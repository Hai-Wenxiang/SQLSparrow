"""SQLSparrow GRPO 训练监控读图（阶段 3.3）：奖励曲线 / 健康信号 / 失败签名。

输入 = train/grpo.py 的输出目录（读 <dir>/log_history.json；缺失时回退读
<dir>/logs/ 下的 tensorboard 事件文件）。产出：
  1. 控制台摘要（首末段对比 + 关键指标走势）
  2. 健康检查——已知失败签名逐条对照（见 _check_health）
  3. PNG 四联图（--png）：奖励均值±std / 零方差组占比+补全长度 / 熵 / loss+grad_norm
     ——知乎长文与 README 的素材直接从这里出图。

用法：
  .venv/Scripts/python train/monitor.py <data-drive>/checkpoints/smoke-grpo-base
  .venv/Scripts/python train/monitor.py <dir> --png curve.png
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

# 关注的指标（log_history 键 → 展示名）；loss/grad_norm/lr 逐条记录都可能有
REWARD_KEY = "rewards/execution_reward/mean"
REWARD_STD_KEY = "rewards/execution_reward/std"
ZERO_STD_KEY = "frac_reward_zero_std"
LEN_KEY = "completions/mean_length"
ENTROPY_KEY = "entropy"


def load_history(run_dir: str) -> list[dict]:
    d = Path(run_dir)
    j = d / "log_history.json"
    if j.exists():
        return json.loads(j.read_text(encoding="utf-8"))
    ev = sorted((d / "logs").glob("events.out.tfevents.*")) if (d / "logs").exists() else []
    if ev:
        from tensorboard.backend.event_processing.event_accumulator import EventAccumulator

        acc = EventAccumulator(str(d / "logs")); acc.Reload()
        keys = {REWARD_KEY, REWARD_STD_KEY, ZERO_STD_KEY, LEN_KEY, ENTROPY_KEY,
                "loss", "grad_norm", "step"}
        hist: dict[int, dict] = {}
        for tag in acc.Tags().get("scalars", []):
            norm = tag.removeprefix("train/")  # transformers 5.17 的 TB tag 带 train/ 前缀
            if norm not in keys:
                continue
            for p in acc.Scalars(tag):
                hist.setdefault(p.step, {})[norm] = p.value
        out = [dict(step=s, **v) for s, v in sorted(hist.items())]
        if out:
            return out
    raise SystemExit(f"找不到监控数据：{j} 与 {d}/logs/ 均不存在/为空")


def series(hist: list[dict], key: str) -> tuple[list, list]:
    pts = [(h.get("step") or i + 1, h[key]) for i, h in enumerate(hist) if key in h]
    return [p[0] for p in pts], [p[1] for p in pts]


def _mean(v: list) -> float:
    return sum(v) / len(v) if v else float("nan")


def check_health(hist: list[dict], max_completion: int | None) -> list[str]:
    """已知失败签名（每条 = 看到什么 → 判什么 → 怎么办）。返回告警列表。"""
    warns: list[str] = []
    _, reward = series(hist, REWARD_KEY)
    _, rstd = series(hist, REWARD_STD_KEY)
    _, zstd = series(hist, ZERO_STD_KEY)
    _, clen = series(hist, LEN_KEY)
    _, ent = series(hist, ENTROPY_KEY)
    if not reward:
        return ["无奖励记录——reward 函数没接上或 logging_steps 太大"]
    if all(v == 0 for v in reward):
        warns.append("❌ 奖励全零：奖励函数/模板断裂（对照 train/reward.py 自检 + raw prompt 直发）")
    if reward and all(v == 1 for v in reward) and rstd and all(v == 0 for v in rstd):
        warns.append("⚠️ 奖励恒 1 且 std=0：训练数据被 SFT 背过，无学习信号（换非过拟合起点/新题）")
    if zstd and _mean(zstd) > 0.9:
        warns.append(f"⚠️ 零方差组占比均值 {_mean(zstd):.2f}：>90% 的组全对或全错，组内无优势信号"
                     "——数据难度要往模型当前能力边缘配（题目太难/太易都这样）")
    if ent and _mean(ent) < 0.01:
        warns.append(f"⚠️ 熵均值 {_mean(ent):.4f}：策略近确定性，探索崩塌（升温度/降学习率）")
    if max_completion and clen and max(clen) >= max_completion * 0.95:
        warns.append(f"⚠️ 补全长度顶到上限 {max_completion}：疑似 <think> 占满/输出截断"
                     "（检查 prompt 是否预渲染 enable_thinking=False）")
    return warns


def plot(hist: list[dict], out_png: str, title: str) -> None:
    import matplotlib

    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    fig, axes = plt.subplots(2, 2, figsize=(11, 7))
    fig.suptitle(title)
    x, r = series(hist, REWARD_KEY)
    _, rs = series(hist, REWARD_STD_KEY)
    axes[0][0].plot(x, r, "o-", color="tab:green", label="reward mean")
    if rs:
        lo = [a - b for a, b in zip(r[:len(rs)], rs)]
        hi = [a + b for a, b in zip(r[:len(rs)], rs)]
        axes[0][0].fill_between(x[:len(rs)], lo, hi, alpha=0.2, color="tab:green", label="±std")
    axes[0][0].set_title("执行奖励"); axes[0][0].legend(); axes[0][0].grid(alpha=0.3)
    for key, ax, color, name in ((ZERO_STD_KEY, axes[0][1], "tab:red", "frac_reward_zero_std"),
                                 (LEN_KEY, axes[1][0], "tab:blue", "completion len")):
        xs, ys = series(hist, key)
        if ys:
            ax.plot(xs, ys, "o-", color=color); ax.set_title(name); ax.grid(alpha=0.3)
    for key in ("entropy", "loss"):
        xs, ys = series(hist, key)
        if ys:
            axes[1][1].plot(xs, ys, "o-", label=key)
    axes[1][1].legend(); axes[1][1].grid(alpha=0.3); axes[1][1].set_title("entropy / loss")
    fig.tight_layout()
    fig.savefig(out_png, dpi=130)
    print(f"[monitor] 曲线图 → {out_png}")


def main() -> None:
    ap = argparse.ArgumentParser(description="GRPO 训练读图与健康检查")
    ap.add_argument("run_dir", help="grpo.py 输出目录")
    ap.add_argument("--png", default=None, help="输出 PNG 路径（缺省 <run_dir>/curves.png）")
    ap.add_argument("--max-completion", type=int, default=None, help="训练时的 max_completion_length（截断检查用）")
    a = ap.parse_args()

    hist = load_history(a.run_dir)
    n = len(hist)
    def seg(key: str, lo: int, hi: int) -> str:
        vals = [h[key] for h in hist if key in h][lo:hi]
        return f"{_mean(vals):.3f}" if vals else "—"
    print(f"===== GRPO 读图：{a.run_dir}（{n} 个日志点）=====")
    print(f"奖励均值    前1/3={seg(REWARD_KEY, 0, n // 3)}  后1/3={seg(REWARD_KEY, 2 * n // 3, n)}")
    print(f"奖励std     前1/3={seg(REWARD_STD_KEY, 0, n // 3)}  后1/3={seg(REWARD_STD_KEY, 2 * n // 3, n)}")
    print(f"零方差组    前1/3={seg(ZERO_STD_KEY, 0, n // 3)}  后1/3={seg(ZERO_STD_KEY, 2 * n // 3, n)}")
    print(f"补全长度    前1/3={seg(LEN_KEY, 0, n // 3)}  后1/3={seg(LEN_KEY, 2 * n // 3, n)}")
    print(f"熵          前1/3={seg(ENTROPY_KEY, 0, n // 3)}  后1/3={seg(ENTROPY_KEY, 2 * n // 3, n)}")
    warns = check_health(hist, a.max_completion)
    print("--- 健康检查 ---" if warns else "--- 健康检查：全部通过 ✓ ---")
    for w in warns:
        print("  " + w)
    png = a.png or str(Path(a.run_dir) / "curves.png")
    plot(hist, png, Path(a.run_dir).name)
    sys.exit(1 if any(w.startswith("❌") for w in warns) else 0)


if __name__ == "__main__":
    main()
