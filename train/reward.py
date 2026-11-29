"""SQLSparrow GRPO 执行奖励：二元结果集比对（对齐 Arctic-Text2SQL-R1 / EX 口径）。

设计（首推方案阶段 3，v1 从简）：
    reward = 1.0 * 执行结果正确
  - "正确" = 模型 SQL 与金标 SQL 在种子库上结果集一致（无 ORDER BY 无序多重集合比对、
    有则有序比对），复用 data/factory/ex_eval.py 口径——**结果集比对而非字符串比对**，
    这是对 reward hacking（"语法合法但结果错"）的防御
  - SQL 执行报错 / 超时 / 非 SELECT / 空输出一律 0.0
  - 稠密奖励（FINER-SQL 式部分匹配）仅作 v2 备选，勿提前复杂化

供 TRL GRPOTrainer 使用（数据列由 trainer 以同名 kwargs 传入，值为按样本对齐的 list）：
    import sys; sys.path.insert(0, "train")
    from reward import make_execution_reward
    reward_fn = make_execution_reward(corpus_dir="data/schemas/corpus")
    trainer = GRPOTrainer(model=..., reward_funcs=[reward_fn], ...)
    # 数据集需含列：prompt（对话）+ golden_sql + schema_id（ordered 可缺省，
    # 自动按金标是否含 ORDER BY 判断）

独立自检（不依赖 TRL / GPU，验证奖励方向性）：
  .venv/Scripts/python train/reward.py \
      --corpus-dir data/schemas/corpus --samples data/out/validated/samples_exec_valid.jsonl
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO_ROOT / "eval"))
sys.path.insert(0, str(REPO_ROOT / "data" / "factory"))  # exec_db 内部 import ex_eval 需要

import exec_db  # noqa: E402


def _completion_text(completion) -> str:
    """TRL completions 兼容：非对话=str；对话=list[dict] 取最后一条 assistant。"""
    if isinstance(completion, str):
        return completion
    if isinstance(completion, (list, tuple)):
        for msg in reversed(completion):
            if isinstance(msg, dict) and msg.get("role") == "assistant":
                return str(msg.get("content", ""))
    return str(completion)


def _as_list(v, n: int) -> list:
    """数据列对齐：TRL 传 list；标量（手工调试）广播成 n 个。"""
    if v is None:
        return [None] * n
    if isinstance(v, (list, tuple)):
        return list(v)
    return [v] * n


def make_execution_reward(corpus_dir: str, timeout_s: float = 5.0):
    """构造二元执行奖励函数（闭包持有 ExecDB 与金标结果缓存，勿跨进程 pickle）。"""
    db = exec_db.ExecDB(corpus_dir, timeout_s=timeout_s)
    golden_cache: dict[tuple[str, str], list | None] = {}

    def execution_reward(prompts=None, completions=None, completion_ids=None,
                         golden_sql=None, schema_id=None, ordered=None, **kw) -> list[float]:
        texts = [_completion_text(c) for c in completions]
        n = len(texts)
        gsqls = _as_list(golden_sql, n)
        sids = _as_list(schema_id, n)
        ords = _as_list(ordered, n)
        rewards: list[float] = []
        for text, gsql, sid, o in zip(texts, gsqls, sids, ords):
            reward = 0.0
            sql = exec_db.extract_sql(text)
            if gsql and sid and sql:
                if o is None:
                    o = "order by" in gsql.lower()
                key = (sid, gsql)
                if key not in golden_cache:
                    golden_cache[key] = db.run(sid, gsql, timeout_s=30.0)[0]
                golden_rows = golden_cache[key]
                if golden_rows is not None:
                    pred_rows, _ = db.run(sid, sql)
                    if pred_rows is not None and db.ex_equal(pred_rows, golden_rows, bool(o)):
                        reward = 1.0
            rewards.append(reward)
        return rewards

    execution_reward.__name__ = "execution_reward"  # TRL 日志列名
    return execution_reward


# ---------- 独立自检 ----------


def _selftest(corpus_dir: str, samples: str) -> int:
    records = [json.loads(l) for l in open(samples, encoding="utf-8") if l.strip()]
    r = next(x for x in records if not x.get("repair"))
    reward_fn = make_execution_reward(corpus_dir)
    base = dict(golden_sql=[r["golden_sql"]] * 4, schema_id=[r["schema_id"]] * 4,
                ordered=[None] * 4)
    checks = [
        ("金标原样 → 1.0",
         reward_fn(completions=[r["golden_sql"]], **{k: [v[0]] for k, v in base.items()}) == [1.0]),
        ("围栏+废话包装 → 1.0（结果集比对不吃字符串差异）",
         reward_fn(completions=[f"```sql\n{r['golden_sql']}\n```\n这是查询。"], **base)[0] == 1.0),
        ("空 SELECT（结果集必不同）→ 0.0（reward hacking 防御方向）",
         reward_fn(completions=["SELECT 1 WHERE 1 = 0"], **base)[0] == 0.0),
        ("语法垃圾 → 0.0", reward_fn(completions=["这是一个回答，不是 SQL"], **base)[0] == 0.0),
        ("空输出 → 0.0", reward_fn(completions=[""], **base)[0] == 0.0),
    ]
    ok = True
    for name, passed in checks:
        ok &= passed
        print(f"  [{'PASS' if passed else 'FAIL'}] {name}")
    print(f"reward 自检 {'全过' if ok else '存在失败'}"
          f"（样本 {r['id']} @ {r['schema_id']}）")
    return 0 if ok else 1


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description="执行奖励函数自检")
    ap.add_argument("--corpus-dir", default=str(REPO_ROOT / "data" / "schemas" / "corpus"))
    ap.add_argument("--samples", default=str(REPO_ROOT / "data" / "out" / "validated" / "samples_exec_valid.jsonl"))
    a = ap.parse_args()
    sys.exit(_selftest(a.corpus_dir, a.samples))
