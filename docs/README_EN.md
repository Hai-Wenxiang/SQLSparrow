# SQLSparrow 🐦 — 1.7B Chinese Text-to-SQL specialist (v0.3 released)

> [!NOTE]
> **v0.3 released** ([ModelScope](https://modelscope.cn/models/Hanshu12138/SQLSparrow-1.7B) & this repo, tag v0.3; M3 checkpoint: val240clean 81.7% · 80.0% served via Ollama).
> In progress: bench expansion to 500 questions under final review; HF upload in prep. GRPO ablations showed no gain at either scale (RL line paused — see Evaluation).

<p align="center">
  <img src="assets/first-screen.gif" width="720" alt="SQLSparrow demo: ask in natural language → get SQL → executed against a seed database"><br/>
  <b>1.7B Chinese Text-to-SQL expert model · QLoRA SFT + GRPO execution reward · runs on 6GB VRAM or CPU after Q4 quantization</b><br/>
  Base: Qwen3-1.7B (Apache-2.0) · This repo: Apache-2.0
</p>

<p align="center">
  English · <a href="README.md">简体中文</a>
</p>

<p align="center">
  <a href="#-quick-start">Quick Start</a> · <a href="#-sqlsparrow-bench">Benchmark</a> · <a href="#evaluation-results">Evaluation Results</a> · <a href="#-related-work">Related Work</a>
</p>

## Why This Project

Real-world Chinese enterprise databases are full of Chinese column names (`学生表.籍贯`, "student.origin") and pinyin-abbreviation field names (`xsmc`). Academic benchmarks stopped at the 2021–2023 annotation era, and nobody has systematically evaluated **≤2B** small models in the LLM era. SQLSparrow distills small models with 30K AI-synthesized, execution-verified Chinese samples, and nails three points nobody worked through:

1. **Tiny size + modern evaluation on Chinese schemas** (the base model struggles badly on pinyin column names (stratified re-measurement pending on val240clean))
2. **Execution-feedback multi-turn repair** (the user says "that's wrong", the model rewrites the SQL — repair context helps the base model substantially (stratified re-measurement pending on val240clean))
3. **One-command deployment on a 6GB Pascal-era GPU with Ollama** (`ollama run sparrowsql` and it just works)

## Evaluation Results

> All rows on the current clean exam val240clean (n=240) · schema-level held-out

| Model | Overall EX |
|---|---|
| Qwen3-1.7B zero-shot | 37.5% |
| Qwen3-4B zero-shot | 51.7% |
| + SFT v1 (1,078 samples) | 51.2% |
| + SFT v1.5 (2,147 samples) | 65.4% |
| **+ SFT v2 · M1 (7,022 samples) — this release** | **71.2%** |
| + M1 ablation plain_sub | 73.8% |
| + M1 ablation chain_sub | 72.9% |
| + GRPO 500 steps on M1 | 72.1% |
| + SFT v3 · M2 (13,209 samples) | 76.2% |
| **+ SFT v3 · M3 (31,866 samples) — v0.3 candidate** | **81.7%** |
| + GRPO-v2 500 steps on M2 | 75.8% |

> Stratified breakdown pending re-measurement on val240clean.
>
> EX = execution accuracy (result-set comparison, aligned with the Spider/BIRD protocol). The 1.7B specialist reaches 71.2% vs 37.5% for its untuned base, while using only 42% of the 4B generalist's parameters;
> **M1 main point** (SFT v2 · 7,022-sample frozen snapshot, trained across three overnight segments, 9.4h in total) lands at 71.2% on val240clean, and the scaling ladder holds step by step (1,078 → 2,147 → 7,022 → 13,209 → 31,866 samples: 51.2% → 65.4% → 71.2% → 76.2% → **81.7%**) —
> on the retired exam, the pinyin-schema weakness kept narrowing with scale and multi-turn repair remained a clear strength (stratified re-measurement pending). Deployment reality on the current exam (M3 via Ollama Q4_K_M): **80.0%** vs 81.7% under transformers — a serving gap of only 1.7pp (earlier checkpoints lost ~15.5pp through the same stack on the retired val238 exam). Details in [eval/results/](./eval/results/).

## 🏆 bench-v1 Official Head-to-head

> 300-question frozen exam · 25 independent schemas · zero overlap with training

| Model | Overall EX |
|---|---|
| Qwen3-1.7B zero-shot | 36.7% |
| XiYanSQL-QwenCoder-3B zero-shot (Text-to-SQL specialist) | 44.0% |
| Qwen3-4B zero-shot | 49.0% |
| **SQLSparrow SFT v1.5** (1.7B, 2147 samples) | **56.0%** |

> Beats the Text-to-SQL-specialized XiYan-3B by **+12pp** and the 2.4×-parameter Qwen3-4B by **+7pp**.
> The exam includes anti-freebie questions (questions that never read out column names), a 100%-executable gate,
> and zero schema overlap with the training set (25 bench-only databases, physically isolated).
> Both the eval runner and the exam ship open-source with this repo.

## 🚀 Quick Start

```bash
# Environment (locked versions in requirements.lock.txt)
python -m venv .venv && .venv/Scripts/pip install -r requirements.txt
python tests/smoke_env.py            # 5-point health check: CUDA / SQLite Chinese / EX protocol / Qwen3 template / NF4

# Eval runner (golden self-check should score 100%; pass --model to evaluate any model)
python eval/runner.py --samples data/out/validated/samples_exec_valid.jsonl --backend golden

# After release: one command and you're using it
ollama run sparrowsql "卖得最贵的商品叫什么名字？"   # "What's the name of the most expensive product?"
```

## 📊 SQLSparrow-Bench

A 300–500-question Chinese benchmark with human final review: 5 difficulty levels × 4 naming styles × direct-QA/multi-turn-repair — three dimensions in total.
Design spec and hard anti-leakage rules: [eval/bench/README.md](./eval/bench/README.md).

## 🔬 Related Work

DuSQL/CHASE/SeSQL = 2021–2023 academic annotation era, no systematic evaluation of ≤2B small models; the "multi-turn" in CHASE/SeSQL is clarification-seeking, not execution-feedback repair; BIRD-History/INTERACT target English large models. On the method side, "SFT warm-up + GRPO execution reward" aligns with Arctic-Text2SQL-R1 (a binary, simple reward is enough).

## Repository Layout

```text
├── data/     # schema corpus (100 databases) + data factory (generate → SQLite execution check → judge filter)
├── train/    # sft.py (QLoRA + empty-think-block mask) / grpo.py (GRPO + execution reward) / reward.py
├── eval/     # runner.py (EX + difficulty stratification) + bench/ (our benchmark) + results/
├── export/   # LoRA merge → GGUF quantization (v0.3 GGUF shipped to ModelScope)
├── deploy/   # Modelfile + Gradio demo
├── tests/    # smoke tests + fixtures
└── docs/     # project proposals / survey report / hardware notes
```

## 简体中文

The full Chinese README lives at [README.md](./README.md) — this file is its complete English counterpart, and both ship together from v0.1.

---


> ⚠️ `.env` holds private deployment configuration; it is blocked by [.gitignore](./.gitignore) and must never be committed.
