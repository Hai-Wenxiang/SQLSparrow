# M1 错例归因 · 运行手册（T-ANAL-M1-ERRCASE）

## 包内容

- `errcase_input/m1_all_238.json`：M1 评测全量逐条（238 条：id/ok/golden_sql/pred_sql/error/difficulty/naming/has_repair）
- `errcase_input/errors_63.json`：已预筛的 63 条错例（你的工作对象）
- `corpus/`：val238 涉及的 20 个留出库（DDL+SEEDS，可重建 SQLite 真执行验证）

## 归因流程

1. 逐条读 `errors_63.json`，判断错误类型，建议分类（可增删）：
   schema 幻觉（捏造列/表）/ 聚合逻辑错（GROUP BY/HAVING）/ 窗口用法错 / 时间口径错（今年/去年边界）/ JOIN 键错 / repair 反馈误导（多轮题） / 其他
2. 拿不准时用 corpus 重建库真执行验证：
   ```python
   import sqlite3, json
   conn = sqlite3.connect(':memory:'); conn.executescript(open('corpus/s0182.sql', encoding='utf-8').read())
   print(conn.execute(pred_sql).fetchall()[:5]); print(conn.execute(golden_sql).fetchall()[:5])
   ```
3. 产出 `results/errcase_m1.md`：
   - 错误类型分布表（计数 + 占比）
   - 每类 2-3 个代表案例（id + 金标 vs 生成 + 一句归因）
   - GRPO v2 难题池建议（哪类错适合进池、建议占比）
   - README「失败模式」小节素材段（3-5 句话）
4. 交卷：`python tools/taskctl.py done T-ANAL-M1-ERRCASE --result-dir results/`

## 硬规矩

- 归因必须基于证据（真执行比对或明确报错），不猜
- 数字（如各类占比）必须与 errors_63.json 一致
