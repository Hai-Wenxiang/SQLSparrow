"""T-ENG-GRPO-MAXHOURS 契约测试：grpo.py 的 --max-hours 必须真停车、真存档。

背景（GRPO-V2 夜跑实测踩坑）：修复前 grpo.py 只往 GRPOConfig 塞 max_time，TRL 1.15 的
GRPOTrainer 不执行该参数 → --max-hours 静默失效，分段接力退化为外层 timeout 硬杀。
修复 = 移植 sft.py 的 MaxHoursCallback（88b180c 机制），停车存完整 checkpoint。

纯逻辑测试：假 state/control 驱动回调 + mock trainer 记录存档调用；另两条源码级钉子
防行为漂移（注册守卫存在 / max_time 死代码不复活）。
"""
from __future__ import annotations

import time
from pathlib import Path
from types import SimpleNamespace

import grpo
from grpo import MaxHoursCallback

SRC = Path(grpo.__file__).read_text(encoding="utf-8")


def _cb(max_hours=1.0, trainer=None):
    return MaxHoursCallback(max_hours, trainer)


def _run_steps(cb, steps, max_steps=100, gap=None):
    """驱动 on_train_begin → N 次 on_step_end。gap：模拟已流逝秒数（改 t0）。"""
    state = SimpleNamespace(global_step=0, max_steps=max_steps)
    control = SimpleNamespace(should_training_stop=False)
    cb.on_train_begin(None, state, control)
    if gap is not None:
        cb.t0 = time.monotonic() - gap
    for _ in range(steps):
        state.global_step += 1
        cb.on_step_end(None, state, control)
    return state, control


def test_stop_at_deadline():
    cb = _cb(1.0)
    state, control = _run_steps(cb, steps=5, gap=3601)  # 满 1h
    assert control.should_training_stop is True
    assert cb.stopped_by_time is True


def test_no_stop_before_deadline():
    cb = _cb(1.0)
    state, control = _run_steps(cb, steps=5, gap=60)  # 才 1 分钟
    assert control.should_training_stop is False
    assert cb.stopped_by_time is False


def test_no_stop_at_natural_end():
    """global_step == max_steps（最后一步）：守卫拦截，不设停车标志
    （自然结束时 trainer 收尾即可，callback 不重复存档）。"""
    calls = []

    class FakeTrainer:
        model = object()

        def _save_checkpoint(self, model, trial=None):
            calls.append(1)

    cb = MaxHoursCallback(1.0, FakeTrainer())
    state = SimpleNamespace(global_step=3, max_steps=3)
    control = SimpleNamespace(should_training_stop=False)
    cb.on_train_begin(None, state, control)
    cb.t0 = time.monotonic() - 3601  # 时间已满
    cb.on_step_end(None, state, control)
    assert control.should_training_stop is False  # global_step < max_steps 不成立 → 守卫拦截
    assert cb.stopped_by_time is False
    cb.on_train_end(SimpleNamespace(output_dir="out"), state, control)
    assert calls == []  # 自然结束不额外存档


def test_zero_hours_disables():
    cb = _cb(0.0)
    state, control = _run_steps(cb, steps=5, gap=7200)
    assert control.should_training_stop is False


def test_save_checkpoint_on_train_end():
    calls = []

    class FakeTrainer:
        model = object()

        def _save_checkpoint(self, model, trial=None):
            calls.append((model, trial))

    cb = MaxHoursCallback(1.0, FakeTrainer())
    state, control = _run_steps(cb, steps=7, gap=3601)
    assert control.should_training_stop is True
    args = SimpleNamespace(output_dir="out")
    cb.on_train_end(args, state, control)
    assert len(calls) == 1
    ck = Path("out") / f"checkpoint-{state.global_step}"
    assert ck.name == "checkpoint-7"


def test_source_registration_guard():
    """源码钉子：注册必须在 args.max_hours > 0 守卫之下（与 sft.py 对齐）。"""
    assert "if args.max_hours > 0:" in SRC
    assert "trainer.add_callback(MaxHoursCallback(args.max_hours, trainer))" in SRC


def test_source_no_max_time_injection():
    """源码钉子：max_time 死代码不得复活（TRL 1.15 不执行；墙钟硬断会跳过存档）。"""
    assert 'cfg_kwargs["max_time"]' not in SRC
    assert '"max_time" in inspect.signature' not in SRC
