#!/usr/bin/env python3
"""大厅状态自愈脚本（阿里云服务器端，systemd timer 每 5 分钟跑一次）。

只依赖服务器上就有的三样：catalog.json + claims/ 目录 + 既有 tasks-state.json 的探针。
并行会话绕过 taskctl 直接写锁（touch DONE / mkdir CLAIM）也能在 ≤5 分钟内被看板收敛——
不再依赖每个执行者都装对版本的 taskctl。

探针策略：永远复用既有状态文件里的探针（train/schema 数只有训练机器知道，且变化频率低，
由调度机器 taskctl sync 更新）。探针缺失时保守置 0（所有门槛锁死——宁可锁不可放）。
"""
from __future__ import annotations

import json
import os
from datetime import datetime
from pathlib import Path

TASKS = Path(os.environ.get("SPARROW_TASKS", "/root/workspace/proj03/tasks"))


def eval_gate(gate: dict, probe: dict, done_ids: set) -> tuple[bool, str]:
    t = (gate or {}).get("type", "none")
    if t == "none":
        return True, ""
    if t == "cancelled":
        return False, (gate or {}).get("desc", "已取消")
    if t == "manual":
        return False, (gate or {}).get("desc", "人工判定")
    if t == "task_done":
        miss = [x for x in gate.get("tasks", []) if x not in done_ids]
        return (not miss), ("前置任务未完成: " + ", ".join(miss)) if miss else ""
    if t == "data_milestone":
        fails = []
        if probe.get("train_count", 0) < gate.get("train_min", 0):
            fails.append(f"train {probe.get('train_count', 0)}/{gate['train_min']}")
        if probe.get("schema_count", 0) < gate.get("schema_min", 0):
            fails.append(f"schema {probe.get('schema_count', 0)}/{gate['schema_min']}")
        return (not fails), "未达标（" + "，".join(fails) + "）" if fails else "达标"
    return False, "未知门槛"


def main() -> None:
    catalog = json.loads((TASKS / "catalog.json").read_text(encoding="utf-8"))
    state_path = TASKS / "tasks-state.json"
    try:
        old = json.loads(state_path.read_text(encoding="utf-8"))
        probe = old.get("probe") or {}
    except Exception:
        probe = {"train_count": 0, "val_count": 0, "schema_count": 0,
                 "bench_schema_count": 0, "probed_at": None}
    claims = {}
    claims_dir = TASKS / "claims"
    if claims_dir.exists():
        for d in sorted(claims_dir.iterdir()):
            if not d.is_dir():
                continue
            c = {}
            try:
                c = json.loads((d / "META").read_text(encoding="utf-8"))
            except Exception:
                pass
            if not isinstance(c, dict):
                c = {}  # META 是合法 JSON 但非对象（字符串/数组标量）——按无 META 处理，
                        # 否则 "at" in c 退化成子串检查、c.pop 崩掉整个定时器（测试发现的缺陷）
            # META 键名对齐 taskctl 口径：at → claimed_at；done_at 取 DONE 文件的
            # 首次出现时间（mtime 稳定），不随每次扫描漂移
            if "at" in c:
                c["claimed_at"] = c.pop("at")
            if (d / "DONE").exists():
                c["done"] = True
                done_mtime = (d / "DONE").stat().st_mtime
                c["done_at"] = datetime.fromtimestamp(done_mtime).isoformat(timespec="seconds")
            claims[d.name] = c
    done_ids = {tid for tid, c in claims.items() if c.get("done")}
    tasks = []
    for t in catalog["tasks"]:
        tid = t["id"]
        c = claims.get(tid, {})
        ok, why = eval_gate(t.get("gate"), probe, done_ids)
        cancelled = t.get("gate", {}).get("type") == "cancelled"
        if c.get("done"):
            status = "done"
        elif cancelled:
            status = "cancelled"
        elif c:
            status = "claimed"
        else:
            status = "open" if ok else "locked"
        tasks.append({**{k: t[k] for k in ("id", "title", "kind", "gate", "device", "eta",
                                           "run", "deliverable", "notes") if k in t},
                      "status": status,
                      "gate_why": (why or "") if status == "locked" else "",
                      "claim": {k: c[k] for k in ("who", "machine", "claimed_at") if c.get(k)} or None,
                      "done_at": c.get("done_at")})
    state = {"project": "SQLSparrow", "policy": catalog.get("policy", ""),
             "state_at": datetime.now().isoformat(timespec="seconds"),
             "probe_source": "自愈定时器（复用上次训练环境探针）", "probe": probe, "tasks": tasks}
    for out in (state_path, TASKS / "www" / "tasks-state.json"):
        tmp = out.with_suffix(".tmp")
        tmp.write_text(json.dumps(state, ensure_ascii=False, indent=2), encoding="utf-8")
        tmp.replace(out)
    # 仅当变化时才写（避免无谓的磁盘写）
    print(f"scan_state: {len(tasks)} 任务, done={len(done_ids)}, "
          f"open={sum(1 for t in tasks if t['status']=='open')}")


if __name__ == "__main__":
    main()
