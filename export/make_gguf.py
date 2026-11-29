"""SQLSparrow GGUF 导出：merge 后的 HF 目录 → f16 GGUF → Q4_K_M（调 llama.cpp 工具）。

工具准备（首次，一次性；详见 README/技能库 gguf-export-deploy）：
  tools 目录放两样——convert_hf_to_gguf.py（llama.cpp 仓库单文件）+ llama-quantize.exe
  （llama.cpp release 的 win-x64 CPU 包即可，量化不吃 CUDA）。
  pip 装 gguf sentencepiece（清华源）。

用法：
  .venv/Scripts/python export/make_gguf.py \
      --hf-dir <data-drive>/export/smoke-merged \
      --tools <data-drive>/tools/llama.cpp \
      --out <data-drive>/export/sparrowsql-smoke-Q4_K_M.gguf

产物：--out（Q4_K_M）与同名 -f16.gguf（中间件，验证后可删）。
"""
from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path


def main() -> None:
    ap = argparse.ArgumentParser(description="HF → GGUF f16 → Q4_K_M")
    ap.add_argument("--hf-dir", required=True, help="merge_lora.py 的输出目录")
    ap.add_argument("--tools", required=True,
                    help="llama.cpp 工具目录（convert_hf_to_gguf.py + llama-quantize）")
    ap.add_argument("--out", required=True, help="最终 Q4_K_M gguf 输出路径")
    a = ap.parse_args()

    tools = Path(a.tools)
    convert = tools / "convert_hf_to_gguf.py"
    quant = tools / "llama-quantize.exe"
    for p in (convert, quant):
        if not p.exists():
            raise SystemExit(f"缺工具: {p}")

    out = Path(a.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    f16 = out.with_name(out.stem + "-f16.gguf")

    subprocess.run([sys.executable, str(convert), str(a.hf_dir),
                    "--outfile", str(f16), "--outtype", "f16"], check=True)
    subprocess.run([str(quant), str(f16), str(out), "Q4_K_M"], check=True)
    print(f"[gguf] f16 = {f16.stat().st_size / 2**30:.2f} GiB")
    print(f"[gguf] Q4_K_M = {out.stat().st_size / 2**30:.2f} GiB → {out}")


if __name__ == "__main__":
    main()
