"""M1 消融三臂渲染器契约测试（tools/task_bundles/gen_render.py）。

这是"推理链无增益→v0.2 发无链版"结论的数据侧源头——配对铁律破了，
消融对比就不成立（plain_sub 与 chain_sub 必须同子集，唯一差异=推理链）。
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pytest

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "tools" / "task_bundles"))

import gen_render
from gen_render import main, render


def rec(rid, reasoning=None, golden="SELECT 1"):
    r = {"id": rid, "schema_id": "s1", "question": f"q{rid}", "golden_sql": golden}
    if reasoning is not None:
        r["reasoning"] = reasoning
    return r


class TestRenderArms:
    def test_plain_full_golden_as_is(self):
        out = render(rec("a", reasoning="R"), "plain_full")
        assert out["assistant_text"] == "SELECT 1"  # 与现状渲染等价（M1 主点）
        assert out["golden_sql"] == "SELECT 1"  # 其余字段原样

    def test_plain_sub_fenced(self):
        out = render(rec("a", reasoning="R"), "plain_sub")
        assert out["assistant_text"] == "```sql\nSELECT 1\n```"

    def test_chain_sub_reasoning_then_fenced(self):
        out = render(rec("a", reasoning="  先找表，再过滤  "), "chain_sub")
        # reasoning 去首尾空白后置顶，SQL 围栏跟随
        assert out["assistant_text"] == "先找表，再过滤\n```sql\nSELECT 1\n```"

    def test_unknown_arm_raises(self):
        with pytest.raises(ValueError, match="未知臂"):
            render(rec("a"), "weird")

    def test_chain_sub_without_reasoning_raises(self):
        # 子集过滤失效防线：无 reasoning 的记录混进 chain_sub 必须炸（而不是静默空链）
        with pytest.raises(ValueError, match="无 reasoning 记录"):
            render(rec("a"), "chain_sub")

    def test_blank_reasoning_raises(self):
        with pytest.raises(ValueError, match="无 reasoning 记录"):
            render(rec("a", reasoning="   "), "chain_sub")


class TestMain:
    def run(self, tmp_path, records):
        train = tmp_path / "train.jsonl"
        train.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in records) + "\n",
                         encoding="utf-8")
        out_dir = tmp_path / "arms"
        argv_bak = sys.argv
        sys.argv = ["gen_render.py", "--train", str(train), "--out-dir", str(out_dir)]
        try:
            main()
        finally:
            sys.argv = argv_bak
        return {arm: [json.loads(l) for l in (out_dir / f"train_{arm}.jsonl")
                      .read_text(encoding="utf-8").splitlines()]
                for arm in ("plain_full", "plain_sub", "chain_sub")}

    def test_three_arms_and_pairing(self, tmp_path, capsys):
        # 配对铁律：plain_sub 与 chain_sub 同子集（=带 reasoning 的记录），
        # plain_full 全量；三臂同源同考卷
        recs = [rec("a", reasoning="R1"), rec("b"), rec("c", reasoning="R3")]
        arms = self.run(tmp_path, recs)
        assert len(arms["plain_full"]) == 3
        assert [r["id"] for r in arms["plain_sub"]] == ["a", "c"]
        assert [r["id"] for r in arms["chain_sub"]] == ["a", "c"]  # 同子集
        assert "同子集" in capsys.readouterr().out

    def test_all_other_fields_copied(self, tmp_path):
        arms = self.run(tmp_path, [rec("a", reasoning="R")])
        for arm, rows in arms.items():
            src = rows[0]
            assert src["schema_id"] == "s1" and src["question"] == "qa"

    def test_empty_subset_refuses_to_train(self, tmp_path):
        # 全量记录都无 reasoning → 子集臂 0 条 → SystemExit（禁止空臂开训）
        with pytest.raises(SystemExit, match="0 条"):
            self.run(tmp_path, [rec("a"), rec("b")])

    def test_empty_snapshot_refuses(self, tmp_path):
        with pytest.raises(SystemExit, match="0 条"):
            self.run(tmp_path, [])

    def test_arm_output_feeds_render_sample(self, tmp_path):
        # 链式契约：渲染臂产物 → prompt.render_sample（训练侧消费方）——
        # assistant_text 必须原样成为最终 assistant 轮（消融三臂共用同一渲染路径）
        sys.path.insert(0, str(REPO / "data" / "factory"))
        import prompt
        arms = self.run(tmp_path, [rec("a", reasoning="先查学生表")])
        for arm, rows in arms.items():
            msgs = prompt.render_sample(rows[0], "CREATE TABLE t(x);")
            assert msgs[-1]["content"] == rows[0]["assistant_text"], arm
            # repair 链的中间轮不受 assistant_text 影响
            assert msgs[0]["role"] == "system"
