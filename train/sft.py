"""SQLSparrow SFT 冷启动训练：Qwen3-1.7B QLoRA（transformers Trainer + peft，TRL 为底自行实现）。

设计要点（对齐 docs/调查报告-SQLSparrow.md 6.1/6.2 与首推方案阶段 2）：
  - QLoRA：NF4 + 双重量化，LoRA r=16 / alpha=32 / lr=2e-4（3060 12GB 约 4-8 小时全量）
  - 数据记录格式见 data/README.md（id/schema_id/question/golden_sql/repair），
    DDL 按 schema_id 从 corpus 目录取（-- >>> DDL 段），对话渲染统一走 data/factory/prompt.py
  - Qwen3 thinking 坑：全样本按 enable_thinking=False 语义构造——训练序列中 assistant
    目标段含空 think 块（<think>\n\n</think>\n\n），但对空 think 块不计损失（对齐 ms-swift
    ignore_empty_think）；loss 只落在最终金标 SQL + <|im_end|>（repair 链的 wrong_sql 是
    历史条件，模型不该学会输出错误 SQL，因此全部 mask）

用法（冒烟，fixtures 在 tests/fixtures/）：
  .venv/Scripts/python train/sft.py \
      --data tests/fixtures/smoke_train.jsonl \
      --corpus-dir tests/fixtures/smoke_corpus \
      --out <data-drive>/checkpoints/smoke-sft \
      --max-steps 500 --seq-len 512 --batch-size 4 --demo

用法（全量，阶段 1 数据就绪后）：
  .venv/Scripts/python train/sft.py \
      --data data/out/train/train.jsonl --corpus-dir data/schemas/corpus \
      --out <data-drive>/checkpoints/sft-v1 --epochs 3 --seq-len 2048

用法（长任务分段跑，效果与连续跑一致）：每段同一条命令 + --resume，
段末 max-hours 在步边界停车并已存 checkpoint（含优化器/调度器/RNG）：
  .venv/Scripts/python train/sft.py ... --save-steps 250 --max-hours 4 --resume
  ⚠️ 分段间必须：同一冻结数据快照、同一超参（batch/seq/lr/seed）、同一 GPU；
  checkpoint 只保留最近 save_steps 粒度的恢复点，段边界会重算 ≤save_steps 步（无损，只是耗时）
"""
from __future__ import annotations

import argparse
import json
import sys
import time
from dataclasses import dataclass
from pathlib import Path

import torch
from torch.utils.data import Dataset
from transformers.trainer_callback import TrainerCallback

REPO_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO_ROOT / "data" / "factory"))

import prompt  # noqa: E402  data/factory/prompt.py，SYSTEM 模板唯一权威来源

THINK_BLOCK = "<think>\n\n</think>\n\n"  # Qwen3 enable_thinking=False 的空思考块


def parse_args() -> argparse.Namespace:
    p = argparse.ArgumentParser(description="SQLSparrow SFT（QLoRA）")
    p.add_argument("--model", default="Qwen/Qwen3-1.7B", help="基座模型（HF repo 或本地路径）")
    p.add_argument("--data", required=True, help="训练样本 jsonl（data/README 记录格式）")
    p.add_argument("--corpus-dir", required=True, help="schema 语料目录（*.sql 含 DDL/SEEDS 段）")
    p.add_argument("--out", required=True, help="checkpoint 输出目录（LoRA adapter + tokenizer）")
    p.add_argument("--max-steps", type=int, default=-1, help=">0 时覆盖 epochs（冒烟用）")
    p.add_argument("--epochs", type=float, default=3.0)
    p.add_argument("--seq-len", type=int, default=2048)
    p.add_argument("--batch-size", type=int, default=4)
    p.add_argument("--grad-accum", type=int, default=1)
    p.add_argument("--lr", type=float, default=2e-4)
    p.add_argument("--lora-r", type=int, default=16)
    p.add_argument("--lora-alpha", type=int, default=32)
    p.add_argument("--seed", type=int, default=42)
    p.add_argument("--demo", action="store_true", help="训练结束后用 val 记录做一次贪心生成自检")
    p.add_argument("--demo-data", default=None, help="生成自检用的 jsonl（默认取 --data 前 2 条）")
    p.add_argument("--save-steps", type=int, default=0,
                   help=">0 时每 N 步存 checkpoint（含优化器/调度器/RNG，供分段续跑）；0=不存")
    p.add_argument("--max-hours", type=float, default=0,
                   help=">0 时训练满 H 小时在步边界干净停车（配合 --save-steps/--resume 分段跑）")
    p.add_argument("--resume", action="store_true",
                   help="自动从 --out 下最新 checkpoint-* 恢复（数据快照/超参/批次必须与前段一致）")
    p.add_argument("--resume-from", default=None,
                   help="显式指定恢复的 checkpoint 路径（回滚到指定存档点用；优先级高于 --resume）")
    return p.parse_args()


# ---------- corpus 与数据装载 ----------


def load_ddl_map(corpus_dir: str) -> dict[str, str]:
    """读 corpus 目录全部 .sql，取每个文件的 DDL 段（-- >>> DDL 与 -- >>> SEEDS 之间）。

    schema_id 取文件名 stem 首段，与 data/factory/validate_schemas.py 的约定一致
    （文件名 = {schema_id}_{domain_slug}_{naming}.sql → stem.split("_")[0]）。
    """
    ddl_map: dict[str, str] = {}
    for path in sorted(Path(corpus_dir).glob("*.sql")):
        text = path.read_text(encoding="utf-8")
        if "-- >>> DDL" not in text or "-- >>> SEEDS" not in text:
            raise ValueError(f"{path.name} 缺 -- >>> DDL / -- >>> SEEDS 标记")
        ddl = text.split("-- >>> DDL", 1)[1].split("-- >>> SEEDS", 1)[0].strip()
        if not ddl:
            raise ValueError(f"{path.name} DDL 段为空")
        sid = path.stem.split("_")[0]
        if sid in ddl_map:
            raise ValueError(f"schema_id 重复：{sid}（{path.name} 与已有文件冲突）")
        ddl_map[sid] = ddl
    if not ddl_map:
        raise FileNotFoundError(f"{corpus_dir} 下没有 .sql 语料")
    return ddl_map


def load_records(data_path: str) -> list[dict]:
    records = []
    with open(data_path, encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if line:
                records.append(json.loads(line))
    if not records:
        raise FileNotFoundError(f"{data_path} 没有样本")
    return records


# ---------- tokenize + loss mask ----------


def _chat_ids(tok, messages: list[dict], **kw) -> list[int]:
    """apply_chat_template(tokenize=True) 统一取 input_ids 为 list[int]。

    transformers 5.x 返回 BatchEncoding（input_ids/attention_mask），4.x 返回 list[int]。
    """
    out = tok.apply_chat_template(messages, tokenize=True, **kw)
    ids = out["input_ids"] if hasattr(out, "keys") else out
    if torch.is_tensor(ids):
        ids = ids.tolist()
    if ids and isinstance(ids[0], (list, tuple)):
        ids = ids[0]
    return list(ids)


def encode_record(tok, record: dict, ddl: str, seq_len: int) -> dict | None:
    """渲染一条记录为训练序列：前缀（system+user+历史轮）mask，最终金标 SQL 计损失。

    实测 Qwen3 模板（enable_thinking=False）：最终 assistant 轮自动插入空 think 块
    （<think>\n\n</think>\n\n），repair 链中间 assistant 轮不插——与调查报告 6.1 一致。
    """
    messages = prompt.render_sample(record, ddl)
    prefix_ids = _chat_ids(tok, messages[:-1], add_generation_prompt=True, enable_thinking=False)
    full_ids = _chat_ids(tok, messages, add_generation_prompt=False, enable_thinking=False)

    # 前缀边界必须严格对齐：special token（<|im_start|>/<think>）保证切分稳定
    if full_ids[: len(prefix_ids)] != prefix_ids:
        raise RuntimeError(
            f"模板前缀边界不对齐（record={record.get('id')}）：\n"
            f"prefix={tok.decode(prefix_ids)!r}\nfull={tok.decode(full_ids)!r}"
        )

    labels = list(full_ids)
    for i in range(len(prefix_ids)):
        labels[i] = -100

    # 空 think 块存在但不计损失：enable_thinking=False 时模板已把空块并进生成前缀
    # （prefix mask 覆盖），若它落在 target 开头则在此兜底 mask（对齐 ms-swift ignore_empty_think）
    think_ids = tok.encode(THINK_BLOCK, add_special_tokens=False)
    target = full_ids[len(prefix_ids):]
    if target[: len(think_ids)] == think_ids:
        for j in range(len(think_ids)):
            labels[len(prefix_ids) + j] = -100
    elif THINK_BLOCK not in tok.decode(full_ids):
        # 全序列连空 think 块都没有：模板行为与预期不符（如换基座），人工确认
        print(f"[warn] record={record.get('id')} 全序列未出现空 think 块", file=sys.stderr)

    if len(full_ids) > seq_len:
        return None  # 超长丢弃（冒烟数据不会触发；全量运行时统计打印）
    return {"input_ids": full_ids, "labels": labels}


class SFTDataset(Dataset):
    def __init__(self, feats: list[dict]):
        self.feats = feats

    def __len__(self):
        return len(self.feats)

    def __getitem__(self, idx):
        return self.feats[idx]


@dataclass
class PadCollator:
    pad_id: int

    def __call__(self, feats: list[dict]) -> dict:
        maxlen = max(len(f["input_ids"]) for f in feats)
        input_ids, labels, attn = [], [], []
        for f in feats:
            pad = maxlen - len(f["input_ids"])
            input_ids.append(f["input_ids"] + [self.pad_id] * pad)
            labels.append(f["labels"] + [-100] * pad)
            attn.append([1] * len(f["input_ids"]) + [0] * pad)
        return {
            "input_ids": torch.tensor(input_ids, dtype=torch.long),
            "labels": torch.tensor(labels, dtype=torch.long),
            "attention_mask": torch.tensor(attn, dtype=torch.long),
        }


# ---------- main ----------


def main() -> None:
    args = parse_args()
    torch.manual_seed(args.seed)

    from transformers import (
        AutoModelForCausalLM,
        AutoTokenizer,
        BitsAndBytesConfig,
        Trainer,
        TrainingArguments,
    )
    from peft import LoraConfig, get_peft_model, prepare_model_for_kbit_training

    ddl_map = load_ddl_map(args.corpus_dir)
    records = load_records(args.data)
    missing = {r["schema_id"] for r in records} - set(ddl_map)
    if missing:
        raise KeyError(f"corpus 缺少 schema: {sorted(missing)}")

    tok = AutoTokenizer.from_pretrained(args.model)
    if tok.pad_token_id is None:
        tok.pad_token = tok.eos_token

    feats, dropped = [], 0
    for r in records:
        enc = encode_record(tok, r, ddl_map[r["schema_id"]], args.seq_len)
        if enc is None:
            dropped += 1
        else:
            feats.append(enc)
    print(f"[data] 样本 {len(records)} 条 → 训练序列 {len(feats)} 条（超长丢弃 {dropped}）")

    # 首条样本肉眼检查：mask 边界 + 空 think 块
    first = feats[0]
    print("[sample] 可训练目标段:", repr(tok.decode([t for t in first["labels"] if t != -100])))

    bnb_config = BitsAndBytesConfig(
        load_in_4bit=True,
        bnb_4bit_quant_type="nf4",
        bnb_4bit_compute_dtype=torch.bfloat16,
        bnb_4bit_use_double_quant=True,
    )
    model = AutoModelForCausalLM.from_pretrained(
        args.model,
        quantization_config=bnb_config,
        dtype=torch.bfloat16,
        attn_implementation="sdpa",
    )
    model.config.use_cache = False
    model = prepare_model_for_kbit_training(model, use_gradient_checkpointing=True)
    lora_config = LoraConfig(
        r=args.lora_r,
        lora_alpha=args.lora_alpha,
        lora_dropout=0.05,
        bias="none",
        task_type="CAUSAL_LM",
        target_modules=["q_proj", "k_proj", "v_proj", "o_proj", "gate_proj", "up_proj", "down_proj"],
    )
    model = get_peft_model(model, lora_config)
    model.print_trainable_parameters()

    # 总步数自算（transformers 5.x 移除了 warmup_ratio，改传 warmup_steps）
    eff_batch = args.batch_size * args.grad_accum
    if args.max_steps > 0:
        total_steps = args.max_steps
    else:
        import math

        total_steps = math.ceil(len(feats) / eff_batch) * int(math.ceil(args.epochs))
    train_args = TrainingArguments(
        output_dir=args.out,
        per_device_train_batch_size=args.batch_size,
        gradient_accumulation_steps=args.grad_accum,
        learning_rate=args.lr,
        lr_scheduler_type="cosine",
        warmup_steps=max(1, int(0.05 * total_steps)),
        num_train_epochs=args.epochs if args.max_steps <= 0 else 1.0,
        max_steps=args.max_steps,
        bf16=True,
        gradient_checkpointing=True,
        optim="paged_adamw_8bit",
        logging_steps=20,
        # 分段训练（--save-steps/--max-hours/--resume）：checkpoint 含优化器/调度器/RNG
        # 状态，恢复后与连续跑同轨迹（≈同样结果）。⚠️ 分段间数据快照/超参/批次必须一致
        save_strategy="steps" if args.save_steps > 0 else "no",
        save_steps=args.save_steps if args.save_steps > 0 else 500,
        save_total_limit=None,
        report_to=[],
        seed=args.seed,
        dataloader_num_workers=0,
    )
    class MaxHoursCallback(TrainerCallback):
        """--max-hours：满时在步边界停车，on_train_end 当场存完整 checkpoint（模型+优化器+
        调度器+RNG），下一段 --resume 从此恢复，轨迹与连续跑一致。"""

        def __init__(self, max_hours: float, trainer_ref) -> None:
            self.max_hours = max_hours
            self.trainer = trainer_ref
            self.t0 = None
            self.stopped_by_time = False

        def on_train_begin(self, args, state, control, **kw) -> None:
            self.t0 = time.monotonic()

        def on_step_end(self, args, state, control, **kw) -> None:
            if (not control.should_training_stop and self.max_hours > 0
                    and time.monotonic() - self.t0 >= self.max_hours * 3600
                    and state.global_step < state.max_steps):
                control.should_training_stop = True
                self.stopped_by_time = True
                print(f"[max-hours] 满 {self.max_hours}h，将在 step {state.global_step} 停车并存 checkpoint")

        def on_train_end(self, args, state, control, **kw) -> None:
            if self.stopped_by_time:
                ck = Path(args.output_dir) / f"checkpoint-{state.global_step}"
                self.trainer._save_checkpoint(self.trainer.model, trial=None)
                print(f"[max-hours] checkpoint 已存 → {ck}（下一段加 --resume 续跑）")

    trainer = Trainer(
        model=model,
        args=train_args,
        train_dataset=SFTDataset(feats),
        data_collator=PadCollator(tok.pad_token_id),
    )
    resume_ck = None
    if args.resume_from:
        resume_ck = args.resume_from
        print(f"[resume] 显式回滚恢复：{resume_ck}")
    elif args.resume:
        cks = sorted(Path(args.out).glob("checkpoint-*"),
                     key=lambda p: int(p.name.split("-")[1]))
        if cks:
            resume_ck = str(cks[-1])
            print(f"[resume] 从 {resume_ck} 恢复（优化器/调度器/RNG 状态随 ckpt 恢复）")
        else:
            print("[resume] 未找到历史 checkpoint——从头开跑（首段正常）")
    if args.max_hours > 0:
        trainer.add_callback(MaxHoursCallback(args.max_hours, trainer))
    trainer.train(resume_from_checkpoint=resume_ck)

    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    trainer.save_model(str(out))  # 保存 LoRA adapter
    tok.save_pretrained(str(out))
    print(f"[save] LoRA adapter → {out}")

    if args.demo:
        demo_records = load_records(args.demo_data) if args.demo_data else records[:2]
        run_demo(args.model, out, demo_records, ddl_map)


def run_demo(model_name: str, adapter_dir: Path, records: list[dict], ddl_map: dict[str, str]) -> None:
    """贪心生成自检：确认训练产物能按非思考模式直接吐 SQL。"""
    import gc

    from peft import PeftModel

    gc.collect()
    torch.cuda.empty_cache()

    from transformers import AutoModelForCausalLM, AutoTokenizer, BitsAndBytesConfig

    tok = AutoTokenizer.from_pretrained(model_name)
    bnb_config = BitsAndBytesConfig(
        load_in_4bit=True,
        bnb_4bit_quant_type="nf4",
        bnb_4bit_compute_dtype=torch.bfloat16,
        bnb_4bit_use_double_quant=True,
    )
    base = AutoModelForCausalLM.from_pretrained(
        model_name, quantization_config=bnb_config, dtype=torch.bfloat16, attn_implementation="sdpa"
    )
    model = PeftModel.from_pretrained(base, str(adapter_dir))
    model.eval()

    for r in records:
        ddl = ddl_map[r["schema_id"]]
        messages = [
            {"role": "system", "content": prompt.build_system_prompt(ddl)},
            {"role": "user", "content": r["question"]},
        ]
        text = tok.apply_chat_template(
            messages, tokenize=False, add_generation_prompt=True, enable_thinking=False
        )
        ids = tok(text, return_tensors="pt").to(model.device)
        with torch.no_grad():
            out = model.generate(**ids, max_new_tokens=128, do_sample=False)
        gen = tok.decode(out[0][ids["input_ids"].shape[1]:], skip_special_tokens=True)
        print(f"\n[demo] {r['id']}: {r['question']}\n  金标: {r['golden_sql']}\n  生成: {gen.strip()}")


if __name__ == "__main__":
    main()
