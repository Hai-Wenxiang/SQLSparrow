#!/usr/bin/env python3
"""GGUF 内嵌模板补丁：空思考块改为无条件插入（部署裸跑 UX）。
用法：python patch_jinja.py <merged_dir>
"""
import sys
from pathlib import Path

if len(sys.argv) < 2:
    raise SystemExit("用法: patch_jinja.py <merged_dir>")
d = Path(sys.argv[1])
p = d / "chat_template.jinja"
t = p.read_text(encoding="utf-8")

old = (
    "    {%- if enable_thinking is defined and enable_thinking is false %}\n"
    "        {{- '<think>\\n\\n</think>\\n\\n' }}\n"
    "    {%- endif %}"
)
new = "    {{- '<think>\\n\\n</think>\\n\\n' }}"
if old not in t:
    if "enable_thinking is false" not in t:
        print("已打过补丁（无条件块已存在），跳过")
        sys.exit(0)
    raise SystemExit("定位失败——请人工检查 jinja 片段")
p.write_text(t.replace(old, new), encoding="utf-8")

t2 = p.read_text(encoding="utf-8")
assert "enable_thinking is false" not in t2
print(f"补丁完成 → {p}")
