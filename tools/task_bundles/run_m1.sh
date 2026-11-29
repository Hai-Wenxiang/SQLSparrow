#!/usr/bin/env bash
# M1 任务一键脚本：渲染 → 环境 → 训练 → val238 评测。
# 用法：bash run_m1.sh plain_full|plain_sub|chain_sub
# 前置：base/（基座权重，拉取方式见 README_RUN.md）、Python 3.12、NVIDIA GPU ≥12GB
set -euo pipefail
ARM=${1:?用法: bash run_m1.sh plain_full|plain_sub|chain_sub}

# 0) 前置检查
[ -d base ] || { echo "❌ 缺 base/（基座权重）。拉取：scp -r <ALI_USER>@<ALI_HOST>:<ALI_WORK_PATH>/models/Qwen3-1.7B base"; exit 1; }
[ -f MANIFEST.txt ] && echo "MANIFEST：$(head -4 MANIFEST.txt | tr '\n' ' ')"
nvidia-smi --query-gpu=name,memory.total --format=csv,noheader || echo "⚠️ 没测到 NVIDIA GPU"

# 1) 三臂渲染（同源冻结快照）
python3 gen_render.py --train data/train.jsonl --out-dir data
[ -s "data/train_${ARM}.jsonl" ] || { echo "❌ 臂 ${ARM} 数据文件缺失或为空（0 条）"; exit 1; }

# 2) 环境（锁版；torch cu130 只在 pytorch 官方索引有 → 双索引安装，tuna 单索引会挂）
if [ ! -d .venv ]; then
  python3 -m venv .venv
  # 锁文件生成于 Windows 训练机器：剔除 Windows 专属包（triton-windows 等）再装
  grep -viE '^triton-windows' requirements.lock.txt > requirements.linux.lock
  .venv/bin/pip install -r requirements.linux.lock \
    --index-url https://download.pytorch.org/whl/cu130 \
    --extra-index-url https://pypi.tuna.tsinghua.edu.cn/simple
fi
. .venv/bin/activate
# 防 CPU torch 偷换（unsloth 著名坑）：版本必须带 +cu130 且 CUDA 可用
python - <<'EOF'
import torch
v = torch.__version__
assert "+cu130" in v, f"torch 版本异常：{v}（CPU 版混入——删 .venv 重装并检查索引参数）"
assert torch.cuda.is_available(), "CUDA 不可用：查 NVIDIA 驱动（nvidia-smi）与 CUDA Version ≥ 13.0"
print("torch 自检 ✓", v, "| GPU:", torch.cuda.get_device_name(0))
EOF
export HF_HUB_OFFLINE=1
mkdir -p results checkpoints

# 3) 训练（sft-v1.5 同配方：2ep / batch4 / seq2048）
#    显存不够走降配阶梯（等效 batch4 不变；内存 offload 救不了训练，别用）：
#      ~10GB 卡：--batch-size 2 --grad-accum 2（慢 ~15%）
#      ~8GB 卡：--batch-size 1 --grad-accum 4（慢 ~25-40%）；GRPO 任务固定 batch1×accum8
python train/sft.py --model base --data "data/train_${ARM}.jsonl" --corpus-dir corpus \
  --out "checkpoints/sft-${ARM}" --epochs 2 --batch-size 4 --seq-len 2048 --demo   --save-steps 250 ${EXTRA_SFT_ARGS:-}

# 4) 冻结考卷 val238 评测
python eval/runner.py --backend transformers --model base --adapter "checkpoints/sft-${ARM}" \
  --samples data/val.jsonl --corpus-dir corpus --out "results/val238_${ARM}.json"

echo ""
echo "✅ ${ARM} 完成。交卷：python tools/taskctl.py done <你的任务ID> --result-dir results/"
