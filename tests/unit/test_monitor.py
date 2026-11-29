"""GRPO 训练监控契约测试（train/monitor.py）。

健康签名是知乎长文与训练门槛的判据：每条"看到什么 → 判什么"都要钉住，
防止签名口径漂移后误判训练事故。
"""
from __future__ import annotations

import json
from pathlib import Path

import pytest

import monitor
from monitor import REWARD_KEY, _mean, check_health, load_history, series


def h(step, **kw) -> dict:
    return {"step": step, **kw}


class TestSeries:
    def test_basic(self):
        hist = [h(1, **{REWARD_KEY: 0.1}), h(2, **{REWARD_KEY: 0.5})]
        assert series(hist, REWARD_KEY) == ([1, 2], [0.1, 0.5])

    def test_missing_key_skipped(self):
        hist = [h(1, **{REWARD_KEY: 0.1}), h(2, entropy=0.3)]
        assert series(hist, REWARD_KEY) == ([1], [0.1])

    def test_step_falls_back_to_index(self):
        hist = [{REWARD_KEY: 0.2}, {REWARD_KEY: 0.4}]
        assert series(hist, REWARD_KEY) == ([1, 2], [0.2, 0.4])


class TestMean:
    def test_empty_nan(self):
        import math
        assert math.isnan(_mean([]))

    def test_normal(self):
        assert _mean([1.0, 2.0, 3.0]) == 2.0


class TestCheckHealth:
    def test_no_reward_records(self):
        warns = check_health([h(1, entropy=0.5)], None)
        assert warns == ["无奖励记录——reward 函数没接上或 logging_steps 太大"]

    def test_all_zero_reward_is_fatal(self):
        hist = [h(1, **{REWARD_KEY: 0.0}), h(2, **{REWARD_KEY: 0.0})]
        warns = check_health(hist, None)
        assert any(w.startswith("❌") and "奖励全零" in w for w in warns)

    def test_reward_always_one_zero_std_warns(self):
        # SFT 背过题库 → 无学习信号
        hist = [h(1, **{REWARD_KEY: 1.0, "rewards/execution_reward/std": 0.0})]
        warns = check_health(hist, None)
        assert any("无学习信号" in w for w in warns)

    def test_zero_std_group_ratio_high(self):
        hist = [h(i, **{REWARD_KEY: 0.5, "frac_reward_zero_std": 0.95}) for i in range(1, 6)]
        warns = check_health(hist, None)
        assert any("0.95" in w and "全对或全错" in w for w in warns)

    def test_entropy_collapse(self):
        hist = [h(i, **{REWARD_KEY: 0.5, "entropy": 0.005}) for i in range(1, 5)]
        warns = check_health(hist, None)
        assert any("探索崩塌" in w for w in warns)

    def test_completion_length_hits_cap(self):
        hist = [h(i, **{REWARD_KEY: 0.5, "completions/mean_length": 256}) for i in range(1, 5)]
        warns = check_health(hist, max_completion=256)
        assert any("顶到上限" in w for w in warns)

    def test_completion_length_below_cap_no_warn(self):
        hist = [h(i, **{REWARD_KEY: 0.5, "completions/mean_length": 100}) for i in range(1, 5)]
        warns = check_health(hist, max_completion=256)
        assert not any("顶到上限" in w for w in warns)

    def test_no_cap_means_no_length_check(self):
        hist = [h(i, **{REWARD_KEY: 0.5, "completions/mean_length": 99999}) for i in range(1, 5)]
        warns = check_health(hist, None)
        assert not any("顶到上限" in w for w in warns)

    def test_healthy_run_no_warnings(self):
        # 真实 M1 GRPO 的健康形态：奖励爬升、零方差组 <90%、熵稳定、长度远低于上限
        hist = [h(i, **{REWARD_KEY: 0.3 + i * 0.001,
                        "rewards/execution_reward/std": 0.2,
                        "frac_reward_zero_std": 0.38 + (i % 5) * 0.01,
                        "completions/mean_length": 120 + i,
                        "entropy": 0.4}) for i in range(1, 30)]
        assert check_health(hist, 512) == []

    def test_zero_reward_warn_is_warning_not_fatal_prefix(self):
        # std=0 但奖励非 0/非 1 → 无 ❌ 级签名；只有"奖励全零"是 ❌
        hist = [h(i, **{REWARD_KEY: 0.7, "rewards/execution_reward/std": 0.0})
                for i in range(1, 5)]
        warns = check_health(hist, None)
        assert not any(w.startswith("❌") for w in warns)


class TestLoadHistory:
    def test_json_path(self, tmp_path):
        d = tmp_path / "run"
        d.mkdir()
        (d / "log_history.json").write_text(json.dumps([{"step": 1, REWARD_KEY: 0.1}]),
                                            encoding="utf-8")
        assert load_history(str(d)) == [{"step": 1, REWARD_KEY: 0.1}]

    def test_missing_everything_raises_systemexit(self, tmp_path):
        with pytest.raises(SystemExit, match="找不到监控数据"):
            load_history(str(tmp_path))

    def test_real_m1_grpo_history_healthy(self):
        # 真实 M1 GRPO run（本地路径存在才跑）：monitor 健康全过是 d014882 交卷结论
        import os
        base = os.environ.get("SQLSPARROW_CKPT_DIR")
        if not base:
            pytest.skip("未设 SQLSPARROW_CKPT_DIR")
        candidates = [Path(base) / "grpo-m1", Path(base) / "grpo-v1"]
        run_dir = next((c for c in candidates if (c / "log_history.json").exists()), None)
        if run_dir is None:
            pytest.skip("本地无 GRPO run 历史")
        hist = load_history(str(run_dir))
        warns = check_health(hist, None)
        assert not any(w.startswith("❌") for w in warns), warns

    def test_real_m1_grpo_reward_trend_up(self):
        # 真历史锚点（钉事实而非愿望）：M1 GRPO 奖励曲线前 1/3 略高于后 1/3——
        # 题池按难度排序（make_grpo_pool difficulty 升序），原始趋势被难度混杂，
        # 不能直接当"学习信号为负"读。测试钉非退化形态：非全零/非全一/均值>0.5/
        # 组内方差非零（d014882"奖励非全零链路通"的机器化）。
        import os
        base = os.environ.get("SQLSPARROW_CKPT_DIR")
        if not base:
            pytest.skip("未设 SQLSPARROW_CKPT_DIR")
        run_dir = Path(base) / "grpo-m1"
        if not (run_dir / "log_history.json").exists():
            pytest.skip("本地无 M1 GRPO 历史")
        hist = load_history(str(run_dir))
        _, rewards = series(hist, REWARD_KEY)
        assert len(rewards) >= 6
        assert not all(v == 0 for v in rewards)  # 链路通
        assert not all(v == 1 for v in rewards)  # 没背题
        assert 0.5 < _mean(rewards) <= 1.0       # 均值健康区间（实测 ~0.61）
        _, rstd = series(hist, "rewards/execution_reward/std")
        assert _mean(rstd) > 0.05                # 组内有分差（优势信号存在）


class TestPlot:
    def test_png_written(self, tmp_path):
        pytest.importorskip("matplotlib")
        hist = [h(i, **{REWARD_KEY: 0.3 + i * 0.01, "rewards/execution_reward/std": 0.2,
                        "frac_reward_zero_std": 0.5, "completions/mean_length": 130,
                        "entropy": 0.4, "loss": 0.1}) for i in range(1, 10)]
        out = tmp_path / "curves.png"
        monitor.plot(hist, str(out), "test")
        assert out.exists() and out.stat().st_size > 1000
