"""Bench 终审审计契约测试（data/factory/audit_bench.py）。

四类 EX 公平性陷阱逐条钉（对齐 Spider/BIRD 评审惯例）：
  A. LIMIT 前N + 底层并列 → 模型选另一并列项会被 EX 误杀
  B. 题面没要求排序但金标带 ORDER BY → 有序比对冤死
  C. 与训练题重复/高相似 → "背题型"虚高
  D. 单数问法但金标多行 → 问法与答案形状矛盾
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pytest

import audit_bench
from audit_bench import ORDER_WORDS, SINGULAR, limit_k, tie_check
from validate_samples import SchemaDB


SCHEMA = """-- >>> DDL
CREATE TABLE 商品(
  商品_id INTEGER PRIMARY KEY,
  商品名称 TEXT,
  售价 REAL,
  类别 TEXT
);
-- >>> SEEDS
INSERT INTO 商品 VALUES (1, '甲', 100.0, '电子');
INSERT INTO 商品 VALUES (2, '乙', 100.0, '电子');
INSERT INTO 商品 VALUES (3, '丙', 50.0, '食品');
INSERT INTO 商品 VALUES (4, '丁', 60.0, '食品');
"""


@pytest.fixture()
def db(tmp_path):
    d = tmp_path / "benchcorpus"
    d.mkdir()
    (d / "b0001_a_b.sql").write_text(SCHEMA, encoding="utf-8")
    return SchemaDB(d)


class TestLimitK:
    def test_int_limit(self):
        assert limit_k(audit_bench.parse(
            "SELECT 商品名称 FROM 商品 ORDER BY 售价 DESC LIMIT 5")) == 5

    def test_no_limit(self):
        assert limit_k(audit_bench.parse("SELECT 商品名称 FROM 商品")) is None

    def test_non_select(self):
        assert limit_k(audit_bench.parse("SELECT 1 UNION SELECT 2")) is None


class TestTieCheck:
    def test_tie_flagged(self, db):
        tree = audit_bench.parse("SELECT 商品名称 FROM 商品 ORDER BY 售价 DESC LIMIT 1")
        msg = tie_check(db, "b0001", tree, 1)
        assert "并列" in msg

    def test_no_tie_clean(self, db):
        tree = audit_bench.parse("SELECT 商品名称 FROM 商品 WHERE 商品_id = 1 ORDER BY 售价 DESC LIMIT 1")
        assert tie_check(db, "b0001", tree, 1) == ""

    def test_no_order_no_check(self, db):
        tree = audit_bench.parse("SELECT 商品名称 FROM 商品 LIMIT 2")
        assert tie_check(db, "b0001", tree, 2) == ""

    def test_topk_all_distinct(self, db):
        tree = audit_bench.parse("SELECT 商品名称 FROM 商品 ORDER BY 售价 DESC LIMIT 4")
        assert tie_check(db, "b0001", tree, 4) == ""  # 甲乙并列但都进 Top4 内，不误杀


class TestRegexVocab:
    @pytest.mark.parametrize("q", ["从高到低排列", "卖得最贵的商品是哪个", "销量前三名",
                                   "销量前3名", "按价格排序", "最近的订单", "班上前3名"])
    def test_order_words_matched(self, q):
        assert ORDER_WORDS.search(q), q

    @pytest.mark.parametrize("q", ["查询所有学生", "有多少个班级", "统计每个类别的商品数量",
                                   "三天前下的单", "从前有座山"])
    def test_order_words_not_matched(self, q):
        assert not ORDER_WORDS.search(q), q

    @pytest.mark.parametrize("q", ["提前一个月下单的订单", "面前三个人", "目前一个月的销量",
                                   "眼前三个商品", "日前一个月的数据"])
    def test_positional_prefix_not_sort(self, q):
        # 2026-11-22 修复：位置/时间短语里的"前N量词"不是排序语义——
        # 误判会让 B 旗（题面无序但金标带 ORDER BY）漏报，不公平题溜过审计
        assert not ORDER_WORDS.search(q), q

    @pytest.mark.parametrize("q", ["是哪个", "是哪位", "哪一家"])
    def test_singular_matched(self, q):
        assert SINGULAR.search(q), q

    def test_plural_not_matched(self):
        assert not SINGULAR.search("列出全部学生")


@pytest.fixture()
def audit_env(tmp_path, monkeypatch):
    """假仓库：bench 语料 + 微型训练集（C 检查要在秒级跑完）。"""
    bench_corpus = tmp_path / "benchcorpus"
    bench_corpus.mkdir()
    (bench_corpus / "b0001_a_b.sql").write_text(SCHEMA, encoding="utf-8")
    train = tmp_path / "train.jsonl"
    train.write_text(
        json.dumps({"id": "t1", "question": "查询一班的学生人数"}, ensure_ascii=False) + "\n",
        encoding="utf-8")
    out_dir = tmp_path / "data" / "out" / "bench"
    out_dir.mkdir(parents=True)  # audit_bench 直接写文件不建目录（真实流水线由前置步骤建）
    monkeypatch.setattr(audit_bench, "REPO", tmp_path)
    monkeypatch.setattr(audit_bench, "BENCH_DIR", bench_corpus)
    monkeypatch.setattr(audit_bench, "TRAIN", train)
    monkeypatch.setattr(audit_bench, "VAL", tmp_path / "no_such_val.jsonl")
    return tmp_path, out_dir


def run_audit(env, candidates: list[dict]) -> list[dict]:
    tmp_path, out_dir = env
    cand = tmp_path / "cands.jsonl"
    cand.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in candidates)
                    + "\n", encoding="utf-8")
    sys.argv = ["audit_bench.py", "--candidates", str(cand)]
    assert audit_bench.main() == 0
    flags_file = out_dir / "audit_flags.jsonl"
    return [json.loads(l) for l in flags_file.read_text(encoding="utf-8").splitlines()]


def brec(i, q, sql):
    return {"id": f"b{i:03d}", "schema_id": "b0001", "question": q, "golden_sql": sql,
            "difficulty": 2, "naming": "cn"}


class TestAuditMain:
    def test_clean_records_zero_flags(self, audit_env):
        flags = run_audit(audit_env, [
            brec(1, "统计每个类别的商品数量", "SELECT 类别, COUNT(*) FROM 商品 GROUP BY 类别"),
        ])
        assert flags == []

    def test_flag_a_tie_with_limit(self, audit_env):
        flags = run_audit(audit_env, [
            brec(1, "卖得最贵的商品是哪个", "SELECT 商品名称 FROM 商品 ORDER BY 售价 DESC LIMIT 1")])
        flat = [f for fl in flags for f in fl["flags"]]
        assert any(f.startswith("A ") for f in flat)

    def test_flag_b_order_not_implied(self, audit_env):
        flags = run_audit(audit_env, [
            brec(1, "查询商品名称", "SELECT 商品名称 FROM 商品 ORDER BY 商品_id")])
        fl = flags[0]
        assert any(f.startswith("B ") for f in fl["flags"])
        assert fl.get("fix_b") is True  # 程序化修复标记（去 ORDER BY）

    def test_no_flag_b_when_order_implied(self, audit_env):
        # "从高到低"在题面 → ORDER BY 合法
        flags = run_audit(audit_env, [
            brec(1, "商品按售价从高到低排列", "SELECT 商品名称 FROM 商品 ORDER BY 售价 DESC")])
        assert not any(f.startswith("B") for fl in flags for f in fl["flags"])

    def test_flag_b_with_limit_counts_as_implied(self, audit_env):
        # LIMIT 前N 本身隐含顺序语义（取 TopN）→ 不算 B
        flags = run_audit(audit_env, [
            brec(1, "查一下商品", "SELECT 商品名称 FROM 商品 ORDER BY 售价 DESC LIMIT 1")])
        assert not any(f.startswith("B") for fl in flags for f in fl["flags"])

    def test_flag_c1_exact_duplicate_with_train(self, audit_env):
        flags = run_audit(audit_env, [
            brec(1, "查询一班的学生人数", "SELECT COUNT(*) FROM 学生")])
        assert any(f.startswith("C1") for fl in flags for f in fl["flags"])

    def test_flag_c2_high_similarity(self, audit_env):
        # 与训练题仅差一个尾字符（句号）→ bigram Jaccard ≈ 0.89 ≥ 0.75 → 背题型
        flags = run_audit(audit_env, [
            brec(1, "查询一班的学生人数。", "SELECT COUNT(*) FROM 学生")])
        flat = [f for fl in flags for f in fl["flags"]]
        assert any(f.startswith("C2") for f in flat)

    def test_moderate_similarity_not_flagged(self, audit_env):
        # 相似度 0.6（低于 0.75 阈值）→ 放行
        flags = run_audit(audit_env, [
            brec(1, "查询一班的学生数量", "SELECT COUNT(*) FROM 学生")])
        assert not any(f.startswith("C") for fl in flags for f in fl["flags"])

    def test_flag_d_singular_multirow(self, audit_env):
        flags = run_audit(audit_env, [
            brec(1, "售价100的商品是哪个", "SELECT 商品名称 FROM 商品 WHERE 售价 = 100.0")])
        flat = [f for fl in flags for f in fl["flags"]]
        assert any(f.startswith("D ") and "2 行" in f for f in flat)

    def test_parse_failure_flagged_a0(self, audit_env):
        flags = run_audit(audit_env, [brec(1, "残缺题", "SELEC 残缺 SQL")])
        assert any(f.startswith("A0") for fl in flags for f in fl["flags"])

    def test_multiple_flags_coexist(self, audit_env):
        # 一题同时踩 A（LIMIT 边界并列）与 C1（与训练题重复）——
        # 注：A 与 D 天然互斥（D 要求无 LIMIT 的多行金标，A 要求 LIMIT）
        flags = run_audit(audit_env, [
            brec(1, "查询一班的学生人数", "SELECT 商品名称 FROM 商品 ORDER BY 售价 DESC LIMIT 1")])
        flat = [f for fl in flags for f in fl["flags"]]
        assert any(f.startswith("A ") for f in flat)  # 甲乙售价并列卡在 LIMIT 边界
        assert any(f.startswith("C1") for f in flat)
