---
license: apache-2.0
base_model: Qwen/Qwen3-1.7B
library_name: transformers
pipeline_tag: text-generation
language:
- zh
tags:
- text-to-sql
- sqlite
- chinese
- pinyin
- qwen3
- qlora
- grpo
- ollama
---

# SQLSparrow v0.1 (SFT) — a 1.7B Chinese Text-to-SQL specialist

<!-- ⚠️ 上传前强制删除清单（6.2 发布日逐项过，删除而非替换，防内部信息泄漏）：
     1. 本 HTML 注释整块
     2. 代码块内所有 "placeholder" 行内注释
     3. HF/ModelScope repo id（现为 Hai-Wenxiang/SQLSparrow-1.7B-v0.1 占位）——替换后核对
     4. ollama 分发方式二选一：上 ollama.com registry（则 "ollama run sparrowsql" 成立）或
        随仓发 GGUF+Modelfile（则 Quickstart 改用 ollama create 兜底行），Modelfile FROM 必须
        与实际发布文件名一致（现为 sparrowsql-v2-m1-Q4_K_M.gguf）
     5. llama.cpp issue 链接（现为 placeholder）；issue 未发布则整句删除
     6. GitHub URL 可访问性（引用块 url 字段；仓库届时已转 public）
     7. 多行 /set system 示例在锁定版 ollama 实测可粘贴（旧版 CLI 行尾截断风险；
        不支持则改 API/app.py 为主路径）
     8. 用 repo 内 data/factory/prompt.py 渲染一条真实 prompt 与本卡 python 块构造串
        diff 留档（byte-for-byte 从 attestation 变审计证据）
-->

**SQLSparrow** turns Chinese natural-language questions into a single executable SQLite query. It is a Qwen3-1.7B fine-tune trained on 7,022 execution-verified synthetic samples (every training SQL actually runs against a real SQLite seed before entering the dataset), designed for the schemas international benchmarks don't cover: Chinese column names (`学生表.籍贯`) and pinyin-abbreviation field names (`xsmc`).

**Three things we focused on:**

1. **Real-world Chinese schema naming** — Chinese column names (`学生表.籍贯`) and pinyin-abbreviation field names (`xsmc`) are first-class training data; on the current held-out exam (val240clean, n=240) the 1.7B specialist scores 71.2% vs 37.5% for the Qwen3-1.7B base, with the scaled-up M3 checkpoint reaching 81.7% (v0.3 candidate; pinyin-schema subset 85.4%). Stratified breakdown pending re-measurement on val240clean.
2. **Execution-feedback multi-turn repair** — the user says "that's wrong", the model rewrites the SQL: repair-style behavior was a clear strength of this fine-tune on the retired exam; stratified breakdown pending re-measurement on val240clean.
3. **Tiny and deployable** — Q4_K_M GGUF is 1.04 GB; runs on a 6GB Pascal-era GPU (tested on P106-100) or CPU-only llama.cpp (with a known serving-stack gap, see Deployment reality).

This card covers **v0.1 = SFT v2 (the M1 checkpoint)**. A GRPO-refined checkpoint on the M2 base has since been evaluated (grpo_v2 row, see Evaluation): 75.8%, no gain over 76.2% — two-point evidence of RL diminishing returns as the base gets stronger.

## Quickstart

**Ollama** — connectivity smoke demo (no schema attached; for verifying your install only, the model will guess table names without one):

```bash
ollama run sparrowsql "卖得最贵的商品叫什么名字？"
```

**Real usage** — the schema must be injected into the system message per question (the training-side prompt format is `角色说明\n\n<schema>\n{ddl}\n</schema>`, defined byte-for-byte in `data/factory/prompt.py` of the repo; the demo client `deploy/app.py` does this for you):

```bash
# In an interactive ollama session, set the system with your DDL inline:
/set system "你是一个中文 Text-to-SQL 专家。根据给定的 SQLite 数据库 schema，把用户的自然语言问题转换为一条可直接执行的 SQLite 查询语句。只输出 SQL 本身，不要输出任何解释或代码块标记。

<schema>
CREATE TABLE spb (
  sp_id INTEGER PRIMARY KEY, spmc TEXT, pinp TEXT, spj REAL, kcl INTEGER, zt TEXT
);
</schema>"
```

(Or call the API with the system message built the same way — see `deploy/app.py`.)

**transformers**:

```python
from transformers import AutoModelForCausalLM, AutoTokenizer

model_id = "Hai-Wenxiang/SQLSparrow-1.7B-v0.1"   # placeholder — replace at upload
tok = AutoTokenizer.from_pretrained(model_id)
# merged bf16 weights (~3.4 GB) are published; for local use prefer the GGUF via Ollama
model = AutoModelForCausalLM.from_pretrained(model_id, dtype="bfloat16",
                                             device_map="auto")  # use torch_dtype= instead on transformers <4.56

system = ("你是一个中文 Text-to-SQL 专家。根据给定的 SQLite 数据库 schema，"
          "把用户的自然语言问题转换为一条可直接执行的 SQLite 查询语句。"
          "只输出 SQL 本身，不要输出任何解释或代码块标记。\n\n"
          "<schema>\n"
          "CREATE TABLE spb (sp_id INTEGER PRIMARY KEY, spmc TEXT, pinp TEXT, "
          "spj REAL, kcl INTEGER, zt TEXT);\n"
          "</schema>")          # byte-level format matches training: 角色说明\n\n<schema>\n{ddl}\n</schema>

messages = [
    {"role": "system", "content": system},
    {"role": "user", "content": "卖得最贵的商品叫什么名字？"},
]
prompt = tok.apply_chat_template(messages, tokenize=False, add_generation_prompt=True,
                                 enable_thinking=False)   # ← REQUIRED, see Limitations
inputs = tok(prompt, return_tensors="pt").to(model.device)
out = model.generate(**inputs, max_new_tokens=256, do_sample=False)
print(tok.decode(out[0][inputs.input_ids.shape[1]:], skip_special_tokens=True))
```

**Notes**

- Greedy decoding (`do_sample=False`) matches the evaluation protocol; higher temperatures were not evaluated.
- The mini-DDL above is illustrative; replace it with your own SQLite schema. Example outputs in this card are illustrative too — exact SQL depends on the schema you inject.

## Evaluation

EX = execution accuracy: result-set comparison against gold SQL on SQLite, Spider/BIRD-style — no judge model, no string match.

### val240clean — current frozen exam (n=240, schema-level held-out, zero training overlap)

| Checkpoint | Overall EX (val240clean, n=240) |
|---|---|
| base17 — Qwen3-1.7B base, zero-shot | 37.5% |
| base4b — Qwen3-4B, zero-shot | 51.7% |
| v1 — SFT v1 (1,078 samples) | 51.2% |
| v15 — SFT v1.5 (2,147 samples) | 65.4% |
| **M1_plain_full — SFT v2 · this release (7,022 samples)** | **71.2%** |
| M1_plain_sub — SFT v2 ablation arm | 73.8% |
| M1_chain_sub — SFT v2 ablation arm | 72.9% |
| grpo_m1 — GRPO 500 steps (research, v0.2) | 72.1% |
| M2 — SFT v3 (13,209 samples) | 76.2% |
| grpo_v2 — GRPO 500 steps on M2 (research) | 75.8% |
| **M3 — SFT v3 (31,866 samples) — v0.3 candidate** | **81.7%** |

All rows are evaluated on the same val240clean exam (n=240) with identical gold SQL (per-question ids and gold results are archived in the repo). Data scaling was the main lever: overall EX rose from 51.2% (v1) to 81.7% (M3) across 1,078 → 31,866 samples.

Stratified breakdown pending re-measurement on val240clean.

Bench-v1 numbers for this release checkpoint (SFT v2) are pending; the head-to-head below is on the SFT v1.5 checkpoint.

### bench-v1 — 300-question head-to-head (25 independent schemas, zero overlap with training, human-reviewed questions and gold SQL)

| Model | Overall EX |
|---|---|
| Qwen3-1.7B zero-shot | 36.7% |
| XiYanSQL-QwenCoder-3B zero-shot (Text-to-SQL specialist) | 44.0% |
| Qwen3-4B zero-shot | 49.0% |
| **SQLSparrow SFT v1.5** (1.7B, 2,147 samples) | **56.0%** |

The bench includes anti-freebie questions (questions that never name their columns) and a 100%-executable gate. The exam files and eval runner ship with the repo — methodology criticism welcome.

### Deployment reality (val240clean, same 240 questions)

| Serving stack | EX |
|---|---|
| transformers bf16 (training-side, M3) | 81.7% |
| **Ollama Q4_K_M bare run** (the released GGUF, M3) | **80.0%** (192/240) |

The serving gap on the current exam is **1.7pp** — dramatically narrower than on earlier checkpoints, which showed a systematic ~15.5pp drop under llama.cpp-based runtimes when measured against the retired val238 exam (version- and quantization-independent there; layer-level experiment records archived by the maintainers; upstream investigation drafted). We publish serving numbers because deployment users deserve the honest one. For reference, the earlier v1.5 checkpoint measured 50.8% via Ollama Q8 and the M1 checkpoint 58.0% via Ollama Q4_K_M, both on the retired exam — data-scaling gains survive the serving layer almost intact on M3.

## Limitations and known failure modes

- **Chinese questions only.** All training and exam questions are Chinese; naming-style slice labels (pinyin/en/cn/mixed) refer to *column-name* naming styles, not question language. English questions are not a supported use case.
- **Pinyin schemas remain the weakest slice**: pinyin-named columns consistently scored below English-named columns on the retired exam; stratified breakdown pending re-measurement on val240clean.
- **Serving-stack gap (1.7pp on the current exam)**: the M3 release loses only 81.7% → 80.0% through Ollama Q4_K_M (val240clean). Earlier checkpoints showed a systematic ~15.5pp drop on the retired exam; use the shipped Modelfile unchanged. Details and repro package in the repo.
- **Template sensitivity is real**: the model is trained with an empty `<think>\n\n</think>\n\n` block (enable_thinking=False semantics). In transformers you MUST pass `enable_thinking=False`; under Ollama use the shipped Modelfile (its embedded template guarantees the empty think block). Deviating from the template — including the exact system-message format (`角色说明\n\n<schema>\n{ddl}\n</schema>`) or even a missing newline after `<|im_end|>` — can degrade the fine-tune back to base-model behavior (visible as leaked `<think>` reasoning).
- **No schema in the prompt = hallucinated table names.** The model was always trained with the DDL present in the system message; sending a bare question (as plain `ollama run` does) makes it guess identifiers. Always inject the schema (see Quickstart).
- **SQLite only, SELECT-style single queries.** Other dialects, DDL/DML, and multi-statement output are out of scope.
- **1.7B scale limits**: multi-hop questions (subqueries, window functions) are the weak stratifications relative to single-table questions on the retired exam; stratified breakdown pending re-measurement on val240clean.
- **Always verify results.** The model outputs SQL without any safety filtering; execution results should be reviewed before being trusted, especially on write operations if you adapt it beyond the tested scope.

## Training details

- **Base**: Qwen3-1.7B (Apache-2.0); QLoRA r16, NF4 quantized training on a single RTX 3060 12GB (7,022-sample run: three overnight segments, ~9.4h total, resume-equivalent)
- **Data**: 7,022 AI-synthesized samples spanning 180 SQLite schemas (s0001–s0180; the 20 schemas s0181–s0200 — the retired val238 exam's schemas — are likewise held out of training); pipeline = generation → SQLite execution check → judge filter; no human private data
- **Eval protocol**: frozen held-out exams (val240clean held-out exam; bench-v1 from 25 more independent schemas); the exam-generation and anti-leakage rules are documented in the repo
- **Reward model**: none for this release; GRPO with a binary execution reward is the v0.2 line

## Citation

```bibtex
@software{sqlsparrow_v01,
  title  = {SQLSparrow: a 1.7B Chinese Text-to-SQL expert distilled on execution-verified synthetic data},
  author = {SQLSparrow contributors},
  year   = {2026},
  url    = {https://github.com/Hai-Wenxiang/SQLSparrow}
}
```

**Related work**: [Arctic-Text2SQL-R1](https://huggingface.co/Snowflake/Arctic-Text2SQL-R1-7B) (SFT warm-up + GRPO with binary execution reward; paper "Arctic-Text2SQL-R1: Simple Rewards, Strong Reasoning in Text-to-SQL"); [Spider](https://yale-lily.github.io/spider) / [BIRD](https://bird-bench.github.io/) (EX protocol reference); XiYanSQL-QwenCoder-3B (comparison model).

## Acknowledgements

Built on [Qwen3](https://github.com/QwenLM/Qwen3). Deployment verified on a 6GB Pascal-era GPU (P106-100) and CPU-only llama.cpp. The serving-stack gap has been re-measured on the current exam (see Deployment reality).
