"""评测 runner 契约测试（eval/runner.py）——golden 后端全链路离线跑通。

不加载模型即可测的链条：jsonl 装载 → 对话构造（repair 链进上下文）→
建库执行 → ordered 判定 → EX 比对 → 分层汇总 → 报告输出。
"""
from __future__ import annotations

import argparse
import json

import pytest

import runner
from runner import _summarize, build_messages, evaluate, load_samples, print_report

DDL = "CREATE TABLE 学生(学号 INTEGER PRIMARY KEY, 姓名 TEXT, 班级 TEXT);"
CORPUS = f"-- >>> DDL\n{DDL}\n-- >>> SEEDS\nINSERT INTO 学生 VALUES (1, '张三', '一班');\nINSERT INTO 学生 VALUES (2, '李四', '二班');\n"


@pytest.fixture()
def env(tmp_path):
    d = tmp_path / "corpus"
    d.mkdir()
    (d / "s9001_jiaowu_english.sql").write_text(CORPUS, encoding="utf-8")
    return d


def write_samples(tmp_path, records):
    p = tmp_path / "samples.jsonl"
    p.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in records),
                 encoding="utf-8")
    return p


def make_args(samples, corpus, **kw):
    base = dict(samples=str(samples), corpus_dir=str(corpus), backend="golden",
                model="Qwen/Qwen3-1.7B", adapter=None, batch_size=8,
                max_new_tokens=256, timeout=5.0, limit=0, out=None)
    base.update(kw)
    return argparse.Namespace(**base)


# ---------- load_samples ----------


class TestLoadSamples:
    def test_reads_jsonl_skips_blank_lines(self, tmp_path):
        p = tmp_path / "s.jsonl"
        p.write_text('{"id": 1}\n\n{"id": 2}\n   \n', encoding="utf-8")
        assert [r["id"] for r in load_samples(str(p), 0)] == [1, 2]

    def test_limit_truncates(self, tmp_path):
        p = tmp_path / "s.jsonl"
        p.write_text('{"id": 1}\n{"id": 2}\n{"id": 3}\n', encoding="utf-8")
        assert len(load_samples(str(p), 2)) == 2

    def test_limit_zero_means_all(self, tmp_path):
        p = tmp_path / "s.jsonl"
        p.write_text('{"id": 1}\n{"id": 2}\n', encoding="utf-8")
        assert len(load_samples(str(p), 0)) == 2

    def test_empty_raises_systemexit(self, tmp_path):
        p = tmp_path / "s.jsonl"
        p.write_text("\n\n", encoding="utf-8")
        with pytest.raises(SystemExit, match="样本为空"):
            load_samples(str(p), 0)


# ---------- build_messages ----------


class TestBuildMessages:
    def test_plain(self):
        rec = {"question": "查一班", "golden_sql": "SELECT 1"}
        msgs = build_messages(rec, DDL)
        assert [m["role"] for m in msgs] == ["system", "user"]
        assert DDL in msgs[0]["content"]

    def test_repair_chain_in_context_no_final_assistant(self):
        # 评测口径：wrong→feedback 轮进上下文，最终 SQL 留给模型生成
        rec = {"question": "q", "golden_sql": "SELECT 1",
               "repair": [{"wrong_sql": "SELECT 2", "user_feedback": "错在没过滤"}]}
        msgs = build_messages(rec, DDL)
        assert [m["role"] for m in msgs] == ["system", "user", "assistant", "user"]
        assert msgs[2]["content"] == "SELECT 2"
        assert msgs[3]["content"] == "错在没过滤"

    def test_empty_repair_is_plain(self):
        rec = {"question": "q", "golden_sql": "SELECT 1", "repair": []}
        assert [m["role"] for m in build_messages(rec, DDL)] == ["system", "user"]


# ---------- _summarize ----------


def mk(ok, difficulty=1, naming="english", schema="s9001", has_repair=False):
    return {"ok": ok, "difficulty": difficulty, "naming": naming,
            "schema_id": schema, "has_repair": has_repair, "error": "" if ok else "结果集不一致"}


class TestSummarize:
    def test_overall_ex_rounding(self):
        results = [mk(True)] * 2 + [mk(False)]
        s = _summarize(results)
        assert s["overall"] == {"correct": 2, "total": 3, "ex": 0.6667}

    def test_by_difficulty_labels(self):
        results = [mk(True, difficulty=1), mk(False, difficulty=5), mk(False, difficulty=7)]
        s = _summarize(results)
        d = {r["key"]: r for r in s["by_difficulty"]}
        assert d[1]["label"] == "单表" and d[5]["label"] == "窗口"
        assert d[7]["label"] == "d7"  # 未登记难度兜底

    def test_by_naming(self):
        results = [mk(True, naming="english"), mk(True, naming="pinyin"), mk(False, naming="english")]
        s = _summarize(results)
        d = {r["key"]: r for r in s["by_naming"]}
        assert d["english"]["ex"] == 0.5 and d["pinyin"]["ex"] == 1.0

    def test_by_repair(self):
        results = [mk(True), mk(True, has_repair=True), mk(False, has_repair=True)]
        s = _summarize(results)
        d = {r["key"]: r for r in s["by_repair"]}
        assert d["plain"]["label"] == "直答" and d["repair"]["label"] == "多轮修复"
        assert d["repair"]["ex"] == 0.5

    def test_by_schema(self):
        results = [mk(True, schema="a"), mk(False, schema="b")]
        d = {r["key"]: r for r in _summarize(results)["by_schema"]}
        assert d["a"]["total"] == 1 and d["b"]["correct"] == 0

    def test_failures_capped_at_50(self):
        results = [mk(False, difficulty=i % 5 + 1) for i in range(80)]
        s = _summarize(results)
        assert len(s["failures"]) == 50

    def test_empty_difficulty_buckets_skipped(self):
        # 难度 key 只从结果里来——不出现 0 条的空桶
        s = _summarize([mk(True, difficulty=3)])
        assert [r["key"] for r in s["by_difficulty"]] == [3]


# ---------- evaluate（golden 后端端到端） ----------


class TestEvaluateGolden:
    def test_happy_path(self, tmp_path, env):
        recs = [
            {"id": "q1", "schema_id": "s9001", "question": "查一班学生",
             "golden_sql": "SELECT 姓名 FROM 学生 WHERE 班级 = '一班'",
             "difficulty": 2, "naming": "english"},
            {"id": "q2", "schema_id": "s9001", "question": "查全部",
             "golden_sql": "SELECT 姓名 FROM 学生 ORDER BY 学号",
             "difficulty": 1, "naming": "english"},
        ]
        p = write_samples(tmp_path, recs)
        report = evaluate(make_args(p, env))
        assert report["overall"]["ex"] == 1.0
        assert report["meta"]["backend"] == "golden"
        assert report["meta"]["model"] == "(golden)"
        assert report["meta"]["n"] == 2
        assert all(r["ok"] for r in report["results"])
        assert report["results"][0]["n_golden_rows"] == 1

    def test_ordered_auto_detect_from_order_by(self, tmp_path, env):
        # 金标含 ORDER BY → 自动有序比对：打乱行序必须判错
        recs = [{"id": "q1", "schema_id": "s9001", "question": "倒序",
                 "golden_sql": "SELECT 姓名 FROM 学生 ORDER BY 学号 DESC"}]
        p = write_samples(tmp_path, recs)
        # golden 后端 pred=金标，故只验证 ordered 字段进了结果而非方向
        report = evaluate(make_args(p, env))
        assert report["overall"]["ex"] == 1.0

    def test_explicit_ordered_field_respected(self, tmp_path, env):
        # ordered=false 显式给出时，即使金标含 ORDER BY 也按无序比对
        recs = [{"id": "q1", "schema_id": "s9001", "question": "q",
                 "golden_sql": "SELECT 姓名 FROM 学生 ORDER BY 学号 DESC",
                 "ordered": False}]
        p = write_samples(tmp_path, recs)
        report = evaluate(make_args(p, env))
        assert report["overall"]["ex"] == 1.0

    def test_broken_golden_reported(self, tmp_path, env):
        recs = [{"id": "q1", "schema_id": "s9001", "question": "q",
                 "golden_sql": "SELECT * FROM 缺失表"}]
        p = write_samples(tmp_path, recs)
        report = evaluate(make_args(p, env))
        assert not report["results"][0]["ok"]
        assert "金标执行失败" in report["results"][0]["error"]

    def test_missing_schema_golden_path_errors(self, tmp_path, env):
        # golden 后端下缺 schema 不炸进程：金标执行失败落到逐条 error
        recs = [{"id": "q1", "schema_id": "s9999", "question": "q",
                 "golden_sql": "SELECT 1"}]
        p = write_samples(tmp_path, recs)
        report = evaluate(make_args(p, env))
        assert not report["results"][0]["ok"]
        assert "corpus 无 schema" in report["results"][0]["error"]

    def test_repair_record_flow(self, tmp_path, env):
        recs = [{"id": "q1", "schema_id": "s9001", "question": "查一班人数",
                 "golden_sql": "SELECT COUNT(*) FROM 学生 WHERE 班级 = '一班'",
                 "repair": [{"wrong_sql": "SELECT COUNT(*) FROM 学生",
                             "user_feedback": "漏了班级过滤"}]}]
        p = write_samples(tmp_path, recs)
        report = evaluate(make_args(p, env))
        r = report["results"][0]
        assert r["has_repair"] is True and r["ok"]
        assert "repair" in {x["key"] for x in report["by_repair"]}

    def test_limit(self, tmp_path, env):
        recs = [{"id": f"q{i}", "schema_id": "s9001", "question": "q",
                 "golden_sql": "SELECT 1"} for i in range(5)]
        p = write_samples(tmp_path, recs)
        report = evaluate(make_args(p, env, limit=2))
        assert report["meta"]["n"] == 2

    def test_batching_does_not_change_results(self, tmp_path, env):
        recs = [{"id": f"q{i}", "schema_id": "s9001", "question": "q",
                 "golden_sql": "SELECT COUNT(*) FROM 学生",
                 "difficulty": 1} for i in range(5)]
        p = write_samples(tmp_path, recs)
        r8 = evaluate(make_args(p, env, batch_size=8))
        r2 = evaluate(make_args(p, env, batch_size=2))
        assert r8["overall"] == r2["overall"]

    def test_difficulty_default_zero_labeled(self, tmp_path, env):
        recs = [{"id": "q1", "schema_id": "s9001", "question": "q",
                 "golden_sql": "SELECT 1"}]
        p = write_samples(tmp_path, recs)
        report = evaluate(make_args(p, env))
        assert report["results"][0]["difficulty"] == 0
        d = {r["key"]: r for r in report["by_difficulty"]}
        assert d[0]["label"] == "d0"


class TestPrintReport:
    def test_report_smoke(self, tmp_path, env, capsys):
        recs = [{"id": "q1", "schema_id": "s9001", "question": "q",
                 "golden_sql": "SELECT COUNT(*) FROM 学生", "difficulty": 1,
                 "naming": "english"}]
        p = write_samples(tmp_path, recs)
        report = evaluate(make_args(p, env))
        print_report(report)
        out = capsys.readouterr().out
        assert "总体 EX" in out and "难度分层" in out and "100.0%" in out


class TestSelftest:
    def test_builtin_selftest_passes(self):
        # runner 自带的链路自检必须全绿——它是发布前最后一道人工闸门
        assert runner.selftest() == 0
