"""SQLSparrow LoRA 合并导出：adapter merge 进基座 → 存 HF 格式（GGUF 转换的输入）。

QLoRA 合并口径：基座按 fp16 加载（非 NF4——merge 目标是全精度交付权重），
LoRA delta 直接加进 fp16 权重，save_pretrained 落 safetensors。
产物目录 = convert_hf_to_gguf.py 的输入（见 export/make_gguf.py）。

用法：
  .venv/Scripts/python export/merge_lora.py \
      --model Qwen/Qwen3-1.7B --adapter <data-drive>/checkpoints/smoke-sft \
      --out <data-drive>/export/smoke-merged

提示：模型加载前确认 HF_HOME 对（setx 不传导已开 shell）；离线跑加 HF_HUB_OFFLINE=1。
"""
from __future__ import annotations

import argparse
from pathlib import Path

import torch
from peft import PeftModel
from transformers import AutoModelForCausalLM, AutoTokenizer


def main() -> None:
    ap = argparse.ArgumentParser(description="LoRA merge → HF 目录")
    ap.add_argument("--model", default="Qwen/Qwen3-1.7B")
    ap.add_argument("--adapter", required=True, help="LoRA adapter 目录")
    ap.add_argument("--out", required=True, help="合并后 HF 模型输出目录")
    a = ap.parse_args()

    base = AutoModelForCausalLM.from_pretrained(a.model, dtype=torch.float16)
    model = PeftModel.from_pretrained(base, a.adapter)
    merged = model.merge_and_unload()
    Path(a.out).mkdir(parents=True, exist_ok=True)
    merged.save_pretrained(a.out, safe_serialization=True)
    AutoTokenizer.from_pretrained(a.model).save_pretrained(a.out)
    n = sum(p.numel() for p in merged.parameters())
    print(f"[merge] 完成：{n/1e9:.2f}B 参数 → {a.out}")


if __name__ == "__main__":
    main()
