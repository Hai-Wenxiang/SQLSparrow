# SQLSparrow 数据工厂 · 生成规范 v1.1

> 本文件是数据生成/审校的**唯一权威规范**。所有生成任务（schema / 样本 / judge）必须逐条遵守。
> 产出经确定性脚本校验（执行校验是项目可信度根基），违反红线的样本会被门禁直接拒绝。
> **v1.1 增补（2026-11-14 扩量）**：两步修复链、相对时间表述、reasoning 字段——见 §2.5/§2.3/§2.7，v1 批次无需回补。

---

## 0. 通用红线（所有任务）

1. **SQLite 方言**，单条 `SELECT`（允许 UNION/子查询/CTE/窗口函数），禁止 INSERT/UPDATE/DELETE/PRAGMA。
2. **确定性**：禁止 `random()`、`randomblob()`、`current_timestamp/current_date/current_time`；`date()/datetime()/strftime()/julianday()` 的参数不得含 `'now'`/`'localtime'`/`'utc'`（要按年份过滤就写 `>= 2025-01-01` 这类字面量）。
3. **非空结果**：金标 SQL 在该 schema 的种子数据上必须至少返回 1 行。写完可以心算验证过滤条件命中了种子数据里的哪些行。
4. **全序 ORDER BY**：凡带 `ORDER BY` 的金标 SQL，排序列组合必须唯一确定每行顺序（平局时追加排序列，如 `ORDER BY "月份", "订单ID"`）——两次执行结果不一致的样本会被拒绝。
5. **中文/混合标识符一律双引号**：`SELECT "姓名" FROM "学生表" WHERE "籍贯" = '浙江'`；纯英文/拼音标识符可不加引号。
6. **SQL 写成单行**（JSON 字符串里不出现字面换行；长 SQL 用空格分隔）。
7. 输出 JSONL，UTF-8，一行一条 JSON。写完用以下命令自检坏行并修复后再汇报完成：
   ```
   .venv/Scripts/python -c "import json,sys;[json.loads(l) for l in open(r'<你的chunk文件>',encoding='utf-8') if l.strip()];print('OK')"
   ```
8. 宁缺毋滥：自己拿不准歧义与否的题，直接不生成。

---

## 1. 任务一：schema 语料生成

### 1.1 交付物

每个 schema 一个文件：`data/schemas/corpus/{schema_id}_{domain_slug}_{naming}.sql`，外加一条 metadata 写入你批次的 chunk 文件（如 `data/out/raw/meta_chunk_a.jsonl`）。

### 1.2 文件内格式（必须含两个分隔标记）

```sql
-- SQLSparrow schema s0001 · 领域=电商 · naming=cn · comments=yes
-- >>> DDL
CREATE TABLE "订单表" (
    "订单ID" INTEGER PRIMARY KEY,
    "客户ID" INTEGER NOT NULL REFERENCES "客户表"("客户ID"),
    "下单日期" TEXT NOT NULL,          -- 格式 YYYY-MM-DD，跨 2022~2026
    "金额" REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO "订单表" VALUES (1, 1, '2025-03-14', 299.00), ...;
```

- `-- >>> DDL` 与 `-- >>> SEEDS` 两行标记缺一不可（训练 prompt 只取 DDL 段，建库取全文）。
- 注释风格 `comments=no` 时 DDL 内不写列注释；`comments=yes` 时关键列带 `-- 注释`。

### 1.3 多样性矩阵（按你批次分到的槽位执行，一个 schema 一个组合）

- **领域 14 选 1（v1.2 增补 +制造/能源/保险/教培）**：电商 ecommerce / 教务 school / 医院 hospital / 物流 logistics / 财务 finance / 社交 social / IoT iot / 政务 gov / 餐饮 restaurant / 图书馆 library / 制造 manufacturing / 能源 energy / 保险 insurance / 教培 tutoring
- **规模**：3~15 张表
- **命名风格 naming**：
  - `en`：全英文（`orders.amount`）
  - `pinyin`：拼音缩写为主，配注释解释（`xsmc` = 学生名称，`bjg` = 籍贯）——参考国内真实库习惯
  - `cn`：纯中文（`"学生表"."籍贯"`）
  - `mixed`：中文表名+英文列名、或英文表名+中文列名等混搭
- **注释 comments**：yes / no

### 1.4 种子数据要求

- 每表 **5~20 行**；每表有主键；跨表外键引用真实存在（`PRAGMA foreign_key_check` 必须零孤儿行）
- 值要有**区分度和故事性**：过滤/聚合条件要能命中部分行而非全表（否则题没有区分度）
- 日期跨 2022~2026 多年（支撑"今年/去年/近三个月"类问题与修复链）
- 中文场景值要真实自然（姓名、城市、商品名、病种……不要 aaa/bbb 占位）
- 每个表至少一个"有语义的数值列"（金额/成绩/库存/评分……），支撑聚合与窗口题

### 1.5 metadata 行格式（一行一个 JSON）

```json
{"schema_id": "s0001", "domain": "电商", "domain_slug": "ecommerce", "naming": "cn", "comments": "yes", "n_tables": 5, "tables": ["订单表", "客户表"]}
```

`tables` 顺序 = DDL 建表顺序，表名与 DDL 完全一致。

---

## 2. 任务二：样本生成

### 2.1 输入

你批次分到的 schema 文件列表（在 `data/schemas/corpus/`）。逐个 schema 读全文（DDL + 种子数据），基于**种子数据里的真实值**出题。

### 2.2 每个_schema_ 出 12 题，难度分布固定

| 难度 | 题量 | 特征（校验脚本按此做 AST 硬检查，标签错=拒） |
|---|---|---|
| d1 | 2 | 单表过滤/投影；无 JOIN、无聚合、无子查询、无窗口 |
| d2 | 3 | 有 JOIN（含逗号连接）；无聚合/子查询/窗口 |
| d3 | 3 | 有聚合（GROUP BY 或聚合函数）；无子查询、无窗口 |
| d4 | 2 | 有子查询或 CTE；无窗口 |
| d5 | 2 | 有窗口函数（`OVER (...)`） |

### 2.3 question 要求

- 用自然中文提问，风格轮换：直接问 / 场景描述式 / 口语化 / 带具体条件值（如"金额超过 500 的"）
- **相对时间表述（v1.1）**：每 schema 至少 2 题用口语时间词（"今年 / 去年 / 今年上半年 / 最近三个月 / 上个月"），约定**今年=2026、去年=2025**（种子数据覆盖 2022~2026），SQL 侧仍写死字面量日期（红线 2）；表述须让答案唯一（如"最近三个月"指 2026 年最近完整三个月则写明口径）
- 使用与列注释一致的自然语言表达，**不得照抄列名原词当问题主体**（考察的是 schema 理解），但也不许制造指代不明的歧义（一题多解的题会被 judge 拒）
- 问题必须由该 schema 可回答，且答案非空

### 2.4 golden_sql 要求

满足通用红线；聚合题注意 `GROUP BY` 完整；窗口题优先 `ROW_NUMBER/RANK/SUM() OVER` 等常用窗口。

### 2.5 repair 链（≥30% 样本带 1 条，即每 schema 至少 4 题；v1.1：其中**至少 1 条为两步链**）

```json
"repair": [{"wrong_sql": "单行SQL", "user_feedback": "口语化反馈", "repaired_sql": "单行SQL"}, ...]
```

- `wrong_sql` = **常见真实错误**：时间范围错（去年写成今年）/ 连接键错 / 漏 WHERE / 漏 GROUP BY / 聚合列错 / 边界 off-by-one（`>` 写成 `>=`）。它必须**可执行**且结果 ≠ 金标（执行报错的 SQL 用户看到的是报错不是错结果，不合格）
- `user_feedback`：用户看到错结果后的口语反馈，描述**观察到的现象**（"这里面怎么还有去年的单子"），**不得**直接说出正确 SQL；现象必须与 `wrong_sql` 在种子数据上的**真实输出**一致（出现的数字/名单/量级不得编造——11-22 互审发现的高频瑕疵，judge 会对照种子核）
- `repaired_sql`：修复后结果与金标 EX 相等（文本可以与金标略有差异，结果必须一致）
- **两步链（v1.1）**：第一轮修复后结果仍不对（中间步 `repaired_sql` 必须可执行且仍 ≠ 金标），用户再反馈一次，第二轮修复才达标——模拟真实"改一次还不对"场景；中间步与最后一步共用同一 JSON 结构依次排列
- 错误类型与 question 内容要自然匹配，不要硬凑

### 2.6 记录格式（一行一个 JSON）

```json
{"id": "s0001_d3_004", "schema_id": "s0001", "difficulty": 3, "naming": "cn",
 "question": "上个月每家门店的销售额是多少？", "golden_sql": "SELECT ... FROM ...",
 "repair": [], "reasoning": "取订单表按门店分组 SUM 金额；用下单日期过滤 2026-05 单月"}
```

- `id` = `{schema_id}_d{难度}_{序号:03d}`，序号在你批次内该 schema 从 001 递增
- `naming` 与该 schema metadata 一致；无 repair 链写 `"repair": []`
- **reasoning 字段（v1.1 必填）**：每题附 `"reasoning"`，1~2 句简短推理链（用到哪些表 → 连接键 → 过滤/分组条件），必须与金标 SQL 实际一致（表名/键名照实写）；它是 v0.2"带推理链消融"的原料，默认不进 v0.1 训练文本
- 写入你批次的 chunk：`data/out/raw/samples/chunk_{batch}.jsonl`

---

## 3. 任务三：AI-as-judge 审校

### 3.1 输入

`data/out/validated/samples_exec_valid.jsonl`（已过执行门禁）中分给你的 id 区段。

### 3.2 五查（逐条独立判断，对照该 schema 的 DDL）

1. **歧义**：问题存在多种合理解释而金标只覆盖一种 → reject
2. **指代**：问题提到的字段/表在 schema 中不存在或指代不明 → reject
3. **可回答性**：问题超出 schema 能回答的范围 → reject
4. **问答匹配**：SQL 明显没有回答所问（问 A 答 B）→ reject
5. **难度相符**：SQL 实际特征与 difficulty 标签明显不符（如 d1 实为多表连接）→ reject

### 3.3 输出（一行一个 JSON）

```json
{"id": "s0001_d3_004", "verdict": "accept"}
{"id": "s0001_d1_001", "verdict": "reject", "reason": "问题中'最好'无明确定义，金标只按金额判断"}
```

- `verdict` 只有 `accept`/`reject`；reject 必须给 `reason`（一句话）
- 写入 `data/out/raw/judge/verdict_chunk_{batch}.jsonl`
- 判定只看文本与 schema，不重新执行 SQL（执行正确性已由门禁保证）
