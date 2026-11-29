"""SQLSparrow 数据工厂门禁一：schema 语料校验。

对 data/schemas/corpus/*.sql 逐个：
  1. 全文（DDL+种子）在 :memory: SQLite 完整执行
  2. 表数 3~15（多样性矩阵下限）
  3. 每表种子行数 5~20
  4. PRAGMA foreign_key_check 零孤儿行
  5. 与 metadata cross-check：schema_id/命名风格/表数/表清单与实际一致
  6. 必含 '-- >>> DDL' 与 '-- >>> SEEDS' 分隔标记（训练 prompt 只取 DDL 段）

用法：
  python data/factory/validate_schemas.py             # 校验 + 合并写 schemas/metadata.jsonl
  python data/factory/validate_schemas.py --quarantine  # 不达标 .sql 移入 data/out/rejected/schemas/
"""
from __future__ import annotations

import argparse
import json
import shutil
import sqlite3
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
CORPUS = REPO / "data" / "schemas" / "corpus"
META_OUT = REPO / "data" / "schemas" / "metadata.jsonl"
RAW_META_DIR = REPO / "data" / "out" / "raw"
REJECT_DIR = REPO / "data" / "out" / "rejected" / "schemas"

DDL_MARK = "-- >>> DDL"
SEEDS_MARK = "-- >>> SEEDS"
# v1.2 增补（2026-11-25 夜班）：+制造/能源/保险/教培 四个新领域——多样性优先扩 schema
# （新库落槽 s0326-s0365，全部在 val 分界 s0554 之前，不动 val/考卷）；纯增量改动，
# 存量 500 库不受影响，改后全量重跑回归通过
DOMAINS = {"电商", "教务", "医院", "物流", "财务", "社交", "IoT", "政务", "餐饮", "图书馆",
           "制造", "能源", "保险", "教培"}
NAMINGS = {"en", "pinyin", "cn", "mixed"}
MIN_TABLES, MAX_TABLES = 3, 15
MIN_ROWS, MAX_ROWS = 5, 20


def load_metadata() -> dict[str, dict]:
    """合并 schemas/metadata.jsonl + out/raw/meta_chunk_*.jsonl，schema_id 重复报错。"""
    meta: dict[str, dict] = {}
    sources = [META_OUT] + sorted(RAW_META_DIR.glob("meta_chunk_*.jsonl")) if META_OUT.exists() else sorted(RAW_META_DIR.glob("meta_chunk_*.jsonl"))
    for path in sources:
        for lineno, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            line = line.strip()
            if not line:
                continue
            try:
                row = json.loads(line)
            except json.JSONDecodeError as e:
                print(f"❌ metadata 解析失败 {path.name}:{lineno} — {e}")
                continue
            sid = row.get("schema_id")
            if not sid:
                continue
            if sid in meta and meta[sid] != row:
                print(f"❌ schema_id 重复且内容不一致：{sid}（{path.name}）")
            meta[sid] = row
    return meta


def extract_ddl(sql_text: str) -> str:
    """取 DDL 段（训练 prompt 用），无标记时返回全文。"""
    if DDL_MARK in sql_text and SEEDS_MARK in sql_text:
        return sql_text.split(DDL_MARK, 1)[1].split(SEEDS_MARK, 1)[0].strip()
    return sql_text.strip()


def validate_schema(path: Path, meta_row: dict | None) -> tuple[bool, str]:
    text = path.read_text(encoding="utf-8")
    schema_id = path.stem.split("_")[0]

    if DDL_MARK not in text or SEEDS_MARK not in text:
        return False, "缺少 -- >>> DDL / -- >>> SEEDS 分隔标记"
    if DDL_MARK in text.split(SEEDS_MARK, 1)[1]:
        return False, "DDL 段中出现了 SEEDS 标记（标记顺序错误）"

    conn = sqlite3.connect(":memory:")
    try:
        conn.executescript(text)
    except sqlite3.Error as e:
        return False, f"SQLite 执行失败: {e}"

    tables = [
        r[0]
        for r in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'"
        ).fetchall()
    ]
    if not (MIN_TABLES <= len(tables) <= MAX_TABLES):
        return False, f"表数 {len(tables)} 超出 [{MIN_TABLES},{MAX_TABLES}]"

    for t in tables:
        try:
            n = conn.execute(f'SELECT COUNT(*) FROM "{t}"').fetchone()[0]
        except sqlite3.Error as e:
            return False, f"表 {t} 行数查询失败: {e}"
        if not (MIN_ROWS <= n <= MAX_ROWS):
            return False, f"表 {t} 种子行数 {n} 超出 [{MIN_ROWS},{MAX_ROWS}]"

    orphans = conn.execute("PRAGMA foreign_key_check").fetchall()
    if orphans:
        return False, f"foreign_key_check 发现 {len(orphans)} 条孤儿行，示例 {orphans[0]}"
    conn.close()

    if meta_row is None:
        return False, "metadata 缺失该 schema_id"
    expect_tables = meta_row.get("tables")
    if meta_row.get("schema_id") != schema_id:
        return False, f"metadata schema_id={meta_row.get('schema_id')} 与文件名 {schema_id} 不一致"
    if meta_row.get("domain") not in DOMAINS:
        return False, f"domain 非法: {meta_row.get('domain')}"
    if meta_row.get("naming") not in NAMINGS:
        return False, f"naming 非法: {meta_row.get('naming')}"
    if meta_row.get("comments") not in {"yes", "no"}:
        return False, f"comments 非法: {meta_row.get('comments')}"
    if meta_row.get("n_tables") != len(tables):
        return False, f"metadata n_tables={meta_row.get('n_tables')} ≠ 实际 {len(tables)}"
    if sorted(expect_tables or []) != sorted(tables):
        return False, f"metadata tables 与实际不符：实际={tables}"
    return True, f"{len(tables)} 表"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--quarantine", action="store_true", help="不达标 .sql 移入 rejected 目录")
    ap.add_argument("--scan-dir", default=str(CORPUS), help="schema 目录（默认训练 corpus；bench 用 data/schemas/bench）")
    ap.add_argument("--meta-out", default=str(META_OUT), help="合并 metadata 输出路径（默认训练 metadata.jsonl）")
    args = ap.parse_args()

    scan_dir = Path(args.scan_dir)
    meta_out = Path(args.meta_out)
    meta = load_metadata()
    files = sorted(scan_dir.glob("*.sql"))
    if not files:
        print(f"⚠️ {scan_dir} 下没有 .sql 文件")
        return 1

    passed: list[dict] = []
    failed = 0
    for f in files:
        ok, detail = validate_schema(f, meta.get(f.stem.split("_")[0]))
        if ok:
            passed.append(meta[f.stem.split("_")[0]])
            print(f"✅ {f.name} — {detail}")
        else:
            failed += 1
            print(f"❌ {f.name} — {detail}")
            if args.quarantine:
                REJECT_DIR.mkdir(parents=True, exist_ok=True)
                shutil.move(str(f), REJECT_DIR / f.name)

    # 无孤儿 metadata（chunk 里有、scan 目录里没有的 schema_id）——仅训练 corpus 扫描时检查
    if scan_dir.resolve() == CORPUS.resolve():
        known_ids = {f.stem.split("_")[0] for f in files}
        orphan_meta = sorted(set(meta) - known_ids)
        for sid in orphan_meta:
            print(f"⚠️ metadata 有 {sid} 但 corpus 无对应文件（可能是待生成、已隔离或属另一目录）")

    # 合并写回 metadata（只含本次扫描目录中通过的）
    meta_out.parent.mkdir(parents=True, exist_ok=True)
    with meta_out.open("w", encoding="utf-8") as fp:
        for row in sorted(passed, key=lambda r: r["schema_id"]):
            fp.write(json.dumps(row, ensure_ascii=False) + "\n")

    print("=" * 40)
    print(f"通过 {len(passed)}/{len(files)}，失败 {failed}；{meta_out.name} 已写 {len(passed)} 条")
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
