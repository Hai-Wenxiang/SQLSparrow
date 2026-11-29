# 知乎长文素材骨架（T-DOC-ZHIHU · 只整理不发布）

> 目标：为 6.3 的知乎长文备好**素材骨架**（章节 + 每节素材引用 + 候选标题），不是成稿。
> 产出：`zhishu_draft.md`。素材都在包内 `materials/`（调查报告 / achievements / plan / data_board）。

## 建议章节线（按"踩坑叙事"组织，别写成教程）

1. **开局：1.7B 小模型凭什么做中文 Text-to-SQL** —— 用调查报告的竞品格局 + 拼音断层数据
   （素材：docs_调查报告-SQLSparrow.md、achievements a-011/a-001）
2. **数据工厂：100% 过执行门禁是怎么做到的** —— 双跑确定性/全序 ORDER BY/AST 难度匹配 +
   judge 拒 19 条的全是叙事问题（门禁管可执行，judge 管真实）
   （素材：plan.json p1 notes、achievements a-005、data_board 里程碑政策）
3. **SFT：数据翻倍 +11.7pp** —— scaling 曲线前两点（63.3%→65.5%），里程碑制为什么不为中间量开训
   （素材：achievements a-012/a-015、data_board policy）
4. **GRPO：150 步零增益教会我们的事** —— 组内零方差=无信号、长 prompt logits OOM、
   3060 GRPO 可行性（紧凑子集 +1.2pp）
   （素材：achievements a-014、plan p3 notes）
5. **部署：GGUF 掉 16pp 的元凶排查** —— 模板层/量化/运行时三层洗清法，决定性对照实验设计
   （素材：achievements a-013、plan p5 notes）
6. **任务大厅：一个人怎么指挥多台旧 GPU** —— 里程碑门槛 + 原子认领锁的设计（本文的日常就是素材）
   （素材：docs/任务大厅.md、tools/tasks_catalog.json）

## 硬性要求

- 每节列：核心论点一句话 + 引用的具体数字/文件 + 缺什么素材（标 TODO）
- 3 个候选标题（一个数据向、一个踩坑向、一个反直觉向）
- 所有数字必须能在 materials/ 里找到出处，禁止凭记忆写
