"""任务大厅控制器契约测试（tools/taskctl.py）——全部离线，不碰阿里云。

钉住四件事：
  - eval_gate 门槛矩阵（里程碑制不可绕过的机器判据）
  - build_state 三态推导（open/claimed/done/locked）与探针复用策略
    （协作者机器绝不现探，防全 0 污染门槛）
  - .env 装载
  - 真实 tasks_catalog.json 的结构完整性（目录=唯一权威元数据）
"""
from __future__ import annotations

import json

import pytest

import taskctl


# ---------- 连接与 .env ----------


class TestEnv:
    def test_target_and_root(self):
        env = {"ALI_USER": "u1", "ALI_HOST": "h1", "ALI_WORK_PATH": "/w/"}
        assert taskctl._target(env) == "u1@h1"
        assert taskctl.tasks_root(env) == "/w/tasks"  # 尾斜杠剥掉
        assert taskctl.tasks_root({**env, "ALI_WORK_PATH": "/w"}) == "/w/tasks"

    def test_load_env_missing_file(self, tmp_path, monkeypatch):
        monkeypatch.setattr(taskctl, "REPO_ROOT", tmp_path)
        with pytest.raises(SystemExit, match="缺 .env"):
            taskctl.load_env()

    def test_load_env_missing_key(self, tmp_path, monkeypatch):
        monkeypatch.setattr(taskctl, "REPO_ROOT", tmp_path)
        (tmp_path / ".env").write_text("ALI_HOST=h1\nALI_USER=u1\n", encoding="utf-8")
        with pytest.raises(SystemExit, match="ALI_WORK_PATH"):
            taskctl.load_env()

    def test_load_env_parses_comments_and_blanks(self, tmp_path, monkeypatch):
        monkeypatch.setattr(taskctl, "REPO_ROOT", tmp_path)
        (tmp_path / ".env").write_text(
            "# 注释\n\nALI_HOST = h1\nALI_USER=u1\nALI_WORK_PATH=/w\nOTHER=x\n",
            encoding="utf-8")
        env = taskctl.load_env()
        assert env == {"ALI_HOST": "h1", "ALI_USER": "u1", "ALI_WORK_PATH": "/w", "OTHER": "x"}


# ---------- eval_gate：门槛矩阵 ----------


PROBE = {"train_count": 7000, "val_count": 238, "schema_count": 300,
         "bench_schema_count": 40, "probed_at": "2026-11-19T01:00:00"}


class TestEvalGate:
    def test_none_open(self):
        ok, why = taskctl.eval_gate({}, PROBE, set())
        assert ok and "无门槛" in why

    def test_manual_always_locked(self):
        ok, why = taskctl.eval_gate({"gate": {"type": "manual", "desc": "用户拍板"}},
                                    PROBE, set())
        assert not ok and why == "用户拍板"

    def test_manual_default_desc(self):
        _, why = taskctl.eval_gate({"gate": {"type": "manual"}}, PROBE, set())
        assert why == "人工判定"

    def test_task_done_all_met(self):
        g = {"gate": {"type": "task_done", "tasks": ["A", "B"]}}
        ok, why = taskctl.eval_gate(g, PROBE, {"A", "B"})
        assert ok and "已完成" in why

    def test_task_done_missing(self):
        g = {"gate": {"type": "task_done", "tasks": ["A", "B"]}}
        ok, why = taskctl.eval_gate(g, PROBE, {"A"})
        assert not ok and "B" in why

    def test_data_milestone_met(self):
        g = {"gate": {"type": "data_milestone", "train_min": 5000, "schema_min": 300}}
        ok, why = taskctl.eval_gate(g, PROBE, set())
        assert ok and "达标" in why

    def test_data_milestone_train_short(self):
        g = {"gate": {"type": "data_milestone", "train_min": 12000, "schema_min": 300}}
        ok, why = taskctl.eval_gate(g, PROBE, set())
        assert not ok and "train 7000/12000" in why

    def test_data_milestone_schema_short(self):
        g = {"gate": {"type": "data_milestone", "train_min": 0, "schema_min": 500}}
        ok, why = taskctl.eval_gate(g, PROBE, set())
        assert not ok and "schema 300/500" in why

    def test_data_milestone_both_short_joined(self):
        g = {"gate": {"type": "data_milestone", "train_min": 12000, "schema_min": 500}}
        _, why = taskctl.eval_gate(g, PROBE, set())
        assert "train" in why and "schema" in why  # 两项都列出

    def test_unknown_gate_type_locked(self):
        ok, why = taskctl.eval_gate({"gate": {"type": "weird"}}, PROBE, set())
        assert not ok and "未知门槛类型" in why

    def test_missing_gate_key_means_none(self):
        ok, _ = taskctl.eval_gate({"id": "x"}, PROBE, set())
        assert ok


# ---------- remote_scan_claims（mock ssh：META 键名映射与容错） ----------


class TestRemoteScanClaims:
    """钉住调度机器侧的锁文件解析契约——b555f52 修过服务器侧同族缺陷（at→claimed_at），
    调度机器这条路径同样不许漂。"""

    ENV = {"ALI_USER": "u", "ALI_HOST": "h", "ALI_WORK_PATH": "/w"}

    @staticmethod
    def _ssh_mock(files: list[str], metas: dict[str, str]):
        """files = find 输出行（claims/<tid>/CLAIM|META|DONE）；metas = META 路径→内容。"""
        def fake_ssh(env, cmd, timeout=60):
            if cmd.startswith("find "):
                return 0, "\n".join(files)
            if cmd.startswith("cat "):
                path = cmd.split("cat ", 1)[1].strip("'")
                return 0, metas.get(path, "")
            return 0, ""
        return fake_ssh

    def test_meta_at_key_mapped_to_claimed_at(self, monkeypatch):
        # META 写入键是 at（_meta_write 契约），读出必须映射成 claimed_at
        files = ["/w/tasks/claims/T-A/CLAIM", "/w/tasks/claims/T-A/META"]
        metas = {"/w/tasks/claims/T-A/META":
                 json.dumps({"who": "张三", "machine": "4070本", "at": "2026-11-15T10:00:00"})}
        monkeypatch.setattr(taskctl, "ssh", self._ssh_mock(files, metas))
        c = taskctl.remote_scan_claims(self.ENV)
        assert c == {"T-A": {"who": "张三", "machine": "4070本",
                             "claimed_at": "2026-11-15T10:00:00"}}

    def test_done_flag_and_done_at_filled(self, monkeypatch):
        files = ["/w/tasks/claims/T-A/CLAIM", "/w/tasks/claims/T-A/META",
                 "/w/tasks/claims/T-A/DONE"]
        metas = {"/w/tasks/claims/T-A/META": json.dumps({"who": "w", "machine": "m", "at": "t"})}
        monkeypatch.setattr(taskctl, "ssh", self._ssh_mock(files, metas))
        c = taskctl.remote_scan_claims(self.ENV)
        assert c["T-A"]["done"] is True
        assert c["T-A"]["done_at"]  # 调度机器侧现状：扫描时刻兜底（服务器侧已改 mtime，见 scan_state）

    def test_broken_meta_tolerated(self, monkeypatch):
        files = ["/w/tasks/claims/T-A/CLAIM", "/w/tasks/claims/T-A/META"]
        metas = {"/w/tasks/claims/T-A/META": "not json"}
        monkeypatch.setattr(taskctl, "ssh", self._ssh_mock(files, metas))
        c = taskctl.remote_scan_claims(self.ENV)
        assert c == {"T-A": {}}  # 条目在、claim 信息空

    def test_find_failure_returns_empty(self, monkeypatch):
        monkeypatch.setattr(taskctl, "ssh", lambda env, cmd, timeout=60: (1, "err"))
        assert taskctl.remote_scan_claims(self.ENV) == {}

    def test_stray_lines_ignored(self, monkeypatch):
        files = ["", "  ", "no-slash-line", "/w/tasks/claims/T-A/META"]
        metas = {"/w/tasks/claims/T-A/META": json.dumps({"who": "w", "at": "t"})}
        monkeypatch.setattr(taskctl, "ssh", self._ssh_mock(files, metas))
        assert set(taskctl.remote_scan_claims(self.ENV)) == {"T-A"}


# ---------- cmd_claim：门槛复核-收回流程（里程碑制不可绕过） ----------


CLAIM_CATALOG = {
    "policy": "p",
    "tasks": [
        {"id": "T-FREE", "title": "无门槛", "kind": "eng", "gate": {"type": "none"}},
        {"id": "T-MILE", "title": "里程碑", "kind": "train",
         "gate": {"type": "data_milestone", "train_min": 99999, "schema_min": 99999}},
    ],
}


class TestCmdClaim:
    """认领 = mkdir 原子锁 + 事后门槛复核：锁定任务的锁立即收回（不可绕过里程碑制）。
    全程 mock ssh/scp/刷新链，不碰远端与本地看板状态。"""

    @pytest.fixture()
    def claim_env(self, monkeypatch):
        ssh_calls: list[str] = []
        exports: list[dict] = []

        def fake_ssh(env, cmd, timeout=60):
            ssh_calls.append(cmd)
            if cmd.startswith("mkdir "):
                return (0, "") if not any(c.startswith("rm -rf") for c in ssh_calls) else (0, "")
            return 0, ""

        # mkdir 第二次（同 tid）返回失败——用集合记已建目录模拟原子锁
        made: set[str] = set()

        def fake_ssh2(env, cmd, timeout=60):
            ssh_calls.append(cmd)
            if cmd.startswith("mkdir ") and "/claims/" in cmd:
                tid_dir = cmd.split("mkdir ", 1)[1].split(" 2>")[0].strip().strip("'\"")
                if tid_dir in made:
                    return 1, "File exists"
                made.add(tid_dir)
                return 0, ""
            return 0, ""

        def fake_refresh(env):
            state = {"project": "SQLSparrow", "probe_source": "x",
                     "probe": {"train_count": 100, "val_count": 0, "schema_count": 10,
                               "bench_schema_count": 0, "probed_at": "t"},
                     "tasks": [
                         {"id": "T-FREE", "title": "无门槛", "status": "claimed",
                          "gate": {"type": "none"}, "claim": None},
                         {"id": "T-MILE", "title": "里程碑", "status": "claimed",
                          "gate": {"type": "data_milestone", "train_min": 99999,
                                   "schema_min": 99999}, "claim": None},
                     ]}
            exports.append(state)
            return state

        monkeypatch.setattr(taskctl, "load_env", lambda: {"ALI_USER": "u", "ALI_HOST": "h",
                                                           "ALI_WORK_PATH": "/w"})
        monkeypatch.setattr(taskctl, "ssh", fake_ssh2)
        monkeypatch.setattr(taskctl, "scp_to", lambda *a, **kw: None)
        monkeypatch.setattr(taskctl, "load_catalog", lambda env=None: CLAIM_CATALOG)
        monkeypatch.setattr(taskctl, "refresh_and_export", fake_refresh)
        return {"ssh_calls": ssh_calls, "made": made, "exports": exports}

    @staticmethod
    def claim_args(tid):
        import argparse
        return argparse.Namespace(tid=tid, who="张三", machine="4070本")

    def test_claim_open_task_succeeds(self, claim_env, capsys):
        taskctl.cmd_claim(self.claim_args("T-FREE"))
        out = capsys.readouterr().out
        assert "已接取 T-FREE" in out and "张三 @ 4070本" in out
        # 没有收回动作
        assert not any("rm -rf" in c for c in claim_env["ssh_calls"])

    def test_claim_locked_task_releases_lock(self, claim_env):
        # 里程碑门槛未达标（probe 100 << 99999）→ 认领锁立即收回 + 退出
        with pytest.raises(SystemExit, match="门槛未达标"):
            taskctl.cmd_claim(self.claim_args("T-MILE"))
        assert any("rm -rf" in c and "T-MILE" in c for c in claim_env["ssh_calls"])  # 锁被收回
        assert len(claim_env["exports"]) == 2  # 收回后又刷新一次（看板回归真实状态）

    def test_claim_contended_task_exits(self, claim_env):
        # 原子锁：第二个认领者 mkdir 失败 → 直接退出（不写 META、不复核门槛）
        taskctl.cmd_claim(self.claim_args("T-FREE"))
        with pytest.raises(SystemExit, match="已被接取"):
            taskctl.cmd_claim(self.claim_args("T-FREE"))

    def test_claim_unknown_task_releases_lock(self, claim_env):
        # 目录里没有的任务：mkdir 居然成功（远端无约束）→ 复核发现不在目录 → 收回
        with pytest.raises(SystemExit, match="门槛未达标"):
            taskctl.cmd_claim(self.claim_args("T-GHOST"))
        assert any("rm -rf" in c and "T-GHOST" in c for c in claim_env["ssh_calls"])


# ---------- probe_repo ----------


class TestProbeRepo:
    def test_counts(self, tmp_path, monkeypatch):
        monkeypatch.setattr(taskctl, "REPO_ROOT", tmp_path)
        out = tmp_path / "data" / "out"
        out.mkdir(parents=True)
        (out / "train.jsonl").write_text("a\nb\nc\n", encoding="utf-8")
        (out / "val.jsonl").write_text("v1\n", encoding="utf-8")
        corpus = tmp_path / "data" / "schemas" / "corpus"
        corpus.mkdir(parents=True)
        (corpus / "s1_a_b.sql").write_text("x", encoding="utf-8")
        (corpus / "s2_c_d.sql").write_text("x", encoding="utf-8")
        (corpus / "notes.md").write_text("x", encoding="utf-8")
        bench = tmp_path / "data" / "schemas" / "bench"
        bench.mkdir(parents=True)
        (bench / "s1.sql").write_text("x", encoding="utf-8")
        (bench / "readme.md").write_text("x", encoding="utf-8")
        p = taskctl.probe_repo()
        assert p["train_count"] == 3
        assert p["val_count"] == 1
        assert p["schema_count"] == 2  # 只数 .sql
        assert p["bench_schema_count"] == 1  # 只数 s*.sql
        assert p["probed_at"]

    def test_missing_paths_zero(self, tmp_path, monkeypatch):
        monkeypatch.setattr(taskctl, "REPO_ROOT", tmp_path)
        p = taskctl.probe_repo()
        assert p["train_count"] == 0 and p["schema_count"] == 0 and p["val_count"] == 0


# ---------- build_state：三态推导与探针策略 ----------


CATALOG = {
    "policy": "p",
    "tasks": [
        {"id": "T-OPEN", "title": "开放任务", "kind": "eng", "gate": {"type": "none"},
         "device": "cpu", "eta": "1h", "run": "run.md", "deliverable": "d"},
        {"id": "T-MILE", "title": "里程碑任务", "kind": "train",
         "gate": {"type": "data_milestone", "train_min": 5000, "schema_min": 300},
         "device": "gpu", "eta": "9h", "run": "run.md", "deliverable": "d"},
        {"id": "T-AFTER-A", "title": "前置 A", "kind": "eng", "gate": {"type": "none"},
         "device": "cpu", "eta": "1h", "run": "run.md", "deliverable": "d"},
        {"id": "T-AFTER-B", "title": "依赖 B", "kind": "eng",
         "gate": {"type": "task_done", "tasks": ["T-AFTER-A"]}},
    ],
}


@pytest.fixture()
def fake_repo(tmp_path, monkeypatch):
    repo = tmp_path / "repo"
    (repo / "tools").mkdir(parents=True)
    (repo / "tools" / "tasks_catalog.json").write_text(
        json.dumps(CATALOG, ensure_ascii=False), encoding="utf-8")
    monkeypatch.setattr(taskctl, "REPO_ROOT", repo)
    monkeypatch.setattr(taskctl, "remote_scan_claims", lambda env: {})
    monkeypatch.setattr(taskctl, "_fetch_remote_json", lambda env, p: None)
    return repo


def st_by_id(state):
    return {t["id"]: t for t in state["tasks"]}


ENV = {"ALI_USER": "u", "ALI_HOST": "h", "ALI_WORK_PATH": "/w"}
# 注：build_state 的探针复用路径参数 f"{tasks_root(env)}/…" 在调用 mock 前求值，
# 所以必须传合法 env dict 而非 None。


class TestBuildState:
    def test_open_when_gate_ok(self, fake_repo):
        st = st_by_id(taskctl.build_state(ENV))
        assert st["T-OPEN"]["status"] == "open"
        assert st["T-OPEN"]["gate_why"] == ""

    def test_locked_when_milestone_not_met(self, fake_repo):
        # 探针走 _fetch_remote_json（mock 返回 None）→ 全 0 → 锁定
        st = st_by_id(taskctl.build_state(ENV))
        assert st["T-MILE"]["status"] == "locked"
        assert "train" in st["T-MILE"]["gate_why"]

    def test_probe_reused_from_server_not_reprobed(self, fake_repo, monkeypatch):
        # 协作者机器（无 data/out）必须复用远端旧探针——绝不全 0 污染门槛
        old = {"probe": {"train_count": 7000, "val_count": 238, "schema_count": 300,
                         "bench_schema_count": 0, "probed_at": "2026-11-18T20:00:00"}}
        monkeypatch.setattr(taskctl, "_fetch_remote_json", lambda env, p: old)
        state = taskctl.build_state(ENV)
        st = st_by_id(state)
        assert st["T-MILE"]["status"] == "open"
        assert "复用" in state["probe_source"]

    def test_probe_missing_marks_source(self, fake_repo):
        state = taskctl.build_state(ENV)
        assert "缺失" in state["probe_source"]
        assert state["probe"]["probed_at"] is None

    def test_factory_machine_probes_locally(self, fake_repo):
        # 本地有 data/out/train.jsonl → 现探（训练机器身份）
        out = fake_repo / "data" / "out"
        out.mkdir(parents=True)
        (out / "train.jsonl").write_text("x\n" * 6000, encoding="utf-8")
        corpus = fake_repo / "data" / "schemas" / "corpus"
        corpus.mkdir(parents=True)
        for i in range(300):
            (corpus / f"s{i:04d}_a_b.sql").write_text("-- >>> DDL\n-- >>> SEEDS\n",
                                                      encoding="utf-8")
        state = taskctl.build_state(ENV)
        assert "训练环境本地探针" in state["probe_source"]
        assert state["probe"]["train_count"] == 6000
        assert state["probe"]["schema_count"] == 300
        assert st_by_id(state)["T-MILE"]["status"] == "open"

    def test_claimed_beats_locked_display(self, fake_repo, monkeypatch):
        # 已被认领的任务显示 claimed——门槛复核是 claim 时的职责，展示层不越权
        monkeypatch.setattr(taskctl, "remote_scan_claims",
                            lambda env: {"T-MILE": {"who": "w", "machine": "m",
                                                    "claimed_at": "t"}})
        st = st_by_id(taskctl.build_state(ENV))
        assert st["T-MILE"]["status"] == "claimed"
        assert st["T-MILE"]["claim"]["who"] == "w"

    def test_done_and_done_gate_chain(self, fake_repo, monkeypatch):
        # A done → 依赖 A 的 B 解锁为 open
        claims = {"T-AFTER-A": {"done": True, "done_at": "2026-11-19T01:00:00",
                                "who": "w", "machine": "m", "claimed_at": "t"}}
        monkeypatch.setattr(taskctl, "remote_scan_claims", lambda env: claims)
        st = st_by_id(taskctl.build_state(ENV))
        assert st["T-AFTER-A"]["status"] == "done"
        assert st["T-AFTER-A"]["done_at"] == "2026-11-19T01:00:00"
        assert st["T-AFTER-B"]["status"] == "open"

    def test_claim_without_done_is_claimed_not_done(self, fake_repo, monkeypatch):
        monkeypatch.setattr(taskctl, "remote_scan_claims",
                            lambda env: {"T-OPEN": {"who": "w", "machine": "m"}})
        st = st_by_id(taskctl.build_state(ENV))
        assert st["T-OPEN"]["status"] == "claimed"
        assert st["T-OPEN"]["done_at"] is None

    def test_catalog_fields_copied_only_when_present(self, fake_repo):
        # CATALOG 里 T-AFTER-B 缺 device/eta/run/deliverable → 不造空字段
        st = st_by_id(taskctl.build_state(ENV))
        assert "device" not in st["T-AFTER-B"]

    def test_policy_passthrough(self, fake_repo):
        assert taskctl.build_state(ENV)["policy"] == "p"


class TestPrintState:
    def test_smoke_labels(self, fake_repo, capsys):
        state = taskctl.build_state(ENV)
        taskctl.print_state(state)
        out = capsys.readouterr().out
        assert "🔒" in out and "○" in out  # locked 与 open 都出现
        assert "T-MILE" in out and "train" in out  # 门槛原因带探针数


# ---------- 真实目录完整性（tools/tasks_catalog.json） ----------


class TestCatalogIntegrity:
    @pytest.fixture(scope="class")
    def real_catalog(self):
        return json.loads((taskctl.REPO_ROOT / "tools" / "tasks_catalog.json")
                          .read_text(encoding="utf-8"))

    def test_ids_unique(self, real_catalog):
        ids = [t["id"] for t in real_catalog["tasks"]]
        assert len(ids) == len(set(ids))

    def test_required_fields(self, real_catalog):
        for t in real_catalog["tasks"]:
            assert t.get("id") and t.get("title") and t.get("kind"), t
            assert "gate" in t and "deliverable" in t, t["id"]

    def test_gate_types_known(self, real_catalog):
        for t in real_catalog["tasks"]:
            g = t.get("gate") or {}
            # cancelled = conf-009 传播线取消引入的合法状态（88adb6c，看板 ✂ 已取消）
            assert g.get("type", "none") in {"none", "manual", "task_done",
                                             "data_milestone", "cancelled"}, t["id"]

    def test_task_done_refs_resolve(self, real_catalog):
        ids = {t["id"] for t in real_catalog["tasks"]}
        for t in real_catalog["tasks"]:
            for dep in (t.get("gate") or {}).get("tasks", []):
                assert dep in ids, f"{t['id']} 依赖不存在的 {dep}"

    def test_milestone_gate_numbers_pinned(self, real_catalog):
        # 里程碑门槛铁律的机器化（M1=5K/300 → M2=12K/500 → M3=30K 数据门槛）：
        # 这些数字是用户拍板的训练发车线，改数字 = 改铁律，必须先过这里
        # （M3 原为"斜率人工判定"条件触发，conf-006 拍板 + f709e45 落地后转为 data_milestone，
        #   去拆段化后单一任务 T-M2-SFT / T-M3-SFT——e6e68a1）
        by_id = {t["id"]: t for t in real_catalog["tasks"]}
        m1 = by_id["T-M1-SFT-PLAIN"]["gate"]
        assert (m1["train_min"], m1["schema_min"]) == (5000, 300)
        m2 = by_id["T-M2-SFT"]["gate"]
        assert (m2["train_min"], m2["schema_min"]) == (12000, 500)
        assert m2["milestone"] == "M2"
        m3 = by_id["T-M3-SFT"]["gate"]
        assert m3["type"] == "data_milestone" and m3["milestone"] == "M3"
        assert (m3["train_min"], m3["schema_min"]) == (30000, 500)

    def test_train_tasks_all_gated(self, real_catalog):
        # kind=train 的任务必须有非 none 门槛（训练任务永不裸奔）
        for t in real_catalog["tasks"]:
            if t.get("kind") == "train":
                g = t.get("gate") or {}
                assert g.get("type") != "none", f"{t['id']} 训练任务无门槛"

    def test_continuation_segments_chain_in_order(self, real_catalog):
        # M2/M3 续跑段必须链式依赖（P2←P1、P3←P2…）——乱序解锁会把段边界搞乱
        by_id = {t["id"]: t for t in real_catalog["tasks"]}
        for series in ("T-M2-SFT-P", "T-M3-SFT-P"):
            segs = sorted(t for t in by_id if t.startswith(series))
            nums = [int(t.split("-P")[-1]) for t in segs]
            assert nums == sorted(nums)
            for t, n in zip(segs, nums):
                if n == 1:
                    continue
                deps = (by_id[t]["gate"] or {}).get("tasks", [])
                assert f"{series}{n - 1}" in deps, f"{t} 未依赖前一段 {series}{n - 1}"

    def test_bundle_tid_sets_exist_in_catalog(self, real_catalog):
        # pack_bundles 里硬编码的任务集合必须在目录里有定义（防目录/打包两处漂移）
        from pack_bundles import M1_TIDS, SEGMENT_HEAD_TIDS
        ids = {t["id"] for t in real_catalog["tasks"]}
        assert M1_TIDS <= ids
        assert SEGMENT_HEAD_TIDS <= ids
