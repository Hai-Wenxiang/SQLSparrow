# SQLSparrow 数据工厂

AI 生成（本仓库 = token 优势主场）+ 确定性脚本校验。生成规范见 [factory/gen_instructions.md](./factory/gen_instructions.md)。

## 目录

```text
├── schemas/
│   ├── corpus/            # schema 语料：s0001_ecommerce_cn.sql（-- >>> DDL / -- >>> SEEDS 两段）
│   └── metadata.jsonl     # validate_schemas.py 合并生成（不要手改）
├── factory/               # 流水线脚本（全部从仓库根目录用 .venv/Scripts/python 运行）
│   ├── gen_instructions.md    # 生成规范（schema/样本/judge 三任务共用）
│   ├── prompt.py              # SYSTEM 模板 + 多轮对话渲染（训练侧也从此取）
│   ├── ex_eval.py             # EX 口径比对 / 结果与 SQL 归一化
│   ├── validate_schemas.py    # 门禁一：schema 校验（--quarantine 隔离不达标）
│   ├── validate_samples.py    # 门禁二：执行校验（确定性/非空/难度 AST/repair 链）
│   └── assemble.py            # judge 过滤 + 去重 + schema 切分 + train/val + stats + preview
└── out/                   # 生成产物（gitignore）：raw/ 候选、validated/ 过门禁、rejected/ 留档、train/val/preview/stats
```

## 流水线顺序

```bash
# 1. schema 语料（子代理按 gen_instructions.md 任务一生成后）
python data/factory/validate_schemas.py --quarantine

# 2. 样本生成（子代理按任务二写 data/out/raw/samples/chunk_*.jsonl 后）
python data/factory/validate_samples.py

# 3. AI-as-judge（子代理按任务三写 data/out/raw/judge/verdict_chunk_*.jsonl 后）
python data/factory/assemble.py
```

## 数据记录格式

```json
{"id": "s0001_d3_004", "schema_id": "s0001", "difficulty": 3, "naming": "cn",
 "question": "上个月每家门店的销售额是多少？", "golden_sql": "SELECT ...",
 "repair": [{"wrong_sql": "...", "user_feedback": "...", "repaired_sql": "..."}]}
```

- DDL 不进记录：训练时按 `schema_id` 从 corpus 取 DDL 段组装 system prompt（[factory/prompt.py](./factory/prompt.py)），样本文件保持轻量、天然按 schema 切分
- repair 链渲染成多轮对话：assistant 答 wrong_sql → user 反馈 → assistant 答金标
- **train/val 按 schema 切分**（排序尾段 10% 的 schema 归 val），绝不按样本切——这是项目可信度的根基

## 扩量

v1 = 100 schema + ~1000 条；质检通过后按同一规范扩 schema 池到 300~500、样本到 30K+2K，门禁脚本无需改动（chunk 并入即可）。
