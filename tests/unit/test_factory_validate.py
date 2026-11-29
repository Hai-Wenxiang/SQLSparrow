"""数据工厂门禁测试（validate_schemas.py 门禁一 + validate_samples.py 门禁二）。

这是 11.9K 条数据的总闸门：每个拒绝理由都必须是"设计如此"而非"实现巧合"。
钉住：SQL AST 难度标签硬匹配、不确定性函数黑名单、金标确定性双跑、
ORDER BY 全序验证（平局在 EX 有序比对时误伤模型）、repair 链五步校验、
schema 语料六条验收。
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pytest

import validate_samples as vs
import validate_schemas as vsc
from validate_samples import (SchemaDB, ast_features, check_difficulty,
                              check_nondeterministic, parse_single_select,
                              validate_record)


# ---------- 夹具：迷你教务库（3 表 × 6 行，FK 干净） ----------

def schema_sql(sid: str = "s9001", naming: str = "cn") -> str:
    assert sid.startswith("s")
    return f"""-- {sid} 教务 {naming}
-- >>> DDL
CREATE TABLE 学生(
  学号 INTEGER PRIMARY KEY,
  姓名 TEXT NOT NULL,
  班级 TEXT,
  班级_id INTEGER REFERENCES 班级表(班级_id)
);
CREATE TABLE 班级表(
  班级_id INTEGER PRIMARY KEY,
  班级名 TEXT,
  人数 INTEGER
);
CREATE TABLE 选课(
  选课_id INTEGER PRIMARY KEY,
  学号 INTEGER REFERENCES 学生(学号),
  课程 TEXT,
  分数 REAL
);
-- >>> SEEDS
INSERT INTO 班级表 VALUES (1, '一班', 3);
INSERT INTO 班级表 VALUES (2, '二班', 3);
INSERT INTO 班级表 VALUES (3, '三班', 0);
INSERT INTO 班级表 VALUES (4, '四班', 0);
INSERT INTO 班级表 VALUES (5, '五班', 0);
INSERT INTO 学生 VALUES (1, '张三', '一班', 1);
INSERT INTO 学生 VALUES (2, '李四', '一班', 1);
INSERT INTO 学生 VALUES (3, '王五', '二班', 2);
INSERT INTO 学生 VALUES (4, '赵六', '二班', 2);
INSERT INTO 学生 VALUES (5, '钱七', '一班', 1);
INSERT INTO 学生 VALUES (6, '孙八', '二班', 2);
INSERT INTO 选课 VALUES (1, 1, '数学', 90.0);
INSERT INTO 选课 VALUES (2, 2, '数学', 78.0);
INSERT INTO 选课 VALUES (3, 3, '英语', 85.0);
INSERT INTO 选课 VALUES (4, 1, '英语', 88.0);
INSERT INTO 选课 VALUES (5, 4, '数学', 92.0);
INSERT INTO 选课 VALUES (6, 5, '物理', 60.0);
"""


@pytest.fixture()
def corpus(tmp_path):
    d = tmp_path / "corpus"
    d.mkdir()
    (d / "s9001_jiaowu_cn.sql").write_text(schema_sql("s9001"), encoding="utf-8")
    return d


@pytest.fixture()
def db(corpus):
    return SchemaDB(corpus)


META = {"s9001": {"schema_id": "s9001", "domain": "教务", "naming": "cn",
                  "comments": "yes", "n_tables": 3, "tables": ["学生", "班级表", "选课"]}}


def rec(**kw) -> dict:
    base = {"id": "q1", "schema_id": "s9001", "difficulty": 1, "naming": "cn",
            "question": "查学号为1的学生姓名", "golden_sql": "SELECT 姓名 FROM 学生 WHERE 学号 = 1"}
    base.update(kw)
    return base


# ---------- parse_single_select ----------


class TestParseSingleSelect:
    def test_plain_select(self):
        tree, err = parse_single_select("SELECT 1")
        assert err == "" and tree is not None

    def test_union_is_select_class(self):
        tree, err = parse_single_select("SELECT 1 UNION SELECT 2")
        assert err == "" and tree is not None

    def test_two_statements_rejected(self):
        _, err = parse_single_select("SELECT 1; SELECT 2")
        assert "语句数" in err

    def test_write_rejected(self):
        for sql in ("INSERT INTO t VALUES (1)", "UPDATE t SET x=1", "DELETE FROM t",
                    "CREATE TABLE t(x)", "DROP TABLE t", "PRAGMA journal_mode"):
            _, err = parse_single_select(sql)
            assert "非 SELECT" in err, sql

    def test_parse_error(self):
        _, err = parse_single_select("SELECT FROM WHERE 残缺")
        assert "解析失败" in err


# ---------- check_nondeterministic ----------


class TestNondeterministic:
    def test_random_rejected(self):
        for sql in ("SELECT random()", "SELECT rand()", "SELECT randomblob(4)"):
            tree, _ = parse_single_select(sql)
            assert "随机函数" in check_nondeterministic(tree), sql

    def test_current_functions_rejected(self):
        for sql in ("SELECT current_timestamp", "SELECT current_date", "SELECT current_time"):
            tree, _ = parse_single_select(sql)
            assert "禁用 current_" in check_nondeterministic(tree), sql

    def test_datetime_now_rejected(self):
        for sql in ("SELECT datetime('now')", "SELECT date('now','localtime')",
                    "SELECT strftime('%Y','now')", "SELECT strftime('%Y','2024-01-01','utc')"):
            tree, _ = parse_single_select(sql)
            assert "不确定时间取值" in check_nondeterministic(tree), sql

    def test_strftime_mapped_node_caught(self):
        # 2026-11-19 修复的门禁漏洞：sqlglot 把 strftime→TimeToStr，节点名不在
        # DATETIME_FUNCS → 'now' 漏网。别名表必须持续有效。
        tree, _ = parse_single_select("SELECT strftime('%Y','now') FROM 学生")
        assert "不确定时间取值" in check_nondeterministic(tree)

    def test_zero_arg_datetime_rejected(self):
        # unixepoch() 无参 = 当前时间 = 不确定
        tree, _ = parse_single_select("SELECT unixepoch()")
        assert "无参形式取当前时间" in check_nondeterministic(tree)

    def test_datetime_with_literal_arg_allowed(self):
        for sql in ("SELECT unixepoch('subsec')",  # SQLite 里非法→NULL，确定性
                    "SELECT datetime('2024-01-01 00:00:00')",
                    "SELECT date(学号) FROM 学生"):
            tree, _ = parse_single_select(sql)
            assert check_nondeterministic(tree) == "", sql

    def test_strftime_utc_literal_conservatively_rejected(self):
        # 确定性 NULL 也拒（宁枉勿纵，与"参数含 utc 即拒"的文档规则一致）
        tree, _ = parse_single_select("SELECT strftime('%Y','utc')")
        assert "不确定时间取值" in check_nondeterministic(tree)

    def test_datetime_constant_allowed(self):
        tree, _ = parse_single_select("SELECT datetime('2024-01-01 00:00:00')")
        assert check_nondeterministic(tree) == ""

    def test_deterministic_query_clean(self):
        tree, _ = parse_single_select(
            "SELECT 班级, COUNT(*) AS n FROM 学生 GROUP BY 班级")
        assert check_nondeterministic(tree) == ""


# ---------- ast_features / check_difficulty ----------


class TestAstFeatures:
    def test_plain(self):
        tree, _ = parse_single_select("SELECT 姓名 FROM 学生")
        assert ast_features(tree) == {"join": False, "agg": False, "sub": False,
                                      "window": False}

    def test_join_detected(self):
        tree, _ = parse_single_select(
            "SELECT s.姓名 FROM 学生 s JOIN 班级表 b ON s.班级_id = b.班级_id")
        assert ast_features(tree)["join"] is True

    def test_agg_and_group(self):
        tree, _ = parse_single_select(
            "SELECT 班级, COUNT(*) FROM 学生 GROUP BY 班级")
        f = ast_features(tree)
        assert f["agg"] is True and f["join"] is False

    def test_subquery(self):
        tree, _ = parse_single_select(
            "SELECT 姓名 FROM 学生 WHERE 学号 IN (SELECT 学号 FROM 选课)")
        assert ast_features(tree)["sub"] is True

    def test_window(self):
        tree, _ = parse_single_select(
            "SELECT 姓名, ROW_NUMBER() OVER (ORDER BY 学号) FROM 学生")
        assert ast_features(tree)["window"] is True

    def test_union_counts_as_join(self):
        # 现状钉死：Union 的 from_tables 兜底 [None, None] → join=True（进 d2 桶）
        tree, _ = parse_single_select("SELECT 姓名 FROM 学生 UNION SELECT 班级名 FROM 班级表")
        assert ast_features(tree)["join"] is True


class TestCheckDifficulty:
    def test_d1_single_table(self):
        tree, _ = parse_single_select("SELECT 姓名 FROM 学生 WHERE 学号 = 1")
        assert check_difficulty(tree, 1) == ""

    def test_d2_join(self):
        tree, _ = parse_single_select(
            "SELECT s.姓名 FROM 学生 s JOIN 班级表 b ON s.班级_id = b.班级_id")
        assert check_difficulty(tree, 2) == ""

    def test_d3_agg_with_join_allowed(self):
        # d3 规则不查 join：连接+聚合按聚合桶验收
        tree, _ = parse_single_select(
            "SELECT b.班级名, COUNT(*) FROM 学生 s JOIN 班级表 b ON s.班级_id = b.班级_id "
            "GROUP BY b.班级名")
        assert check_difficulty(tree, 3) == ""

    def test_d3_plain_join_rejected(self):
        tree, _ = parse_single_select(
            "SELECT s.姓名 FROM 学生 s JOIN 班级表 b ON s.班级_id = b.班级_id")
        assert "难度标签 d3" in check_difficulty(tree, 3)

    def test_d4_subquery(self):
        tree, _ = parse_single_select(
            "SELECT 姓名 FROM 学生 WHERE 学号 IN (SELECT 学号 FROM 选课)")
        assert check_difficulty(tree, 4) == ""

    def test_d5_window(self):
        tree, _ = parse_single_select(
            "SELECT 姓名, ROW_NUMBER() OVER (ORDER BY 学号) FROM 学生")
        assert check_difficulty(tree, 5) == ""

    def test_mismatch_rejected(self):
        tree, _ = parse_single_select("SELECT 姓名 FROM 学生 WHERE 学号 = 1")
        assert "与 AST 特征不符" in check_difficulty(tree, 3)

    def test_d2_with_agg_rejected(self):
        # d2 禁聚合：连接+COUNT 是 d3 桶
        tree, _ = parse_single_select(
            "SELECT s.姓名, COUNT(*) FROM 学生 s JOIN 班级表 b ON s.班级_id = b.班级_id "
            "GROUP BY s.姓名")
        assert "难度标签 d2" in check_difficulty(tree, 2)

    def test_d4_allows_join_and_agg(self):
        # d4 只要求有子查询：连接+聚合+子查询按 d4 验收（特征并集上浮到最高档）
        tree, _ = parse_single_select(
            "SELECT b.班级名 FROM 班级表 b WHERE b.班级_id IN "
            "(SELECT s.班级_id FROM 学生 s WHERE s.年龄 > 18)")
        assert check_difficulty(tree, 4) == ""

    def test_d5_dominates_all(self):
        # d5 只看窗口函数：带窗口的复杂查询（含连接/子查询）也按 d5 验收
        tree, _ = parse_single_select(
            "SELECT 姓名 FROM 学生 WHERE 学号 IN (SELECT 学号 FROM 选课) "
            "ORDER BY ROW_NUMBER() OVER (ORDER BY 学号)")
        assert check_difficulty(tree, 5) == ""

    def test_illegal_difficulty(self):
        tree, _ = parse_single_select("SELECT 1")
        assert "difficulty 非法" in check_difficulty(tree, 9)


# ---------- SchemaDB ----------


class TestSchemaDB:
    def test_run_and_cache(self, db):
        rows, err = db.run("s9001", "SELECT COUNT(*) FROM 学生")
        assert err == "" and rows == [(6,)]
        assert db.get("s9001")[0] is db.get("s9001")[0]  # 连接缓存

    def test_unknown_sid(self, db):
        rows, err = db.run("s9999", "SELECT 1")
        assert rows is None and "无 schema 文件" in err

    def test_broken_schema(self, tmp_path):
        d = tmp_path / "c"
        d.mkdir()
        (d / "bad_x_y.sql").write_text(
            "-- >>> DDL\nCREATE TABLE 坏(;  -- 缺右括号\n-- >>> SEEDS\n", encoding="utf-8")
        db2 = SchemaDB(d)
        rows, err = db2.run("bad", "SELECT 1")
        assert rows is None and "建库失败" in err

    def test_sid_prefix_glob(self, tmp_path):
        d = tmp_path / "c"
        d.mkdir()
        (d / "s9099_a_b.sql").write_text(schema_sql("s9099"), encoding="utf-8")
        db2 = SchemaDB(d)
        rows, err = db2.run("s9099", "SELECT COUNT(*) FROM 学生")
        assert err == "" and rows == [(6,)]


# ---------- ORDER BY 全序验证 ----------


class TestOrderKeyUniqueness:
    def test_unique_key_passes(self, db):
        tree, _ = parse_single_select("SELECT 姓名, 学号 FROM 学生 ORDER BY 学号")
        rows, _ = db.run("s9001", tree.sql(dialect="sqlite"))
        assert vs.order_key_uniqueness(db, "s9001", tree, rows) == ""

    def test_tie_rejected(self, db):
        # 班级只有两个取值 → 平局 → EX 有序比对会误伤模型，门禁必须拒
        tree, _ = parse_single_select("SELECT 姓名, 班级 FROM 学生 ORDER BY 班级")
        rows, _ = db.run("s9001", tree.sql(dialect="sqlite"))
        assert "平局" in vs.order_key_uniqueness(db, "s9001", tree, rows)

    def test_unique_expression_passes(self, db):
        # 非输出列表达式走"克隆树追加 SELECT 列"路径
        tree, _ = parse_single_select("SELECT 姓名 FROM 学生 ORDER BY 学号 * 1")
        rows, _ = db.run("s9001", tree.sql(dialect="sqlite"))
        assert vs.order_key_uniqueness(db, "s9001", tree, rows) == ""

    def test_tie_expression_rejected(self, db):
        # 班级不在输出列 → 表达式路径；取值有重复 → 平局
        tree, _ = parse_single_select("SELECT 姓名 FROM 学生 ORDER BY 班级")
        rows, _ = db.run("s9001", tree.sql(dialect="sqlite"))
        assert "平局" in vs.order_key_uniqueness(db, "s9001", tree, rows)

    def test_output_column_alias_key(self, db):
        tree, _ = parse_single_select(
            "SELECT 学号 AS sid, 姓名 FROM 学生 ORDER BY sid")
        rows, _ = db.run("s9001", tree.sql(dialect="sqlite"))
        assert vs.order_key_uniqueness(db, "s9001", tree, rows) == ""

    def test_ordinal_key(self, db):
        tree, _ = parse_single_select("SELECT 学号, 姓名 FROM 学生 ORDER BY 1")
        rows, _ = db.run("s9001", tree.sql(dialect="sqlite"))
        assert vs.order_key_uniqueness(db, "s9001", tree, rows) == ""

    def test_ordinal_out_of_range(self, db):
        tree, _ = parse_single_select("SELECT 姓名 FROM 学生 ORDER BY 5")
        rows, _ = db.run("s9001", tree.sql(dialect="sqlite"))
        assert "超出输出列数" in vs.order_key_uniqueness(db, "s9001", tree, rows)

    def test_root_only_order_subquery_ignored(self, db):
        # 子查询里的 ORDER BY 不影响外层行序——不参与全序验证
        tree, _ = parse_single_select(
            "SELECT 姓名 FROM 学生 WHERE 学号 IN "
            "(SELECT 学号 FROM 选课 ORDER BY 分数)")
        assert tree.args.get("order") is None
        rows, _ = db.run("s9001", tree.sql(dialect="sqlite"))
        assert vs.order_key_uniqueness(db, "s9001", tree, rows) == ""

    def test_no_order_by_passes(self, db):
        tree, _ = parse_single_select("SELECT 姓名 FROM 学生")
        rows, _ = db.run("s9001", tree.sql(dialect="sqlite"))
        assert vs.order_key_uniqueness(db, "s9001", tree, rows) == ""

    def test_union_rejected(self, db):
        tree, _ = parse_single_select("SELECT 姓名 FROM 学生 UNION SELECT 班级名 FROM 班级表")
        rows, _ = db.run("s9001", tree.sql(dialect="sqlite"))
        assert "仅支持单 SELECT" in vs.order_key_uniqueness(db, "s9001", tree, rows)


# ---------- validate_record：字段 / 门禁 / repair 链 ----------


class TestValidateRecordFields:
    def test_happy_path_plain(self, db):
        out, err = validate_record(rec(), META, set(), db)
        assert err == "" and out is not None
        assert out["result_rows"] == 1 and out["ordered"] is False

    def test_missing_field(self, db):
        bad = rec()
        del bad["golden_sql"]
        _, err = validate_record(bad, META, set(), db)
        assert "缺字段" in err

    def test_duplicate_id(self, db):
        _, err = validate_record(rec(), META, {"q1"}, db)
        assert "id 重复" in err

    def test_empty_question(self, db):
        _, err = validate_record(rec(question="   "), META, set(), db)
        assert "question 为空" in err

    def test_empty_golden(self, db):
        _, err = validate_record(rec(golden_sql=""), META, set(), db)
        assert "golden_sql 为空" in err

    def test_repair_not_list(self, db):
        _, err = validate_record(rec(repair="oops"), META, set(), db)
        assert "repair 不是列表" in err

    def test_reasoning_present_but_empty(self, db):
        # v1.1 规范：reasoning 存在就必须非空（chain 消融臂的数据要求）
        _, err = validate_record(rec(reasoning="  "), META, set(), db)
        assert "reasoning" in err

    def test_unknown_schema(self, db):
        _, err = validate_record(rec(schema_id="s9999"), META, set(), db)
        assert "schema_id 未知" in err

    def test_naming_mismatch(self, db):
        _, err = validate_record(rec(naming="pinyin"), META, set(), db)
        assert "naming 与 metadata 不一致" in err

    def test_difficulty_not_int(self, db):
        _, err = validate_record(rec(difficulty="1"), META, set(), db)
        assert "difficulty 非法" in err

    def test_difficulty_out_of_range(self, db):
        _, err = validate_record(rec(difficulty=6), META, set(), db)
        assert "difficulty 非法" in err


class TestValidateRecordExecution:
    def test_golden_error_rejected(self, db):
        _, err = validate_record(rec(golden_sql="SELECT 缺失列 FROM 学生"), META, set(), db)
        assert "金标" in err

    def test_empty_result_rejected(self, db):
        _, err = validate_record(
            rec(golden_sql="SELECT 姓名 FROM 学生 WHERE 学号 = 999"), META, set(), db)
        assert "结果为空" in err

    def test_nondeterministic_golden_rejected(self, db):
        _, err = validate_record(rec(golden_sql="SELECT random()"), META, set(), db)
        assert "随机函数" in err

    def test_difficulty_mismatch_rejected(self, db):
        _, err = validate_record(rec(difficulty=3), META, set(), db)  # 单表无聚合
        assert "与 AST 特征不符" in err

    def test_order_tie_rejected_via_pipeline(self, db):
        # 端到端：ORDER BY 平局样本在 validate_record 里被全序验证拦下
        _, err = validate_record(
            rec(difficulty=1, golden_sql="SELECT 姓名, 班级 FROM 学生 ORDER BY 班级"),
            META, set(), db)
        assert "平局" in err

    def test_ordered_unique_golden_passes(self, db):
        r = rec(difficulty=1,
                golden_sql="SELECT 姓名, 学号 FROM 学生 ORDER BY 学号")
        out, err = validate_record(r, META, set(), db)
        assert err == "" and out["ordered"] is True


def repair_chain(wrong="SELECT 姓名 FROM 学生 WHERE 学号 = 2",
                 fb="错人了，查的是学号2的姓名，应查学号1",
                 repaired="SELECT 姓名 FROM 学生 WHERE 学号 = 1", n=1):
    return [{"wrong_sql": wrong, "user_feedback": fb, "repaired_sql": repaired}] * max(1, n) \
        if n == 1 else [{"wrong_sql": wrong, "user_feedback": fb, "repaired_sql": repaired}]


class TestValidateRecordRepair:
    def test_valid_single_step_chain(self, db):
        r = rec(repair=repair_chain())
        out, err = validate_record(r, META, set(), db)
        assert err == "" and out is not None

    def test_wrong_equals_golden_rejected(self, db):
        r = rec(repair=repair_chain(wrong="SELECT 姓名 FROM 学生 WHERE 学号 = 1"))
        _, err = validate_record(r, META, set(), db)
        assert "无反馈触发点" in err

    def test_wrong_unexecutable_rejected(self, db):
        # 用户必须"看到错结果"而不是报错——错 SQL 也要能执行
        r = rec(repair=repair_chain(wrong="SELECT 缺失列 FROM 学生"))
        _, err = validate_record(r, META, set(), db)
        assert "不可执行" in err and "错结果" in err

    def test_short_feedback_rejected(self, db):
        r = rec(repair=repair_chain(fb="不对"))
        _, err = validate_record(r, META, set(), db)
        assert "user_feedback 过短" in err

    def test_final_step_not_equal_golden_rejected(self, db):
        r = rec(repair=repair_chain(repaired="SELECT 姓名 FROM 学生 WHERE 学号 = 3"))
        _, err = validate_record(r, META, set(), db)
        assert "最终修复结果 ≠ 金标" in err

    def test_intermediate_step_equal_golden_rejected(self, db):
        # 链中间步就修对了 → 链应提前结束，多出来的是废话轮
        r = rec(repair=[
            {"wrong_sql": "SELECT 姓名 FROM 学生 WHERE 学号 = 2",
             "user_feedback": "错人了，应查学号1",
             "repaired_sql": "SELECT 姓名 FROM 学生 WHERE 学号 = 1"},
            {"wrong_sql": "SELECT 姓名 FROM 学生 WHERE 学号 = 3",
             "user_feedback": "又错了，应查学号1",
             "repaired_sql": "SELECT 姓名 FROM 学生 WHERE 学号 = 1"},
        ])
        _, err = validate_record(r, META, set(), db)
        assert "中间步已等于金标" in err

    def test_two_step_chain_valid(self, db):
        # 两步：第一步修一半（仍≠金标），第二步修到位
        r = rec(repair=[
            {"wrong_sql": "SELECT 姓名 FROM 学生 WHERE 学号 = 2",
             "user_feedback": "错人了，应查学号1",
             "repaired_sql": "SELECT 姓名 FROM 学生 WHERE 学号 = 3"},  # 仍≠金标
            {"wrong_sql": "SELECT 姓名 FROM 学生 WHERE 学号 = 3",
             "user_feedback": "还是错，应查学号1",
             "repaired_sql": "SELECT 姓名 FROM 学生 WHERE 学号 = 1"},  # ≡金标
        ])
        out, err = validate_record(r, META, set(), db)
        assert err == ""

    def test_repair_missing_key_rejected(self, db):
        entry = {"wrong_sql": "SELECT 1", "user_feedback": "反馈反馈反馈"}
        r = rec(repair=[entry])
        _, err = validate_record(r, META, set(), db)
        assert "缺 repaired_sql" in err

    def test_repair_element_not_dict(self, db):
        _, err = validate_record(rec(repair=["字符串"]), META, set(), db)
        assert "repair 元素不是对象" in err


# ---------- 门禁一：validate_schemas ----------


GOOD_META = {"schema_id": "s9001", "domain": "教务", "naming": "cn", "comments": "yes",
             "n_tables": 3, "tables": ["学生", "班级表", "选课"]}


def write_corpus(tmp_path, text, name="s9001_jiaowu_cn.sql"):
    p = tmp_path / name
    p.write_text(text, encoding="utf-8")
    return p


class TestExtractDdl:
    def test_with_markers(self):
        text = "头注释\n-- >>> DDL\nCREATE TABLE t(x);\n-- >>> SEEDS\nINSERT INTO t VALUES(1);\n"
        assert vsc.extract_ddl(text) == "CREATE TABLE t(x);"

    def test_without_markers_full_text(self):
        text = "CREATE TABLE t(x);\n"
        assert vsc.extract_ddl(text) == text.strip()


class TestValidateSchema:
    def test_good(self, tmp_path):
        p = write_corpus(tmp_path, schema_sql())
        ok, detail = vsc.validate_schema(p, GOOD_META)
        assert ok, detail
        assert "3 表" in detail

    def test_missing_markers(self, tmp_path):
        p = write_corpus(tmp_path, "CREATE TABLE t(x);")
        ok, err = vsc.validate_schema(p, GOOD_META)
        assert not ok and "分隔标记" in err

    def test_markers_in_wrong_order(self, tmp_path):
        # SEEDS 在前、DDL 段里又出现 SEEDS → 标记顺序错误
        text = "-- >>> SEEDS\nINSERT INTO x;\n-- >>> DDL\n-- >>> SEEDS\n"
        p = write_corpus(tmp_path, text)
        ok, err = vsc.validate_schema(p, GOOD_META)
        assert not ok and "标记顺序错误" in err

    def test_too_few_tables(self, tmp_path):
        text = schema_sql().replace(
            "CREATE TABLE 选课(", "CREATE TABLE 选课_X(")  # 仍 3 表——改用删表法
        # 手工做一个 2 表版本
        text = "-- >>> DDL\nCREATE TABLE a(x INTEGER);\nCREATE TABLE b(y INTEGER);\n" \
               "-- >>> SEEDS\n" + "".join(f"INSERT INTO a VALUES ({i});\n" for i in range(5)) \
               + "".join(f"INSERT INTO b VALUES ({i});\n" for i in range(5))
        p = write_corpus(tmp_path, text)
        ok, err = vsc.validate_schema(p, GOOD_META)
        assert not ok and "表数" in err

    def test_too_few_rows(self, tmp_path):
        text = schema_sql().replace(
            "INSERT INTO 选课 VALUES (6, 5, '物理', 60.0);\n", "")  # 选课剩 5 行仍达标
        # 删到 4 行
        for old in ("INSERT INTO 选课 VALUES (5, 4, '数学', 92.0);\n",
                    "INSERT INTO 选课 VALUES (6, 5, '物理', 60.0);\n"):
            text = text.replace(old, "")
        p = write_corpus(tmp_path, text)
        ok, err = vsc.validate_schema(p, GOOD_META)
        assert not ok and "种子行数" in err

    def test_fk_orphan_rejected(self, tmp_path):
        # 孤儿行：选课引用了不存在的学号
        text = schema_sql() + "INSERT INTO 选课 VALUES (7, 999, '化学', 70.0);\n"
        p = write_corpus(tmp_path, text)
        ok, err = vsc.validate_schema(p, GOOD_META)
        assert not ok and "孤儿行" in err

    def test_meta_missing(self, tmp_path):
        p = write_corpus(tmp_path, schema_sql())
        ok, err = vsc.validate_schema(p, None)
        assert not ok and "metadata 缺失" in err

    def test_meta_sid_mismatch(self, tmp_path):
        p = write_corpus(tmp_path, schema_sql())
        ok, err = vsc.validate_schema(p, {**GOOD_META, "schema_id": "s9002"})
        assert not ok and "不一致" in err

    @pytest.mark.parametrize("field,value", [
        ("domain", "游戏"), ("naming", "klingon"), ("comments", "maybe")])
    def test_meta_enum_violations(self, tmp_path, field, value):
        p = write_corpus(tmp_path, schema_sql())
        ok, err = vsc.validate_schema(p, {**GOOD_META, field: value})
        assert not ok and "非法" in err

    def test_meta_n_tables_mismatch(self, tmp_path):
        p = write_corpus(tmp_path, schema_sql())
        ok, err = vsc.validate_schema(p, {**GOOD_META, "n_tables": 5})
        assert not ok and "n_tables" in err

    def test_meta_tables_list_mismatch(self, tmp_path):
        p = write_corpus(tmp_path, schema_sql())
        ok, err = vsc.validate_schema(p, {**GOOD_META, "tables": ["学生", "班级表", "别的"]})
        assert not ok and "与实际不符" in err


class TestLoadMetadata:
    def test_merge_and_precedence(self, tmp_path, monkeypatch):
        monkeypatch.setattr(vsc, "META_OUT", tmp_path / "metadata.jsonl")
        monkeypatch.setattr(vsc, "RAW_META_DIR", tmp_path / "raw")
        (tmp_path / "raw").mkdir()
        (tmp_path / "metadata.jsonl").write_text(
            json.dumps({"schema_id": "s1", "naming": "cn"}) + "\n", encoding="utf-8")
        (tmp_path / "raw" / "meta_chunk_1.jsonl").write_text(
            json.dumps({"schema_id": "s2", "naming": "en"}) + "\n", encoding="utf-8")
        meta = vsc.load_metadata()
        assert set(meta) == {"s1", "s2"}

    def test_duplicate_sid_last_wins_with_warning(self, tmp_path, monkeypatch, capsys):
        monkeypatch.setattr(vsc, "META_OUT", tmp_path / "metadata.jsonl")
        monkeypatch.setattr(vsc, "RAW_META_DIR", tmp_path / "raw")
        (tmp_path / "raw").mkdir()
        (tmp_path / "metadata.jsonl").write_text(
            json.dumps({"schema_id": "s1", "v": 1}) + "\n", encoding="utf-8")
        (tmp_path / "raw" / "meta_chunk_1.jsonl").write_text(
            json.dumps({"schema_id": "s1", "v": 2}) + "\n", encoding="utf-8")
        meta = vsc.load_metadata()
        assert meta["s1"]["v"] == 2
        assert "重复" in capsys.readouterr().out

    def test_malformed_line_skipped(self, tmp_path, monkeypatch):
        monkeypatch.setattr(vsc, "META_OUT", tmp_path / "metadata.jsonl")
        monkeypatch.setattr(vsc, "RAW_META_DIR", tmp_path / "raw")
        (tmp_path / "raw").mkdir()
        (tmp_path / "metadata.jsonl").write_text("not json\n" + json.dumps({"schema_id": "s1"}) + "\n",
                                                 encoding="utf-8")
        assert set(vsc.load_metadata()) == {"s1"}


class TestValidateSchemasMain:
    def test_main_writes_meta_and_exit_code(self, tmp_path, monkeypatch):
        scan = tmp_path / "corpus"
        scan.mkdir()
        (scan / "s9001_jiaowu_cn.sql").write_text(schema_sql(), encoding="utf-8")
        (scan / "s9002_dianzi_en.sql").write_text(
            schema_sql("s9002").replace("-- >>> DDL", "-- 缺标记"), encoding="utf-8")
        raw = tmp_path / "raw"
        raw.mkdir()
        (raw / "meta_chunk_1.jsonl").write_text(json.dumps(GOOD_META) + "\n", encoding="utf-8")
        monkeypatch.setattr(vsc, "CORPUS", scan)
        monkeypatch.setattr(vsc, "META_OUT", tmp_path / "metadata.jsonl")
        monkeypatch.setattr(vsc, "RAW_META_DIR", raw)
        monkeypatch.setattr(vsc, "REJECT_DIR", tmp_path / "rejected")
        monkeypatch.setattr(sys, "argv", ["validate_schemas.py",
                                          "--meta-out", str(tmp_path / "metadata.jsonl"),
                                          "--scan-dir", str(scan)])
        rc = vsc.main()
        assert rc == 1  # 有失败 → 非 0
        meta = (tmp_path / "metadata.jsonl").read_text(encoding="utf-8")
        assert "s9001" in meta and "s9002" not in meta  # 只写通过的

    def test_quarantine_moves_failures(self, tmp_path, monkeypatch):
        scan = tmp_path / "corpus"
        scan.mkdir()
        (scan / "s9001_jiaowu_cn.sql").write_text(schema_sql(), encoding="utf-8")
        (scan / "s9002_bad_en.sql").write_text("没有标记", encoding="utf-8")
        raw = tmp_path / "raw"
        raw.mkdir()
        (raw / "meta_chunk_1.jsonl").write_text(json.dumps(GOOD_META) + "\n", encoding="utf-8")
        reject = tmp_path / "rejected"
        monkeypatch.setattr(vsc, "CORPUS", scan)
        monkeypatch.setattr(vsc, "META_OUT", tmp_path / "metadata.jsonl")
        monkeypatch.setattr(vsc, "RAW_META_DIR", raw)
        monkeypatch.setattr(vsc, "REJECT_DIR", reject)
        monkeypatch.setattr(sys, "argv", ["validate_schemas.py", "--quarantine",
                                          "--meta-out", str(tmp_path / "metadata.jsonl"),
                                          "--scan-dir", str(scan)])
        vsc.main()
        assert not (scan / "s9002_bad_en.sql").exists()
        assert (reject / "s9002_bad_en.sql").exists()
        assert (scan / "s9001_jiaowu_cn.sql").exists()  # 通过的不动
