#!/usr/bin/env python3
"""Windows 原生一键脚本（M1 三臂 SFT，无需 WSL2）：渲染 → 环境 → 训练 → val238 评测。

口径与 Linux 版 run_m1.sh 完全一致（同冻结快照/同配方/同考卷），结果可横向对比。
项目训练机器就是 Windows 3060 原生训练的实证（SFT v1/v1.5、GRPO 全走原生 venv）。

前置：NVIDIA 驱动（nvidia-smi 右上角 CUDA Version ≥ 13.0）+ Python 3.12（勾 Add to PATH）。
用法：python run_m1_win.py plain_full|plain_sub|chain_sub
      OOM 降配：--batch-size 2 --grad-accum 2（~10GB）或 --batch-size 1 --grad-accum 4（~8GB）
"""
from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path

BUNDLE = Path(__file__).resolve().parent
ARMS = ("plain_full", "plain_sub", "chain_sub")
TUNA = "https://pypi.tuna.tsinghua.edu.cn/simple"
PYTORCH_CU130 = "https://download.pytorch.org/whl/cu130"


def sh(cmd: list, **kw) -> None:
    print("+", " ".join(map(str, cmd)), flush=True)
    subprocess.run([str(c) for c in cmd], check=True, **kw)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("arm", choices=ARMS)
    ap.add_argument("--batch-size", type=int, default=4)
    ap.add_argument("--grad-accum", type=int, default=1)
    ap.add_argument("--save-steps", type=int, default=250)
    ap.add_argument("--max-hours", type=float, default=0,
                    help=">0 时满时停车存 checkpoint；下一段同命令加 --resume 续跑，效果与连续一致")
    ap.add_argument("--resume", action="store_true")
    a = ap.parse_args()

    if not (BUNDLE / "base").exists():
        sys.exit('❌ 缺 base/（基座权重）。拉取：scp -r root@<ALI_HOST>:/root/workspace/proj03/models/Qwen3-1.7B base')
    if not (BUNDLE / "MANIFEST.txt").exists():
        sys.exit("❌ 缺 MANIFEST.txt（快照校验文件）——包不完整，重新 pull")

    # 1) 三臂渲染（同源冻结快照）
    sh([sys.executable, BUNDLE / "gen_render.py",
        "--train", BUNDLE / "data" / "train.jsonl", "--out-dir", BUNDLE / "data"])
    train_file = BUNDLE / "data" / f"train_{a.arm}.jsonl"
    if not train_file.exists() or train_file.stat().st_size == 0:
        sys.exit(f"❌ 臂 {a.arm} 数据文件缺失或为空（0 条）——数据缺 reasoning 字段或快照为空")

    # 2) 环境（Windows 锁版：requirements.lock.txt 本就生成于 Windows 训练机器，含 triton-windows，
    #     原样安装即可；torch cu130 走 pytorch 官方索引双索引——清华镜像没有 +cu130 本地版）
    venv = BUNDLE / ".venv"
    vpy = venv / "Scripts" / "python.exe"
    if not vpy.exists():
        sh([sys.executable, "-m", "venv", venv])
    sh([vpy, "-m", "pip", "install", "-r", BUNDLE / "requirements.lock.txt",
        "--index-url", PYTORCH_CU130, "--extra-index-url", TUNA],
       stdout=subprocess.DEVNULL)
    # 防 CPU torch 偷换（unsloth 著名坑）：版本必须带 +cu130 且 CUDA 可用
    r = subprocess.run([vpy, "-c",
                        "import torch;print(torch.__version__, torch.cuda.is_available())"],
                       capture_output=True, text=True)
    out = (r.stdout or "").strip()
    print("torch 自检：", out)
    if "+cu130" not in out or not out.endswith("True"):
        sys.exit(f"❌ torch 环境异常（{out or r.stderr}）——删 .venv 重装并检查索引参数/驱动")

    # 3) 训练（sft-v1.5 同配方；显存不够用 --batch-size/--grad-accum 降配，别 offload）
    out_dir = BUNDLE / "checkpoints" / f"sft-{a.arm}"
    sh([vpy, BUNDLE / "train" / "sft.py", "--model", BUNDLE / "base",
        "--data", train_file, "--corpus-dir", BUNDLE / "corpus",
        "--out", out_dir, "--epochs", 2, "--batch-size", a.batch_size,
        "--seq-len", 2048, "--grad-accum", a.grad_accum, "--demo",
        "--save-steps", a.save_steps,
        *([] if a.max_hours <= 0 else ["--max-hours", a.max_hours]),
        *(["--resume"] if a.resume else [])])

    # 4) 冻结考卷 val238 评测
    (BUNDLE / "results").mkdir(exist_ok=True)
    sh([vpy, BUNDLE / "eval" / "runner.py", "--backend", "transformers",
        "--model", BUNDLE / "base", "--adapter", out_dir,
        "--samples", BUNDLE / "data" / "val.jsonl", "--corpus-dir", BUNDLE / "corpus",
        "--out", BUNDLE / "results" / f"val238_{a.arm}.json"])

    print(f"\n✅ {a.arm} 完成。交卷：python tools/taskctl.py done <你的任务ID> --result-dir results/")


if __name__ == "__main__":
    main()
