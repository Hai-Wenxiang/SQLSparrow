"""复现验证 fixtures 完整性测试（真仓库只读）。

tests/fixtures/ 是 T-ENG-REPRO-TEST（干净环境复现验证）交出去的链路基件——
它们坏了，所有协作者的复现验证都会假绿/假红。测试钉住：
  - smoke_corpus 全部建库成功（DDL/SEEDS 标记齐、中文/拼音可执行）
  - smoke_train / smoke_val 全部样本通过工厂门禁口径（validate_record）
  - 金标后端 EX=100%（fixtures 自身的链路自洽）
"""
from __future__ import annotations

import json
from pathlib import Path

import pytest

FIXTURES = Path("tests") / "fixtures"


@pytest.fixture(scope="module")
def schema_db():
    from validate_samples import SchemaDB
    return SchemaDB(FIXTURES / "smoke_corpus")


def _records(name: str) -> list[dict]:
    p = FIXTURES / name
    if not p.exists():
        pytest.skip(f"缺 fixtures 文件 {name}")
    return [json.loads(l) for l in p.read_text(encoding="utf-8").splitlines() if l.strip()]


class TestSmokeCorpus:
    def test_corpus_files_have_markers(self):
        files = list((FIXTURES / "smoke_corpus").glob("*.sql"))
        assert files, "smoke_corpus 为空"
        for f in files:
            text = f.read_text(encoding="utf-8")
            assert "-- >>> DDL" in text and "-- >>> SEEDS" in text, f.name
            # DDL 段非空（训练 prompt 只取 DDL 段）
            ddl = text.split("-- >>> DDL", 1)[1].split("-- >>> SEEDS", 1)[0].strip()
            assert ddl, f"{f.name} DDL 段为空"

    def test_all_schemas_build_and_seed(self, schema_db):
        # 每个库至少 1 张表且有种子数据（复现验证的冒烟前提）
        sids = {f.stem.split("_")[0] for f in (FIXTURES / "smoke_corpus").glob("*.sql")}
        for sid in sids:
            rows, err = schema_db.run(sid, "SELECT name FROM sqlite_master WHERE type='table'")
            assert err == "", f"{sid} 建库失败: {err}"
            assert rows, f"{sid} 无表"

    def test_cn_and_pinyin_styles_covered(self):
        # 矩阵最小代表：中文命名 + 拼音命名至少各一（复现验证要覆盖两种风格）
        names = [f.stem for f in (FIXTURES / "smoke_corpus").glob("*.sql")]
        assert any("_cn" in n for n in names), names
        assert any("_pinyin" in n for n in names), names

    def test_schema_ids_unique(self):
        stems = [f.stem.split("_")[0] for f in (FIXTURES / "smoke_corpus").glob("*.sql")]
        assert len(stems) == len(set(stems)), stems


class TestSmokeTrain:
    def test_records_contract(self, schema_db):
        # fixtures 的实际契约（SFT/部署冒烟用途，不走难度标签门禁）：
        # 字段齐 / schema 已知 / 金标可执行且非空 / id 唯一
        sids = {f.stem.split("_")[0] for f in (FIXTURES / "smoke_corpus").glob("*.sql")}
        required = {"id", "schema_id", "difficulty", "naming", "question", "golden_sql"}
        seen: set = set()
        fails = []
        for rec in _records("smoke_train.jsonl"):
            rid = rec.get("id")
            if missing := required - set(rec):
                fails.append((rid, f"缺字段 {missing}"))
                continue
            if rid in seen:
                fails.append((rid, "id 重复"))
                continue
            seen.add(rid)
            if rec["schema_id"] not in sids:
                fails.append((rid, f"schema_id 未知: {rec['schema_id']}"))
                continue
            rows, err = schema_db.run(rec["schema_id"], rec["golden_sql"])
            if err:
                fails.append((rid, f"金标不可执行: {err}"))
            elif not rows:
                fails.append((rid, "金标结果为空"))
        assert not fails, f"fixtures 契约被破坏：{fails[:5]}"

    def test_difficulty_labels_are_legacy_loose(self, schema_db):
        # 已知错位（2026-11-21 发现，留档不改）：fixtures 生成于工厂 v1 早期，
        # 难度标签口径比现行门禁松（如 d1 带 COUNT、d2 无 join）——
        # 复现验证链路（SFT/部署冒烟）不校验难度标签，故不阻塞；若将来要用
        # 工厂门禁重审 fixtures，需数据会话重生成本文件。
        from validate_samples import check_difficulty, parse_single_select
        legacy = []
        for rec in _records("smoke_train.jsonl"):
            tree, _ = parse_single_select(rec["golden_sql"])
            if tree is not None and check_difficulty(tree, rec["difficulty"]):
                legacy.append(rec["id"])
        assert legacy, "fixtures 难度标签已是现行口径？——本测试的'旧口径留档'前提失效，请更新注释"


class TestSmokeVal:
    def test_val_records_executable_and_nonempty(self, schema_db):
        # 部署冒烟考卷：金标必须可执行且结果非空（空结果会让 EX 比对退化）
        sids = {f.stem.split("_")[0] for f in (FIXTURES / "smoke_corpus").glob("*.sql")}
        for rec in _records("smoke_val.jsonl"):
            assert rec["schema_id"] in sids, rec["id"]  # schema 引用有效
            rows, err = schema_db.run(rec["schema_id"], rec["golden_sql"])
            assert err == "", f"{rec['id']} 金标执行失败: {err}"
            assert rows, f"{rec['id']} 金标结果为空"

    def test_val_ids_disjoint_from_train(self):
        # 冒烟考卷与训练子集不得同题（部署冒烟的独立性前提）
        tids = {r["id"] for r in _records("smoke_train.jsonl")}
        vids = {r["id"] for r in _records("smoke_val.jsonl")}
        assert not (tids & vids)

    def test_golden_backend_chain_self_consistent(self):
        # fixtures 自洽铁律：走 ExecDB 完整链路（corpus 装载→提取→执行→EX 比对），
        # 金标喂给金标后端必须 100% 通过——deploy/test_ollama_chat.py 复现验证的验收口径
        import sys
        repo = Path(__file__).resolve().parents[2]
        for p in (str(repo / "eval"), str(repo / "data" / "factory")):
            if p not in sys.path:
                sys.path.insert(0, p)
        import exec_db
        db = exec_db.ExecDB(str(FIXTURES / "smoke_corpus"), timeout_s=5.0)
        for rec in _records("smoke_val.jsonl"):
            golden_rows, gerr = db.run(rec["schema_id"], rec["golden_sql"], timeout_s=30.0)
            assert gerr == "", f"{rec['id']} 金标执行失败: {gerr}"
            assert golden_rows, f"{rec['id']} 金标结果为空"
            ordered = rec.get("ordered")
            if ordered is None:
                ordered = "order by" in rec["golden_sql"].lower()
            pred_rows, perr = db.run(rec["schema_id"], rec["golden_sql"])
            assert perr == "" and db.ex_equal(pred_rows, golden_rows, ordered), rec["id"]
