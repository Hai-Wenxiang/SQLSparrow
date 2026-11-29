"""大厅状态自愈脚本契约测试（tools/task_bundles/scan_state.py）。

这是阿里云服务器端 systemd timer 每 5 分钟跑的关键基础设施——并行会话绕过
taskctl 直接写锁（touch DONE / mkdir CLAIM）也要能被它收敛。钉住：
  - eval_gate 门槛矩阵（与 taskctl 同口径的独立实现，两处不许漂移）
  - META 键名对齐（at→claimed_at）与 broken META 容错
  - done_at 取 DONE 文件 mtime（稳定不漂移，b555f52 修复的缺陷不再复发）
  - 探针缺失时保守置 0（所有门槛锁死——宁可锁不可放）
  - 三态推导 + 输出双写（tasks-state.json 与 www/ 副本）
"""
from __future__ import annotations

import json
import os
import sys
from datetime import datetime, timedelta
from pathlib import Path

import pytest

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "tools" / "task_bundles"))

import scan_state


@pytest.fixture()
def tasks_root(tmp_path, monkeypatch):
    """假远端 tasks/ 目录：catalog + claims + www。"""
    t = tmp_path / "tasks"
    (t / "claims").mkdir(parents=True)
    (t / "www").mkdir()
    monkeypatch.setattr(scan_state, "TASKS", t)
    return t


CATALOG = {
    "policy": "里程碑门槛制",
    "tasks": [
        {"id": "T-OPEN", "title": "开放", "kind": "eng", "gate": {"type": "none"},
         "device": "cpu", "eta": "1h", "run": "run.md", "deliverable": "d"},
        {"id": "T-MILE", "title": "里程碑", "kind": "train",
         "gate": {"type": "data_milestone", "train_min": 12000, "schema_min": 500}},
        {"id": "T-AFTER", "title": "依赖", "kind": "eng",
         "gate": {"type": "task_done", "tasks": ["T-OPEN"]}},
        {"id": "T-MANUAL", "title": "人工", "kind": "doc",
         "gate": {"type": "manual", "desc": "用户拍板"}},
    ],
}


def seed_catalog(root: Path, catalog=None):
    (root / "catalog.json").write_text(json.dumps(catalog or CATALOG, ensure_ascii=False),
                                       encoding="utf-8")


def seed_claim(root: Path, tid: str, who="w", machine="m", at="2026-11-15T10:00:00",
               done=False, done_at=None, meta_extra=None, meta_raw=None):
    d = root / "claims" / tid
    d.mkdir(parents=True, exist_ok=True)
    meta = meta_raw if meta_raw is not None else {
        "who": who, "machine": machine, "at": at, **(meta_extra or {})}
    (d / "META").write_text(json.dumps(meta, ensure_ascii=False), encoding="utf-8")
    (d / "CLAIM").write_text("", encoding="utf-8")
    if done:
        done_file = d / "DONE"
        done_file.write_text("", encoding="utf-8")
        if done_at is not None:  # done_at 是绝对时间——回写 DONE 的 mtime
            ts = done_at.timestamp()
            os.utime(done_file, (ts, ts))


def read_state(root: Path) -> dict:
    return json.loads((root / "tasks-state.json").read_text(encoding="utf-8"))


def run_scan():
    scan_state.main()
    return None


# ---------- eval_gate（独立实现，与 taskctl.eval_gate 同口径不许漂移） ----------


PROBE_OK = {"train_count": 20000, "schema_count": 500}


class TestEvalGate:
    def test_none(self):
        assert scan_state.eval_gate(None, PROBE_OK, set()) == (True, "")

    def test_manual(self):
        assert scan_state.eval_gate({"type": "manual", "desc": "拍板"}, PROBE_OK, set()) == (False, "拍板")

    def test_task_done_met(self):
        ok, why = scan_state.eval_gate({"type": "task_done", "tasks": ["A"]}, PROBE_OK, {"A"})
        assert ok and why == ""

    def test_task_done_missing(self):
        ok, why = scan_state.eval_gate({"type": "task_done", "tasks": ["A", "B"]}, PROBE_OK, {"A"})
        assert not ok and "B" in why

    def test_data_milestone_met(self):
        ok, why = scan_state.eval_gate(
            {"type": "data_milestone", "train_min": 12000, "schema_min": 500}, PROBE_OK, set())
        assert ok

    def test_data_milestone_short(self):
        ok, why = scan_state.eval_gate(
            {"type": "data_milestone", "train_min": 12000, "schema_min": 500},
            {"train_count": 5000, "schema_count": 300}, set())
        assert not ok and "5000/12000" in why and "300/500" in why

    def test_unknown_type_locked(self):
        assert scan_state.eval_gate({"type": "weird"}, PROBE_OK, set()) == (False, "未知门槛")

    def test_gate_missing_probe_defaults_zero(self):
        # 探针缺字段按 0 计——宁可锁不可放
        ok, _ = scan_state.eval_gate({"type": "data_milestone", "train_min": 1}, {}, set())
        assert not ok


# ---------- main：claims 扫描与状态推导 ----------


class TestScanMain:
    def test_empty_claims_all_open_or_locked(self, tasks_root):
        seed_catalog(tasks_root)
        run_scan()
        st = {t["id"]: t for t in read_state(tasks_root)["tasks"]}
        assert st["T-OPEN"]["status"] == "open"
        assert st["T-MILE"]["status"] == "locked"  # 无探针 → 保守 0 → 锁
        assert st["T-AFTER"]["status"] == "locked"  # 前置未完成
        assert st["T-MANUAL"]["status"] == "locked"

    def test_probe_reused_from_old_state(self, tasks_root):
        seed_catalog(tasks_root)
        old = {"probe": {"train_count": 20000, "schema_count": 500, "probed_at": "x"}}
        (tasks_root / "tasks-state.json").write_text(json.dumps(old), encoding="utf-8")
        run_scan()
        state = read_state(tasks_root)
        assert state["probe"]["train_count"] == 20000
        st = {t["id"]: t for t in state["tasks"]}
        assert st["T-MILE"]["status"] == "open"  # 复用探针达标 → 解锁

    def test_claimed_at_mapped_from_at_key(self, tasks_root):
        # b555f52 修复：META 的 at 键必须映射成 claimed_at（此前看板显示 None）
        seed_catalog(tasks_root)
        seed_claim(tasks_root, "T-OPEN", who="张三", machine="4070本", at="2026-11-15T10:00:00")
        run_scan()
        st = {t["id"]: t for t in read_state(tasks_root)["tasks"]}
        assert st["T-OPEN"]["status"] == "claimed"
        assert st["T-OPEN"]["claim"] == {"who": "张三", "machine": "4070本",
                                         "claimed_at": "2026-11-15T10:00:00"}

    def test_done_at_from_done_mtime_stable(self, tasks_root):
        # b555f52 修复：done_at 取 DONE 文件 mtime——两次扫描不漂移
        seed_catalog(tasks_root)
        frozen = datetime.now() - timedelta(days=2)
        seed_claim(tasks_root, "T-OPEN", done=True, done_at=frozen)
        run_scan()
        first = {t["id"]: t for t in read_state(tasks_root)["tasks"]}["T-OPEN"]["done_at"]
        assert first.startswith(frozen.isoformat(timespec="seconds")[:10])  # 冻结日的日期
        run_scan()  # 再扫一次
        second = {t["id"]: t for t in read_state(tasks_root)["tasks"]}["T-OPEN"]["done_at"]
        assert first == second  # mtime 稳定，不随扫描时间漂移

    def test_done_unlocks_dependent(self, tasks_root):
        seed_catalog(tasks_root)
        seed_claim(tasks_root, "T-OPEN", done=True)
        run_scan()
        st = {t["id"]: t for t in read_state(tasks_root)["tasks"]}
        assert st["T-OPEN"]["status"] == "done"
        assert st["T-AFTER"]["status"] == "open"

    def test_broken_meta_tolerated(self, tasks_root):
        # META 损坏（非 JSON 文本）不拖垮扫描。现状语义：c={} 为 falsy → 状态回 open
        # （认领目录在但 META 不可读 = 隐身认领，等重新写 META 才显示 claimed）——钉现状。
        seed_catalog(tasks_root)
        d = tasks_root / "claims" / "T-OPEN"
        d.mkdir(parents=True)
        (d / "META").write_text("not json at all", encoding="utf-8")  # 原始文本（非 JSON）
        run_scan()  # 不抛
        st = {t["id"]: t for t in read_state(tasks_root)["tasks"]}
        assert st["T-OPEN"]["status"] == "open"  # 无有效 META → 隐身（非 claimed）
        assert st["T-OPEN"]["claim"] is None

    def test_meta_json_non_dict_scalar_tolerated(self, tasks_root):
        # 2026-11-22 测试发现的真缺陷：META 是合法 JSON 但非对象（字符串标量）时，
        # "at" in c 退化成子串检查、c.pop 崩掉整个定时器——修复后按无 META 处理
        #（状态回 open，同上隐身语义）。
        seed_catalog(tasks_root)
        d = tasks_root / "claims" / "T-OPEN"
        d.mkdir(parents=True)
        (d / "META").write_text(json.dumps("json at all 的事故现场"), encoding="utf-8")
        run_scan()  # 修复前：AttributeError 'str' object has no attribute 'pop'
        st = {t["id"]: t for t in read_state(tasks_root)["tasks"]}
        assert st["T-OPEN"]["status"] == "open"
        assert st["T-OPEN"]["claim"] is None

    def test_meta_json_list_tolerated(self, tasks_root):
        # 数组标量同理
        seed_catalog(tasks_root)
        d = tasks_root / "claims" / "T-OPEN"
        d.mkdir(parents=True)
        (d / "META").write_text(json.dumps([{"at": "x"}]), encoding="utf-8")
        run_scan()
        st = {t["id"]: t for t in read_state(tasks_root)["tasks"]}
        assert st["T-OPEN"]["status"] == "open"
        assert st["T-OPEN"]["claim"] is None

    def test_done_without_meta(self, tasks_root):
        # 绕过 taskctl 的最小写锁：只有 DONE 没有 META
        seed_catalog(tasks_root)
        d = tasks_root / "claims" / "T-OPEN"
        d.mkdir(parents=True)
        (d / "DONE").write_text("", encoding="utf-8")
        run_scan()
        st = {t["id"]: t for t in read_state(tasks_root)["tasks"]}
        assert st["T-OPEN"]["status"] == "done"

    def test_non_dir_entries_in_claims_ignored(self, tasks_root):
        seed_catalog(tasks_root)
        (tasks_root / "claims" / "stray.txt").write_text("x", encoding="utf-8")
        run_scan()  # 不抛

    def test_state_shape(self, tasks_root):
        seed_catalog(tasks_root)
        run_scan()
        state = read_state(tasks_root)
        assert state["project"] == "SQLSparrow"
        assert state["policy"] == "里程碑门槛制"
        assert state["probe_source"] == "自愈定时器（复用上次训练环境探针）"
        assert state["state_at"]
        for t in state["tasks"]:
            assert {"id", "title", "status", "gate_why", "claim", "done_at"} <= set(t)

    def test_gate_why_only_when_locked(self, tasks_root):
        seed_catalog(tasks_root)
        run_scan()
        st = {t["id"]: t for t in read_state(tasks_root)["tasks"]}
        assert st["T-MILE"]["gate_why"]  # locked 带原因
        assert st["T-OPEN"]["gate_why"] == ""  # open 不带

    def test_www_copy_written(self, tasks_root):
        # 公网看板副本：www/tasks-state.json 与主状态同内容
        seed_catalog(tasks_root)
        run_scan()
        www = json.loads((tasks_root / "www" / "tasks-state.json").read_text(encoding="utf-8"))
        assert www == read_state(tasks_root)

    def test_atomic_write_no_tmp_left(self, tasks_root):
        # tmp.replace 原子写：跑完不残留 .tmp 文件（看板不会读到半截 JSON）
        seed_catalog(tasks_root)
        run_scan()
        leftovers = [p.name for p in tasks_root.glob("*.tmp")]
        assert not leftovers

    def test_missing_old_state_probe_defaults_zero(self, tasks_root):
        # 状态文件不存在 → 探针保守全 0 → 门槛全锁（宁可锁不可放）
        seed_catalog(tasks_root)
        run_scan()
        state = read_state(tasks_root)
        assert state["probe"] == {"train_count": 0, "val_count": 0, "schema_count": 0,
                                  "bench_schema_count": 0, "probed_at": None}
        st = {t["id"]: t for t in state["tasks"]}
        assert st["T-MILE"]["status"] == "locked"
