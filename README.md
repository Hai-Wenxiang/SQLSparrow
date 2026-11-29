# SQLSparrow 🐦 — 1.7B 中文 Text-to-SQL 专精模型（v0.3 已发布）

> [!NOTE]
> **v0.3 已发布**（[ModelScope](https://modelscope.cn/models/Hanshu12138/SQLSparrow-1.7B) / 本仓库 tag v0.3；M3 checkpoint：val240clean 81.7% · Ollama 部署口径 80.0%）。
> 路线中：bench 扩至 500 题冻结终审、HF 上架筹备。GRPO 两规模消融结论为无增益（RL 线暂缓，详见评测表）。

<p align="center">
  <img src="assets/first-screen.gif" width="720" alt="SQLSparrow 演示：自然语言问 → SQL 答 → 种子库执行"><br/>
  <b>1.7B 中文 Text-to-SQL 专家模型 · QLoRA SFT + GRPO 执行奖励 · Q4 量化后 6GB 显存/CPU 可跑</b><br/>
  基座 Qwen3-1.7B（Apache-2.0）· 本仓库 License Apache-2.0
</p>

<p align="center">
  <a href="#-快速开始">快速开始</a> · <a href="#-sqlsparrow-bench">Benchmark</a> · <a href="#-评测结果">评测结果</a> · <a href="#-测试">测试</a> · <a href="#-related-work">Related Work</a> · <a href="#english">English</a>
</p>

## 为什么做这个

真实中国企业库大量存在中文列名（`学生表.籍贯`）和拼音字段名（`xsmc`），学术基准停留在
2021-2023 标注时代，LLM 时代无人对 **≤2B** 小模型做系统评测。SQLSparrow 用 AI 合成 +
执行校验的 3 万条中文数据蒸馏小模型，做三个别人没做透的点：

1. **极小尺寸 + 中文 schema 的现代评测**（拼音列名上基座只有 21.7%，见下表）
2. **执行反馈驱动的多轮修复**（用户说"不对"，模型改 SQL——修复上下文能把基座从 25.9% 抬到 50%）
3. **6GB Pascal 老卡 + Ollama 一键部署**（`ollama run sparrowsql` 即用）

## 评测结果

> 干净考卷 val240clean：s0271–s0300 留出库 240 题，与全部训练数据零重叠

> ⚠️ **考卷泄漏修正记录（2026-11-20）**：此前使用的 val238 考卷经三层验证发现 238 题全部被卷入
> 训练集（同题同金标），本节以下数字全部换用重建的干净考卷重新实测；旧口径数字作废，
> 事件与处置见本仓库提交历史（考卷泄漏事件与重建记录）。

| 模型 | 总体 EX | 直答 | 多轮修复 | pinyin |
|---|---|---|---|---|
| Qwen3-1.7B 零样本 | 37.5% | — | — | — |
| Qwen3-4B 零样本 | 51.7% | — | — | — |
| + SFT v1（1078 条） | 51.2% | 71.2% | — | 51.0% |
| + SFT v1.5（2147 条） | 65.4% | 86.2% | — | 67.7% |
| **+ SQLSparrow SFT v2 · M1**（全量快照） | **71.2%** | 88.3% | 88.3% | 69.8% |
| + M1 子集臂 · 无链（reasoning 子集） | **73.8%** | — | 92.5% | **77.1%** |
| + M1 子集臂 · 带推理链（消融） | 72.9% | — | 89.4% | 75.0% |
| + SFT v2 · M2（12K 快照） | 76.2% | — | — | — |
| **+ SFT v3 · M3（30K 快照，v0.3 候选）** | **81.7%** | 73.3% | 94.7% | **85.4%** |
| + M3 子集臂 · 带推理链（30K 消融复核） | 78.8% | 71.2% | 90.4% | 82.3% |
| + GRPO 500 步（难题池，M1/SFT v2 基座） | 72.1% | — | 88.3% | 71.9% |
| + GRPO-v2 500 步（难题池，M2 基座） | 75.8% | 65.8% | 91.5% | 81.3% |

> EX = 执行准确率（结果集比对，对齐 Spider/BIRD 口径）。干净口径下的三条结论：
> ① **scaling 成立且未饱和**：1078→2147→12K→30K = 51.2→65.4→76.2→**81.7%**，1.7B 专家对 4B 通用零样本
> （51.7%）反超 **+30.0pp**——"小专家 > 大通用"全面兑现，拼音 51→85% 断层抹平；
> ② **推理链消融（双规模硬结论）**：M1 规模 -0.8pp（噪声内）、M3 规模 78.8% vs 81.7% = **-2.9pp
> （明确负向）**——推理链在两规模均无增益，全量采无链渲染（省 ~60% 训练 token）；
> ③ **GRPO 两点对照（难题池 500 步）**：M1 基座 +0.9pp（71.2→72.1）；M2 基座 **−0.4pp（75.8 vs 76.2，1 题，噪声内）**
> —— 增益随基座变强缩小至消失，**RL 边际递减两点对照成立**（monitor 三指标全程健康，排除训练异常解释），大剂量留给 v0.2 需据此重新论证；
> 拼音断层随 scaling 收窄：51→68→77%（无链臂）。
> 明细见 [eval/results/val240clean/](./eval/results/val240clean/)；考卷构建方法与 sha256 见
> data/out/val240clean.MANIFEST.txt。
>
> **部署口径**：sparrowsql-v3 GGUF（Q4_K_M）已部署 Ollama，干净考卷 val240clean 实测
> **80.0%（192/240）**，vs transformers 81.7%——**serving gap 仅 -1.7pp**（早期 checkpoint 在旧考卷
> val238 上曾系统性掉 ~15.5pp；逐层归因：transformers → llama.cpp 直连 **-9.6pp**、Q4 量化
> **-5.1pp**、Ollama 封装 **≈0**，空思考块模板补丁价值 **≈+36pp**，数据与复现记录见
> [tests/README.md](./tests/README.md)，该组为旧考卷口径仅作链路层间相对对照）。

## 🚀 快速开始

```bash
# 环境准备（锁定版本见 requirements.lock.txt）
python -m venv .venv && .venv/Scripts/pip install -r requirements.txt
python tests/smoke_env.py            # 5 项体检：CUDA/SQLite 中文/EX 口径/Qwen3 模板/NF4

# 评测 runner（金标自检应 100%；换 --model 评任意模型）
python eval/runner.py --samples data/out/validated/samples_exec_valid.jsonl --backend golden

# 发布后：一条命令用起来
ollama run sparrowsql "卖得最贵的商品叫什么名字？"

# 测试（460+ 纯逻辑单测，秒级；GPU e2e 在 Ollama 在跑时生效，不可达自动 skip）
.venv/Scripts/python -m pytest tests/unit -k "not ollama"
```

## 🧪 测试

三层防线，详见 [tests/README.md](./tests/README.md)：

- **纯逻辑单测（460+ 条，秒级，无 GPU / 无外联）**：EX 口径 / 执行核心（query_only 防写、超时中断）/
  GRPO 奖励方向性 / 评测 runner / 数据工厂两道门禁（AST 难度 + 不确定性黑名单）/ 任务大厅门槛矩阵 /
  打包防冲卷铁律 / 结果文件锚点（README 每个数字可溯源到 eval/results/*.json）。
- **GPU 端到端**：Ollama chat → extract_sql → 建库执行 → EX 比对（部署链路验收，Ollama 不可达自动 skip）。
- **冒烟体检**：`python tests/smoke_env.py`（CUDA / SQLite 中文 / 模板 / NF4）。

> 依赖本地组件（`dashboard/`，gitignore）的测试在 fresh clone 上自动整组 skip，不影响其余用例。

## 📊 SQLSparrow-Bench

300~500 题人工终审中文基准：难度五级 × 命名四风格 × 直答/多轮修复三维度。
设计规范与防泄漏铁律见 [eval/bench/README.md](./eval/bench/README.md)。

## 🔬 Related Work

DuSQL/CHASE/SeSQL = 2021-2023 学术标注时代，无 ≤2B 小模型系统评测；CHASE/SeSQL 的多轮
是追问澄清而非执行反馈修复；BIRD-History/INTERACT 面向英文大模型。方法路线上，
"SFT 预热 + GRPO 执行奖励"对齐 Arctic-Text2SQL-R1（二元简单奖励就够）。

## 目录结构

```text
├── data/     # schema 语料（500 库 + bench 25 库）+ 数据工厂（生成→SQLite执行校验→judge过滤）
├── train/    # sft.py（QLoRA+空think块mask）/ grpo.py（GRPO+执行奖励）/ reward.py
├── eval/     # runner.py（EX+难度分层）+ bench/（自建基准）+ results/
├── export/   # LoRA merge → GGUF 量化
├── deploy/   # Modelfile + Gradio demo
├── tests/    # 冒烟体检 + 460+ 纯逻辑单测 + GPU e2e
└── docs/     # 立项方案 / 调查报告 / 错例归因 / 复现验证
```

## English

**SQLSparrow** is a 1.7B Chinese Text-to-SQL expert model distilled with 30K
execution-verified synthetic samples (QLoRA SFT) and refined with GRPO under a binary
execution reward (result-set comparison, Arctic-Text2SQL-R1 style). It targets three
under-served niches: modern evaluation of ≤2B models on Chinese/pinyin schemas,
execution-feedback multi-turn SQL repair, and one-command deployment on 6GB GPUs via
Ollama. Benchmark (SQLSparrow-Bench, 300-500 human-reviewed questions) and the eval
runner will be released alongside v0.1. See the Chinese sections above for details;
full English README ships with v0.1.

---


> ⚠️ `.env` 含服务器明文密码，已被 [.gitignore](./.gitignore) 挡住，绝不提交。
