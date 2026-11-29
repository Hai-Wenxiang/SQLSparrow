#!/usr/bin/env python3
"""M1 冻结快照三臂渲染器（消融实验 2.4 的数据侧）。

三臂同源（同一份 data/train.jsonl 冻结快照），唯一差异是 assistant 最终轮文本：
  plain_full  全量记录            assistant_text = golden_sql（与现状渲染等价，M1 主点）
  plain_sub   带 reasoning 的子集  assistant_text = ```sql\\n{golden}\\n```（严格对照臂）
  chain_sub   带 reasoning 的子集  assistant_text = {reasoning}\\n```sql\\n{golden}\\n```（消融臂）

输出 data/train_{arm}.jsonl；其余字段原样复制；repair 记录的中间轮不动
（data/factory/prompt.render_sample 只在最终轮读取 assistant_text）。
配对铁律：plain_sub 与 chain_sub 必须同子集同考卷，唯一差异=推理链。
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path


def render(rec: dict, arm: str) -> dict:
    out = dict(rec)
    golden = rec["golden_sql"]
    if arm == "plain_full":
        out["assistant_text"] = golden
    elif arm == "plain_sub":
        out["assistant_text"] = f"```sql\n{golden}\n```"
    elif arm == "chain_sub":
        reasoning = (rec.get("reasoning") or "").strip()
        if not reasoning:
            raise ValueError(f"chain_sub 遇到无 reasoning 记录 {rec.get('id')}（子集过滤失效）")
        out["assistant_text"] = f"{reasoning}\n```sql\n{golden}\n```"
    else:
        raise ValueError(f"未知臂 {arm}")
    return out


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--train", default="data/train.jsonl", help="冻结快照（MANIFEST 校验后使用）")
    ap.add_argument("--out-dir", default="data")
    a = ap.parse_args()

    recs = [json.loads(l) for l in open(a.train, encoding="utf-8") if l.strip()]
    sub = [r for r in recs if (r.get("reasoning") or "").strip()]
    out_dir = Path(a.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    for arm, pool in [("plain_full", recs), ("plain_sub", sub), ("chain_sub", sub)]:
        path = out_dir / f"train_{arm}.jsonl"
        with open(path, "w", encoding="utf-8") as f:
            for r in pool:
                f.write(json.dumps(render(r, arm), ensure_ascii=False) + "\n")
        print(f"{path}  {len(pool)} 条")
        if not pool:
            raise SystemExit(
                f"❌ {path} 为 0 条（arm={arm}）——数据缺 reasoning 字段或快照为空，"
                "禁止空臂开训。检查冻结快照的 reasoning 覆盖率（M1 预检口径：缺失臂直接发车失败）")
    print(f"\n配对消融口径：plain_sub vs chain_sub = {len(sub)} 条同子集（唯一差异=推理链）；"
          f"plain_full = {len(recs)} 条全量（M1 scaling 主点）。")


if __name__ == "__main__":
    main()
