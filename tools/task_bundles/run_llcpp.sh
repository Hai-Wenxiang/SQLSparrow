#!/usr/bin/env bash
# llama.cpp 版本对照实验一键脚本（T-EXP-LLCPP）。
# 包内自带两版源码（llama.cpp-b12377 / b12391），本地 cmake 构建 llama-server（CPU 即可）。
# 前置：build-essential cmake（apt install build-essential cmake）；构建约 10-20 分钟。
# 用法：bash run_llcpp.sh
set -euo pipefail
mkdir -p results runs
command -v cmake >/dev/null || { echo "❌ 缺 cmake：sudo apt install build-essential cmake"; exit 1; }

# 0) 环境（只要 tokenizer 渲染 + 评测，不装训练栈）
if [ ! -d .venv ]; then
  python3 -m venv .venv
  .venv/bin/pip install -r requirements_llcpp.txt -i https://pypi.tuna.tsinghua.edu.cn/simple
fi
. .venv/bin/activate
export HF_HUB_OFFLINE=1

# 1) 解压 + 构建（CPU 版；有 GPU 想加速自行加 -DGGML_CUDA=ON 重编）
for t in llama.cpp-*.tar.gz; do tar xzf "$t"; done
for v in b12377 b12391; do
  [ -d "runs/llama.cpp-$v" ] || mv "llama.cpp-$v" "runs/llama.cpp-$v"
  if [ ! -x "runs/llama.cpp-$v/build/bin/llama-server" ]; then
    echo "构建 $v（10 分钟左右，一次性）…"
    cmake -S "runs/llama.cpp-$v" -B "runs/llama.cpp-$v/build" -DGGML_CUDA=OFF -DLLAMA_CURL=OFF >/dev/null
    cmake --build "runs/llama.cpp-$v/build" --target llama-server -j"$(nproc)" >/dev/null
  fi
done

# 2) 各起 llama-server 跑 val238（贪心、raw prompt 口径，只考察运行时本身）
PORT=8081
for v in b12377 b12391; do
  BIN="runs/llama.cpp-$v/build/bin/llama-server"
  "$BIN" --version | head -1 || true
  "$BIN" -m model/sparrowsql-v0.1-Q4_K_M.gguf --port "$PORT" -c 4096 -t 4 &
  SRV=$!
  echo "等待 $v 起服务…"; sleep 8
  python llcpp_eval.py --server "http://127.0.0.1:$PORT" --tag "$v" --out "results/llcpp_$v.json"
  kill $SRV 2>/dev/null || true; sleep 2
  PORT=$((PORT+1))
done

# 3) 汇总对比
OLD=$(ls results/llcpp_b123*.json | grep -v compare | sort | head -1)
NEW=$(ls results/llcpp_b123*.json | grep -v compare | sort | tail -1)
python llcpp_eval.py --compare "$OLD" "$NEW" --out results/llcpp_compare.json
echo ""
echo "✅ 对照完成。交卷：python tools/taskctl.py done T-EXP-LLCPP --result-dir results/"
echo "若新版本 EX 显著高于旧版本 → 掉分是运行时 bug 实锤，把 compare.json 交给调度机器写上游 issue。"
