"""演示界面与 bench 组装契约测试（deploy/app.py + data/factory/assemble_bench.py）。

app.py：mock 模式全链路（不调模型）、SQL 执行只读保护、DDL 切分容错。
assemble_bench：与训练版 assemble 同规矩但全量进 bench（不切 train/val），
judge 文件名带 bench 前缀隔离。
"""
from __future__ import annotations

import json
import sys
import urllib.request
from pathlib import Path

import pytest

gradio = pytest.importorskip("gradio")

import app  # noqa: E402  deploy/app.py（conftest 已挂 deploy/ 进 path）
import assemble_bench  # noqa: E402


# ---------- app.py ----------


DEMO = """-- >>> DDL
CREATE TABLE 商品(商品_id INTEGER PRIMARY KEY, 商品名称 TEXT, 售价 REAL, 库存 INTEGER, 类别 TEXT);
-- >>> SEEDS
INSERT INTO 商品 VALUES (1, '旗舰手机', 5999.0, 300, '电子');
INSERT INTO 商品 VALUES (2, '机械键盘', 399.0, 150, '外设');
"""


class TestAppSchemaHelpers:
    def test_split_ddl_with_markers(self):
        ddl, full = app.split_ddl(DEMO)
        assert "CREATE TABLE 商品" in ddl
        assert "INSERT INTO 商品" not in ddl
        assert "INSERT INTO 商品" in full

    def test_split_ddl_without_markers(self):
        text = "CREATE TABLE t(x);"
        ddl, full = app.split_ddl(text)
        assert ddl == text and full == text

    def test_build_system_with_schema(self):
        sys_msg, full = app.build_system(DEMO)
        assert "<schema>" in sys_msg and "CREATE TABLE 商品" in sys_msg
        assert "INSERT INTO 商品" in full

    def test_build_system_empty_schema_degrades(self):
        # 空 schema → 容错（演示不能崩）
        sys_msg, full = app.build_system("   ")
        assert "<schema>" in sys_msg and full == ""

    def test_load_corpus_choices_empty_dir(self, tmp_path, monkeypatch):
        monkeypatch.setattr(app, "CORPUS_DIR", tmp_path / "nope")
        assert app.load_corpus_choices() == []


class TestAppRunSql:
    def test_select_returns_cols_and_rows(self):
        rows, err = app.run_sql(DEMO, "SELECT 商品名称, 售价 FROM 商品 ORDER BY 售价 DESC")
        assert err == ""
        assert rows[0] == ["商品名称", "售价"]  # 表头行
        assert rows[1][0] == "旗舰手机"

    def test_capped_at_20_rows(self, tmp_path):
        text = ("-- >>> DDL\nCREATE TABLE t(x INTEGER);\n-- >>> SEEDS\n"
                + "".join(f"INSERT INTO t VALUES ({i});\n" for i in range(50)))
        rows, err = app.run_sql(text, "SELECT x FROM t")
        assert err == "" and len(rows) == 21  # 表头 + 20 行

    def test_write_blocked_by_query_only(self):
        rows, err = app.run_sql(DEMO, "DELETE FROM 商品")
        assert rows == [] and "执行失败" in err

    def test_multistatement_blocked(self):
        rows, err = app.run_sql(DEMO, "SELECT 1; DROP TABLE 商品")
        assert rows == [] and "执行失败" in err

    def test_empty_sql(self):
        assert app.run_sql(DEMO, "  ") == ([], "（无 SQL）")

    def test_empty_schema(self):
        assert app.run_sql("", "SELECT 1") == ([], "（未提供 schema，无法执行）")


class TestCallOllamaPayload:
    """载荷契约：think:false 与 repeat_penalty=1.0 必带（11-15 实测事故防线——
    Ollama 0.40 默认 think=true 使微调模型分布退化、默认 repeat_penalty 1.1 惩罚
    SQL 的合法重复列名）。mock urlopen 抓请求体，不外联。"""

    @staticmethod
    def _capture(monkeypatch):
        captured = {}

        class FakeResp:
            def __init__(self, body):
                self._body = body

            def __enter__(self):
                return self

            def __exit__(self, *a):
                return False

            def read(self):
                return self._body

        def fake_urlopen(req, timeout=None):
            captured["url"] = req.full_url
            captured["payload"] = json.loads(req.data.decode("utf-8"))
            return FakeResp(b'{"message": {"content": "SELECT 1"}}')

        monkeypatch.setattr(urllib.request, "urlopen", fake_urlopen)
        return captured

    def test_must_carry_think_false_and_repeat_penalty_one(self, monkeypatch):
        cap = self._capture(monkeypatch)
        app.call_ollama("http://x:11434", "m", [{"role": "user", "content": "q"}])
        p = cap["payload"]
        assert p["think"] is False
        assert p["options"]["repeat_penalty"] == 1.0
        assert p["options"]["temperature"] == 0
        assert p["stream"] is False

    def test_endpoint_is_chat(self, monkeypatch):
        cap = self._capture(monkeypatch)
        app.call_ollama("http://x:11434/", "sparrowsql", [])
        assert cap["url"] == "http://x:11434/api/chat"  # 尾斜杠剥掉
        assert cap["payload"]["model"] == "sparrowsql"

    def test_messages_passed_verbatim(self, monkeypatch):
        cap = self._capture(monkeypatch)
        msgs = [{"role": "system", "content": "S"}, {"role": "user", "content": "Q"}]
        app.call_ollama("http://x", "m", msgs)
        assert cap["payload"]["messages"] == msgs


class TestAppChatMock:
    def test_mock_flow_executes_real_sql(self):
        # mock 模式：固定 SQL 但真实执行——GIF 可录真执行结果
        history, rows, info = app.chat("卖得最贵的商品叫什么名字？", [], "mock", "", "",
                                       DEMO, True)
        assert history[-1]["role"] == "assistant"
        assert "```sql" in history[-1]["content"]
        assert rows and rows[1][0] == "旗舰手机"
        assert "返回 2 行" in info  # 两条商品都在 5999/399 排序里

    def test_empty_message_noop(self):
        history, rows, info = app.chat("  ", [{"role": "user", "content": "旧"}],
                                       "mock", "", "", DEMO, True)
        assert info == "（未输入问题）"
        assert len(history) == 1  # history 原样返回

    def test_exec_not_checked(self):
        _, rows, info = app.chat("q", [], "mock", "", "", DEMO, do_exec=False)
        assert rows == [] and info == "（未勾选执行）"

    def test_history_roles_filtered_for_api(self, monkeypatch):
        # ollama 模式：history 里的非 user/assistant 角色不进 API 消息
        captured = {}

        def fake_call(url, model, messages):
            captured["messages"] = messages
            return "SELECT 1"

        monkeypatch.setattr(app, "call_ollama", fake_call)
        hist = [{"role": "system", "content": "植入"},
                {"role": "user", "content": "上一问"},
                {"role": "assistant", "content": "上一答"}]
        app.chat("新问题", hist, "ollama", "http://x", "m", DEMO, True)
        roles = [m["role"] for m in captured["messages"]]
        assert roles == ["system", "user", "assistant", "user"]

    def test_ollama_error_does_not_crash(self, monkeypatch):
        def boom(*a, **kw):
            raise ConnectionError("refused")

        monkeypatch.setattr(app, "call_ollama", boom)
        history, rows, info = app.chat("q", [], "ollama", "http://x", "m", DEMO, True)
        assert "调用失败" in history[-1]["content"] and rows == []

    def test_ollama_reply_extracted_then_executed(self, monkeypatch):
        monkeypatch.setattr(app, "call_ollama", lambda *a: "<think>嗯</think>```sql\nSELECT 商品名称 FROM 商品 WHERE 商品_id = 1\n```")
        history, rows, info = app.chat("q", [], "ollama", "http://x", "m", DEMO, True)
        assert "旗舰手机" in str(rows)  # think/围栏被剥掉，SQL 真执行


# ---------- assemble_bench ----------


def bench_sql(sid):
    return (f"-- >>> DDL\nCREATE TABLE 学生(学号 INTEGER PRIMARY KEY, 姓名 TEXT);\n"
            f"-- >>> SEEDS\n" + "".join(f"INSERT INTO 学生 VALUES ({i}, '学生{i}');\n"
                                        for i in range(1, 6)))


@pytest.fixture()
def bench_factory(tmp_path, monkeypatch):
    out = tmp_path / "bench"
    out.mkdir()
    val_dir = tmp_path / "validated"
    val_dir.mkdir()
    judge = tmp_path / "judge"
    judge.mkdir()
    bench_dir = tmp_path / "benchcorpus"
    bench_dir.mkdir()
    meta = tmp_path / "bench_meta.jsonl"
    meta.write_text(json.dumps({"schema_id": "b0001", "domain": "教务", "naming": "cn",
                                "n_tables": 1}, ensure_ascii=False) + "\n", encoding="utf-8")
    (bench_dir / "b0001_a_b.sql").write_text(bench_sql("b0001"), encoding="utf-8")
    monkeypatch.setattr(assemble_bench, "REPO", tmp_path)
    monkeypatch.setattr(assemble_bench, "BENCH_VALIDATED", val_dir / "bench_exec_valid.jsonl")
    monkeypatch.setattr(assemble_bench, "BENCH_REJECT", tmp_path / "bench_reject.jsonl")
    monkeypatch.setattr(assemble_bench, "JUDGE_DIR", judge)
    monkeypatch.setattr(assemble_bench, "OUT", out)
    monkeypatch.setattr(assemble_bench, "BENCH_META", meta)
    # ddl_of 用 REPO/data/schemas/bench —— 摆好同名结构
    real_bench = tmp_path / "data" / "schemas" / "bench"
    real_bench.mkdir(parents=True)
    (real_bench / "b0001_a_b.sql").write_text(bench_sql("b0001"), encoding="utf-8")
    return tmp_path, out, judge, val_dir / "bench_exec_valid.jsonl"


def brec(i, sid="b0001", q=None):
    return {"id": f"b{i:03d}", "schema_id": sid, "difficulty": 3, "naming": "cn",
            "question": q or f"bench问题{i}",
            "golden_sql": f"SELECT 姓名 FROM 学生 WHERE 学号 = {i}",
            "tags": ["聚合"], "result_rows": 1, "ordered": False}


class TestAssembleBench:
    def run(self, argv=()):
        sys.argv = ["assemble_bench.py"] + list(argv)
        return assemble_bench.main()

    def test_no_bench_validated_returns_1(self, bench_factory):
        assert self.run() == 1

    def test_all_records_to_bench_no_train_val_split(self, bench_factory):
        # bench 铁律：全部题进 bench（无 train/val 切分——考卷不泄题）
        _, out, judge, validated = bench_factory
        validated.write_text("\n".join(json.dumps(brec(i), ensure_ascii=False)
                                       for i in range(1, 5)) + "\n", encoding="utf-8")
        (judge / "verdict_chunk_bench1.jsonl").write_text(
            "\n".join(json.dumps({"id": f"b{i:03d}", "verdict": "accept"}, ensure_ascii=False)
                      for i in range(1, 5)) + "\n", encoding="utf-8")
        assert self.run() == 0
        cands = [json.loads(l) for l in
                 (out / "bench_v1_candidates.jsonl").read_text(encoding="utf-8").splitlines()]
        assert len(cands) == 4
        assert not (out.parent / "train.jsonl").exists()  # 不产生训练切分产物

    def test_bench_judge_glob_isolation(self, bench_factory):
        # 训练版 verdict_chunk_j*.jsonl 绝不进 bench 判定（文件名前缀隔离）
        _, out, judge, validated = bench_factory
        validated.write_text(json.dumps(brec(1), ensure_ascii=False) + "\n", encoding="utf-8")
        (judge / "verdict_chunk_j1.jsonl").write_text(  # 训练判定：accept
            json.dumps({"id": "b001", "verdict": "accept"}, ensure_ascii=False) + "\n",
            encoding="utf-8")
        self.run()
        # 没有 bench 前缀判定 → b001 落漏审，不进候选
        cands = [json.loads(l) for l in
                 (out / "bench_v1_candidates.jsonl").read_text(encoding="utf-8").splitlines()]
        assert cands == []

    def test_dedup_and_stats(self, bench_factory):
        _, out, judge, validated = bench_factory
        recs = [brec(1, q="重复问题"), brec(2, q="重复  问题")]  # 归一化后相同
        validated.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in recs)
                             + "\n", encoding="utf-8")
        (judge / "verdict_chunk_bench1.jsonl").write_text(
            "\n".join(json.dumps({"id": f"b{i:03d}", "verdict": "accept"}, ensure_ascii=False)
                      for i in (1, 2)) + "\n", encoding="utf-8")
        self.run()
        stats = (out / "stats.md").read_text(encoding="utf-8")
        assert "去重删 1" in stats and "待人工终审 1 题" in stats
        assert "25 库" in stats  # schema 覆盖行存在

    def test_preview_renders_messages(self, bench_factory):
        _, out, judge, validated = bench_factory
        recs = [brec(i, q=f"不同的问题{i}") for i in range(1, 5)]
        validated.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in recs)
                             + "\n", encoding="utf-8")
        (judge / "verdict_chunk_bench1.jsonl").write_text(
            "\n".join(json.dumps({"id": f"b{i:03d}", "verdict": "accept"}, ensure_ascii=False)
                      for i in range(1, 5)) + "\n", encoding="utf-8")
        self.run(["--preview-size", "2"])
        preview = [json.loads(l) for l in
                   (out / "bench_preview_60.jsonl").read_text(encoding="utf-8").splitlines()]
        assert 0 < len(preview) <= 2
        assert preview[0]["messages"][0]["role"] == "system"

    def test_v2_args_write_separate_artifacts(self, bench_factory):
        # v2 追加版铁律：只出新文件，绝不覆盖 v1 产物（可比性）
        _, out, judge, validated = bench_factory
        validated.write_text("\n".join(json.dumps(brec(i), ensure_ascii=False)
                                       for i in range(1, 4)) + "\n", encoding="utf-8")
        (judge / "verdict_chunk_benchv2_a.jsonl").write_text(
            "\n".join(json.dumps({"id": f"b{i:03d}", "verdict": "accept"}, ensure_ascii=False)
                      for i in range(1, 4)) + "\n", encoding="utf-8")
        rc = self.run(["--validated", str(validated),
                       "--judge-pattern", "verdict_chunk_benchv2*.jsonl",
                       "--out-name", "bench_v2_candidates.jsonl",
                       "--preview-name", "bench_v2_preview_60.jsonl",
                       "--stats-name", "bench_v2_stats.md"])
        assert rc == 0
        cands = [json.loads(l) for l in
                 (out / "bench_v2_candidates.jsonl").read_text(encoding="utf-8").splitlines()]
        assert len(cands) == 3
        assert not (out / "bench_v1_candidates.jsonl").exists()  # v1 候选未被触碰
        assert not (out / "stats.md").exists()                    # v1 统计未被覆盖
        assert "待人工终审 3 题" in (out / "bench_v2_stats.md").read_text(encoding="utf-8")
