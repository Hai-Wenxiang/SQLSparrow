#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""SQLSparrow scaling 曲线图（val240clean EX vs 训练条数，log2 横轴）。

数据写活：读同目录 data_points.json（M3 出分后把 future 里的 null 换成分数，
重跑本脚本即得新图；highlight 键指定发布锚高亮点 x）。

用法：
    python plot_scaling.py                     # 浅色 + 深色各出一张 → results/
    python plot_scaling.py --theme light       # 只出浅色
    python plot_scaling.py --data 其他.json --out-dir 其他目录

产物：
    scaling.png       浅色版（GitHub README 默认主题）
    scaling_dark.png  深色版（GitHub 深色主题，配合 <picture> 标签切换）
两版均 ≥1600px 宽。
"""
import argparse
import json
import shutil
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import FixedLocator, FixedFormatter

# 中文字体（Windows：微软雅黑；缺字体时回退黑体，跨平台可改此列表）
plt.rcParams["font.sans-serif"] = ["Microsoft YaHei", "SimHei", "Noto Sans CJK SC",
                                   "PingFang SC", "sans-serif"]
plt.rcParams["axes.unicode_minus"] = False

# ---------------------------------------------------------------- 主题（GitHub 双主题配色）
THEMES = {
    "light": {
        "bg": "#ffffff", "fg": "#1f2328", "grid": "#d8dee4",
        "overall": "#0969da", "pinyin": "#bc4c00", "base": "#57606a",
        "future_line": "#8c959f", "sub": "#59636e",
    },
    "dark": {
        "bg": "#0d1117", "fg": "#e6edf3", "grid": "#30363d",
        "overall": "#58a6ff", "pinyin": "#ffa657", "base": "#8b949e",
        "future_line": "#6e7681", "sub": "#9198a1",
    },
}

FIGSIZE = (12.8, 7.0)   # × dpi 150 → 1920×1050 px（≥1600 达标）
DPI = 150


def load_data(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def draw(theme: str, data: dict, out_png: Path):
    t = THEMES[theme]
    fig, ax = plt.subplots(figsize=FIGSIZE, dpi=DPI)
    fig.patch.set_facecolor(t["bg"])
    ax.set_facecolor(t["bg"])

    xs_all, ys_all = [], []          # 自动定坐标范围用
    plotted_labels = []

    # ---- 基座水平虚线（最先画，垫底；带图例条目）----
    base = data.get("base_val240clean", data.get("base_val238"))
    ax.axhline(base, ls=(0, (6, 4)), lw=1.6, color=t["base"], alpha=0.9, zorder=2,
               label=f"基座零样本（{base:.1f}%）")
    plotted_labels.append(f"基座零样本（{base:.1f}%）")

    # ---- 未来里程碑：有分连虚线段+空心点；没分画竖直引导线留空 ----
    future = data.get("future", {})
    for name, (fx, fy) in future.items():
        if fy is not None:
            last_x = data["overall"][-1][0]
            ax.plot([last_x, fx], [data["overall"][-1][1], fy],
                    ls="--", lw=1.6, color=t["overall"], alpha=0.55, zorder=3)
            ax.plot(fx, fy, "o", ms=11, mfc=t["bg"], mec=t["overall"],
                    mew=2.0, zorder=6)
            ax.annotate(f"{fy:.1f}", (fx, fy), textcoords="offset points",
                        xytext=(0, 12), ha="center", fontsize=11.5,
                        color=t["overall"], fontweight="bold")
            label = name
        else:
            ax.axvline(fx, ls=(0, (4, 4)), lw=1.3, color=t["future_line"],
                       alpha=0.8, zorder=2)
            ax.annotate(f"{name} 待跑", (fx, 1.0), xycoords=("data", "axes fraction"),
                        xytext=(0, -14), textcoords="offset points",
                        ha="center", va="top", fontsize=11,
                        color=t["sub"], fontstyle="italic")
            label = f"{name}（待跑）"
        plotted_labels.append(label)
        xs_all.append(fx)

    # ---- 两条实线：整体 EX / 拼音 EX ----
    series = [("overall", "整体 EX", t["overall"], True)]
    if "pinyin" in data:
        series.append(("pinyin", "拼音 EX", t["pinyin"], False))
    for key, label, color, is_overall in series:
        pts = data[key]
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        ax.plot(xs, ys, "-o", lw=2.6, ms=9, color=color, zorder=5,
                markerfacecolor=color, markeredgecolor=t["bg"], markeredgewidth=1.4,
                label=label)
        plotted_labels.insert(-1 if key == "overall" else len(plotted_labels), label)
        for x, y in zip(xs, ys):
            off = (0, 13) if is_overall else (0, -19)
            ax.annotate(f"{y:.1f}", (x, y), textcoords="offset points",
                        xytext=off, ha="center",
                        fontsize=11.5, color=color, fontweight="bold")
        xs_all.extend(xs)
        ys_all.extend(ys)
        ys_all.append(base)

    # 拼音故事线标注（仅当数据含拼音序列时渲染）
    py = data.get("pinyin")
    if py:
        y_text = base + (py[1][1] - base) * 0.28
        x_text = py[1][0] * 1.9
        ax.annotate(f"拼音子集 {py[0][1]:.1f} → {py[-1][1]:.1f}：口音断层被数据量抹平",
                    xy=(py[1][0], py[1][1]), xytext=(x_text, y_text),
                    fontsize=11, color=t["pinyin"],
                    arrowprops=dict(arrowstyle="->", color=t["pinyin"], lw=1.2,
                                    connectionstyle="arc3,rad=-0.15"),
                    ha="center")

    # ---- 坐标轴 ----
    ax.set_xscale("log", base=2)
    pyx = {p[0] for p in data["pinyin"]} if "pinyin" in data else set()
    tick_xs = sorted({p[0] for p in data["overall"]} | pyx
                     | {fx for fx, _ in future.values()})
    ax.xaxis.set_major_locator(FixedLocator(tick_xs))
    ax.xaxis.set_major_formatter(FixedFormatter([f"{x:,}" for x in tick_xs]))
    ax.minorticks_off()
    ax.set_xlabel("训练条数（log$_2$ 刻度）", fontsize=13, color=t["fg"], labelpad=10)
    ax.set_ylabel("val240clean EX（%）", fontsize=13, color=t["fg"], labelpad=10)

    pad = (max(xs_all) / min(xs_all)) ** 0.06
    ax.set_xlim(min(xs_all) / pad, max(xs_all) * pad)
    ymin, ymax = min(ys_all), max(ys_all)
    span = ymax - ymin
    ax.set_ylim(ymin - span * 0.22, ymax + span * 0.30)

    ax.grid(True, which="major", color=t["grid"], lw=0.8, alpha=0.7, zorder=1)
    ax.tick_params(colors=t["fg"], labelsize=11.5)
    for spine in ax.spines.values():
        spine.set_color(t["grid"])

    ax.legend(loc="lower right", fontsize=12, framealpha=0.12,
              facecolor=t["fg"], labelcolor=t["fg"],
              edgecolor=t["grid"], handlelength=2.2)

    # 发布锚高亮：空心外环（highlight 键指定 x，默认最后一点）
    hx = data.get("highlight")
    m1x, m1y = next((p for p in data["overall"] if p[0] == hx), data["overall"][-1])
    ax.plot(m1x, m1y, "o", ms=17, mfc="none", mec=t["overall"], mew=1.6,
            alpha=0.75, zorder=4)

    fig.suptitle("SQLSparrow 数据规模 → val240clean EX scaling",
                 fontsize=17, fontweight="bold", color=t["fg"], y=0.965)
    ax.set_title("Qwen3-1.7B 中文 text-to-SQL · QLoRA SFT · val240clean 冻结考卷 · 全部为同口径实测",
                 fontsize=11.5, color=t["sub"], pad=14)

    fig.tight_layout(rect=(0, 0, 1, 0.96))
    out_png.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(out_png, dpi=DPI, facecolor=t["bg"])
    plt.close(fig)

    from matplotlib.image import imread
    h, w = imread(out_png).shape[:2]
    print(f"[{theme}] → {out_png}  ({w}×{h}px)")
    return out_png


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--data", default=str(Path(__file__).parent / "data_points.json"))
    ap.add_argument("--out-dir", default=str(Path(__file__).parent / "results"))
    ap.add_argument("--theme", choices=["light", "dark", "both"], default="both")
    args = ap.parse_args()

    data = load_data(Path(args.data))
    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    themes = ["light", "dark"] if args.theme == "both" else [args.theme]
    for th in themes:
        name = "scaling.png" if th == "light" else "scaling_dark.png"
        draw(th, data, out_dir / name)

    # 数据与脚本随图入库，保证 results/ 自洽可复现
    data_dst = out_dir / "data_points.json"
    if Path(args.data).resolve() != data_dst.resolve():
        shutil.copy(args.data, data_dst)
        print(f"data → {data_dst}")


if __name__ == "__main__":
    main()
