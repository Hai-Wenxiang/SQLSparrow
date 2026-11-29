# SQLSparrow-Bench 设计规范（v1 草案）

> 本文是 SQLSparrow-Bench 的**唯一权威规范**：300~500 题人工终审的中文 Text-to-SQL 基准。
> 阶段 4 交付物，随开源发布（W4）。评测口径与 runner 见 `eval/runner.py`。
> 状态：**bench-v1 已冻结（2026-11-15）**——300 题，25 库，终审四维审计全绿（详见 stats_v1.md）；改动只允许出 v2 追加版——**bench schema 必须与训练
> schema 完全不相交**（防泄漏铁律，见 §6）。

## 0. 定位与 related work 区隔（README 必写）

| 基准 | 时代 | 缺口 |
|---|---|---|
| DuSQL / CHASE / SeSQL | 2021-2023 学术标注 | LLM 时代无更新；无 ≤2B 小模型系统评测 |
| CHASE / SeSQL 的"多轮" | 追问澄清 | 不是执行反馈修复闭环 |
| BIRD-History / INTERACT | 交互式 | 英文；面向大模型 |

**我们的钉子**：小模型时代 + 中文/拼音 schema + 执行反馈修复闭环 + 本地部署场景。

## 1. 规模与来源

- 300~500 题，全部从数据工厂 validated 池抽取（**执行校验通过是入场券**），再人工终审
- 独立 schema 集合：bench 专用 schema 不出现在 train/val（见 §6）
- 每题双人终审：表述歧义 / 金标多写法争议 → 直接换题，宁缺毋滥

## 2. 结构（三个维度）

| 维度 | 取值 | 配比 |
|---|---|---|
| 难度 | d1 单表 / d2 连接 / d3 聚合 / d4 子查询 / d5 窗口 | ≈ 1 : 1.5 : 1.5 : 1 : 1 |
| 命名 | en / pinyin / cn / mixed | 均分 |
| 场景 | 直答 / 多轮修复（wrong→feedback→修复） | 修复子集 ≈ 1/3 |

题目字段与数据工厂一致（id/schema_id/question/golden_sql/ordered/difficulty/repair），
外加 `tags`（考察能力标注：聚合去重 / 时间窗口 / HAVING 等，供错误分析）。

## 3. 出题原则

继承 `data/factory/gen_instructions.md` 全部红线（SQLite 方言、单条 SELECT、确定性、
非空结果、全序 ORDER BY、中文标识符双引号、SQL 单行），附加 bench 特有：

1. **反送分题**：问题不得原样念出列名/表名，必须用业务口语改写
2. **问法多样性**：同一意图至少 3 种问法分布在不同题（约束/时限/口语/正式）
3. **修复子集的现实性**：wrong_sql 必须是"像人会犯的错"（列名混用/聚合漏 GROUP BY/
   时间边界差一天），反馈要给出可行动的修正方向而非答案

## 4. 评测口径

- **唯一指标 EX**：执行结果集比对（无 ORDER BY 按无序多重集合、有则按有序，对齐
  Spider/BIRD），复用 `data/factory/ex_eval.py`，禁用字符串相似度
- runner：`eval/runner.py`（分层报告：总体 / 难度 / 命名 / 直答 vs 修复）
- 对比表最低配置：基座 1.7B（零样本）/ SFT / +GRPO / 一个云端 API 参照
  （7B 级本地模型在GPU 机器 16G 上评）

## 5. 终审流程

1. 脚本校验：`validate_samples.py` 门禁（执行 + 全序 + 难度 AST 复核）
2. AI 互审：歧义标注（一题多解 / 口语指代不清）
3. 人工终审：逐题过目拍板
4. 冻结发版：`bench-v1`；任何改动只允许出 v2 追加版，**不覆盖旧版**（可比性）

## 6. 防泄漏铁律

- bench schema 与训练 schema 完全不相交（切分按 schema_id，见 plan 铁律）
- bench 不参与任何超参选择 / 早停判断
- 修复子集的 wrong_sql 不进任何训练集
