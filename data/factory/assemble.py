"""SQLSparrow 数据工厂组装：judge 过滤 + 去重 + schema 切分 + train/val 落盘 + 统计报告。

输入：
  data/out/validated/samples_exec_valid.jsonl        执行门禁通过的样本
  data/out/raw/judge/verdict_chunk_*.jsonl           AI-as-judge 判定
  data/schemas/corpus/*.sql + metadata.jsonl         schema 语料

输出：
  data/out/train.jsonl / val.jsonl                   按 schema 切分的最终数据
                                                     （现役考卷库整库隔离：考卷库样本不进训练，2026-11-22 起）
  data/out/preview_50.jsonl                          分层人工抽检样例（含渲染后对话）
  data/out/stats.md                                  通过漏斗 + 分布矩阵

用法：python data/factory/assemble.py [--preview-size 50]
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
from validate_schemas import CORPUS, extract_ddl
from validate_samples import VALIDATED_OUT

REPO = Path(__file__).resolve().parents[2]
OUT = REPO / "data" / "out"
JUDGE_DIR = OUT / "raw" / "judge"
META_OUT = REPO / "data" / "schemas" / "metadata.jsonl"


def exam_schema_ids() -> set[str]:
    """现役考卷的 schema 全集——考卷库整库隔离的名单来源。

    从规范考卷文件动态取（eval/bench git 追踪副本优先，工厂冲不掉），换卷时无需改代码，
    新考卷文件的 schema_id 自动成为新隔离名单（退役考卷库则自动回归训练池）。
    找不到考卷文件返回空集（fresh clone / 单测夹具），此时不隔离。

    回归背景（2026-11-22 用户拍板整库隔离）：11-21/22 收口曾把 s0271-s0300 隔离池 1048 条
    放回 train（含 240 道考卷题金标逐字同源），M 系打包会原样带走=背题。
    """
    candidates = (
        REPO / "eval" / "bench" / "val240clean_canonical.jsonl",
        REPO / "data" / "out" / "val240clean.jsonl",
    )
    for p in candidates:
        if p.exists():
            sids = {json.loads(l)["schema_id"]
                    for l in p.read_text(encoding="utf-8").splitlines() if l.strip()}
            if sids:
                return sids
    return set()


def load_jsonl(paths) -> list[dict]:
    rows = []
    for p in paths:
        for line in p.read_text(encoding="utf-8").splitlines():
            if line.strip():
                rows.append(json.loads(line))
    return rows


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--preview-size", type=int, default=50)
    args = ap.parse_args()

    if not VALIDATED_OUT.exists():
        print("❌ 无执行校验通过的样本——先跑 validate_samples.py")
        return 1

    records = load_jsonl([VALIDATED_OUT])
    n_exec_pass = len(records)

    # ---- judge 过滤 ----
    verdicts: dict[str, dict] = {}
    judge_files = sorted(JUDGE_DIR.glob("verdict_chunk_*.jsonl"))
    for row in load_jsonl(judge_files) if judge_files else []:
        verdicts[row["id"]] = row
    if judge_files:
        accepted, rejected_by_judge, pending = [], [], []
        for rec in records:
            v = verdicts.get(rec["id"])
            if v is None:
                pending.append(rec)
            elif v.get("verdict") == "accept":
                accepted.append(rec)
            else:
                rejected_by_judge.append(rec)
    else:
        accepted, rejected_by_judge, pending = records, [], []
        print("⚠️ 未找到 judge verdict 文件——跳过 judge 过滤（仅用于流水线调试）")

    # ---- 现役考卷库整库隔离 ----
    exam_sids = exam_schema_ids()
    n_exam_quarantined = 0
    if exam_sids:
        kept = [r for r in accepted if r["schema_id"] not in exam_sids]
        n_exam_quarantined = len(accepted) - len(kept)
        if n_exam_quarantined:
            span = f"{min(exam_sids)}..{max(exam_sids)}"
            print(f"🔒 考卷库整库隔离：剔除 {n_exam_quarantined} 条（现役考卷 {len(exam_sids)} 库 {span} 不进训练）")
        accepted = kept

    # ---- 去重（question 全局归一去重 + schema 内金标 SQL 归一去重）----
    seen_q: set[str] = set()
    seen_sql: dict[str, set] = defaultdict(set)
    final, n_dup = [], 0
    accepted.sort(key=lambda r: (r["schema_id"], r["id"]))  # 先排序保证去重结果确定性
    for rec in accepted:
        nq = ex_eval.normalize_question(rec["question"])
        nsq = ex_eval.normalize_sql(rec["golden_sql"])
        if nq in seen_q or nsq in seen_sql[rec["schema_id"]]:
            n_dup += 1
            continue
        seen_q.add(nq)
        seen_sql[rec["schema_id"]].add(nsq)
        final.append(rec)

    # ---- 按 schema 切分（绝不按样本切）----
    schema_ids = sorted({r["schema_id"] for r in final})
    n_val_schemas = max(1, len(schema_ids) // 10)
    val_schemas = set(schema_ids[-n_val_schemas:])  # 取排序尾段，确定性
    train = [r for r in final if r["schema_id"] not in val_schemas]
    val = [r for r in final if r["schema_id"] in val_schemas]

    with (OUT / "train.jsonl").open("w", encoding="utf-8") as f:
        for r in train:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")
    with (OUT / "val.jsonl").open("w", encoding="utf-8") as f:
        for r in val:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")

    # ---- stats.md ----
    meta = {row["schema_id"]: row for row in load_jsonl([META_OUT]) if row.get("schema_id")}
    dist = lambda key: Counter(str(r.get(key)) for r in final)  # noqa: E731
    reasons = Counter(
        row.get("reject_reason", "?").split("（")[0].split(":")[0]
        for row in load_jsonl([REPO / "data" / "out" / "rejected" / "reject_execution.jsonl"])
    ) if (REPO / "data" / "out" / "rejected" / "reject_execution.jsonl").exists() else Counter()

    lines = [
        "# 数据工厂 v1 统计报告\n",
        f"- 原始候选 → 执行门禁通过：{n_exec_pass}",
        f"- judge accept：{len(accepted) + n_exam_quarantined}（judge reject {len(rejected_by_judge)}，未覆盖 {len(pending)}）",
    ]
    if exam_sids:
        lines.append(f"- 考卷库整库隔离：剔除 {n_exam_quarantined} 条（现役考卷 {len(exam_sids)} 库不进训练）")
    lines += [
        f"- 去重删除：{n_dup}",
        f"- **最终 {len(final)} 条 = train {len(train)} + val {len(val)}**",
        f"- schema 总数 {len(schema_ids)}，其中 val schema {n_val_schemas} 个：`{sorted(val_schemas)}`\n",
        "## 拒绝原因（执行门禁）\n",
    ]
    lines += [f"- {c:>4} × {r}" for r, c in reasons.most_common(15)]
    lines.append("\n## 分布\n")
    domain_dist = Counter(meta[r["schema_id"]]["domain"] for r in final if r["schema_id"] in meta)
    for key, counter in (("difficulty", dist("difficulty")), ("naming", dist("naming")), ("domain", domain_dist)):
        lines.append(f"- {key}：{dict(sorted(counter.items()))}")
    lines.append(f"- 带 repair 链：{sum(1 for r in final if r.get('repair'))}/{len(final)}")
    per_schema = Counter(r["schema_id"] for r in final)
    lines.append(f"- 每 schema 平均 {len(final) / max(1, len(schema_ids)):.1f} 条；最少 {min(per_schema.values())}，最多 {max(per_schema.values())}")
    (OUT / "stats.md").write_text("\n".join(lines) + "\n", encoding="utf-8")

    # ---- 分层 preview ----
    strata: dict[tuple, list] = defaultdict(list)
    for r in final:
        strata[(r["difficulty"], bool(r.get("repair")))].append(r)
    take_total = min(args.preview_size, len(final))
    per_stratum = {k: max(1, round(take_total * len(v) / len(final))) for k, v in strata.items()}
    rng = random.Random(42)
    picked: list[dict] = []
    for k, rows in sorted(strata.items()):
        rows = sorted(rows, key=lambda r: r["id"])
        rng.shuffle(rows)
        picked.extend(rows[: per_stratum[k]])
    with (OUT / "preview_50.jsonl").open("w", encoding="utf-8") as f:
        for r in sorted(picked, key=lambda r: (r["difficulty"], r["schema_id"]))[:take_total]:
            sql_path = next(CORPUS.glob(f"{r['schema_id']}_*.sql"))
            ddl = extract_ddl(sql_path.read_text(encoding="utf-8"))
            f.write(json.dumps({"record": r, "ddl": ddl, "messages": prompt.render_sample(r, ddl)}, ensure_ascii=False) + "\n")

    print("=" * 40)
    print(f"最终 {len(final)} 条（train {len(train)} / val {len(val)}），preview {min(len(picked), take_total)} 条")
    print(f"产物：{OUT / 'train.jsonl'} · {OUT / 'val.jsonl'} · {OUT / 'stats.md'} · {OUT / 'preview_50.jsonl'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
