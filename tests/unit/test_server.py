"""看板服务契约测试（dashboard/server.py）。

安全边界：所有会写状态文件 / 触发 SSH / 跑 nvidia-smi 的入口都在测试里
monkeypatch 掉——绝不碰真实 dashboard/state/，绝不外联。
端到端 HTTP 用 127.0.0.1 随机端口起真服务验证路由与写回。
"""
from __future__ import annotations

import json
import sys
import threading
import time
import urllib.request
from http.server import ThreadingHTTPServer

import pytest

try:  # dashboard/ 整目录 gitignore（conf-001）——fresh clone 无此模块，整组跳过而非报错
    import server
    from server import (_shortstat, collect_data, collect_eval, parse_apps, parse_gpu,
                        read_json, run_raw, write_json)
except ModuleNotFoundError:
    pytest.skip("dashboard/ 为本地组件（gitignore），跳过看板契约测试", allow_module_level=True)


# ---------- 基础工具 ----------


class TestJsonIo:
    def test_roundtrip(self, tmp_path):
        p = tmp_path / "a" / "b.json"  # write_json 需自动建父目录
        write_json(p, {"项目": "SQLSparrow", "n": 3})
        assert read_json(p, None) == {"项目": "SQLSparrow", "n": 3}

    def test_write_ensure_ascii_false(self, tmp_path):
        p = tmp_path / "c.json"
        write_json(p, {"k": "中文"})
        assert "中文" in p.read_text(encoding="utf-8")

    def test_read_malformed_returns_default(self, tmp_path):
        p = tmp_path / "bad.json"
        p.write_text("{not json", encoding="utf-8")
        assert read_json(p, {"d": 1}) == {"d": 1}

    def test_read_missing_returns_default(self, tmp_path):
        assert read_json(tmp_path / "nope.json", []) == []


class TestRunRaw:
    def test_success_stdout(self):
        assert run_raw(["python", "-c", "print('ok')"], 10) is not None

    def test_missing_binary_returns_none(self):
        assert run_raw(["definitely-not-a-cmd-xyz"], 5) is None

    def test_timeout_returns_none(self):
        assert run_raw(["python", "-c", "import time; time.sleep(5)"], 0.3) is None


# ---------- git 短统计解析 ----------


class TestShortstat:
    def test_full(self):
        assert _shortstat(" 3 files changed, 10 insertions(+), 2 deletions(-)") == \
            {"files": 3, "adds": 10, "dels": 2}

    def test_singular(self):
        assert _shortstat(" 1 file changed, 1 insertion(+)") == \
            {"files": 1, "adds": 1, "dels": 0}

    def test_empty(self):
        assert _shortstat("") == {"files": 0, "adds": 0, "dels": 0}


# ---------- GPU 探针解析 ----------


class TestParseGpu:
    def test_valid(self):
        assert parse_gpu("35, 4096, 8192") == {"ok": True, "util": 35,
                                               "mem_used": 4096, "mem_total": 8192}

    def test_empty_util_field_defaults_zero(self):
        r = parse_gpu(", 1024, 8192")
        assert r["ok"] and r["util"] == 0

    def test_non_digit_skipped(self):
        assert parse_gpu("N/A, x, y") == {"ok": False}

    def test_multiline_takes_first_valid(self):
        text = "garbage\n10, 100, 200\n20, 300, 400"
        assert parse_gpu(text)["mem_used"] == 100

    def test_empty(self):
        assert parse_gpu("") == {"ok": False}


class TestParseApps:
    def test_filters_na_memory(self):
        # Windows 图形进程 mem=N/A 必须滤掉
        text = "123, C:\\Windows\\explorer.exe, N/A\n456, python.exe, 1024"
        apps = parse_apps(text)
        assert len(apps) == 1 and apps[0]["pid"] == "456"

    def test_basename_forward_and_backward_slash(self):
        apps = parse_apps("1, /usr/bin/ollama, 512")
        assert apps[0]["name"] == "ollama"
        apps = parse_apps("1, C:\\tools\\ollama.exe, 512")
        assert apps[0]["name"] == "ollama.exe"

    def test_name_truncated_to_40(self):
        apps = parse_apps("1, x" * 1 + "long-name" + "y" * 60 + ", 10")
        assert len(apps[0]["name"]) <= 40

    def test_capped_at_six(self):
        text = "\n".join(f"{i}, p{i}.exe, {i}" for i in range(10))
        assert len(parse_apps(text)) == 6

    def test_requires_digit_pid(self):
        assert parse_apps("pid, name, 10") == []


# ---------- collect_eval / collect_data ----------


@pytest.fixture()
def fake_dash(tmp_path, monkeypatch):
    """假仓库 + 假看板状态目录：collect_* 的读写全部圈在 tmp。"""
    repo = tmp_path / "repo"
    (repo / "eval" / "results").mkdir(parents=True)
    (repo / "data" / "out").mkdir(parents=True)
    (repo / "data" / "schemas" / "corpus").mkdir(parents=True)
    state = tmp_path / "state"
    state.mkdir()
    monkeypatch.setattr(server, "ROOT", repo)
    monkeypatch.setattr(server, "STATE", state)
    return repo, state


class TestCollectEval:
    def test_scans_and_maps_fields(self, fake_dash):
        repo, _ = fake_dash
        r = repo / "eval" / "results"
        (r / "m1-val238.json").write_text(json.dumps({
            "meta": {"model": "M", "adapter": "A", "samples": "s", "elapsed_s": 9.5},
            "overall": {"correct": 172, "total": 238, "ex": 0.735},
            "by_difficulty": [{"key": 1}],
            "by_naming": [], "by_repair": [],
        }, ensure_ascii=False), encoding="utf-8")
        (r / "broken.json").write_text("{bad", encoding="utf-8")
        evals = collect_eval()
        assert len(evals) == 1
        e = evals[0]
        assert e["file"] == "m1-val238" and e["model"] == "M" and e["n"] == 238
        assert e["overall"]["ex"] == 0.735

    def test_missing_meta_tolerated(self, fake_dash):
        # overall 在、meta 缺 → 字段全默认（老版结果文件的兼容路径）
        repo, _ = fake_dash
        (repo / "eval" / "results" / "x.json").write_text(
            json.dumps({"overall": {"total": 1, "ex": 1.0}}), encoding="utf-8")
        e = collect_eval()[0]
        assert e["model"] == "" and e["n"] == 1

    def test_non_eval_json_skipped(self, fake_dash):
        # 2026-11-22 起非评测 JSON（无 overall 的清单/配置）一律跳过，不进看板
        repo, _ = fake_dash
        r = repo / "eval" / "results"
        (r / "manifest.json").write_text("{}", encoding="utf-8")
        (r / "list.json").write_text("[]", encoding="utf-8")
        assert collect_eval() == []

    def test_subdir_results_included(self, fake_dash):
        # rglob：子目录（val240clean/ 现役考卷系）的结果也进看板数据源
        repo, _ = fake_dash
        sub = repo / "eval" / "results" / "val240clean"
        sub.mkdir()
        (sub / "a.json").write_text(json.dumps({"overall": {"total": 240}}), encoding="utf-8")
        evals = collect_eval()
        assert [e["file"] for e in evals] == ["a"]


def _board(tmp):
    return {"policy": "p", "val_note": "v", "schema_target": 300, "milestones": [
        {"id": "M1", "label": "M1 · 5K", "target_train": 5000,
         "checkpoint": str(tmp / "ckpt" / "v2"), "eval_file": "m1-val238"},
    ]}


class TestCollectDataMilestones:
    def test_data_pending_with_progress(self, fake_dash):
        repo, state = fake_dash
        (repo / "data" / "out" / "train.jsonl").write_text("x\n" * 3000, encoding="utf-8")
        (state / "data_board.json").write_text(json.dumps(_board(repo), ensure_ascii=False),
                                               encoding="utf-8")
        d = collect_data()
        m = d["milestones"][0]
        assert m["status"] == "data_pending"
        assert m["progress"] == 60.0
        assert "还差 2000 条" in d["next_action"]

    def test_ready_to_train_when_data_met_no_ckpt(self, fake_dash):
        repo, state = fake_dash
        (repo / "data" / "out" / "train.jsonl").write_text("x\n" * 5000, encoding="utf-8")
        (state / "data_board.json").write_text(json.dumps(_board(repo), ensure_ascii=False),
                                               encoding="utf-8")
        d = collect_data()
        assert d["milestones"][0]["status"] == "ready_to_train"
        assert "现在就可开训" in d["next_action"]

    def test_training_when_ckpt_dir_exists_no_adapter(self, fake_dash):
        repo, state = fake_dash
        (repo / "data" / "out" / "train.jsonl").write_text("x\n" * 5000, encoding="utf-8")
        b = _board(repo)
        ckpt = repo / "ckpt" / "v2"
        ckpt.mkdir(parents=True)  # 目录出现但 adapter 未落盘
        (state / "data_board.json").write_text(json.dumps(b, ensure_ascii=False),
                                               encoding="utf-8")
        d = collect_data()
        assert d["milestones"][0]["status"] == "training"
        assert "训练中" in d["next_action"]

    def test_trained_when_adapter_lands_and_val_ex_filled(self, fake_dash):
        repo, state = fake_dash
        (repo / "data" / "out" / "train.jsonl").write_text("x\n" * 5000, encoding="utf-8")
        ckpt = repo / "ckpt" / "v2"
        ckpt.mkdir(parents=True)
        (ckpt / "adapter_model.safetensors").write_bytes(b"x")
        (repo / "eval" / "results" / "m1-val238.json").write_text(json.dumps({
            "meta": {}, "overall": {"correct": 172, "total": 238, "ex": 0.735}}),
            encoding="utf-8")
        (state / "data_board.json").write_text(json.dumps(_board(repo), ensure_ascii=False),
                                               encoding="utf-8")
        m = collect_data()["milestones"][0]
        assert m["status"] == "trained"
        assert m["val_ex"] == "73.5%" and m["val_n"] == 238

    def test_trained_without_matching_eval_has_no_val_ex(self, fake_dash):
        repo, state = fake_dash
        (repo / "data" / "out" / "train.jsonl").write_text("x\n" * 5000, encoding="utf-8")
        ckpt = repo / "ckpt" / "v2"
        ckpt.mkdir(parents=True)
        (ckpt / "adapter_model.safetensors").write_bytes(b"x")
        (state / "data_board.json").write_text(json.dumps(_board(repo), ensure_ascii=False),
                                               encoding="utf-8")
        m = collect_data()["milestones"][0]
        assert m["status"] == "trained"
        assert "val_ex" not in m

    def test_override_training_beats_adapter(self, fake_dash):
        repo, state = fake_dash
        (repo / "data" / "out" / "train.jsonl").write_text("x\n" * 5000, encoding="utf-8")
        b = _board(repo)
        b["milestones"][0]["train_status"] = "training"
        ckpt = repo / "ckpt" / "v2"
        ckpt.mkdir(parents=True)
        (ckpt / "adapter_model.safetensors").write_bytes(b"x")
        (state / "data_board.json").write_text(json.dumps(b, ensure_ascii=False),
                                               encoding="utf-8")
        assert collect_data()["milestones"][0]["status"] == "training"

    def test_milestones_sorted_by_target(self, fake_dash):
        repo, state = fake_dash
        (repo / "data" / "out" / "train.jsonl").write_text("", encoding="utf-8")
        b = _board(repo)
        b["milestones"] = list(reversed(b["milestones"])) + [
            {"id": "M0", "label": "M0", "target_train": 100, "checkpoint": ""}]
        (state / "data_board.json").write_text(json.dumps(b, ensure_ascii=False),
                                               encoding="utf-8")
        assert [m["id"] for m in collect_data()["milestones"]] == ["M0", "M1"]


class TestCollectDataVelocity:
    def test_first_probe_no_velocity(self, fake_dash):
        repo, state = fake_dash
        (repo / "data" / "out" / "train.jsonl").write_text("x\n" * 100, encoding="utf-8")
        d = collect_data()
        assert d["actual"]["velocity_per_h"] is None
        assert d["actual"]["velocity_stalled"] is True
        # 首探必须落盘快照
        probe = json.loads((state / "data_probe.json").read_text(encoding="utf-8"))
        assert probe["train"] == 100

    def test_velocity_positive_within_window(self, fake_dash):
        from datetime import datetime, timedelta
        repo, state = fake_dash
        (repo / "data" / "out" / "train.jsonl").write_text("x\n" * 600, encoding="utf-8")
        ts = (datetime.now() - timedelta(hours=1)).isoformat(timespec="seconds")
        (state / "data_probe.json").write_text(
            json.dumps({"train": 300, "ts": ts}), encoding="utf-8")
        d = collect_data()
        assert d["actual"]["velocity_per_h"] == 300  # (600-300)/1h
        assert d["actual"]["velocity_stalled"] is False

    def test_velocity_suppressed_below_10min(self, fake_dash):
        from datetime import datetime, timedelta
        repo, state = fake_dash
        (repo / "data" / "out" / "train.jsonl").write_text("x\n" * 600, encoding="utf-8")
        ts = (datetime.now() - timedelta(minutes=5)).isoformat(timespec="seconds")
        (state / "data_probe.json").write_text(
            json.dumps({"train": 300, "ts": ts}), encoding="utf-8")
        d = collect_data()
        assert d["actual"]["velocity_per_h"] is None  # <10min 的差值是噪声

    def test_velocity_suppressed_beyond_48h(self, fake_dash):
        from datetime import datetime, timedelta
        repo, state = fake_dash
        (repo / "data" / "out" / "train.jsonl").write_text("x\n" * 600, encoding="utf-8")
        ts = (datetime.now() - timedelta(hours=72)).isoformat(timespec="seconds")
        (state / "data_probe.json").write_text(
            json.dumps({"train": 300, "ts": ts}), encoding="utf-8")
        assert collect_data()["actual"]["velocity_per_h"] is None

    def test_velocity_never_negative(self, fake_dash):
        from datetime import datetime, timedelta
        repo, state = fake_dash
        (repo / "data" / "out" / "train.jsonl").write_text("x\n" * 100, encoding="utf-8")
        ts = (datetime.now() - timedelta(hours=1)).isoformat(timespec="seconds")
        (state / "data_probe.json").write_text(
            json.dumps({"train": 500, "ts": ts}), encoding="utf-8")  # 行数倒退（被重建）
        d = collect_data()
        assert d["actual"]["velocity_per_h"] == 0  # max(delta, 0)
        assert d["actual"]["velocity_stalled"] is True


# ---------- 缓存（stale-while-revalidate） ----------


class TestCaches:
    def test_git_cache_first_blocks_then_stale(self, monkeypatch):
        calls = {"n": 0}

        def fake_collect():
            calls["n"] += 1
            return {"n": calls["n"]}

        monkeypatch.setattr(server, "collect_git", fake_collect)
        monkeypatch.setattr(server, "_git_cache", {"ts": 0.0, "data": None})
        a = server.collect_git_cached()
        b = server.collect_git_cached()  # 5s 内 → 直接返回缓存
        assert calls["n"] == 1 and a is b

    def test_git_cache_force_recollects(self, monkeypatch):
        # 2026-11-20 起 force 路径带 2s 合并窗（docstring：并发 force 用锁合并，
        # 2s 内复用刚采结果，防轮询与慢探针重叠堆积）——断言钉住该设计：
        # 窗内复用不重采，窗外真重采。
        calls = {"n": 0}

        def fake_collect():
            calls["n"] += 1
            return {"n": calls["n"]}

        monkeypatch.setattr(server, "collect_git", fake_collect)
        monkeypatch.setattr(server, "_git_cache", {"ts": 0.0, "data": None})
        server.collect_git_cached()
        server.collect_git_cached(force=True)  # 刚采过（<2s）→ 合并窗内复用
        assert calls["n"] == 1
        server._git_cache["ts"] = time.time() - 3  # 拨出合并窗
        server.collect_git_cached(force=True)
        assert calls["n"] == 2

    def test_machine_cache_stale_return(self, monkeypatch):
        monkeypatch.setattr(server, "_probe_all", lambda: [{"id": "local"}])
        monkeypatch.setattr(server, "_probe_cache", {"ts": 0.0, "data": []})
        first = server.collect_machines()
        second = server.collect_machines()
        assert first == [{"id": "local"}]
        assert second == [{"id": "local"}]  # 有旧数据立即返回（后台刷新）

    def test_git_stale_returns_immediately_bg_refreshes(self, monkeypatch):
        # stale-while-revalidate：采集慢时调用方拿旧数据立即返回（不阻塞），
        # 后台线程刷新缓存——下一窗（>5s 后）能看到新数据
        import threading
        release = threading.Event()
        calls = {"n": 0}

        def slow_collect():
            calls["n"] += 1
            release.wait(5)  # 模拟大 git 操作卡住
            return {"fresh": True}

        monkeypatch.setattr(server, "collect_git", slow_collect)
        monkeypatch.setattr(server, "_git_cache", {"ts": 0.0, "data": {"stale": True}})
        t0 = time.monotonic()
        got = server.collect_git_cached()
        assert time.monotonic() - t0 < 1  # 立即返回，没等慢采集
        assert got == {"stale": True}
        release.set()  # 放行后台线程
        for _ in range(50):  # 等后台线程把新数据写回缓存
            if server._git_cache["data"] == {"fresh": True}:
                break
            time.sleep(0.05)
        assert server._git_cache["data"] == {"fresh": True}
        assert calls["n"] == 1

    def test_machine_cache_force_sync_reprobe(self, monkeypatch):
        # force=True 绕过缓存同步重探（页面"强制刷新"按钮）；
        # 2s 合并窗外的 force 才真重探（窗内复用——防轮询与慢探针重叠堆积）
        calls = {"n": 0}

        def fake_probe_all():
            calls["n"] += 1
            return [{"id": f"probe{calls['n']}"}]

        monkeypatch.setattr(server, "_probe_all", fake_probe_all)
        monkeypatch.setattr(server, "_probe_cache",
                            {"ts": time.time() - 3, "data": [{"id": "cached"}]})  # 窗外
        got = server.collect_machines(force=True)
        assert got == [{"id": "probe1"}]  # 新采的，不是缓存
        assert calls["n"] == 1


# ---------- collect_git：真临时仓库集成（解析器契约） ----------


@pytest.fixture()
def git_repo(tmp_path, monkeypatch):
    """真 git 仓库：两提交（一常规 + 一带 body/二进制/多文件），一脏文件。"""
    import subprocess as sp

    def g(*args, **kw):
        return sp.run(["git", "-C", str(repo)] + list(args), check=True,
                      capture_output=True, text=True, encoding="utf-8", **kw)

    repo = tmp_path / "repo"
    repo.mkdir()
    monkeypatch.setattr(server, "ROOT", repo)
    monkeypatch.setattr(server, "STATE", tmp_path / "state")
    (tmp_path / "state").mkdir()
    (tmp_path / "state" / "data_board.json").write_text("{}", encoding="utf-8")
    g("init", "-b", "main")
    g("config", "user.email", "t@t")
    g("config", "user.name", "tester")
    (repo / "a.txt").write_text("hello\n", encoding="utf-8")
    (repo / "sub").mkdir()
    (repo / "sub" / "b.py").write_text("x = 1\n", encoding="utf-8")
    g("add", ".")
    g("commit", "-m", "first: 常规提交")
    # 第二提交：中文文件名 + 二进制 + 提交 body
    (repo / "数据.jsonl").write_text('{"k": 1}\n', encoding="utf-8")
    (repo / "blob.bin").write_bytes(b"\x00\x01\x02")
    (repo / "sub" / "b.py").write_text("x = 2\n", encoding="utf-8")
    g("add", ".")
    g("commit", "-m", "second: 多文件提交", "-m", "这是 body 第一行\nbody 第二行")
    # 脏文件（未提交修改）
    (repo / "a.txt").write_text("hello modified\n", encoding="utf-8")
    return repo


class TestCollectGit:
    def test_branch_and_log_parsed(self, git_repo):
        d = server.collect_git()
        assert d["branch"] == "main"
        assert len(d["log"]) == 2
        first, second = d["log"][0], d["log"][1]  # 新→旧
        assert second["subject"] == "first: 常规提交"
        assert first["subject"] == "second: 多文件提交"
        assert first["body"].startswith("这是 body 第一行")
        assert "body 第二行" in first["body"]

    def test_numstat_aggregated_per_commit(self, git_repo):
        d = server.collect_git()
        second = d["log"][1]  # first 提交：2 文件 +2/-0
        assert second["files"] == 2
        assert second["adds"] == 2 and second["dels"] == 0

    def test_binary_files_marked(self, git_repo):
        d = server.collect_git()
        newest = d["log"][0]  # second 提交含 blob.bin
        assert newest["binary"] is True
        bin_detail = [f for f in newest["files_detail"] if f["path"] == "blob.bin"]
        assert bin_detail and bin_detail[0]["binary"] is True
        assert bin_detail[0]["adds"] is None

    def test_chinese_path_preserved(self, git_repo):
        # core.quotepath=false：中文文件名不许被转义成 \xxx
        d = server.collect_git()
        paths = [f["path"] for f in d["log"][0]["files_detail"]]
        assert "数据.jsonl" in paths

    def test_dirty_file_detected_with_stats(self, git_repo):
        d = server.collect_git()
        assert d["clean"] is False
        hit = [x for x in d["dirty"] if x["path"] == "a.txt"]
        assert hit and hit[0]["unstaged"] is True
        assert hit[0]["adds"] is not None  # numstat 对上了
        assert d["wt"]["unstaged"]["files"] == 1

    def test_enhanced_fields_within_budget(self, git_repo):
        # 空闲仓库预算内：total/toplevel/remote 等增强段齐全
        d = server.collect_git()
        assert d["degraded"] is False
        assert d["total"] == 2
        assert d["toplevel"].endswith("repo") or "repo" in d["toplevel"]
        assert d["first_commit"]  # 首提交日期可解析


# ---------- _refresh_tasks_if_stale：看板自刷新的防炸路径 ----------


class TestRefreshTasksIfStale:
    def test_fresh_state_no_refresh(self, tmp_path, monkeypatch):
        # task_queue.json 60s 内更新过 → 不触发刷新（连 import 都不该发生）
        monkeypatch.setattr(server, "STATE", tmp_path)
        (tmp_path / "task_queue.json").write_text("{}", encoding="utf-8")
        imported = []

        class Boom:
            def __getattr__(self, name):
                imported.append(name)
                raise AssertionError("不应触碰 taskctl")

        import types
        fake = types.ModuleType("taskctl")
        fake.load_env = lambda: (_ for _ in ()).throw(AssertionError("不应加载"))
        monkeypatch.setitem(sys.modules, "taskctl", Boom())
        monkeypatch.setattr(server, "_tasks_last_refresh", 0.0)
        server._refresh_tasks_if_stale()  # 新鲜 → 直接返回
        assert not imported

    def test_stale_failure_silent(self, tmp_path, monkeypatch, capsys):
        # 过期 + taskctl 抛异常 → 打印一行、沿用旧状态（看板宁可旧不能挂）
        monkeypatch.setattr(server, "STATE", tmp_path)
        stale = tmp_path / "task_queue.json"
        stale.write_text("{}", encoding="utf-8")
        import os
        old = time.time() - 120
        os.utime(stale, (old, old))
        import types
        fake = types.ModuleType("taskctl")

        def boom():
            raise RuntimeError("ssh 断了")

        fake.load_env = boom
        monkeypatch.setitem(sys.modules, "taskctl", fake)
        monkeypatch.syspath_prepend(str(tmp_path))  # import taskctl 命中 fake
        monkeypatch.setattr(server, "_tasks_last_refresh", 0.0)
        server._refresh_tasks_if_stale()  # 不抛
        assert "实时刷新失败" in capsys.readouterr().out

    def test_lock_contention_yields(self, tmp_path, monkeypatch):
        # 已有刷新在跑（锁被占）→ 后来者直接返回（不排队堆积线程）
        monkeypatch.setattr(server, "STATE", tmp_path)
        server._tasks_refresh_lock.acquire()
        try:
            server._refresh_tasks_if_stale()  # 非阻塞获取失败 → 静默返回
        finally:
            server._tasks_refresh_lock.release()


# ---------- 端到端 HTTP（真服务，假状态） ----------


@pytest.fixture()
def httpd(tmp_path, monkeypatch):
    state = tmp_path / "state"
    state.mkdir()
    monkeypatch.setattr(server, "STATE", state)
    # 状态文件夹具
    (state / "confirmations.json").write_text(json.dumps({"items": [
        {"id": "conf-1", "status": "pending", "title": "拍板事项"}]}, ensure_ascii=False),
        encoding="utf-8")
    (state / "skills.json").write_text(json.dumps({"items": [
        {"id": "sk-1", "status": "pending", "title": "技能候选"}]}, ensure_ascii=False),
        encoding="utf-8")
    (state / "task_queue.json").write_text(json.dumps({"tasks": [], "probe": {}}),
                                           encoding="utf-8")
    (state / "plan.json").write_text(json.dumps({"project": "SQLSparrow", "phases": []}),
                                     encoding="utf-8")
    (state / "data_board.json").write_text(json.dumps({"milestones": []}), encoding="utf-8")
    # 外联与重探针全部掐掉：/api/all 的实时段用哨兵
    monkeypatch.setattr(server, "_refresh_tasks_if_stale", lambda: None)
    monkeypatch.setattr(server, "collect_machines", lambda force=False: [])
    monkeypatch.setattr(server, "collect_git_cached", lambda force=False: {"branch": "test"})
    monkeypatch.setattr(server, "collect_data", lambda: {"actual": {}})
    monkeypatch.setattr(server, "collect_eval", lambda: [])
    srv = ThreadingHTTPServer(("127.0.0.1", 0), server.Handler)
    t = threading.Thread(target=srv.serve_forever, daemon=True)
    t.start()
    yield f"http://127.0.0.1:{srv.server_address[1]}", state
    srv.shutdown()


def get(url):
    try:
        with urllib.request.urlopen(url, timeout=5) as r:
            return r.status, r.read()
    except urllib.error.HTTPError as e:
        return e.code, e.read()


def post(url, payload):
    req = urllib.request.Request(url, data=json.dumps(payload).encode("utf-8"),
                                 headers={"Content-Type": "application/json"}, method="POST")
    try:
        with urllib.request.urlopen(req, timeout=5) as r:
            return r.status, r.read()
    except urllib.error.HTTPError as e:
        return e.code, e.read()


class TestHttp:
    def test_index_served(self, httpd):
        base, _ = httpd
        status, body = get(base + "/")
        assert status == 200 and b"__APP_MTIME__" not in body  # 版本戳已注入

    def test_api_all_shape(self, httpd):
        base, _ = httpd
        status, body = get(base + "/api/all")
        data = json.loads(body)
        assert status == 200
        for key in ("now", "plan", "machines", "confirmations", "achievements",
                    "eval", "data", "skills", "tasks", "git"):
            assert key in data, key

    def test_api_all_force_flag_passthrough(self, httpd):
        # force=1（页面"强制刷新"）：响应标记 forced，且采集器收到 force=True
        base, _ = httpd
        seen = {}
        orig_machines = server.collect_machines

        def spy_machines(force=False):
            seen["machines_force"] = force
            return orig_machines(force=force)

        server.collect_machines = spy_machines
        try:
            _, body = get(base + "/api/all?force=1")
            assert json.loads(body)["forced"] is True
            assert seen["machines_force"] is True
            # 普通请求不强制
            _, body = get(base + "/api/all")
            assert json.loads(body)["forced"] is False
        finally:
            server.collect_machines = orig_machines

    def test_404(self, httpd):
        base, _ = httpd
        status, _ = get(base + "/api/nope")
        assert status == 404

    def test_confirm_resolves_pending(self, httpd):
        base, state = httpd
        status, _ = post(base + "/api/confirm/conf-1",
                         {"choice": "同意", "text": "没意见"})
        assert status == 200
        items = json.loads((state / "confirmations.json").read_text(encoding="utf-8"))["items"]
        it = items[0]
        assert it["status"] == "resolved" and it["resolved_at"]
        assert it["response"] == {"choice": "同意", "text": "没意见"}

    def test_confirm_twice_is_404(self, httpd):
        # 已 resolved 的不再命中（幂等防线：重复点选不覆盖历史答复）
        base, _ = httpd
        post(base + "/api/confirm/conf-1", {"choice": "同意"})
        status, _ = post(base + "/api/confirm/conf-1", {"choice": "改主意"})
        assert status == 404

    def test_confirm_unknown_id_404(self, httpd):
        base, _ = httpd
        status, _ = post(base + "/api/confirm/nope", {})
        assert status == 404

    def test_confirm_truncates_oversized_text(self, httpd):
        base, state = httpd
        post(base + "/api/confirm/conf-1", {"choice": "x" * 900, "text": "t" * 5000})
        items = json.loads((state / "confirmations.json").read_text(encoding="utf-8"))["items"]
        assert len(items[0]["response"]["choice"]) == 500
        assert len(items[0]["response"]["text"]) == 2000

    @pytest.mark.parametrize("choice,expected", [
        ("record", "approved"), ("later", "later"),
        ("skip", "skipped"), ("reopen", "pending")])
    def test_skill_choices(self, httpd, choice, expected):
        base, state = httpd
        status, _ = post(base + f"/api/skill/sk-1", {"choice": choice})
        assert status == 200
        items = json.loads((state / "skills.json").read_text(encoding="utf-8"))["items"]
        assert items[0]["status"] == expected and items[0]["decided_at"]

    def test_skill_bad_choice_400(self, httpd):
        base, _ = httpd
        status, _ = post(base + "/api/skill/sk-1", {"choice": "随手"})
        assert status == 400

    def test_skill_reopen_then_redecide(self, httpd):
        # 改主意流：skip → reopen（回 pending）→ record（approved）
        base, state = httpd
        post(base + "/api/skill/sk-1", {"choice": "skip"})
        post(base + "/api/skill/sk-1", {"choice": "reopen"})
        items = json.loads((state / "skills.json").read_text(encoding="utf-8"))["items"]
        assert items[0]["status"] == "pending"
        post(base + "/api/skill/sk-1", {"choice": "record"})
        items = json.loads((state / "skills.json").read_text(encoding="utf-8"))["items"]
        assert items[0]["status"] == "approved"

    def test_post_malformed_body_still_works(self, httpd):
        # 请求体不是合法 JSON → 当空 body 处理，choice 落 "" → 400（而不是 500）
        req = urllib.request.Request(httpd[0] + "/api/skill/sk-1",
                                     data=b"not json", method="POST")
        try:
            with urllib.request.urlopen(req, timeout=5) as r:
                status = r.status
        except urllib.error.HTTPError as e:
            status = e.code
        assert status == 400
