"""SQLSparrow 阶段 0 环境冒烟测试。

逐项验收：
  1. PyTorch CUDA 可用（3060 12GB 训练主力）
  2. SQLite 沙箱执行校验跑通（数据工厂的根基）
  3. 结果集比对逻辑（EX 口径：无 ORDER BY 无序多重集合，有则有序）
  4. Qwen3 chat template enable_thinking=False 空思考块构造（调查报告 6.1 的坑）

用法：python tests/smoke_env.py
"""
from __future__ import annotations

import json
import sqlite3
import sys

PASS, FAIL = "✅", "❌"
results: list[tuple[str, bool, str]] = []


def check(name: str, ok: bool, detail: str = "") -> None:
    results.append((name, ok, detail))
    print(f"{PASS if ok else FAIL} {name}" + (f" — {detail}" if detail else ""))


# ---------- 1. PyTorch CUDA ----------
try:
    import torch

    ok = torch.cuda.is_available()
    name = torch.cuda.get_device_name(0) if ok else "n/a"
    vram = torch.cuda.get_device_properties(0).total_memory / 2**30 if ok else 0
    check(
        "PyTorch CUDA",
        ok,
        f"torch={torch.__version__}, gpu={name}, vram={vram:.1f}GB",
    )
except Exception as e:  # noqa: BLE001
    check("PyTorch CUDA", False, repr(e))

# ---------- 2. SQLite 沙箱执行校验 ----------
SAMPLE_DDL = """
CREATE TABLE 学生表 (学号 INTEGER PRIMARY KEY, 姓名 TEXT, 籍贯 TEXT, 年份 INTEGER);
CREATE TABLE xsmc (xh INTEGER PRIMARY KEY, xsmc TEXT, cj REAL);
INSERT INTO 学生表 VALUES (1, '张三', '浙江', 2025), (2, '李四', '江苏', 2024);
INSERT INTO xsmc VALUES (1, '张三', 95.5), (2, '李四', 88.0);
"""
try:
    conn = sqlite3.connect(":memory:")
    conn.executescript(SAMPLE_DDL)
    # 中文列名 + 拼音字段名两种风格各来一条金标 SQL
    golden_cn = "SELECT 姓名 FROM 学生表 WHERE 籍贯 = '浙江'"
    golden_py = "SELECT xsmc FROM xsmc WHERE cj > 90"
    r1 = [row[0] for row in conn.execute(golden_cn).fetchall()]
    r2 = [row[0] for row in conn.execute(golden_py).fetchall()]
    ok = r1 == ["张三"] and r2 == ["张三"]
    check("SQLite 执行校验（中文列名/拼音字段）", ok, f"cn={r1}, py={r2}")
    conn.close()
except Exception as e:  # noqa: BLE001
    check("SQLite 执行校验（中文列名/拼音字段）", False, repr(e))

# ---------- 3. 结果集比对（EX 口径） ----------
def result_sets_equal(
    pred_rows: list, golden_rows: list, ordered: bool
) -> bool:
    """对齐 Spider/BIRD EX 口径的结果集比对。"""
    if ordered:
        return pred_rows == golden_rows
    import collections

    return collections.Counter(map(tuple, pred_rows)) == collections.Counter(
        map(tuple, golden_rows)
    )


try:
    ordered_ok = result_sets_equal([(1, "a"), (2, "b")], [(1, "a"), (2, "b")], True)
    unordered_ok = result_sets_equal([(2, "b"), (1, "a")], [(1, "a"), (2, "b")], False)
    order_mismatch = not result_sets_equal([(2, "b"), (1, "a")], [(1, "a"), (2, "b")], True)
    check("EX 结果集比对口径", ordered_ok and unordered_ok and order_mismatch)
except Exception as e:  # noqa: BLE001
    check("EX 结果集比对口径", False, repr(e))

# ---------- 4. Qwen3 chat template（enable_thinking=False） ----------
def qwen3_expected_messages(system: str, user: str) -> str:
    """按 Qwen3 非思考模式手工构造 chat 文本，与 tokenizer.apply_chat_template 比对。

    关键点：assistant 开头必须带空思考块 <think>\\n\\n</think>\\n\\n。
    """
    return (
        "<|im_start|>system\n"
        f"{system}<|im_end|>\n"
        "<|im_start|>user\n"
        f"{user}<|im_end|>\n"
        "<|im_start|>assistant\n"
        "<think>\n\n</think>\n\n"
    )


try:
    from transformers import AutoTokenizer

    tok = AutoTokenizer.from_pretrained("Qwen/Qwen3-1.7B")
    rendered = tok.apply_chat_template(
        [
            {"role": "system", "content": "你是 SQL 专家。"},
            {"role": "user", "content": "列出所有学生"},
        ],
        tokenize=False,
        add_generation_prompt=True,
        enable_thinking=False,
    )
    expected = qwen3_expected_messages("你是 SQL 专家。", "列出所有学生")
    has_empty_think = "<think>\n\n</think>" in rendered
    ok = rendered == expected and has_empty_think
    check(
        "Qwen3 chat template（非思考空块）",
        ok,
        "" if ok else f"rendered={json.dumps(rendered, ensure_ascii=False)}",
    )
except Exception as e:  # noqa: BLE001
    check("Qwen3 chat template（非思考空块）", False, repr(e))

# ---------- 5. bitsandbytes 4-bit 量化（QLoRA 的根基） ----------
try:
    import torch
    from bitsandbytes.functional import quantize_4bit, dequantize_4bit

    if torch.cuda.is_available():
        w = torch.randn(256, 256, dtype=torch.bfloat16, device="cuda")
        q, state = quantize_4bit(w, quant_type="nf4")
        w_back = dequantize_4bit(q, state, quant_type="nf4").float()
        err = (w.float() - w_back).abs().mean().item()
        # NF4 对标准正态输入的平均绝对误差理论量级 ≈0.07（实测 3060/5060Ti 均 0.072-0.073），
        # 阈值 0.10 挡的是"量化路径坏了"（如内核不匹配），不是数值精度抖动
        check(
            "bitsandbytes NF4 量化往返",
            err < 0.10 and q.dtype == torch.uint8,
            f"平均误差 {err:.4f}",
        )
    else:
        check("bitsandbytes NF4 量化往返", False, "CUDA 不可用")
except Exception as e:  # noqa: BLE001
    check("bitsandbytes NF4 量化往返", False, repr(e))

# ---------- 汇总 ----------
failed = [name for name, ok, _ in results if not ok]
print("\n" + ("=" * 40))
if failed:
    print(f"冒烟测试未通过 {len(failed)}/{len(results)}：{failed}")
    sys.exit(1)
print(f"全部通过 {len(results)}/{len(results)} — 环境就绪，可以进入阶段 1（数据工厂）")
