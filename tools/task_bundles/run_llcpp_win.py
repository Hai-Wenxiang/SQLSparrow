#!/usr/bin/env python3
"""Windows 原生一键脚本（T-EXP-LLCPP，无需 WSL）：构建两版 llama-server → 跑 val238 → 对比报告。

前置（一次性安装）：
  1) Python 3.10+（python.org 安装包，勾选 Add to PATH）
  2) CMake + VS 2022 Build Tools 的 C++ 工作负载（~7GB）：
       winget install Microsoft.VisualStudio.2022.BuildTools --override "--add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
     （或到 visualstudio.microsoft.com 手动下载，勾选「使用 C++ 的桌面开发」）
  3) pypi 清华镜像可达（装 transformers/tokenizers ~50MB，无 torch）

用法：
  python run_llcpp_win.py                # 全流程（首次构建 ~20-40 分钟）
  python run_llcpp_win.py --skip-build   # 复用上次构建结果，直接评测

与 Linux 版（run_llcpp.sh）完全同口径：贪心 + raw prompt + val238 冻结考卷，
结果可直接横向对比、也可与 Linux 机器的结果合看。
"""
from __future__ import annotations

import argparse
import os
import subprocess
import sys
import tarfile
import time
import urllib.request
from pathlib import Path

BUNDLE = Path(__file__).resolve().parent
BUILDS = ["b12377", "b12391"]
TUNA = "https://pypi.tuna.tsinghua.edu.cn/simple"


def sh(cmd: list, **kw) -> None:
    print("+", " ".join(map(str, cmd)), flush=True)
    subprocess.run([str(c) for c in cmd], check=True, **kw)


def extract_sources() -> None:
    for v in BUILDS:
        tgz = BUNDLE / "src" / f"llama.cpp-{v}.tar.gz"
        d = BUNDLE / "runs" / f"llama.cpp-{v}"
        if (d / "CMakeLists.txt").exists():
            continue
        if not tgz.exists():
            sys.exit(f"❌ 缺源码包 {tgz}")
        print(f"解压 {tgz.name} …")
        d.mkdir(parents=True, exist_ok=True)
        with tarfile.open(tgz) as tf:
            tf.extractall(d, filter="data")
        inner = d / f"llama.cpp-{v}"
        for p in inner.iterdir():          # GitHub 归档带顶层目录，拍平
            p.rename(d / p.name)
        inner.rmdir()


def build(skip: bool) -> None:
    for v in BUILDS:
        d = BUNDLE / "runs" / f"llama.cpp-{v}"
        exe = d / "build" / "bin" / "Release" / "llama-server.exe"
        if exe.exists():
            print(f"✓ {v} 已构建（{exe}）")
            continue
        if skip:
            sys.exit(f"❌ {v} 未构建且指定了 --skip-build")
        print(f"构建 {v}（首次 ~10-20 分钟/版）…")
        sh(["cmake", "-S", d, "-B", d / "build",
            "-DGGML_CUDA=OFF", "-DLLAMA_CURL=OFF"])
        sh(["cmake", "--build", d / "build", "--config", "Release",
            "--target", "llama-server"])


def setup_venv() -> Path:
    venv = BUNDLE / ".venv"
    vpy = venv / "Scripts" / "python.exe"
    if not vpy.exists():
        sh([sys.executable, "-m", "venv", venv])
    sh([vpy, "-m", "pip", "install", "-r", BUNDLE / "requirements_llcpp.txt",
        "-i", TUNA], stdout=subprocess.DEVNULL)
    return vpy


def wait_healthy(url: str, timeout_s: int = 180) -> None:
    deadline = time.time() + timeout_s
    while time.time() < deadline:
        try:
            with urllib.request.urlopen(url, timeout=3) as r:
                if r.status == 200:
                    return
        except Exception:
            time.sleep(2)
    sys.exit(f"❌ llama-server 180s 未就绪：{url}")


def evaluate(vpy: Path) -> None:
    (BUNDLE / "results").mkdir(exist_ok=True)
    env = {**os.environ, "HF_HUB_OFFLINE": "1"}
    gguf = BUNDLE / "model" / "sparrowsql-v0.1-Q4_K_M.gguf"
    port = 8081
    for v in BUILDS:
        exe = BUNDLE / "runs" / f"llama.cpp-{v}" / "build" / "bin" / "Release" / "llama-server.exe"
        print(f"起 {v} 服务（:8081 起顺延）…", flush=True)
        proc = subprocess.Popen(
            [exe, "-m", gguf, "--port", str(port), "-c", "4096", "-t", "4"],
            stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT)
        try:
            wait_healthy(f"http://127.0.0.1:{port}/health")
            sh([vpy, "llcpp_eval.py", "--server", f"http://127.0.0.1:{port}",
                "--tag", v, "--out", f"results/llcpp_{v}.json"], env=env)
        finally:
            proc.terminate()
            time.sleep(2)
        port += 1
    outs = sorted((BUNDLE / "results").glob("llcpp_b*.json"))
    outs = [p for p in outs if "compare" not in p.name]
    if len(outs) >= 2:
        sh([vpy, "llcpp_eval.py", "--compare", outs[0], outs[-1],
            "--out", "results/llcpp_compare.json"])


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--skip-build", action="store_true")
    a = ap.parse_args()

    if subprocess.run(["cmake", "--version"], capture_output=True).returncode != 0:
        sys.exit("❌ 缺 cmake：winget install Microsoft.VisualStudio.2022.BuildTools "
                 "--override \"--add Microsoft.VisualStudio.Workload.VCTools --includeRecommended\"")
    extract_sources()
    build(a.skip_build)
    vpy = setup_venv()
    evaluate(vpy)
    print("\n✅ 对照完成。交卷：python tools/taskctl.py done T-EXP-LLCPP --result-dir results/")
    print("若新版本 EX 显著高于旧版本 → 掉分是运行时 bug 实锤，把 compare.json 交调度机器写上游 issue。")


if __name__ == "__main__":
    main()
