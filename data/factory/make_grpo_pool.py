"""SQLSparrow GRPO 正式题池切分。

选池规则（来源：3060 排障教训——长 prompt logits [B,T,151K] 是 G=8 显存压顶主因）：
  1. 只选小库：schema 表数 ≤ 8（从源头控制 DDL 长度 → prompt 长度）
  2. 只选难题：difficulty ∈ {3, 4, 5}（GRPO 的学习信号来自组内分差，太简单的题全对无梯度）
  3. 只用训练池：排除 val schema（s0181~s0200 保持 held-out）
  4. 只收 judge accept（互审拒题不进池）
  5. 按 DDL 字符长度降序告警：超长 DDL 单独标记（prompt 侧仍可截断表注释）

输出：data/out/grpo_pool.jsonl + 终端统计（难度/命名分布、DDL 长度分位数、prompt token 估算）

用法：python data/factory/make_grpo_pool.py [--max-tables 8] [--target 4000]
"""
from __future__ import annotations

import argparse
import json
import sys
from collections import Counter
from pathlib import Path

from validate_schemas import extract_ddl

REPO = Path(__file__).resolve().parents[2]
VALIDATED = REPO / "data" / "out" / "validated" / "samples_exec_valid.jsonl"
JUDGE_DIR = REPO / "data" / "out" / "raw" / "judge"
TRAIN_META = REPO / "data" / "schemas" / "metadata.jsonl"
CORPUS = REPO / "data" / "schemas" / "corpus"
# 现役考卷 val240clean 的留出池（2026-11-20 换卷：s0181~s0200 因泄漏退役、s0271~s0300 接任，
# 见 data/out/val240clean.MANIFEST.txt）——GRPO 题池必须排除现役考卷库，防背题泄漏。
# 注：tests/unit/test_factory_assemble.py 有跨文件一致性测试钉住本黑名单与考卷实况。
VAL_SCHEMAS = {f"s{i:04d}" for i in range(271, 301)}
OUT = REPO / "data" / "out" / "grpo_pool.jsonl"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--max-tables", type=int, default=8)
    ap.add_argument("--target", type=int, default=4000)
    args = ap.parse_args()

    meta = {json.loads(l)["schema_id"]: json.loads(l)
            for l in TRAIN_META.read_text(encoding="utf-8").splitlines() if l.strip()}

    accepted_ids = set()
    for f in sorted(JUDGE_DIR.glob("verdict_chunk_j*.jsonl")):
        for line in f.read_text(encoding="utf-8").splitlines():
            if line.strip():
                v = json.loads(line)
                if v.get("verdict") == "accept":
                    accepted_ids.add(v["id"])

    # 训练判定文件名是 verdict_chunk_j1..j16，bench 的是 verdict_chunk_bench*——glob 已天然排除 bench
    pool = []
    stats_scan = Counter()
    ddl_lens = []
    for line in VALIDATED.read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        r = json.loads(line)
        stats_scan["total"] += 1
        if r["id"] not in accepted_ids:
            stats_scan["judge_rejected"] += 1
            continue
        if r["schema_id"] in VAL_SCHEMAS:
            stats_scan["val_schema"] += 1
            continue
        if r["difficulty"] not in (3, 4, 5):
            stats_scan["too_easy"] += 1
            continue
        n_tables = meta.get(r["schema_id"], {}).get("n_tables", 99)
        if n_tables > args.max_tables:
            stats_scan["big_schema"] += 1
            continue
        ddl = extract_ddl(next(CORPUS.glob(f"{r['schema_id']}_*.sql")).read_text(encoding="utf-8"))
        ddl_lens.append(len(ddl))
        pool.append({**r, "ddl_chars": len(ddl), "n_tables": n_tables})

    pool.sort(key=lambda r: (r["difficulty"], -r["ddl_chars"]))
    with OUT.open("w", encoding="utf-8") as f:
        for r in pool:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")

    ddl_lens.sort()
    def pct(p):
        return ddl_lens[min(len(ddl_lens) - 1, int(len(ddl_lens) * p))] if ddl_lens else 0

    print("=" * 50)
    print(f"扫描 {stats_scan['total']} 条已验证样本")
    print(f"  排除：judge 拒 {stats_scan['judge_rejected']} / val schema {stats_scan['val_schema']} / "
          f"低难度 {stats_scan['too_easy']} / 大库(>{args.max_tables}表) {stats_scan['big_schema']}")
    print(f"**题池 {len(pool)} 条**（目标 {args.target}，缺口 {max(0, args.target - len(pool))}——第三轮样本后重跑本脚本即自动补足）")
    if pool:
        print(f"难度：{dict(sorted(Counter(r['difficulty'] for r in pool).items()))}")
        print(f"命名：{dict(sorted(Counter(r['naming'] for r in pool).items()))}")
        print(f"DDL 长度：p50={pct(0.5)} p90={pct(0.9)} max={ddl_lens[-1]} 字符（~{pct(0.9) * 6 // 10}0 token 量级）")
        print(f"库数：{len({r['schema_id'] for r in pool})}")
    print(f"产物 → {OUT}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
