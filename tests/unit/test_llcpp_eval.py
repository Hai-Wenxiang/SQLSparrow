"""llama.cpp 版本对照评测器契约测试（tools/task_bundles/llcpp_eval.py 的 compare）。

compare 是版本对照实验的汇总器（T-EXP-LLCPP 定位运行时掉分的工具链一环）：
以第一个文件为基线，算各版本 EX 与相对基线的 pp 差。
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pytest

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "tools" / "task_bundles"))

import llcpp_eval
from llcpp_eval import compare


def write_run(tmp_path, tag, ex, n=238, build=None):
    p = tmp_path / f"{tag}.json"
    p.write_text(json.dumps({"tag": tag, "ex": ex, "n": n, "ok": round(ex * n),
                             "build_info": build or {"version": tag}},
                            ensure_ascii=False), encoding="utf-8")
    return str(p)


class TestCompare:
    def test_delta_pp_against_first_baseline(self, tmp_path):
        # 第一个文件 = 基线：b12377（好版本）0.635 → latest 掉到 0.478 = -15.7pp
        base = write_run(tmp_path, "b12377", 0.635)
        new = write_run(tmp_path, "latest", 0.478)
        r = compare([base, new])
        assert r["compare_of"] == ["b12377", "latest"]
        assert r["ex"] == {"b12377": 0.635, "latest": 0.478}
        assert r["delta_pp"] == {"latest": -15.7}
        assert r["n"] == 238

    def test_baseline_not_in_delta(self, tmp_path):
        # 基线自身不进 delta（对自己没意义）
        base = write_run(tmp_path, "a", 0.5)
        r = compare([base])
        assert r["delta_pp"] == {}

    def test_multiple_versions(self, tmp_path):
        files = [write_run(tmp_path, t, e) for t, e in
                 (("b12377", 0.64), ("b12391", 0.48), ("latest", 0.52))]
        r = compare(files)
        assert r["delta_pp"] == {"b12391": -16.0, "latest": -12.0}

    def test_build_info_collected_per_run(self, tmp_path):
        files = [write_run(tmp_path, "a", 0.5, build={"commit": "x1"}),
                 write_run(tmp_path, "b", 0.5, build={"commit": "x2"})]
        r = compare(files)
        assert r["build_info"]["a"]["commit"] == "x1"
        assert r["build_info"]["b"]["commit"] == "x2"

    def test_positive_delta_when_new_version_fixes(self, tmp_path):
        # 掉分随新版本消失 = 运行时 bug 实锤（note 的判据方向）
        files = [write_run(tmp_path, "bad", 0.48), write_run(tmp_path, "fixed", 0.635)]
        assert compare(files)["delta_pp"] == {"fixed": 15.5}
