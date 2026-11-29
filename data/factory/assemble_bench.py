"""SQLSparrow-Bench 组装：judge 过滤 + 去重 + 分层统计 + 待终审文件。

与训练版 assemble.py 的区别：bench 不做 train/val 切分（全部题进 bench），
多输出 tags 分布，产物落到 data/out/bench/ 供人工终审。

输入：
  data/out/validated/bench_exec_valid.jsonl       执行门禁通过的 bench 题
  data/out/raw/judge/verdict_chunk_bench*.jsonl   AI 互审判定（j 批文件名含 bench 前缀）

输出：
  data/out/bench/bench_v1_candidates.jsonl        待人工终审全量
  data/out/bench/bench_preview_60.jsonl           分层抽检样例（含渲染对话）
  data/out/bench/stats.md                         漏斗 + 三维度分布

用法：python data/factory/assemble_bench.py [--preview-size 60]

v2 追加版（2026-11-25）：新增 --validated / --reject-file / --judge-pattern /
--out-name / --preview-name / --stats-name 六参数，全部缺省 = 原 v1 行为逐字节不变；
v2 用独立 validated 文件 + 独立 judge 前缀 + 独立产物名，绝不覆盖 v1 产物（可比性铁律，
见 eval/bench/README.md §5——候选不冻结，人工终审通过后才落 eval/bench/）。
"""
from __future__ import annotations

import argparse
import json
import random
import sys
from collections import Counter, defaultdict
from pathlib import Path

import ex_eval
import prompt
from validate_schemas import META_OUT, extract_ddl

REPO = Path(__file__).resolve().parents[2]
BENCH_VALIDATED = REPO / "data" / "out" / "validated" / "bench_exec_valid.jsonl"
BENCH_REJECT = REPO / "data" / "out" / "rejected" / "bench_reject.jsonl"
JUDGE_DIR = REPO / "data" / "out" / "raw" / "judge"
OUT = REPO / "data" / "out" / "bench"
BENCH_META = REPO / "data" / "schemas" / "bench" / "metadata.jsonl"


def load_jsonl(paths) -> list[dict]:
    rows = []
    for p in paths:
        for line in p.read_text(encoding="utf-8").splitlines():
            if line.strip():
                rows.append(json.loads(line))
    return rows


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--preview-size", type=int, default=60)
    ap.add_argument("--validated", default=None,
                    help="执行校验产物（默认 validated/bench_exec_valid.jsonl；v2 用独立文件）")
    ap.add_argument("--reject-file", default=None,
                    help="执行门禁拒绝留档（默认 rejected/bench_reject.jsonl；v2 用独立文件）")
    ap.add_argument("--judge-pattern", default="verdict_chunk_bench*.jsonl",
                    help="judge 判定文件 glob（v2 用独立前缀，防串卷）")
    ap.add_argument("--out-name", default=None, help="候选输出名（默认 bench_v1_candidates.jsonl）")
    ap.add_argument("--preview-name", default=None, help="抽检输出名（默认 bench_preview_60.jsonl）")
    ap.add_argument("--stats-name", default=None, help="统计输出名（默认 stats.md）")
    args = ap.parse_args()

    # v2 参数缺省回落到模块常量——monkeypatch 与旧行为都不受影响
    validated_path = Path(args.validated) if args.validated else BENCH_VALIDATED
    reject_path = Path(args.reject_file) if args.reject_file else BENCH_REJECT
    out_name = args.out_name or "bench_v1_candidates.jsonl"
    preview_name = args.preview_name or "bench_preview_60.jsonl"
    stats_name = args.stats_name or "stats.md"

    if not validated_path.exists():
        print("❌ 无 bench 执行校验产物——先跑 validate_samples.py --raw-dir data/out/raw/bench")
        return 1

    records = load_jsonl([validated_path])
    n_exec = len(records)

    # judge 过滤（bench 互审文件名带 bench 前缀，与训练 verdict 隔离）
    verdicts = {}
    for row in load_jsonl(sorted(JUDGE_DIR.glob(args.judge_pattern))):
        verdicts[row["id"]] = row
    accepted = [r for r in records if verdicts.get(r["id"], {}).get("verdict") == "accept"]
    rejected = [r for r in records if verdicts.get(r["id"], {}).get("verdict") == "reject"]
    pending = [r for r in records if r["id"] not in verdicts]

    # 去重：question 全局归一 + schema 内金标归一
    seen_q, seen_sql = set(), defaultdict(set)
    final, n_dup = [], 0
    accepted.sort(key=lambda r: (r["schema_id"], r["id"]))
    for r in accepted:
        nq, nsq = ex_eval.normalize_question(r["question"]), ex_eval.normalize_sql(r["golden_sql"])
        if nq in seen_q or nsq in seen_sql[r["schema_id"]]:
            n_dup += 1
            continue
        seen_q.add(nq)
        seen_sql[r["schema_id"]].add(nsq)
        final.append(r)

    meta = {row["schema_id"]: row for row in load_jsonl([BENCH_META])}
    with (OUT / out_name).open("w", encoding="utf-8") as f:
        for r in final:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")

    # 分层 preview：难度 × 有无 repair
    strata = defaultdict(list)
    for r in final:
        strata[(r["difficulty"], bool(r.get("repair")))].append(r)
    take = min(args.preview_size, len(final))
    per = {k: max(1, round(take * len(v) / len(final))) for k, v in strata.items()}
    rng = random.Random(42)
    picked = []
    for k, rows in sorted(strata.items()):
        rows = sorted(rows, key=lambda r: r["id"])
        rng.shuffle(rows)
        picked.extend(rows[: per[k]])

    def ddl_of(sid: str) -> str:
        return extract_ddl(next((REPO / "data" / "schemas" / "bench").glob(f"{sid}_*.sql")).read_text(encoding="utf-8"))

    with (OUT / preview_name).open("w", encoding="utf-8") as f:
        for r in sorted(picked, key=lambda r: (r["difficulty"], r["schema_id"]))[:take]:
            f.write(json.dumps({"record": r, "ddl": ddl_of(r["schema_id"]),
                                "messages": prompt.render_sample(r, ddl_of(r["schema_id"]))}, ensure_ascii=False) + "\n")

    # stats
    bench_rejects = load_jsonl([reject_path]) if reject_path.exists() else []
    gate_rejects = Counter(row.get("reject_reason", "?").split("（")[0].split(":")[0] for row in bench_rejects)
    judge_rejects = Counter(v.get("reason", "?")[:40] for v in verdicts.values() if v.get("verdict") == "reject")
    lines = [
        "# SQLSparrow-Bench v1 候选统计\n",
        f"- 执行门禁通过 {n_exec} → judge accept {len(accepted)}（reject {len(rejected)}，漏审 {len(pending)}）→ 去重删 {n_dup}",
        f"- **待人工终审 {len(final)} 题**（目标 300~500）\n",
        "## 三维度分布\n",
        f"- 难度：{dict(sorted(Counter(str(r['difficulty']) for r in final).items()))}（目标 ≈1:1.5:1.5:1:1）",
        f"- 命名：{dict(sorted(Counter(r['naming'] for r in final).items()))}",
        f"- 修复子集：{sum(1 for r in final if r.get('repair'))}/{len(final)}（目标 ≈1/3）",
        f"- tags Top：{Counter(t for r in final for t in r.get('tags', [])).most_common(12)}",
        f"- schema 覆盖：{len({r['schema_id'] for r in final})}/25 库\n",
        "## 执行门禁拒因\n",
    ] + [f"- {c:>3} × {r}" for r, c in gate_rejects.most_common(10)] + ["\n## judge 拒因\n"] + [
        f"- {c:>3} × {r}" for r, c in judge_rejects.most_common(10)
    ]
    (OUT / stats_name).write_text("\n".join(lines) + "\n", encoding="utf-8")

    print("=" * 40)
    print(f"bench 候选 {len(final)} 题（judge reject {len(rejected)} / 漏审 {len(pending)} / 去重 {n_dup}），preview {min(len(picked), take)}")
    print(f"产物：{OUT / out_name} · {OUT / stats_name} · {OUT / preview_name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
