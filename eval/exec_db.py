"""SQLSparrow 执行核心：corpus 建库 + 安全执行 + 模型输出 SQL 提取。

评测 runner（eval/runner.py）与 GRPO 奖励函数（train/reward.py）共用：
  - 建库口径与 data/factory/validate_samples.py 的 SchemaDB 一致（:memory: + 全文 executescript）
  - EX 比对复用 data/factory/ex_eval.py（口径对齐 Spider/BIRD，勿在此重复实现）
模型输出按不可信处理：query_only 防写、progress handler 兜底超时、
非 SELECT/WITH 前缀直接拒绝（对齐 data/factory/gen_instructions.md 红线 1）。

单线程假设：sqlite3 连接不可跨线程共享。GRPO DataLoader num_workers>0 时
reward 函数仍在主进程执行，不受影响；评测 runner 本身单进程顺序执行。
"""
from __future__ import annotations

import re
import sqlite3
import time
from pathlib import Path

import ex_eval  # noqa: E402  data/factory/ex_eval.py，由使用方先加 sys.path

# 难度五级分层（首推方案阶段 4：单表/连接/聚合/子查询/窗口）
DIFFICULTY_LABELS: dict[int, str] = {1: "单表", 2: "连接", 3: "聚合", 4: "子查询", 5: "窗口"}


# ---------- corpus 装载 ----------


def load_corpus_map(corpus_dir: str) -> dict[str, dict[str, str]]:
    """读 corpus 目录全部 .sql → {schema_id: {"ddl": 段, "full": 全文}}。

    schema_id 取文件名 stem 首段，与 train/sft.py / validate_schemas.py 约定一致
    （文件名 = {schema_id}_{domain_slug}_{naming}.sql → stem.split("_")[0]）。
    prompt 只用 DDL 段，建库用全文（含 SEEDS）。
    """
    out: dict[str, dict[str, str]] = {}
    for path in sorted(Path(corpus_dir).glob("*.sql")):
        text = path.read_text(encoding="utf-8")
        if "-- >>> DDL" not in text or "-- >>> SEEDS" not in text:
            raise ValueError(f"{path.name} 缺 -- >>> DDL / -- >>> SEEDS 标记")
        ddl = text.split("-- >>> DDL", 1)[1].split("-- >>> SEEDS", 1)[0].strip()
        if not ddl:
            raise ValueError(f"{path.name} DDL 段为空")
        sid = path.stem.split("_")[0]
        if sid in out:
            raise ValueError(f"schema_id 重复: {sid}（{path.name}）")
        out[sid] = {"ddl": ddl, "full": text}
    return out


# ---------- 模型输出提取 ----------

_THINK_RE = re.compile(r"<think>.*?</think>", re.DOTALL)
_FENCE_RE = re.compile(r"```(?:sql|SQL)?\s*\n(.*?)```", re.DOTALL)


def extract_sql(text: str) -> str:
    """从模型输出提取 SQL：剥 think 块、取 markdown 围栏、去首尾空白。

    多条语句不在此拆分——交给 sqlite3.execute 的"一次一条"检查报错，
    评测/奖励按 0 分处理（模型被要求只输出一条 SQL）。
    """
    if "</think>" in text:
        text = text.rsplit("</think>", 1)[1]  # 已闭合：取最后一个闭合标签之后
    elif "<think>" in text:
        text = text.split("<think>", 1)[0]  # 未闭合：think 后全丢弃（答案困在块内=无答案）
    text = _THINK_RE.sub("", text)
    fences = _FENCE_RE.findall(text)
    if fences:
        text = fences[-1]  # 有围栏取最后一个围栏块（解释文字常在围栏外）
    return text.strip()


_LEADING_JUNK = re.compile(r"^(?:\s+|--[^\n]*\n)+")


def _is_read_query(sql: str) -> bool:
    """放行单条 SELECT/WITH/括号包裹的查询（gen 红线 1 的运行时守门）。"""
    s = _LEADING_JUNK.sub("", sql.lstrip())
    low = s.lower()
    return low.startswith(("select", "with", "("))


# ---------- 安全执行 ----------


class ExecDB:
    """按 schema_id 缓存 :memory: 种子库，提供带超时与只读保护的 SQL 执行。"""

    def __init__(self, corpus_dir: str, timeout_s: float = 5.0) -> None:
        self.corpus = load_corpus_map(corpus_dir)
        self.timeout_s = timeout_s
        self._cache: dict[str, sqlite3.Connection] = {}

    def _get(self, schema_id: str) -> tuple[sqlite3.Connection | None, str]:
        if schema_id in self._cache:
            return self._cache[schema_id], ""
        entry = self.corpus.get(schema_id)
        if entry is None:
            return None, f"corpus 无 schema: {schema_id}"
        conn = sqlite3.connect(":memory:")
        try:
            conn.executescript(entry["full"])
            conn.execute("PRAGMA query_only = ON")  # 模型输出不可信，禁写
        except sqlite3.Error as e:
            conn.close()
            return None, f"schema {schema_id} 建库失败: {e}"
        self._cache[schema_id] = conn
        return conn, ""

    def run(self, schema_id: str, sql: str, timeout_s: float | None = None) -> tuple[list | None, str]:
        """执行单条 SQL → (rows, "")；失败 → (None, 错误说明)。"""
        if not _is_read_query(sql):
            return None, "非 SELECT 查询，已拒绝"
        conn, err = self._get(schema_id)
        if err:
            return None, err
        deadline = time.monotonic() + (self.timeout_s if timeout_s is None else timeout_s)

        def _tick() -> int:  # progress handler：超时返回 1 中断 VM
            return 1 if time.monotonic() > deadline else 0

        conn.set_progress_handler(_tick, 100_000)
        try:
            rows = conn.execute(sql).fetchall()
            return rows, ""
        except sqlite3.Error as e:
            return None, f"执行失败: {e}"
        finally:
            conn.set_progress_handler(None, 0)

    # ---------- EX 比对（转发 ex_eval，调用方少一层 import） ----------

    @staticmethod
    def ex_equal(pred_rows: list, golden_rows: list, ordered: bool) -> bool:
        return ex_eval.result_sets_equal(pred_rows, golden_rows, ordered)
