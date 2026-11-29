"""SQLSparrow 训练样本渲染：SYSTEM 模板 + 多轮对话构造（Qwen3 非思考模式）。

这是训练时 system prompt 的唯一权威来源；数据工厂的 preview 与 train/ 的训练脚本都从这里取。
构造逻辑对齐调查报告 6.1：全部走 enable_thinking=False 语义（空 think 块由模板/训练侧处理）。
"""
from __future__ import annotations

SYSTEM_TEMPLATE = (
    "你是一个中文 Text-to-SQL 专家。根据给定的 SQLite 数据库 schema，"
    "把用户的自然语言问题转换为一条可直接执行的 SQLite 查询语句。"
    "只输出 SQL 本身，不要输出任何解释或代码块标记。\n\n"
    "<schema>\n{ddl}\n</schema>"
)


def build_system_prompt(ddl: str) -> str:
    return SYSTEM_TEMPLATE.format(ddl=ddl.strip())


def render_sample(record: dict, ddl: str) -> list[dict]:
    """把一条数据记录渲染成对话消息列表。

    - 无 repair 链：system → user(问题) → assistant(金标 SQL)
    - 有 repair 链：system → user → assistant(wrong_sql) → user(反馈) →
      ...（中间轮）→ assistant(最终修复 SQL，即金标)
    - record 带 assistant_text（M1 消融三臂渲染，gen_render.py 产物）时，
      最终 assistant 轮用它替代金标——其余渲染零改动
    """
    messages = [{"role": "system", "content": build_system_prompt(ddl)}]
    final = record.get("assistant_text") or record["golden_sql"]
    repairs = record.get("repair") or []
    if repairs:
        messages.append({"role": "user", "content": record["question"]})
        for entry in repairs:
            messages.append({"role": "assistant", "content": entry["wrong_sql"]})
            messages.append({"role": "user", "content": entry["user_feedback"]})
        messages.append({"role": "assistant", "content": final})
    else:
        messages.append({"role": "user", "content": record["question"]})
        messages.append({"role": "assistant", "content": final})
    return messages
