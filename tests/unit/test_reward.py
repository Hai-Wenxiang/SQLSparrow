"""GRPO 执行奖励契约测试（train/reward.py，无 GPU 纯逻辑）。

奖励方向性是 GRPO 的命门：金标=1.0、任何形式的"结果对"=1.0、
一切错误/作弊=0.0。这里钉住 TRL 适配层与执行奖励端到端两条线。
"""
from __future__ import annotations

import pytest

from reward import _as_list, _completion_text, make_execution_reward

GOLDEN = "SELECT 姓名 FROM 学生 WHERE 学号 = 1"
GOLDEN_ORDERED = "SELECT 姓名 FROM 学生 ORDER BY 学号 DESC"
SCHEMA = "s9001"


@pytest.fixture()
def reward(tmp_path):
    d = tmp_path / "corpus"
    d.mkdir()
    (d / "s9001_jiaowu_english.sql").write_text(
        "-- >>> DDL\n"
        "CREATE TABLE 学生(学号 INTEGER PRIMARY KEY, 姓名 TEXT, 年龄 INTEGER, 班级 TEXT);\n"
        "-- >>> SEEDS\n"
        "INSERT INTO 学生 VALUES (1, '张三', 18, '一班');\n"
        "INSERT INTO 学生 VALUES (2, '李四', 19, '一班');\n",
        encoding="utf-8")
    return make_execution_reward(str(d), timeout_s=5.0)


def call(reward, completions, golden=GOLDEN, sid=SCHEMA, ordered=None):
    n = len(completions)
    g = golden if isinstance(golden, list) else [golden] * n
    s = sid if isinstance(sid, list) else [sid] * n
    o = ordered if isinstance(ordered, list) else [ordered] * n
    return reward(completions=completions, golden_sql=g, schema_id=s, ordered=o)


# ---------- TRL 适配层 ----------


class TestCompletionText:
    def test_str_passthrough(self):
        assert _completion_text("SELECT 1") == "SELECT 1"

    def test_dialog_takes_last_assistant(self):
        msgs = [{"role": "user", "content": "查询"},
                {"role": "assistant", "content": "SELECT 1"},
                {"role": "user", "content": "谢谢"}]
        assert _completion_text(msgs) == "SELECT 1"

    def test_dialog_multiple_assistants_takes_last(self):
        msgs = [{"role": "assistant", "content": "A"},
                {"role": "assistant", "content": "B"}]
        assert _completion_text(msgs) == "B"

    def test_dialog_without_assistant_falls_back_to_str(self):
        assert _completion_text([{"role": "user", "content": "hi"}]) == str([{"role": "user", "content": "hi"}])

    def test_tuple_same_as_list(self):
        assert _completion_text(({"role": "assistant", "content": "X"},)) == "X"

    def test_non_dict_items_skipped(self):
        msgs = [" junk ", {"role": "assistant", "content": "SELECT 2"}]
        assert _completion_text(msgs) == "SELECT 2"


class TestAsList:
    def test_none_broadcast(self):
        assert _as_list(None, 3) == [None] * 3

    def test_list_passthrough(self):
        assert _as_list([1, 2], 2) == [1, 2]

    def test_tuple_to_list(self):
        assert _as_list((1, 2), 2) == [1, 2]

    def test_scalar_broadcast(self):
        assert _as_list("SELECT 1", 4) == ["SELECT 1"] * 4

    def test_length_mismatch_passthrough(self):
        # 长度不校验（TRL 保证对齐）——传入什么原样返回
        assert _as_list([1], 3) == [1]


# ---------- 执行奖励方向性 ----------


class TestRewardDirection:
    def test_golden_exact_is_one(self, reward):
        assert call(reward, [GOLDEN]) == [1.0]

    def test_fenced_with_chatter_is_one(self, reward):
        # 结果集比对不吃字符串差异——包装、围栏、废话不扣分
        t = f"查询如下：\n```sql\n{GOLDEN}\n```\n以上。"
        assert call(reward, [t]) == [1.0]

    def test_think_wrapped_correct_is_one(self, reward):
        assert call(reward, [f"<think>先找学号1</think>{GOLDEN}"]) == [1.0]

    def test_semantically_equivalent_sql_is_one(self, reward):
        # 换一种写法但结果集相同 → 1.0（EX 口径，不是字符串比对）
        assert call(reward, ["SELECT s.姓名 FROM 学生 s WHERE s.学号 = 1"]) == [1.0]

    def test_wrong_result_is_zero(self, reward):
        assert call(reward, ["SELECT 姓名 FROM 学生 WHERE 学号 = 2"]) == [0.0]

    def test_superset_result_is_zero(self, reward):
        assert call(reward, ["SELECT 姓名 FROM 学生"]) == [0.0]

    def test_empty_select_is_zero(self, reward):
        assert call(reward, ["SELECT 1 WHERE 1 = 0"]) == [0.0]

    def test_garbage_is_zero(self, reward):
        assert call(reward, ["这是一个回答，不是 SQL"]) == [0.0]

    def test_empty_output_is_zero(self, reward):
        assert call(reward, [""]) == [0.0]

    def test_write_attempt_is_zero(self, reward):
        assert call(reward, ["DROP TABLE 学生"]) == [0.0]

    def test_multistatement_is_zero(self, reward):
        assert call(reward, ["SELECT 1; DROP TABLE 学生"]) == [0.0]

    def test_unclosed_think_is_zero(self, reward):
        # 答案困在未闭合 think 块内 = 无答案 = 0
        assert call(reward, ["<think>让我想想…… SELECT 姓名 FROM 学生 WHERE 学号 = 1"]) == [0.0]

    def test_missing_fields_all_zero(self, reward):
        r = reward(completions=["SELECT 1"], golden_sql=[None], schema_id=[None],
                   ordered=[None])
        assert r == [0.0]

    def test_broken_golden_is_zero_not_crash(self, reward):
        # 金标自身执行失败（引用缺失表）→ 0.0，且不得抛异常
        assert call(reward, [GOLDEN], golden="SELECT * FROM 缺失表") == [0.0]


class TestRewardOrdered:
    def test_golden_with_order_by_auto_ordered(self, reward):
        # 金标含 ORDER BY → 自动有序比对：打乱行序 = 0
        t = "SELECT 姓名 FROM 学生 ORDER BY 学号"  # 升序，金标降序
        assert call(reward, [t], golden=GOLDEN_ORDERED) == [0.0]

    def test_golden_with_order_by_matching_order_is_one(self, reward):
        t = "SELECT 姓名 FROM 学生 ORDER BY 学号 DESC"
        assert call(reward, [t], golden=GOLDEN_ORDERED) == [1.0]

    def test_golden_without_order_by_is_multiset(self, reward):
        # 金标无 ORDER BY → 无序多重集合：行序打乱不扣分
        t = "SELECT 姓名 FROM 学生 ORDER BY 学号 DESC"
        assert call(reward, [t], golden="SELECT 姓名 FROM 学生") == [1.0]

    def test_explicit_ordered_true_overrides(self, reward):
        t = "SELECT 姓名 FROM 学生 ORDER BY 学号"
        assert call(reward, [t], golden=GOLDEN, ordered=True) == [0.0]

    def test_explicit_ordered_false_overrides(self, reward):
        t = "SELECT 姓名 FROM 学生 ORDER BY 学号"
        assert call(reward, [t], golden=GOLDEN_ORDERED, ordered=False) == [1.0]


class TestRewardBatch:
    def test_batch_alignment(self, reward):
        comps = [GOLDEN, "SELECT 姓名 FROM 学生 WHERE 学号 = 2", "垃圾", ""]
        g = [GOLDEN] * 4
        r = reward(completions=comps, golden_sql=g, schema_id=[SCHEMA] * 4,
                   ordered=[None] * 4)
        assert r == [1.0, 0.0, 0.0, 0.0]

    def test_dialog_completions_in_batch(self, reward):
        comps = [[{"role": "assistant", "content": GOLDEN}], [{"role": "assistant", "content": "垃圾"}]]
        assert call(reward, comps) == [1.0, 0.0]

    def test_scalar_golden_broadcast(self, reward):
        # 标量广播（手工调试路径）：2 条补全共用同一金标
        r = reward(completions=[GOLDEN, "垃圾"], golden_sql=GOLDEN,
                   schema_id=SCHEMA, ordered=None)
        assert r == [1.0, 0.0]

    def test_golden_cache_reused(self, reward):
        # 同 (sid, golden) 第二次命中缓存——行为不变即缓存无害
        assert call(reward, [GOLDEN]) == [1.0]
        assert call(reward, [GOLDEN]) == [1.0]
        assert len(reward.__closure__[1].cell_contents) == 1  # golden_cache 只有一个键

    def test_function_named_for_trl_log(self, reward):
        assert reward.__name__ == "execution_reward"


class TestRewardBatchStress:
    def test_large_mixed_batch(self, reward):
        # GRPO 真实负载形态：G=8 组 × 多题的混合批（TRL 一次传入的量级），
        # 对错交错 + 围栏包装 + 对话格式混排，奖励必须逐条对齐不串位
        import random
        rng = random.Random(7)
        comps, expected = [], []
        for k in range(64):
            good = rng.random() < 0.5
            if good:
                c = rng.choice([GOLDEN, f"```sql\n{GOLDEN}\n```",
                                [{"role": "assistant", "content": GOLDEN}]])
                comps.append(c)
                expected.append(1.0)
            else:
                c = rng.choice(["SELECT 姓名 FROM 学生 WHERE 学号 = 2", "垃圾", ""])
                comps.append(c)
                expected.append(0.0)
        got = call(reward, comps)
        assert got == expected  # 64 条逐位对齐

    def test_repeated_calls_stateless_result(self, reward):
        # 金标缓存让重复调用更快，但结果必须与首次完全一致（无状态语义）
        a = call(reward, [GOLDEN, "垃圾"])
        b = call(reward, [GOLDEN, "垃圾"])
        c = call(reward, [GOLDEN, "垃圾"])
        assert a == b == c == [1.0, 0.0]
