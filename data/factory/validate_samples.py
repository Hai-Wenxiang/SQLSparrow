"""SQLSparrow 数据工厂门禁二：样本执行校验（确定性脚本，不依赖 AI 自评）。

对 data/out/raw/samples/chunk_*.jsonl 逐条：
  A. 字段完整 / id 唯一 / schema_id 已知 / naming 与 metadata 一致
  B. sqlglot(sqlite) 解析：单条 SELECT 类语句；难度标签与 AST 特征硬匹配
  C. 禁不确定函数（random 类；date 类函数参数含 now/localtime/utc）
  D. 金标 SQL 在该 schema 种子库执行：成功、执行两次结果一致（确定性）、结果非空
  E. repair 链逐项校验：
     - wrong_sql 可执行，且结果与金标 EX 不相等（否则用户不会看到"错结果"）
     - 中间 repaired_sql 可执行且仍 ≠ 金标；最后一步 repaired_sql ≡ 金标（EX 口径）
     - user_feedback 非空且不含完整正确 SQL 的伪装（长度下限）

输出：
  data/out/validated/samples_exec_valid.jsonl   （通过，附 result_rows）
  data/out/rejected/reject_execution.jsonl      （拒绝，附 reject_reason）

用法：python data/factory/validate_samples.py
"""
from __future__ import annotations

import argparse
import json
import sqlite3
import sys
from collections import Counter
from pathlib import Path

import sqlglot
from sqlglot import exp

import ex_eval
from validate_schemas import CORPUS, META_OUT, extract_ddl

REPO = Path(__file__).resolve().parents[2]
RAW_DIR = REPO / "data" / "out" / "raw" / "samples"
VALIDATED_OUT = REPO / "data" / "out" / "validated" / "samples_exec_valid.jsonl"
REJECT_OUT = REPO / "data" / "out" / "rejected" / "reject_execution.jsonl"

REQUIRED_FIELDS = {"id", "schema_id", "difficulty", "naming", "question", "golden_sql"}
SELECT_TYPES = (exp.Select, exp.Union, exp.Intersect, exp.Except)
RANDOM_FUNCS = {"random", "rand", "randomblob"}
DATETIME_FUNCS = {"date", "time", "datetime", "julianday", "strftime", "unixepoch"}
# sqlglot 会把 SQLite 时间函数映射成自家 AST 节点（如 strftime→TimeToStr），
# 节点名不在 DATETIME_FUNCS 里 → 'now' 漏网（2026-11-19 测试发现的真门禁漏洞）。
SQLGLOT_DATETIME_ALIASES = {"timetostr", "time_to_str", "tsordstotimestamp",
                            "ts_or_ds_to_timestamp"}


# ---------- SQL AST 检查 ----------

def parse_single_select(sql: str) -> tuple[exp.Expression | None, str]:
    try:
        stmts = [s for s in sqlglot.parse(sql, read="sqlite") if s is not None]
    except sqlglot.errors.ParseError as e:
        return None, f"sqlglot 解析失败: {e}"
    if len(stmts) != 1:
        return None, f"语句数 {len(stmts)} ≠ 1"
    if not isinstance(stmts[0], SELECT_TYPES):
        return None, f"非 SELECT 类语句: {type(stmts[0]).__name__}"
    return stmts[0], ""


def check_nondeterministic(tree: exp.Expression) -> str:
    """返回拒绝理由，空串表示通过。"""
    for node in tree.walk():
        if isinstance(node, (exp.CurrentDate, exp.CurrentTime, exp.CurrentTimestamp)):
            return f"禁用 current_* 函数: {node.sql()}"
        if not isinstance(node, (exp.Anonymous, exp.Func)):
            continue
        names = {node.key.lower(), str(node.name).lower()}
        try:
            names.add(node.sql_name().lower())
        except Exception:  # noqa: BLE001 — 部分 Expression 无 sql_name
            pass
        if names & RANDOM_FUNCS:
            return f"禁用随机函数: {node.sql()}"
        if names & (DATETIME_FUNCS | SQLGLOT_DATETIME_ALIASES):
            rendered = node.sql().lower()
            if "()" in rendered:
                return f"时间函数无参形式取当前时间: {node.sql()}"  # unixepoch() 等
            if "'now'" in rendered or "'localtime'" in rendered or "'utc'" in rendered:
                # 注：strftime('%Y','utc') 在 SQLite 里是确定性 NULL，此处保守拒之
                # （宁枉勿纵，与文档规则"参数含 utc 即拒"一致）
                return f"禁用不确定时间取值: {node.sql()}"
    return ""


def ast_features(tree: exp.Expression) -> dict:
    root = tree
    selects = [n for n in tree.walk() if isinstance(n, exp.Select)]
    has_sub = len(selects) > 1  # 根之外的 SELECT = 子查询/CTE
    if isinstance(root, exp.Select):
        from_tables = list(root.args["from_"].find_all(exp.Table)) if root.args.get("from_") else []
    else:  # Union 等
        from_tables = [None, None]
    has_join = bool(list(root.find_all(exp.Join))) or len(from_tables) > 1
    has_agg = any(
        isinstance(n, exp.AggFunc)
        or (isinstance(n, exp.Anonymous) and str(n.name).lower() in {"count", "sum", "avg", "min", "max", "total", "group_concat"})
        for n in tree.walk()
    )
    # ⚠️ find_all 返回惰性生成器，bool() 恒为 True —— 必须先 list()
    has_group = bool(list(root.find_all(exp.Group)))
    has_window = bool(list(tree.find_all(exp.Window)))
    return {
        "join": has_join,
        "agg": has_agg or has_group,
        "sub": has_sub,
        "window": has_window,
    }


def check_difficulty(tree: exp.Expression, difficulty: int) -> str:
    f = ast_features(tree)
    rules = {
        1: (not f["join"], not f["agg"], not f["sub"], not f["window"]),
        2: (f["join"], not f["agg"], not f["sub"], not f["window"]),
        3: (f["agg"], not f["sub"], not f["window"]),
        4: (f["sub"], not f["window"]),
        5: (f["window"],),
    }
    if difficulty not in rules:
        return f"difficulty 非法: {difficulty}"
    if not all(rules[difficulty]):
        return f"难度标签 d{difficulty} 与 AST 特征不符: {f}"
    return ""


# ---------- 执行校验 ----------

class SchemaDB:
    """按 schema_id 缓存 :memory: 种子库。"""

    def __init__(self, corpus_dir: Path = CORPUS) -> None:
        self._corpus = corpus_dir
        self._cache: dict[str, sqlite3.Connection] = {}

    def get(self, schema_id: str) -> tuple[sqlite3.Connection | None, str]:
        if schema_id in self._cache:
            return self._cache[schema_id], ""
        files = list(self._corpus.glob(f"{schema_id}_*.sql"))
        if not files:
            return None, f"{self._corpus.name} 无 schema 文件: {schema_id}"
        conn = sqlite3.connect(":memory:")
        try:
            conn.executescript(files[0].read_text(encoding="utf-8"))
        except sqlite3.Error as e:
            conn.close()
            return None, f"schema {schema_id} 建库失败: {e}"
        self._cache[schema_id] = conn
        return conn, ""

    def run(self, schema_id: str, sql: str) -> tuple[list | None, str]:
        conn, err = self.get(schema_id)
        if err:
            return None, err
        try:
            return conn.execute(sql).fetchall(), ""
        except sqlite3.Error as e:
            return None, f"执行失败: {e}"


# ---------- 单条样本校验 ----------

def _output_column_names(tree: exp.Expression) -> list[str]:
    names = []
    for e in tree.args.get("expressions") or []:
        alias = e.args.get("alias")
        if alias is not None:  # ⚠️ sqlglot 的 alias arg 是 Identifier 对象，不是字符串
            names.append(alias.name if isinstance(alias, exp.Identifier) else str(alias))
        elif isinstance(e, exp.Column):
            names.append(e.name)
        else:
            names.append(e.sql(dialect="sqlite"))
    return names


def order_key_uniqueness(db: SchemaDB, schema_id: str, tree: exp.Expression, rows) -> str:
    """ORDER BY 全序验证：排序键组合在全结果集上必须唯一（平局会在 EX 有序比对时误伤模型）。

    做法：排序键若已是输出列（含别名）直接按列名取值；否则克隆查询树、把键表达式
    追加进 SELECT 列表后执行取尾部列（支持非输出列与表限定名）。
    ⚠️ 不用「包子查询取键」的写法——SQLite 会把解析不到的双引号标识符回退成字符串
    字面量（DQS misfeature），键查询不报错却返回常量，平局检测失效。
    """
    if not isinstance(tree, exp.Select):
        return "ORDER BY 全序验证仅支持单 SELECT 语句"
    order_node = tree.args.get("order")  # ⚠️ 只认根节点的 ORDER BY；find() 会误抓子查询内的排序
    if order_node is None:
        return ""
    ordered = order_node.args.get("expressions") or []
    select_exprs = list(tree.args.get("expressions") or [])
    names = _output_column_names(tree)
    key_indices: list[int] = []
    extra_parts: list[str] = []
    for oe in ordered:
        node = oe.this if isinstance(oe, exp.Ordered) else oe
        if isinstance(node, exp.Literal) and node.is_int:
            idx = int(node.this) - 1
            if not (0 <= idx < len(select_exprs)):
                return f"ORDER BY 序号 {node.this} 超出输出列数"
            key_indices.append(idx)
        elif isinstance(node, exp.Column) and node.name in names:
            key_indices.append(names.index(node.name))
        else:
            rendered = node.sql(dialect="sqlite")
            if not rendered:
                return "ORDER BY 含无法静态提取的表达式"
            extra_parts.append(rendered)
    if not key_indices and not extra_parts:
        return "ORDER BY 无有效排序键"

    if extra_parts:
        aug = tree.copy()
        aug.set(
            "expressions",
            list(aug.args.get("expressions") or []) + [sqlglot.parse_one(p, read="sqlite") for p in extra_parts],
        )
        aug_rows, err = db.run(schema_id, aug.sql(dialect="sqlite"))
        if err:
            return f"ORDER BY 排序键验证失败（键表达式引用了未知列）: {err}"
        keys = [
            tuple(ex_eval.normalize_value(r[i]) for i in key_indices)
            + tuple(ex_eval.normalize_value(r[len(names) + j]) for j in range(len(extra_parts)))
            for r in aug_rows
        ]
    else:
        keys = [tuple(ex_eval.normalize_value(r[i]) for i in key_indices) for r in rows]
    if len(set(keys)) != len(rows):
        return "ORDER BY 排序键存在平局（非全序）"
    return ""


def validate_record(rec: dict, meta: dict[str, dict], seen_ids: set, db: SchemaDB) -> tuple[dict | None, str]:
    missing = REQUIRED_FIELDS - set(rec)
    if missing:
        return None, f"缺字段 {sorted(missing)}"
    rid = rec["id"]
    if rid in seen_ids:
        return None, f"id 重复: {rid}"
    if not isinstance(rec["question"], str) or not rec["question"].strip():
        return None, "question 为空"
    if not isinstance(rec["golden_sql"], str) or not rec["golden_sql"].strip():
        return None, "golden_sql 为空"
    if not isinstance(rec.get("repair", []), list):
        return None, "repair 不是列表"
    if "reasoning" in rec and (not isinstance(rec["reasoning"], str) or not rec["reasoning"].strip()):
        return None, "reasoning 存在但为空（v1.1 规范要求非空短链）"

    schema_id = str(rec["schema_id"])
    if schema_id not in meta:
        return None, f"schema_id 未知: {schema_id}"
    if rec.get("naming") != meta[schema_id].get("naming"):
        return None, f"naming 与 metadata 不一致: {rec.get('naming')} vs {meta[schema_id].get('naming')}"
    if not isinstance(rec["difficulty"], int) or rec["difficulty"] not in (1, 2, 3, 4, 5):
        return None, f"difficulty 非法: {rec['difficulty']}"

    tree, err = parse_single_select(rec["golden_sql"])
    if err:
        return None, f"golden_sql {err}"
    err = check_nondeterministic(tree)
    if err:
        return None, f"golden_sql {err}"
    err = check_difficulty(tree, rec["difficulty"])
    if err:
        return None, err

    ordered = isinstance(tree, exp.Select) and bool(tree.args.get("order"))  # 根节点的 ORDER BY（子查询排序不影响外层行序）
    rows1, err = db.run(schema_id, rec["golden_sql"])
    if err:
        return None, f"金标 {err}"
    rows2, err = db.run(schema_id, rec["golden_sql"])
    if err:
        return None, f"金标复跑 {err}"
    if not ex_eval.result_sets_equal(rows1, rows2, ordered):
        return None, "金标两次执行结果不一致（非确定性，如 ORDER BY 平局）"
    if not rows1:
        return None, "金标结果为空（种子数据上无命中行）"
    if ordered:
        err = order_key_uniqueness(db, schema_id, tree, rows1)
        if err:
            return None, f"金标 {err}"

    repairs = rec.get("repair") or []
    if repairs:
        if not isinstance(repairs[0], dict):
            return None, "repair 元素不是对象"
        for i, entry in enumerate(repairs):
            for k in ("wrong_sql", "user_feedback", "repaired_sql"):
                if not isinstance(entry.get(k), str) or not entry[k].strip():
                    return None, f"repair[{i}] 缺 {k} 或为空"
            wrong_tree, err = parse_single_select(entry["wrong_sql"])
            if err:
                return None, f"repair[{i}] wrong_sql {err}"
            wrong_rows, err = db.run(schema_id, entry["wrong_sql"])
            if err:
                return None, f"repair[{i}] wrong_sql 不可执行（用户应看到错结果而非报错）: {err}"
            if ex_eval.result_sets_equal(wrong_rows, rows1, ordered):
                return None, f"repair[{i}] wrong_sql 结果与金标相同（无反馈触发点）"
            fb = entry["user_feedback"].strip()
            if len(fb) < 4:
                return None, f"repair[{i}] user_feedback 过短"
            fixed_tree, err = parse_single_select(entry["repaired_sql"])
            if err:
                return None, f"repair[{i}] repaired_sql {err}"
            err = check_nondeterministic(fixed_tree)
            if err:
                return None, f"repair[{i}] repaired_sql {err}"
            fixed_rows, err = db.run(schema_id, entry["repaired_sql"])
            if err:
                return None, f"repair[{i}] repaired_sql 不可执行: {err}"
            is_last = i == len(repairs) - 1
            fixed_eq = ex_eval.result_sets_equal(fixed_rows, rows1, ordered)
            if is_last and not fixed_eq:
                return None, f"repair[{i}] 最终修复结果 ≠ 金标"
            if not is_last and fixed_eq:
                return None, f"repair[{i}] 中间步已等于金标（链应提前结束）"

    seen_ids.add(rid)
    out = dict(rec)
    out["result_rows"] = len(rows1)
    out["ordered"] = ordered
    return out, ""


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--raw-dir", default=str(RAW_DIR), help="候选 chunk 目录（默认训练 data/out/raw/samples；bench 用 data/out/raw/bench）")
    ap.add_argument("--validated-out", default=str(VALIDATED_OUT), help="通过输出文件（默认训练 validated）")
    ap.add_argument("--reject-out", default=str(REJECT_OUT), help="拒绝输出文件（默认训练 rejected）")
    ap.add_argument("--meta-file", default=str(META_OUT), help="schema metadata 文件（默认训练 metadata.jsonl；bench 用 data/schemas/bench/metadata.jsonl）")
    ap.add_argument("--corpus-dir", default=str(CORPUS), help="schema 语料目录（默认训练 corpus；bench 用 data/schemas/bench）")
    args = ap.parse_args()

    raw_dir = Path(args.raw_dir)
    validated_out = Path(args.validated_out)
    reject_out = Path(args.reject_out)
    meta_file = Path(args.meta_file)
    corpus_dir = Path(args.corpus_dir)
    validated_out.parent.mkdir(parents=True, exist_ok=True)
    reject_out.parent.mkdir(parents=True, exist_ok=True)

    meta: dict[str, dict] = {}
    if meta_file.exists():
        for line in meta_file.read_text(encoding="utf-8").splitlines():
            if line.strip():
                row = json.loads(line)
                meta[row["schema_id"]] = row
    if not meta:
        print(f"❌ {meta_file} 为空——先跑 validate_schemas.py（对应 --scan-dir）")
        return 1

    chunks = sorted(raw_dir.glob("chunk_*.jsonl"))
    if not chunks:
        print(f"⚠️ {raw_dir} 下没有 chunk_*.jsonl")
        return 1

    db = SchemaDB(corpus_dir)
    seen_ids: set = set()
    n_raw = n_pass = n_reject = n_badjson = 0
    reject_reasons: Counter = Counter()
    per_schema_fail: Counter = Counter()

    with validated_out.open("w", encoding="utf-8") as fv, reject_out.open("w", encoding="utf-8") as fr:
        for chunk in chunks:
            for lineno, line in enumerate(chunk.read_text(encoding="utf-8").splitlines(), 1):
                line = line.strip()
                if not line:
                    continue
                n_raw += 1
                try:
                    rec = json.loads(line)
                except json.JSONDecodeError as e:
                    n_badjson += 1
                    fr.write(json.dumps({"chunk": chunk.name, "lineno": lineno, "reject_reason": f"JSON 解析失败: {e}"}, ensure_ascii=False) + "\n")
                    continue
                ok_rec, reason = validate_record(rec, meta, seen_ids, db)
                if ok_rec is None:
                    n_reject += 1
                    reject_reasons[reason.split("（")[0].split(":")[0]] += 1
                    per_schema_fail[str(rec.get("schema_id", "?"))] += 1
                    fr.write(json.dumps({"chunk": chunk.name, "lineno": lineno, "reject_reason": reason, "record": rec}, ensure_ascii=False) + "\n")
                else:
                    n_pass += 1
                    fv.write(json.dumps(ok_rec, ensure_ascii=False) + "\n")

    print("=" * 40)
    print(f"原始 {n_raw} 条（坏 JSON {n_badjson}）→ 通过 {n_pass}，拒绝 {n_reject}")
    if n_raw:
        print(f"通过率 {n_pass / n_raw:.1%}")
    if reject_reasons:
        print("拒绝原因 Top：")
        for reason, cnt in reject_reasons.most_common(10):
            print(f"  {cnt:>4}  {reason}")
    if per_schema_fail:
        worst = ", ".join(f"{k}:{v}" for k, v in per_schema_fail.most_common(5))
        print(f"失败最多的 schema：{worst}")
    print(f"通过 → {validated_out}")
    print(f"拒绝 → {reject_out}")
    return 0 if n_pass > 0 else 1


if __name__ == "__main__":
    sys.exit(main())
