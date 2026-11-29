"""SQLSparrow 数据工厂共用评测逻辑：EX 口径比对 + 结果/SQL 归一化。

从 tests/smoke_env.py 的 result_sets_equal 提炼，供 validate_samples.py / assemble.py 复用。
口径对齐 Spider/BIRD EX：无 ORDER BY 按无序多重集合比对，有则按有序序列比对。
"""
from __future__ import annotations

import collections
import re


def normalize_value(v):
    """结果值归一化：float 统一 4 位小数（消除聚合浮点误差），其余原样。"""
    if isinstance(v, float):
        return round(v, 4) + 0.0  # 归一 -0.0
    return v


def normalize_rows(rows) -> list[tuple]:
    return [tuple(normalize_value(v) for v in row) for row in rows]


def result_sets_equal(pred_rows, golden_rows, ordered: bool) -> bool:
    """EX 口径比对：ordered=True 按有序序列，False 按无序多重集合。"""
    p, g = normalize_rows(pred_rows), normalize_rows(golden_rows)
    if ordered:
        return p == g
    return collections.Counter(p) == collections.Counter(g)


def results_identical(rows_a, rows_b) -> bool:
    """严格序列比对（repair 链用：wrong_sql 必须与金标结果不同才有反馈故事）。"""
    return normalize_rows(rows_a) == normalize_rows(rows_b)


_WS = re.compile(r"\s+")
_QUOTES = str.maketrans("", "", '"`[]')


def normalize_sql(sql: str) -> str:
    """SQL 归一化（去重用）：小写、压空白、去结尾分号、去标识符引号。"""
    s = sql.strip().rstrip(";").strip().lower().translate(_QUOTES)
    return _WS.sub(" ", s)


def normalize_question(q: str) -> str:
    """问题归一化（去重用）：小写、压空白、去标点差异。"""
    return _WS.sub("", q.strip().lower())
