"""SQLSparrow-Bench 终审审计：行业惯例维度的程序化全量检查。

机器门禁管"SQL 能不能跑"，judge 管"叙事真不真"，本脚本管 EX 公平性——
对齐 Spider/BIRD 评审惯例的三类系统性陷阱：
  A. 超词并列歧义：LIMIT 1/前N 题若底层聚合值并列，模型选另一并列项会被 EX 误判 0 分
  B. 无序题带 ORDER BY：题面没要求排序但金标带 ORDER BY，EX 按有序比对——模型行序不同即冤死
     （BIRD/test-suite 惯例：题面不指定顺序就按多重集合比对）
  C. 跨集查重：bench 题与训练题的归一化问题重复 / 高相似（防"背题型"虚高）
  D. 单数问法多行答案：题面问"是哪个/是谁"（单数）金标却返回多行

用法：python data/factory/audit_bench.py [--candidates data/out/bench/bench_v1_candidates.jsonl]
输出：终端报告 + data/out/bench/audit_flags.jsonl（逐条 flag，供修复决策）
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

import sqlglot
from sqlglot import exp

sys.path.insert(0, str(Path(__file__).parent))
from validate_samples import SchemaDB  # noqa: E402
import ex_eval  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
BENCH_DIR = REPO / "data" / "schemas" / "bench"
TRAIN = REPO / "data" / "out" / "train.jsonl"
VAL = REPO / "data" / "out" / "val.jsonl"

ORDER_WORDS = re.compile(
    r"排序|排列|排前|排后|在前|在后|靠前|靠后|从高到低|从低到高|从大到小|从小到大|降序|升序|倒序|倒着|依次|"
    r"高低|先后|顺序|名次|排名|排行|按.{0,8}排|"
    # 前 N 量词：负向后行断言排除位置/时间短语（提前一个月/面前三个人——2026-11-22
    # 测试发现的 B 旗漏报：误判"题面隐含排序"会放行不公平的 ORDER BY 题）
    r"(?<![提面眼目日前])[前][0-9一二三四五六七八九十]+[名个位条笔张种家门]|前几|"
    r"最近[一二三四五六七八九十\d]+[笔次条单张]|"
    r"最贵|最便宜|最高|最低|最多|最少|最大|最小|最早|最晚|最新|最近"
)
SINGULAR = re.compile(r"是哪个|是哪位|是谁|哪一家|哪一门|哪件|哪位|哪一个|是哪")


def parse(sql: str):
    return sqlglot.parse_one(sql, read="sqlite")


def limit_k(tree: exp.Expression):
    lim = tree.args.get("limit") if isinstance(tree, exp.Select) else None
    if lim is None:
        return None
    lit = lim.expression if hasattr(lim, "expression") else lim
    if isinstance(lit, exp.Literal) and lit.is_int:
        return int(lit.this)
    return None


def tie_check(db: SchemaDB, sid: str, tree: exp.Expression, k: int) -> str:
    """A 检查：去掉 LIMIT 后前 k+1 行在『非末位排序键』上是否并列。"""
    no_lim = tree.copy()
    no_lim.args.pop("limit", None)
    order = no_lim.args.get("order")
    if order is None:
        return ""  # 无排序的 LIMIT（如随机截断）本就不会出现——门禁已管
    keys_raw = []
    for oe in order.args.get("expressions") or []:
        node = oe.this if isinstance(oe, exp.Ordered) else oe
        keys_raw.append(node.sql(dialect="sqlite"))
    if not keys_raw:
        return ""
    aug = no_lim.copy()
    n_orig = len(aug.args.get("expressions") or [])
    aug.set("expressions", list(aug.args.get("expressions")) + [parse(p) for p in keys_raw])
    rows, err = db.run(sid, aug.sql(dialect="sqlite"))
    if err or len(rows) <= k or len(keys_raw) < 1:
        return ""
    # 只看业务键（末位通常是主键 tiebreaker，不算并列）
    biz = len(keys_raw) - 1 if len(keys_raw) > 1 else 1
    for i in range(k, len(rows)):
        if all(ex_eval.normalize_value(rows[i][n_orig + j]) == ex_eval.normalize_value(rows[k - 1][n_orig + j]) for j in range(biz)):
            return f"LIMIT {k} 底层并列（第{k}与第{i+1}行业务键相同）——单数问法下 EX 会误杀并列项"
        break
    return ""


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--candidates", default=str(REPO / "data" / "out" / "bench" / "bench_v1_candidates.jsonl"))
    args = ap.parse_args()

    recs = [json.loads(l) for l in open(args.candidates, encoding="utf-8") if l.strip()]
    db = SchemaDB(BENCH_DIR)
    flags = []

    # 训练题归一化集合（C 检查）
    train_qs = set()
    train_q_list = []
    for f in (TRAIN, VAL):
        if f.exists():
            for l in open(f, encoding="utf-8"):
                if l.strip():
                    q = json.loads(l)["question"]
                    nq = ex_eval.normalize_question(q)
                    train_qs.add(nq)
                    train_q_list.append(nq)

    def bigrams(s: str) -> set:
        return {s[i : i + 2] for i in range(len(s) - 1)}

    n_a = n_b = n_c = n_d = 0
    for r in recs:
        fl = {"id": r["id"], "flags": []}
        q, sql = r["question"], r["golden_sql"]
        try:
            tree = parse(sql)
        except Exception as e:  # noqa: BLE001
            fl["flags"].append(f"A0 解析失败 {e}")
            flags.append(fl)
            continue

        k = limit_k(tree)
        if k is not None and k <= 5:
            msg = tie_check(db, r["schema_id"], tree, k)
            if msg:
                fl["flags"].append("A " + msg)
                n_a += 1

        has_order = isinstance(tree, exp.Select) and bool(tree.args.get("order"))
        if has_order:
            implied = bool(ORDER_WORDS.search(q)) or k is not None
            if not implied:
                fl["flags"].append("B 题面未要求排序但金标带 ORDER BY（EX 有序比对不公平）")
                fl["fix_b"] = True
                n_b += 1

        nq = ex_eval.normalize_question(q)
        if nq in train_qs:
            fl["flags"].append("C1 与训练题归一化完全相同")
            n_c += 1
        else:
            bg = bigrams(nq)
            best, best_sim = None, 0.0
            for tq in train_q_list:
                tg = bigrams(tq)
                sim = len(bg & tg) / max(1, len(bg | tg))
                if sim > best_sim:
                    best, best_sim = tq, sim
            if best_sim >= 0.75:
                fl["flags"].append(f"C2 与训练题高相似 {best_sim:.2f}: {best[:40]}")
                n_c += 1

        if SINGULAR.search(q):
            rows, err = db.run(r["schema_id"], sql)
            if not err and rows and len(rows) > 1:
                fl["flags"].append(f"D 单数问法但金标返回 {len(rows)} 行")
                n_d += 1

        if fl["flags"]:
            flags.append(fl)

    out = REPO / "data" / "out" / "bench" / "audit_flags.jsonl"
    with out.open("w", encoding="utf-8") as f:
        for fl in flags:
            f.write(json.dumps(fl, ensure_ascii=False) + "\n")

    print("=" * 50)
    print(f"终审审计：{len(recs)} 题")
    print(f"A 超词并列歧义: {n_a}")
    print(f"B 无序题带 ORDER BY（可程序化修复=去 ORDER BY）: {n_b}")
    print(f"C 跨集重复/高相似: {n_c}")
    print(f"D 单数问法多行答案: {n_d}")
    print(f"flag 明细 → {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
