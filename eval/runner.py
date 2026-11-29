"""SQLSparrow 评测 runner：执行准确率（EX）为核心指标 + 难度五级分层。

口径：EX = 模型 SQL 与金标 SQL 在种子库上执行结果集一致（无 ORDER BY 无序多重集合
比对、有则有序比对，复用 data/factory/ex_eval.py）；难度 1-5 = 单表/连接/聚合/子查询/窗口。
样本格式见 data/README.md（id/schema_id/question/golden_sql/repair/...）；含 repair 链的
样本按多轮前缀评测（wrong→feedback 轮进上下文，最终 SQL 留给模型生成）——即"多轮修复
子集"的评测口径。

用法（金标自检：不加载模型，验证建库/执行/比对链路，EX 应 100%）：
  .venv/Scripts/python eval/runner.py \
      --samples data/out/validated/samples_exec_valid.jsonl --backend golden

用法（真模型评测，可叠 LoRA adapter）：
  .venv/Scripts/python eval/runner.py --samples data/out/val/val.jsonl \
      --corpus-dir data/schemas/corpus --model Qwen/Qwen3-1.7B \
      --adapter checkpoints/sft-v1 \
      --out eval/results/sft-v1.json

提示：tokenizer 加载会联网查 hub 模板，离线跑加 HF_HUB_OFFLINE=1（见调查报告 6.2）。
"""
from __future__ import annotations

import argparse
import json
import sqlite3
import sys
import time
from datetime import datetime
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO_ROOT / "data" / "factory"))

import exec_db  # noqa: E402  同目录，共享执行核心
import prompt  # noqa: E402  data/factory/prompt.py，SYSTEM 模板唯一权威来源


def parse_args() -> argparse.Namespace:
    p = argparse.ArgumentParser(description="SQLSparrow 评测 runner（EX + 难度分层）")
    p.add_argument("--samples", default=None, help="评测样本 jsonl（data/README 记录格式；--selftest 时可省）")
    p.add_argument("--corpus-dir", default=str(REPO_ROOT / "data" / "schemas" / "corpus"))
    p.add_argument("--backend", choices=["golden", "transformers"], default="golden",
                   help="golden=金标自检（链路验证）；transformers=HF 生成评测")
    p.add_argument("--model", default="Qwen/Qwen3-1.7B", help="基座模型（HF repo 或本地路径）")
    p.add_argument("--adapter", default=None, help="LoRA adapter 目录（可选，叠在 --model 上）")
    p.add_argument("--batch-size", type=int, default=8)
    p.add_argument("--max-new-tokens", type=int, default=256)
    p.add_argument("--timeout", type=float, default=5.0, help="单条 SQL 执行超时（秒）")
    p.add_argument("--limit", type=int, default=0, help=">0 时只取前 N 条（抽检用）")
    p.add_argument("--out", default=None, help="结果 JSON 输出路径（缺省只打印）")
    p.add_argument("--selftest", action="store_true", help="跑内置链路自检后退出")
    return p.parse_args()


def load_samples(path: str, limit: int) -> list[dict]:
    records = []
    with open(path, encoding="utf-8") as f:
        for line in f:
            if line.strip():
                records.append(json.loads(line))
    if limit > 0:
        records = records[:limit]
    if not records:
        raise SystemExit(f"样本为空: {path}")
    return records


def build_messages(record: dict, ddl: str) -> list[dict]:
    """评测用对话前缀：repair 链轮进上下文，最终 assistant 轮留给模型生成。"""
    msgs = [{"role": "system", "content": prompt.build_system_prompt(ddl)}]
    repairs = record.get("repair") or []
    if repairs:
        msgs.append({"role": "user", "content": record["question"]})
        for entry in repairs:
            msgs.append({"role": "assistant", "content": entry["wrong_sql"]})
            msgs.append({"role": "user", "content": entry["user_feedback"]})
    else:
        msgs.append({"role": "user", "content": record["question"]})
    return msgs


class TransformersBackend:
    """HF 生成后端：批量贪心解码（padding_side=left），可选 LoRA adapter。"""

    def __init__(self, model: str, adapter: str | None, max_new_tokens: int) -> None:
        import torch
        from peft import PeftModel
        from transformers import AutoModelForCausalLM, AutoTokenizer

        self.torch = torch
        self.tok = AutoTokenizer.from_pretrained(model)
        self.tok.padding_side = "left"  # 批量生成必须左填充
        base = AutoModelForCausalLM.from_pretrained(model, dtype=torch.bfloat16, device_map="auto")
        self.model = PeftModel.from_pretrained(base, str(adapter)) if adapter else base
        self.model.eval()
        self.max_new_tokens = max_new_tokens

    def generate(self, batch_msgs: list[list[dict]]) -> list[str]:
        torch = self.torch
        texts = [
            self.tok.apply_chat_template(m, tokenize=False, add_generation_prompt=True,
                                         enable_thinking=False)
            for m in batch_msgs
        ]
        enc = self.tok(texts, return_tensors="pt", padding=True).to(self.model.device)
        with torch.inference_mode():
            out = self.model.generate(**enc, max_new_tokens=self.max_new_tokens, do_sample=False)
        out = out[:, enc["input_ids"].shape[1]:]
        return [t.strip() for t in self.tok.batch_decode(out, skip_special_tokens=True)]


# ---------- 评测主流程 ----------


def evaluate(args: argparse.Namespace) -> dict:
    records = load_samples(args.samples, args.limit)
    backend = TransformersBackend(args.model, args.adapter, args.max_new_tokens) \
        if args.backend == "transformers" else None
    db = exec_db.ExecDB(args.corpus_dir, timeout_s=args.timeout)

    results: list[dict] = []
    t0 = time.monotonic()
    for i in range(0, len(records), args.batch_size):
        batch = records[i:i + args.batch_size]
        if backend is not None:
            dds = [db.corpus.get(r["schema_id"]) for r in batch]
            missing = [r["id"] for r, d in zip(batch, dds) if d is None]
            if missing:
                raise SystemExit(f"corpus 缺 schema（schema_id 见样本 id）: {missing}")
            preds = backend.generate([build_messages(r, d["ddl"]) for r, d in zip(batch, dds)])
        else:  # golden 自检：pred = 金标本身
            preds = [r["golden_sql"] for r in batch]
        for r, pred_raw in zip(batch, preds):
            pred_sql = exec_db.extract_sql(pred_raw)
            ordered = r.get("ordered")
            if ordered is None:
                ordered = "order by" in r["golden_sql"].lower()
            golden_rows, gerr = db.run(r["schema_id"], r["golden_sql"], timeout_s=30.0)
            pred_rows, perr = db.run(r["schema_id"], pred_sql)
            if gerr:
                ok, err = False, f"金标执行失败: {gerr}"
            elif perr:
                ok, err = False, perr
            else:
                ok, err = db.ex_equal(pred_rows, golden_rows, ordered), ""
            results.append({
                "id": r["id"], "schema_id": r["schema_id"],
                "difficulty": r.get("difficulty", 0), "naming": r.get("naming", "?"),
                "has_repair": bool(r.get("repair")),
                "ok": ok, "error": err,
                "pred_sql": pred_sql[:300], "golden_sql": r["golden_sql"][:300],
                "n_pred_rows": None if pred_rows is None else len(pred_rows),
                "n_golden_rows": None if golden_rows is None else len(golden_rows),
            })

    return {
        "meta": {
            "backend": args.backend, "model": args.model if backend else "(golden)",
            "adapter": args.adapter or "", "samples": args.samples,
            "corpus_dir": args.corpus_dir, "n": len(results),
            "max_new_tokens": args.max_new_tokens,
            "elapsed_s": round(time.monotonic() - t0, 1),
            "fetched_at": datetime.now().isoformat(timespec="seconds"),
        },
        **_summarize(results),
        "results": results,  # 全量逐条明细（GRPO 难题筛选/错误分析用；failures 只是摘要）
    }


def _summarize(results: list[dict]) -> dict:
    def bucket(key_fn, keys: list, label_fn=lambda k: str(k)) -> list[dict]:
        rows = []
        for k in keys:
            sub = [r for r in results if key_fn(r) == k]
            if not sub:
                continue
            c = sum(1 for r in sub if r["ok"])
            rows.append({"key": k, "label": label_fn(k), "total": len(sub),
                         "correct": c, "ex": round(c / len(sub), 4)})
        return rows

    n = len(results)
    correct = sum(1 for r in results if r["ok"])
    diffs = sorted({r["difficulty"] for r in results})
    return {
        "overall": {"correct": correct, "total": n, "ex": round(correct / n, 4)},
        "by_difficulty": bucket(lambda r: r["difficulty"], diffs,
                                lambda k: exec_db.DIFFICULTY_LABELS.get(k, f"d{k}")),
        "by_naming": bucket(lambda r: r["naming"],
                            sorted({r["naming"] for r in results})),
        "by_repair": bucket(lambda r: "repair" if r["has_repair"] else "plain",
                            ["plain", "repair"],
                            {"plain": "直答", "repair": "多轮修复"}.get),
        "by_schema": bucket(lambda r: r["schema_id"],
                            sorted({r["schema_id"] for r in results})),
        "failures": [r for r in results if not r["ok"]][:50],
    }


def print_report(report: dict) -> None:
    m, o = report["meta"], report["overall"]
    print(f"\n===== SQLSparrow 评测（{m['backend']}）=====")
    print(f"模型: {m['model']}" + (f" + adapter {m['adapter']}" if m["adapter"] else ""))
    print(f"样本: {m['samples']}（{o['total']} 条） · 耗时 {m['elapsed_s']}s")
    print(f"总体 EX: {o['correct']}/{o['total']} = {o['ex'] * 100:.1f}%")
    for title, rows in (("难度分层", report["by_difficulty"]), ("命名风格", report["by_naming"]),
                        ("直答 vs 修复", report.get("by_repair", []))):
        print(f"--- {title} ---")
        for r in rows:
            print(f"  {r['label']:<6} {r['correct']}/{r['total']:<4} {r['ex'] * 100:.1f}%")
    if report["failures"]:
        print(f"--- 失败样例（前 {len(report['failures'])} 条，详见 --out JSON）---")
        for f in report["failures"][:5]:
            print(f"  [{f['id']}] {f['error'] or '结果集不一致'}")


# ---------- 内置自检（不依赖 corpus 与模型） ----------


def selftest() -> int:
    """链路自检：EX 比对方向性 + extract_sql 鲁棒性。任何一项失败退出码非 0。"""
    checks: list[tuple[str, bool]] = []
    conn = sqlite3.connect(":memory:")
    conn.executescript("CREATE TABLE t (a INTEGER); INSERT INTO t VALUES (3),(1),(2);")
    golden = conn.execute("SELECT a FROM t ORDER BY a").fetchall()  # [1,2,3]
    run = lambda s: conn.execute(s).fetchall()  # noqa: E731
    checks.append(("EX 有序: 等价 SQL（空白/分号/注释）判对",
                   exec_db.ExecDB.ex_equal(run("SELECT a FROM t ORDER BY a ; -- ok"), golden, True)))
    checks.append(("EX 有序: 逆序判错",
                   not exec_db.ExecDB.ex_equal(run("SELECT a FROM t ORDER BY a DESC"), golden, True)))
    checks.append(("EX 无序: 逆序多重集合判对",
                   exec_db.ExecDB.ex_equal(run("SELECT a FROM t ORDER BY a DESC"), golden, False)))
    checks.append(("EX 无序: 行数不同判错",
                   not exec_db.ExecDB.ex_equal(run("SELECT a FROM t WHERE a > 1 ORDER BY a"), golden, False)))
    cases = [
        ("```sql\nSELECT 1;\n```", "SELECT 1;"),
        ("<think>推理过程…</think>\nSELECT 2", "SELECT 2"),
        ("<think>生成被截断、未闭合", ""),  # 截断=无答案，交由上层记 0 分
        ("说明文字```sql\nSELECT a FROM t\n```解释", "SELECT a FROM t"),
        ("SELECT 'a;b'", "SELECT 'a;b'"),  # 字面量内分号不被围栏逻辑误伤
    ]
    for raw, want in cases:
        checks.append((f"extract_sql: {raw[:24]!r}…", exec_db.extract_sql(raw) == want))
    ok = True
    for name, passed in checks:
        ok &= passed
        print(f"  [{'PASS' if passed else 'FAIL'}] {name}")
    print(f"selftest {'全过' if ok else '存在失败'}（{sum(p for _, p in checks)}/{len(checks)}）")
    return 0 if ok else 1


def main() -> None:
    args = parse_args()
    if args.selftest:
        sys.exit(selftest())
    if not args.samples:
        parse_args.error("--samples 为必填（--selftest 时可省）")
    report = evaluate(args)
    print_report(report)
    if args.out:
        out = Path(args.out)
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
        print(f"结果已写入 {out}")


if __name__ == "__main__":
    main()
