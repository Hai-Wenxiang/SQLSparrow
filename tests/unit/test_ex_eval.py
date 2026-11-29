"""EX 口径契约测试（data/factory/ex_eval.py）。

这是判卷与评测共用的最关键契约：judge 互审、val238 评分、GRPO 奖励
三处都吃这里的比对结论——口径漂移一处，三处同时失真。测试逐条钉住：
  - 无 ORDER BY → 无序多重集合（重复行数敏感）
  - 有 ORDER BY → 有序序列
  - float 统一 4 位小数（聚合浮点误差不扣分）、-0.0 归一
  - 类型不宽容：'1' ≠ 1、None ≠ ''（对齐 Spider/BIRD 严格值比对）
"""
from __future__ import annotations

import ex_eval


# ---------- normalize_value / normalize_rows ----------


class TestNormalizeValue:
    def test_float_rounds_to_4(self):
        assert ex_eval.normalize_value(0.30000000004) == 0.3

    def test_float_negative_zero_normalized(self):
        v = ex_eval.normalize_value(-0.0)
        assert v == 0.0
        assert str(v).startswith("0")  # 不留 "-0.0" 字面

    def test_float_negative_rounding(self):
        assert ex_eval.normalize_value(-1.23456) == -1.2346

    def test_int_untouched(self):
        assert ex_eval.normalize_value(7) == 7
        assert isinstance(ex_eval.normalize_value(7), int)

    def test_str_untouched(self):
        assert ex_eval.normalize_value("张三") == "张三"

    def test_none_untouched(self):
        assert ex_eval.normalize_value(None) is None

    def test_bytes_passthrough(self):
        assert ex_eval.normalize_value(b"abc") == b"abc"


class TestNormalizeRows:
    def test_row_of_mixed_types(self):
        rows = [("张三", 18.000000001, None)]
        assert ex_eval.normalize_rows(rows) == [("张三", 18.0, None)]

    def test_list_rows_coerced_to_tuples(self):
        # sqlite3 返回 tuple，但手工构造常用 list——归一化必须抹平差异
        assert ex_eval.normalize_rows([[1, "a"], [2, "b"]]) == [(1, "a"), (2, "b")]

    def test_empty(self):
        assert ex_eval.normalize_rows([]) == []


# ---------- result_sets_equal（EX 口径核心） ----------


class TestResultSetsEqualUnordered:
    def test_identical(self):
        assert ex_eval.result_sets_equal([("a", 1)], [("a", 1)], ordered=False)

    def test_row_order_ignored(self):
        pred = [(2, "b"), (1, "a")]
        golden = [(1, "a"), (2, "b")]
        assert ex_eval.result_sets_equal(pred, golden, ordered=False)

    def test_duplicate_count_matters(self):
        # 多重集合语义：重复行数不同不算过（防 DISTINCT 混淆）
        pred = [(1,), (1,), (2,)]
        golden = [(1,), (2,), (2,)]
        assert not ex_eval.result_sets_equal(pred, golden, ordered=False)

    def test_subset_not_equal(self):
        assert not ex_eval.result_sets_equal([(1,)], [(1,), (2,)], ordered=False)

    def test_superset_not_equal(self):
        assert not ex_eval.result_sets_equal([(1,), (2,)], [(1,)], ordered=False)

    def test_empty_vs_empty(self):
        assert ex_eval.result_sets_equal([], [], ordered=False)

    def test_empty_vs_nonempty(self):
        assert not ex_eval.result_sets_equal([], [(1,)], ordered=False)

    def test_float_aggregate_error_tolerated(self):
        # AVG 两条路径的浮点尾差必须被 4 位小数归一吃掉
        pred = [(0.30000000000000004,)]
        golden = [(0.3,)]
        assert ex_eval.result_sets_equal(pred, golden, ordered=False)

    def test_none_value_equal(self):
        assert ex_eval.result_sets_equal([(None,)], [(None,)], ordered=False)

    def test_none_vs_empty_string_not_equal(self):
        assert not ex_eval.result_sets_equal([(None,)], [("",)], ordered=False)

    def test_int_vs_str_not_equal(self):
        # 类型不宽容：SQLite 动态类型下 '1' 与 1 结果集不同
        assert not ex_eval.result_sets_equal([(1,)], [("1",)], ordered=False)

    def test_int_vs_float_with_fraction_not_equal(self):
        assert not ex_eval.result_sets_equal([(1,)], [(1.5,)], ordered=False)

    def test_int_vs_float_integral_equal(self):
        # round(1.0,4)+0.0 == 1 → int 1 与 float 1.0 视为同值
        assert ex_eval.result_sets_equal([(1,)], [(1.0,)], ordered=False)

    def test_chinese_values(self):
        pred = [("张三",), ("李四",)]
        golden = [("李四",), ("张三",)]
        assert ex_eval.result_sets_equal(pred, golden, ordered=False)

    def test_column_order_matters_within_row(self):
        # 行内列序是结果集结构的一部分，不因无序比对而放松
        assert not ex_eval.result_sets_equal([("a", 1)], [(1, "a")], ordered=False)


class TestResultSetsEqualOrdered:
    def test_same_order(self):
        assert ex_eval.result_sets_equal([(1,), (2,), (3,)], [(1,), (2,), (3,)], ordered=True)

    def test_reordered_fails(self):
        assert not ex_eval.result_sets_equal([(2,), (1,)], [(1,), (2,)], ordered=True)

    def test_duplicates_same_order(self):
        assert ex_eval.result_sets_equal([(1,), (1,), (2,)], [(1,), (1,), (2,)], ordered=True)

    def test_float_tolerance_still_applies(self):
        assert ex_eval.result_sets_equal([(0.30000000004,), (1,)], [(0.3,), (1,)], ordered=True)

    def test_empty_both(self):
        assert ex_eval.result_sets_equal([], [], ordered=True)

    def test_column_count_mismatch(self):
        assert not ex_eval.result_sets_equal([(1, 2)], [(1,)], ordered=True)


class TestResultsIdentical:
    def test_strict_sequence_even_unsorted_semantics(self):
        # repair 链专用：wrong_sql 必须与金标结果不同才有反馈故事——
        # 这里是有序比对，与 ordered 参数无关
        assert ex_eval.results_identical([(1,), (2,)], [(1,), (2,)])
        assert not ex_eval.results_identical([(2,), (1,)], [(1,), (2,)])

    def test_float_normalized(self):
        assert ex_eval.results_identical([(0.300000000004,)], [(0.3,)])


# ---------- normalize_sql / normalize_question（去重用） ----------


class TestNormalizeSql:
    def test_lowercase_and_whitespace(self):
        assert ex_eval.normalize_sql("SELECT   id\n\tFROM  t") == "select id from t"

    def test_trailing_semicolon(self):
        assert ex_eval.normalize_sql("SELECT 1;") == "select 1"

    def test_identifier_quotes_stripped(self):
        # 双引号 / 反引号 / 方括号三种标识符引号
        assert ex_eval.normalize_sql('SELECT "name" FROM `学生`') == "select name from 学生"
        assert ex_eval.normalize_sql("SELECT [name] FROM t") == "select name from t"

    def test_string_literal_quotes_kept(self):
        # 字符串字面量的单引号必须保留，否则值语义被破坏
        assert ex_eval.normalize_sql("SELECT * FROM t WHERE 名 = '张三'") == \
            "select * from t where 名 = '张三'"

    def test_inner_semicolon_not_stripped(self):
        # rstrip(";") 只去结尾——中间分号（多语句）原样保留
        assert ex_eval.normalize_sql("SELECT 1; SELECT 2;") == "select 1; select 2"

    def test_newlines_collapsed(self):
        assert ex_eval.normalize_sql("SELECT a,\n       b\nFROM t") == "select a, b from t"

    def test_equivalent_forms_dedupe_to_same(self):
        a = "SELECT  `name` FROM `xuesheng`;"
        b = "select name from xuesheng"
        assert ex_eval.normalize_sql(a) == ex_eval.normalize_sql(b)

    def test_comments_not_stripped(self):
        # 现状钉死：归一化不剥 SQL 注释——同义但注释不同的两条 SQL 不会被去重
        # （保守方向：宁可少去重也不误合并）。要放开先改 normalize_sql 并跑全量回归。
        a = "SELECT 1 -- 查一个"
        b = "SELECT 1"
        assert ex_eval.normalize_sql(a) != ex_eval.normalize_sql(b)

    def test_trailing_whitespace_inside_parens_normalized(self):
        assert ex_eval.normalize_sql("SELECT ( 1 + 2 )") == "select ( 1 + 2 )"  # 空白压单不消除


class TestNormalizeQuestion:
    def test_lowercase_and_all_whitespace_removed(self):
        # 注意：实现是删除全部空白（不是压单空格）——中文场景去重口径
        assert ex_eval.normalize_question("  查询 所有  学生的 姓名 ") == "查询所有学生的姓名"

    def test_case_folded(self):
        assert ex_eval.normalize_question("Count The Orders") == "counttheorders"

    def test_punctuation_kept(self):
        # 文档写"去标点差异"但实现只压空白——钉住现状，若将来改口径先动这里
        assert ex_eval.normalize_question("多少个学生?") == "多少个学生?"
        assert ex_eval.normalize_question("多少个学生！") != ex_eval.normalize_question("多少个学生？")

    def test_identical_meaning_dedupe(self):
        # 句读差异不在归一化范围（见上）：去重口径只认空白与大小写
        a = "查询每个班级的人数"
        b = "查询   每个   班级的人数"
        assert ex_eval.normalize_question(a) == ex_eval.normalize_question(b)
