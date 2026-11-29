"""评测 prompt 渲染契约测试（data/factory/prompt.py）。

SYSTEM 模板唯一权威来源：数据工厂 preview 与 train/ 都从这里取——
模板漂移 = 训练/评测/部署三方口径分裂，测试钉死渲染结构。
"""
from __future__ import annotations

import prompt


DDL = "CREATE TABLE 学生(学号 INTEGER, 姓名 TEXT);"


class TestSystemTemplateCanary:
    def test_template_text_frozen(self):
        # 金丝雀：SYSTEM 模板是训练（sft encode）/评测（runner）/部署（app/Modelfile）
        # 三方共用的头号契约——一字之差全线掉分。改动模板必须显式过这里（改 hash），
        # 并同步三处消费方 + 重跑冒烟。
        import hashlib
        text = prompt.SYSTEM_TEMPLATE
        h = hashlib.sha256(text.encode("utf-8")).hexdigest()[:16]
        assert h == "df0cf3b57424ee17", f"模板变了（sha256[:16]={h}）——确认是有意变更并更新此锚"

    def test_template_variables_only_ddl(self):
        # 模板唯一占位符是 {ddl}——多一个变量渲染就会 KeyError
        import string
        fields = [fn for _, fn, _, _ in string.Formatter().parse(prompt.SYSTEM_TEMPLATE) if fn]
        assert fields == ["ddl"]


class TestBuildSystemPrompt:
    def test_contains_schema_block(self):
        s = prompt.build_system_prompt(DDL)
        assert "<schema>" in s and "</schema>" in s and DDL in s

    def test_role_statement_present(self):
        s = prompt.build_system_prompt(DDL)
        assert "中文 Text-to-SQL" in s and "SQLite" in s

    def test_output_only_sql_rule(self):
        s = prompt.build_system_prompt(DDL)
        assert "只输出 SQL" in s

    def test_ddl_stripped(self):
        s = prompt.build_system_prompt(f"\n  {DDL}  \n")
        # 去掉了 DDL 首尾空白：schema 块内紧贴换行，不带前导空格
        assert f"<schema>\n{DDL}\n</schema>" in s

    def test_deterministic(self):
        assert prompt.build_system_prompt(DDL) == prompt.build_system_prompt(DDL)


class TestRenderSample:
    def test_plain_three_messages(self):
        rec = {"question": "查所有学生", "golden_sql": "SELECT * FROM 学生"}
        msgs = prompt.render_sample(rec, DDL)
        assert [m["role"] for m in msgs] == ["system", "user", "assistant"]
        assert msgs[1]["content"] == "查所有学生"
        assert msgs[2]["content"] == "SELECT * FROM 学生"

    def test_repair_chain_structure(self):
        rec = {
            "question": "查一班人数",
            "golden_sql": "SELECT COUNT(*) FROM 学生 WHERE 班级 = '一班'",
            "repair": [
                {"wrong_sql": "SELECT COUNT(*) FROM 学生", "user_feedback": "漏了班级过滤"},
                {"wrong_sql": "SELECT COUNT(*) FROM 学生 WHERE 班级 = '2班'",
                 "user_feedback": "班级名不对，应为'一班'"},
            ],
        }
        msgs = prompt.render_sample(rec, DDL)
        roles = [m["role"] for m in msgs]
        assert roles == ["system", "user", "assistant", "user", "assistant", "user", "assistant"]
        assert msgs[2]["content"] == "SELECT COUNT(*) FROM 学生"
        assert msgs[3]["content"] == "漏了班级过滤"
        assert msgs[6]["content"] == rec["golden_sql"]  # 最终 assistant = 金标

    def test_empty_repair_list_treated_as_plain(self):
        rec = {"question": "q", "golden_sql": "SELECT 1", "repair": []}
        msgs = prompt.render_sample(rec, DDL)
        assert [m["role"] for m in msgs] == ["system", "user", "assistant"]

    def test_assistant_text_overrides_final(self):
        # M1 消融三臂渲染：推理链版本用 assistant_text 顶替金标，其余零改动
        rec = {"question": "q", "golden_sql": "SELECT 1", "assistant_text": "<think>推理</think>SELECT 1"}
        msgs = prompt.render_sample(rec, DDL)
        assert msgs[-1]["content"] == "<think>推理</think>SELECT 1"

    def test_assistant_text_override_with_repair_chain(self):
        rec = {"question": "q", "golden_sql": "SELECT 1",
               "assistant_text": "链式答案",
               "repair": [{"wrong_sql": "SELECT 2", "user_feedback": "错"}]}
        msgs = prompt.render_sample(rec, DDL)
        assert msgs[-1]["content"] == "链式答案"
        assert msgs[2]["content"] == "SELECT 2"

    def test_empty_assistant_text_falls_back_to_golden(self):
        # 空串 falsy → 回退金标（语义：没写链式答案就当没有）
        rec = {"question": "q", "golden_sql": "SELECT 1", "assistant_text": ""}
        msgs = prompt.render_sample(rec, DDL)
        assert msgs[-1]["content"] == "SELECT 1"

    def test_system_message_shared_with_build_system_prompt(self):
        rec = {"question": "q", "golden_sql": "SELECT 1"}
        msgs = prompt.render_sample(rec, DDL)
        assert msgs[0]["content"] == prompt.build_system_prompt(DDL)
