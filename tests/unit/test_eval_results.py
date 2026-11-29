"""真实评测结果文件锚点测试（只读，无外联）。

README / MODEL_CARD / scaling 图的每个数字都必须能溯源到 eval/results/*.json——
这里把考卷锚点值钉死：文件数字变了 = 下游文档必须跟着改，测试先拦一道
（a-025 的"数字溯源"纪律的机器化）。

两代考卷口径（2026-11-20 换卷，见 data/out/val240clean.MANIFEST.txt）：
  - val238（s0181~s0200）：因泄漏退役，旧结果文件保留为历史存证，数字仍钉死
  - val240clean（s0271~s0300）：现役考卷，README 评测节现行口径
"""
from __future__ import annotations

import json
from pathlib import Path

import pytest

try:  # server 属 dashboard/（整目录 gitignore）——fresh clone 跳过而非收集报错
    import server
except ModuleNotFoundError:
    server = None

RESULTS = Path("eval") / "results"
CLEAN = RESULTS / "val240clean"

# ---------- 历史存证口径：val238（已退役，文件不许漂改） ----------

VAL238_ANCHORS = {
    # 文件名: (预期 EX, 说明)
    "baseline-qwen3-1.7b-zeroshot-m1val238.json": (0.395, "基座 39.5%"),
    "sft-v1-newval238.json": (0.5378, "SFT v1（1K 存量）53.8%"),
    "sft-v15-newval238.json": (0.6555, "SFT v1.5（2K）65.5%"),
    "m1-plain-full-val716.json": (0.7353, "M1 主点 plain_full 73.5%（文件名 val716 是误导，实际 val238）"),
    "m1-chain-sub-val238.json": (0.6429, "M1 消融臂 chain_sub 64.3%"),
    "grpo-m1-val238.json": (0.7437, "M1 GRPO 500 步 74.4%"),
}


class TestVal238AnchorsRetired:
    """退役考卷的历史存证——数字冻结，只防存证文件被误改/误删。"""

    @pytest.mark.parametrize("fname", list(VAL238_ANCHORS))
    def test_anchor_value(self, fname):
        expected, why = VAL238_ANCHORS[fname]
        p = RESULTS / fname
        if not p.exists():
            pytest.skip("退役档案已移私有区（公开树不存档）")
        d = json.loads(p.read_text(encoding="utf-8"))
        ex = (d.get("overall") or {}).get("ex")
        assert ex == pytest.approx(expected, abs=5e-4), \
            f"{fname} EX={ex} ≠ 存证 {expected}（{why}）——历史数字不许漂改"

    @pytest.mark.parametrize("fname", list(VAL238_ANCHORS))
    def test_anchor_is_val238_n(self, fname):
        p = RESULTS / fname
        if not p.exists():
            pytest.skip("退役档案已移私有区（公开树不存档）")
        d = json.loads(p.read_text(encoding="utf-8"))
        assert (d.get("overall") or {}).get("total") == 238, fname

    def test_retired_story_still_holds_in_archive(self):
        # 存证内部的自洽：基座 < v1 < v1.5 < M1 < GRPO（历史故事不被改写）
        # 退役档案移私有区后：本地保留副本时才校验
        files = ["baseline-qwen3-1.7b-zeroshot-m1val238.json", "sft-v1-newval238.json",
                 "sft-v15-newval238.json", "m1-plain-full-val716.json", "grpo-m1-val238.json"]
        if not all((RESULTS / f).exists() for f in files):
            pytest.skip("退役档案已移私有区（公开树不存档）")

        def ex(fname):
            return json.loads((RESULTS / fname).read_text(encoding="utf-8"))["overall"]["ex"]
        assert ex("baseline-qwen3-1.7b-zeroshot-m1val238.json") < ex("sft-v1-newval238.json") \
            < ex("sft-v15-newval238.json") < ex("m1-plain-full-val716.json") < ex("grpo-m1-val238.json")


# ---------- 现役口径：val240clean（README 评测节现行数字） ----------

VAL240CLEAN_ANCHORS = {
    # 文件名: (预期 EX, 说明)
    "val240clean_base17.json": (0.375, "基座 Qwen3-1.7B 37.5%"),
    "val240clean_base4b.json": (0.5167, "基座 Qwen3-4B 51.7%"),
    "val240clean_v1.json": (0.5125, "SFT v1 51.3%"),
    "val240clean_v15.json": (0.6542, "SFT v1.5 65.4%"),
    "val240clean_plain_full.json": (0.7125, "M1 主点 plain_full 71.3%"),
    "val240clean_plain_sub.json": (0.7375, "消融对照臂 plain_sub 73.8%"),
    "val240clean_chain_sub.json": (0.7292, "消融臂 chain_sub 72.9%"),
    "val240clean_grpo_m1.json": (0.7208, "M1 GRPO 72.1%"),
}


class TestVal240cleanAnchors:
    @pytest.mark.parametrize("fname", list(VAL240CLEAN_ANCHORS))
    def test_anchor_value(self, fname):
        expected, why = VAL240CLEAN_ANCHORS[fname]
        p = CLEAN / fname
        assert p.exists(), f"现役锚点文件缺失（{why}）：{fname}"
        d = json.loads(p.read_text(encoding="utf-8"))
        ex = (d.get("overall") or {}).get("ex")
        assert ex == pytest.approx(expected, abs=5e-4), \
            f"{fname} EX={ex} ≠ 锚点 {expected}（{why}）——数字变了，README/MODEL_CARD 要跟改"

    @pytest.mark.parametrize("fname", list(VAL240CLEAN_ANCHORS))
    def test_anchor_n(self, fname):
        d = json.loads((CLEAN / fname).read_text(encoding="utf-8"))
        n = (d.get("overall") or {}).get("total")
        assert n in (238, 240), f"{fname} 题量异常：{n}"

    def test_scaling_story_holds(self):
        # 干净口径下的 scaling 故事：v1 < v1.5 < M1 主点
        def ex(fname):
            return json.loads((CLEAN / fname).read_text(encoding="utf-8"))["overall"]["ex"]
        assert ex("val240clean_v1.json") < ex("val240clean_v15.json") < ex("val240clean_plain_full.json")

    def test_grpo_gains_over_sft(self):
        # GRPO 在干净口径下仍为正增益（+0.8pp）
        sft = json.loads((CLEAN / "val240clean_plain_full.json").read_text(encoding="utf-8"))
        grpo = json.loads((CLEAN / "val240clean_grpo_m1.json").read_text(encoding="utf-8"))
        assert grpo["overall"]["ex"] > sft["overall"]["ex"]

    def test_ablation_conclusion_no_chain_gain(self):
        # 消融收官结论（同子集对照）：推理链 -0.8pp 无增益 → v0.2 发无链版
        chain = json.loads((CLEAN / "val240clean_chain_sub.json").read_text(encoding="utf-8"))
        plain_sub = json.loads((CLEAN / "val240clean_plain_sub.json").read_text(encoding="utf-8"))
        assert chain["overall"]["ex"] < plain_sub["overall"]["ex"], \
            "推理链臂反超对照臂 = 消融结论被推翻，README 的 v0.2 决策要重议"

    def test_base17_below_all_sft(self):
        base = json.loads((CLEAN / "val240clean_base17.json").read_text(encoding="utf-8"))
        v1 = json.loads((CLEAN / "val240clean_v1.json").read_text(encoding="utf-8"))
        assert base["overall"]["ex"] < v1["overall"]["ex"]

    def test_all_clean_files_parse(self):
        bad = []
        for f in CLEAN.glob("*.json"):
            try:
                d = json.loads(f.read_text(encoding="utf-8"))
                assert "overall" in d
            except Exception as e:
                bad.append(f"{f.name}: {e}")
        assert not bad, f"损坏的评测结果文件：{bad}"


class TestResultFilesHealth:
    def test_all_result_files_parse(self):
        bad = []
        for f in RESULTS.glob("*.json"):
            try:
                d = json.loads(f.read_text(encoding="utf-8"))
                assert "overall" in d, "缺 overall"
                # 逐题明细：新版 runner 存 results，老版只存 failures（前 50 条摘要）
                assert "results" in d or "failures" in d, "既无 results 也无 failures"
            except Exception as e:
                bad.append(f"{f.name}: {e}")
        assert not bad, f"损坏的评测结果文件：{bad}"

    @pytest.mark.skipif(server is None, reason="dashboard/ 为本地组件（gitignore），fresh clone 跳过")
    def test_collect_eval_sees_all(self):
        # 看板数据源贯通：collect_eval（rglob 含子目录、跳非评测 JSON）与磁盘上
        # "带 overall 的评测形 JSON" 数量一致
        expected = 0
        for f in RESULTS.rglob("*.json"):
            try:
                d = json.loads(f.read_text(encoding="utf-8"))
                if isinstance(d, dict) and d.get("overall"):
                    expected += 1
            except Exception:
                pass
        assert expected > 0
        evals = server.collect_eval()
        assert len(evals) == expected
        by_file = {e["file"] for e in evals}
        assert "val240clean_plain_full" in by_file  # 子目录（现役考卷系）也在
