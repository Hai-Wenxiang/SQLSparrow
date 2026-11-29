"""执行核心契约测试（eval/exec_db.py）。

评测 runner 与 GRPO 奖励共用这一层，红线全在：
  - extract_sql：think 块 / 围栏 / 未闭合 think 的兜底方向
  - _is_read_query：非 SELECT/WITH/括号前缀拒绝，前导注释放行
  - ExecDB：corpus 装载校验、query_only 防写、progress handler 超时、
    多语句拒绝、中文/拼音 schema 端到端
"""
from __future__ import annotations

import pytest

import exec_db
from exec_db import ExecDB, extract_sql, load_corpus_map


# ---------- 夹具：迷你教务库（中文列名）+ 拼音库 ----------

CORPUS_CN = """-- >>> DDL
CREATE TABLE 学生(
  学号 INTEGER PRIMARY KEY,
  姓名 TEXT NOT NULL,
  年龄 INTEGER,
  班级 TEXT
);
CREATE TABLE 成绩(
  学号 INTEGER,
  课程 TEXT,
  分数 REAL
);
-- >>> SEEDS
INSERT INTO 学生 VALUES (1, '张三', 18, '一班');
INSERT INTO 学生 VALUES (2, '李四', 19, '一班');
INSERT INTO 学生 VALUES (3, '王五', NULL, '二班');
INSERT INTO 成绩 VALUES (1, '数学', 90.0);
INSERT INTO 成绩 VALUES (1, '英语', 85.5);
INSERT INTO 成绩 VALUES (2, '数学', 78.0);
"""

CORPUS_PINYIN = """-- >>> DDL
CREATE TABLE xuesheng(
  xuehao INTEGER PRIMARY KEY,
  xingming TEXT
);
-- >>> SEEDS
INSERT INTO xuesheng VALUES (1, 'Zhang San');
INSERT INTO xuesheng VALUES (2, 'Li Si');
"""


@pytest.fixture()
def corpus_dir(tmp_path):
    d = tmp_path / "corpus"
    d.mkdir()
    (d / "s9001_jiaowu_english.sql").write_text(CORPUS_CN, encoding="utf-8")
    (d / "s9002_jiaowu_pinyin.sql").write_text(CORPUS_PINYIN, encoding="utf-8")
    return d


@pytest.fixture()
def db(corpus_dir):
    return ExecDB(str(corpus_dir), timeout_s=5.0)


# ---------- load_corpus_map ----------


class TestLoadCorpusMap:
    def test_basic(self, corpus_dir):
        m = load_corpus_map(str(corpus_dir))
        assert set(m) == {"s9001", "s9002"}
        assert "CREATE TABLE 学生" in m["s9001"]["ddl"]
        assert "INSERT INTO 学生" not in m["s9001"]["ddl"]  # DDL 段不含种子
        assert "INSERT INTO 学生" in m["s9001"]["full"]  # full 含种子

    def test_sid_from_stem_first_segment(self, tmp_path):
        d = tmp_path / "c"
        d.mkdir()
        (d / "abc123_dianzi_mixed.sql").write_text(
            "-- >>> DDL\nCREATE TABLE t(x);\n-- >>> SEEDS\n", encoding="utf-8")
        m = load_corpus_map(str(d))
        assert list(m) == ["abc123"]

    def test_missing_marker_raises(self, tmp_path):
        d = tmp_path / "c"
        d.mkdir()
        (d / "x_a_b.sql").write_text("CREATE TABLE t(x);", encoding="utf-8")
        with pytest.raises(ValueError, match="标记"):
            load_corpus_map(str(d))

    def test_empty_ddl_raises(self, tmp_path):
        d = tmp_path / "c"
        d.mkdir()
        (d / "x_a_b.sql").write_text("-- >>> DDL\n-- >>> SEEDS\n", encoding="utf-8")
        with pytest.raises(ValueError, match="DDL 段为空"):
            load_corpus_map(str(d))

    def test_duplicate_sid_raises(self, tmp_path):
        d = tmp_path / "c"
        d.mkdir()
        body = "-- >>> DDL\nCREATE TABLE t(x);\n-- >>> SEEDS\n"
        (d / "s1_a_b.sql").write_text(body, encoding="utf-8")
        (d / "s1_c_d.sql").write_text(body, encoding="utf-8")
        with pytest.raises(ValueError, match="schema_id 重复"):
            load_corpus_map(str(d))

    def test_non_sql_files_ignored(self, corpus_dir):
        (corpus_dir / "readme.md").write_text("x", encoding="utf-8")
        assert set(load_corpus_map(str(corpus_dir))) == {"s9001", "s9002"}


# ---------- extract_sql ----------


class TestExtractSql:
    def test_plain(self):
        assert extract_sql("SELECT 1") == "SELECT 1"

    def test_whitespace_stripped(self):
        assert extract_sql("  \n SELECT 1 \n ") == "SELECT 1"

    def test_closed_think_removed(self):
        assert extract_sql("<think>让我想想</think>SELECT 1") == "SELECT 1"

    def test_multiple_think_blocks_takes_after_last_close(self):
        # 契约："已闭合 → 取最后一个闭合标签之后"——块间文字一并丢弃
        t = "<think>a</think>前言<think>b</think>SELECT 1"
        assert extract_sql(t) == "SELECT 1"

    def test_unclosed_think_drops_everything_after_open(self):
        # 答案困在未闭合块内 = 无答案，宁枉勿纵（防把思考内容当 SQL 判分）
        assert extract_sql("<think>思考中... SELECT 1") == ""
        assert extract_sql("好的<think>SELECT 1") == "好的"

    def test_think_close_without_open_takes_after_last(self):
        assert extract_sql("残块</think>SELECT 1") == "SELECT 1"

    def test_sql_fence_extracted(self):
        assert extract_sql("```sql\nSELECT 1\n```") == "SELECT 1"

    def test_bare_fence_extracted(self):
        assert extract_sql("```\nSELECT 1\n```") == "SELECT 1"

    def test_chatter_around_fence(self):
        t = "好的，查询如下：\n```sql\nSELECT 1\n```\n希望有帮助。"
        assert extract_sql(t) == "SELECT 1"

    def test_multiple_fences_takes_last(self):
        t = "```sql\nSELECT 0\n```\n不对，改一下：\n```sql\nSELECT 1\n```"
        assert extract_sql(t) == "SELECT 1"

    def test_think_containing_fence(self):
        # 围栏出现在 think 块内、答案在块外——先剥块再取围栏
        t = "<think>示例：```sql\nSELECT 0\n```</think>```sql\nSELECT 1\n```"
        assert extract_sql(t) == "SELECT 1"

    def test_think_block_case_sensitive_tags(self):
        # <Think> 不是 think 标签（大小写敏感）——原样保留
        assert "<Think>" in extract_sql("<Think>x</Think>SELECT 1")

    def test_empty_string(self):
        assert extract_sql("") == ""

    def test_crlf_line_endings(self):
        # Windows 服务器/客户端链路可能带回车：围栏与 think 标签跨 \r\n 也要正常剥
        t = "<think>想一想</think>\r\n好的：\r\n```sql\r\nSELECT 1\r\n```\r\n"
        assert extract_sql(t) == "SELECT 1"

    def test_crlf_plain_sql(self):
        assert extract_sql("SELECT a,\r\n b\r\nFROM t") == "SELECT a,\r\n b\r\nFROM t"

    def test_bom_prefix(self):
        # UTF-8 BOM 开头（某些 HTTP 客户端/文件中转产物）不得破坏提取
        assert extract_sql("\ufeffSELECT 1") == "\ufeffSELECT 1"  # BOM 保留在 SQL 里，
        # 但必须还能执行——由 _is_read_query 前导空白规则放行（BOM 非 \s？→钉现状）

    def test_nested_fence_inner_wins(self):
        # 围栏里再嵌围栏：最后一个围栏块整体取（朴素但确定的契约）
        t = "```sql\nSELECT ```inner``` 1\n```"
        assert extract_sql(t).startswith("SELECT")

    def test_sql_fence_language_tag_forms(self):
        # 现状钉死：围栏语言标记只认 sql/SQL 两种精确形态；混合大小写（Sql，
        # 模型实际不发）不识别 → 整段返回由比对兜底。若要放开先改 _FENCE_RE。
        assert extract_sql("```sql\nSELECT 1\n```") == "SELECT 1"
        assert extract_sql("```SQL\nSELECT 1\n```") == "SELECT 1"
        assert extract_sql("```Sql\nSELECT 1\n```") == "```Sql\nSELECT 1\n```"

    def test_think_only_output_is_empty(self):
        assert extract_sql("<think>只有思考没有答案</think>") == ""

    def test_long_chatter_no_fence_returns_all(self):
        # 无围栏无 think：整段当 SQL（由执行层/比对兜底判错）
        t = "这是一段很长的解释文字，没有任何 SQL"
        assert extract_sql(t) == t

    def test_whitespace_only_fence(self):
        assert extract_sql("```sql\n   \n```") == ""

    def test_fence_sql_content_not_stripped_inner(self):
        # 围栏内多行 SQL 保留内部换行
        assert extract_sql("```sql\nSELECT a,\n b\nFROM t\n```") == "SELECT a,\n b\nFROM t"


# ---------- _is_read_query（经 ExecDB.run 黑盒测） ----------


class TestReadQueryGate:
    def test_select_passes(self, db):
        rows, err = db.run("s9001", "SELECT 姓名 FROM 学生 WHERE 学号 = 1")
        assert err == "" and rows == [("张三",)]

    def test_with_passes(self, db):
        sql = "WITH 一班 AS (SELECT 姓名 FROM 学生 WHERE 班级 = '一班') SELECT 姓名 FROM 一班"
        rows, err = db.run("s9001", sql)
        assert err == "" and sorted(rows) == [("张三",), ("李四",)]

    def test_paren_wrapped_gate_passes_but_sqlite_rejects(self, db):
        # 现状钉死：门禁放行 "(" 前缀，但 SQLite 顶层不接受括号包裹 SELECT
        # ——括号分支实际执行必失败（0 分），无害；若哪天换执行后端，先改这里
        rows, err = db.run("s9001", "(SELECT 姓名 FROM 学生 WHERE 学号 = 2)")
        assert rows is None and "执行失败" in err

    def test_leading_comments_pass(self, db):
        sql = "-- 查询一班学生\n-- 第二行注释\nSELECT 姓名 FROM 学生 WHERE 学号 = 1"
        rows, err = db.run("s9001", sql)
        assert err == "" and rows == [("张三",)]

    def test_leading_whitespace_before_comment(self, db):
        sql = "\n  -- 注释\nSELECT 1"
        rows, err = db.run("s9001", sql)
        assert err == "" and rows == [(1,)]

    def test_write_rejected(self, db):
        for sql in ("INSERT INTO 学生 VALUES (9, '赵六', 20, '三班')",
                    "UPDATE 学生 SET 年龄 = 0",
                    "DELETE FROM 学生",
                    "DROP TABLE 学生",
                    "ALTER TABLE 学生 ADD COLUMN x INT",
                    "CREATE TABLE hack(x)",
                    "PRAGMA journal_mode=WAL",
                    "ATTACH DATABASE 'x.db' AS x",
                    "VACUUM"):
            rows, err = db.run("s9001", sql)
            assert rows is None and "拒绝" in err, sql

    def test_reject_is_case_insensitive_prefix(self, db):
        rows, err = db.run("s9001", "sElEcT 1")
        assert err == "" and rows == [(1,)]  # 前缀判断不区分大小写

    def test_empty_rejected(self, db):
        rows, err = db.run("s9001", "   ")
        assert rows is None and err

    def test_comment_only_rejected(self, db):
        rows, err = db.run("s9001", "-- 只有注释")
        assert rows is None and err


# ---------- ExecDB：装载 / 执行 / 防护 ----------


class TestExecDB:
    def test_unknown_schema(self, db):
        rows, err = db.run("s9999", "SELECT 1")
        assert rows is None and "corpus 无 schema" in err

    def test_broken_schema_reports_build_failure(self, tmp_path):
        d = tmp_path / "c"
        d.mkdir()
        (d / "bad_a_b.sql").write_text(
            "-- >>> DDL\nCREATE TABLE 坏表(缺失右括号;\n-- >>> SEEDS\n", encoding="utf-8")
        db = ExecDB(str(d))
        rows, err = db.run("bad", "SELECT 1")
        assert rows is None and "建库失败" in err

    def test_multistatement_rejected_by_sqlite(self, db):
        rows, err = db.run("s9001", "SELECT 1; DROP TABLE 学生")
        assert rows is None and "执行失败" in err

    def test_query_only_blocks_write_via_select_path(self, db):
        # 括号包裹 / CTE 写法绕不过 query_only——即便前缀判断放行，库也只读
        sql = "WITH s AS (SELECT 1) INSERT INTO 学生 SELECT * FROM s"
        rows, err = db.run("s9001", sql)
        assert rows is None and err  # 语法错误或拒绝，总之不成功
        # 且库未被破坏：查询照常
        rows2, err2 = db.run("s9001", "SELECT COUNT(*) FROM 学生")
        assert rows2 == [(3,)] and err2 == ""

    def test_syntax_error_reported(self, db):
        rows, err = db.run("s9001", "SELECT 不存在的列 FROM 学生")
        assert rows is None and "执行失败" in err

    def test_missing_table_reported(self, db):
        rows, err = db.run("s9001", "SELECT * FROM 缺失表")
        assert rows is None and "执行失败" in err

    def test_connection_cached_across_runs(self, db):
        db.run("s9001", "SELECT 1")
        conn1 = db._cache["s9001"]
        db.run("s9001", "SELECT 2")
        assert db._cache["s9001"] is conn1

    def test_chinese_data_roundtrip(self, db):
        rows, err = db.run("s9001", "SELECT 班级, COUNT(*) FROM 学生 GROUP BY 班级 ORDER BY 班级")
        assert err == ""
        assert rows == [("一班", 2), ("二班", 1)]  # NULL 班级行不计入 COUNT(*)

    def test_null_column_roundtrip(self, db):
        rows, err = db.run("s9001", "SELECT 年龄 FROM 学生 WHERE 学号 = 3")
        assert err == "" and rows == [(None,)]

    def test_pinyin_schema(self, db):
        rows, err = db.run("s9002", "SELECT xingming FROM xuesheng WHERE xuehao = 1")
        assert err == "" and rows == [("Zhang San",)]

    def test_float_aggregate(self, db):
        rows, err = db.run("s9001", "SELECT AVG(分数) FROM 成绩")
        assert err == ""
        assert ExecDB.ex_equal(rows, [(84.5,)], ordered=False)

    def test_ex_equal_forwarding(self, db):
        assert db.ex_equal([(1,)], [(1,)], ordered=False)
        assert not db.ex_equal([(2,)], [(1,)], ordered=False)
        assert not db.ex_equal([(2,), (1,)], [(1,), (2,)], ordered=True)

    def test_timeout_interrupts_runaway_query(self, tmp_path):
        d = tmp_path / "c"
        d.mkdir()
        (d / "t_a_b.sql").write_text(
            "-- >>> DDL\nCREATE TABLE t(x INTEGER);\n-- >>> SEEDS\nINSERT INTO t VALUES (1);\n",
            encoding="utf-8")
        db = ExecDB(str(d), timeout_s=0.05)
        sql = ("WITH RECURSIVE c(x) AS (SELECT 1 UNION ALL SELECT x+1 FROM c) "
               "SELECT sum(x) FROM c")
        rows, err = db.run("t", sql)
        assert rows is None and "执行失败" in err  # interrupted 落在 sqlite3.Error 分支

    def test_timeout_per_call_override(self, db):
        sql = ("WITH RECURSIVE c(x) AS (SELECT 1 UNION ALL SELECT x+1 FROM c) "
               "SELECT sum(x) FROM c")
        rows, err = db.run("s9001", sql, timeout_s=0.05)
        assert rows is None and "执行失败" in err

    def test_timeout_reset_for_next_call(self, db):
        # 超时中断后 progress handler 必须被清掉，后续查询不受影响
        sql_slow = ("WITH RECURSIVE c(x) AS (SELECT 1 UNION ALL SELECT x+1 FROM c) "
                    "SELECT sum(x) FROM c")
        db.run("s9001", sql_slow, timeout_s=0.05)
        rows, err = db.run("s9001", "SELECT COUNT(*) FROM 学生")
        assert err == "" and rows == [(3,)]
