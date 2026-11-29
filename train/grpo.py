"""SQLSparrow GRPO 强化学习（阶段 3）：SFT checkpoint 上加 LoRA 继续训，二元执行奖励。

设计要点（对齐首推方案阶段 3 / 调查报告 6.1）：
  - 奖励：train/reward.py 的二元执行奖励（结果集比对，防 reward hacking），TRL 数据列
    （golden_sql/schema_id/ordered）经 GRPOTrainer 自动以 kwargs 传给奖励函数
  - Qwen3 思考块坑：prompt 列**预渲染成字符串**（apply_chat_template 显式
    enable_thinking=False，空 think 块随生成前缀插入），走 TRL standard 格式——
    若用对话格式，TRL 调模板时不传 enable_thinking，Qwen3 默认开思考，输出会被
    <think> 占满导致 max_completion_length 截断、奖励全零
  - LoRA 续训：--adapter 传 SFT checkpoint（PeftModel is_trainable 续训）；不带
    --adapter 时对基座新挂 peft_config（仅冒烟/消融用）
  - ⚠️ TRL 1.15 移除了 max_prompt_length（prompt 不再截断）——超长 schema 的
    prompt 长度要在数据侧控制（1.6 扩量时按 seq 预算过滤/压缩 DDL）
  - 显存：beta 默认 0.0（免 ref model）；1.7B + G=4~8 预期 <8-10GB（3060 可跑）

用法（50 步微冒烟，验证奖励链路/显存水位）：
  .venv/Scripts/python train/grpo.py \
      --model Qwen/Qwen3-1.7B --adapter <data-drive>/checkpoints/smoke-sft \
      --data tests/fixtures/smoke_train.jsonl --corpus-dir tests/fixtures/smoke_corpus \
      --out <data-drive>/checkpoints/smoke-grpo --max-steps 50

用法（全量，阶段 2 SFT v1 出来后）：
  .venv/Scripts/python train/grpo.py \
      --model Qwen/Qwen3-1.7B --adapter <data-drive>/checkpoints/sft-v1 \
      --data data/out/train/train.jsonl --corpus-dir data/schemas/corpus \
      --out <data-drive>/checkpoints/grpo-v1 --num-generations 8

提示：tokenizer/模型加载前先确认 HF_HOME 在 shell 里可见（setx 不传导已开 shell），
离线跑加 HF_HUB_OFFLINE=1。
"""
from __future__ import annotations

import argparse
import json
import sys
import time
from pathlib import Path

import torch

REPO_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO_ROOT / "train"))
sys.path.insert(0, str(REPO_ROOT / "data" / "factory"))

from reward import make_execution_reward  # noqa: E402  本目录 train/reward.py
from transformers import TrainerCallback  # noqa: E402  MaxHoursCallback 基类（与 sft.py 同机制）


class MaxHoursCallback(TrainerCallback):
    """--max-hours：满时在步边界停车，on_train_end 当场存完整 checkpoint（模型+优化器+
    调度器+RNG），下一段 --resume 从此恢复，轨迹与连续跑一致。

    与 sft.py 的同名 callback 机制对齐（88b180c；T-ENG-GRPO-MAXHOURS）——此前 grpo.py
    只往 GRPOConfig 塞 max_time，而 TRL 1.15 的 GRPOTrainer 不执行该参数（GRPO-V2 夜跑
    实测 --max-hours 静默失效），分段接力退化为外层 timeout 硬杀。max_time 注入已移除，
    防将来 TRL 若实现该参数时墙钟硬断跳过 on_train_end 存档。
    """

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


def parse_args() -> argparse.Namespace:
    p = argparse.ArgumentParser(description="SQLSparrow GRPO（TRL GRPOTrainer + 执行奖励）")
    p.add_argument("--model", default="Qwen/Qwen3-1.7B", help="基座模型（HF repo 或本地路径）")
    p.add_argument("--adapter", default=None, help="SFT LoRA checkpoint 目录（续训起点）")
    p.add_argument("--data", required=True, help="训练样本 jsonl（只取无 repair 的直答样本）")
    p.add_argument("--corpus-dir", required=True, help="schema 语料目录（奖励执行建库用）")
    p.add_argument("--out", required=True, help="checkpoint 输出目录")
    p.add_argument("--max-steps", type=int, default=-1, help=">0 时按步数跑（冒烟用）")
    p.add_argument("--num-generations", type=int, default=8, help="组大小 G（冒烟建议 4）")
    p.add_argument("--batch-size", type=int, default=8, help="per_device_train_batch_size")
    p.add_argument("--grad-accum", type=int, default=1,
                   help="梯度累积；logits 张量 [B×accum?, T, 词表] 随 per-device B 线性膨胀——"
                        "长 schema prompt（3-4K token）+ 词表 151K 时 12GB 卡必须 batch1×accum8（11-15 夜实测 OOM 教训）")
    p.add_argument("--save-steps", type=int, default=500, help="中途存档间隔（过夜长跑防丢）")
    p.add_argument("--max-completion-length", type=int, default=192)
    p.add_argument("--lr", type=float, default=1e-6, help="GRPO 典型 1e-6~5e-6")
    p.add_argument("--timeout", type=float, default=5.0, help="奖励执行单条 SQL 超时（秒）")
    p.add_argument("--report-to", default="tensorboard",
                   help="none / tensorboard；曲线落 <out>/logs，汇总读 train/monitor.py")
    p.add_argument("--max-hours", type=float, default=0,
                   help=">0 时满 H 小时在步边界停车（配合 save_steps checkpoint + --resume 分段跑）")
    p.add_argument("--resume", action="store_true",
                   help="从 --out 下最新 checkpoint-* 恢复（数据/超参/批次必须与前段一致）")
    p.add_argument("--seed", type=int, default=42)
    return p.parse_args()


def build_dataset(args: argparse.Namespace, tok) -> "Dataset":  # noqa: F821
    """样本 → TRL standard 格式：prompt 预渲染字符串 + 奖励所需数据列。"""
    from datasets import Dataset

    import prompt as prompt_mod  # data/factory/prompt.py，SYSTEM 模板唯一权威来源

    ddl_map: dict[str, str] = {}
    for path in sorted(Path(args.corpus_dir).glob("*.sql")):
        text = path.read_text(encoding="utf-8")
        ddl_map[path.stem.split("_")[0]] = (
            text.split("-- >>> DDL", 1)[1].split("-- >>> SEEDS", 1)[0].strip()
        )

    rows = []
    n_skip = 0
    with open(args.data, encoding="utf-8") as f:
        for line in f:
            if not line.strip():
                continue
            r = json.loads(line)
            if r.get("repair"):  # v1 只训直答；repair 链留 v2（多轮 rollout 复杂度高）
                n_skip += 1
                continue
            ddl = ddl_map.get(r["schema_id"])
            if ddl is None:
                n_skip += 1
                continue
            messages = [
                {"role": "system", "content": prompt_mod.build_system_prompt(ddl)},
                {"role": "user", "content": r["question"]},
            ]
            rows.append({
                # 预渲染 + enable_thinking=False：空 think 块在生成前缀里，模型续写即 SQL
                "prompt": tok.apply_chat_template(
                    messages, tokenize=False, add_generation_prompt=True, enable_thinking=False
                ),
                "golden_sql": r["golden_sql"],
                "schema_id": r["schema_id"],
                "ordered": "order by" in r["golden_sql"].lower(),
            })
    if not rows:
        raise SystemExit("数据集为空（全被过滤？检查 repair/schema_id）")
    print(f"[grpo] 数据集 {len(rows)} 条直答样本（跳过 {n_skip} 条 repair/缺 schema）")
    return Dataset.from_list(rows)


def main() -> None:
    args = parse_args()
    from peft import PeftModel
    from transformers import AutoModelForCausalLM, AutoTokenizer
    from trl import GRPOConfig, GRPOTrainer

    tok = AutoTokenizer.from_pretrained(args.model)
    tok.padding_side = "left"

    dtype = torch.bfloat16
    peft_config = None
    if args.adapter:
        base = AutoModelForCausalLM.from_pretrained(args.model, dtype=dtype, attn_implementation="sdpa")
        model = PeftModel.from_pretrained(base, args.adapter, is_trainable=True)
        print(f"[grpo] 载入 SFT adapter 续训: {args.adapter}")
    else:
        from peft import LoraConfig

        model = AutoModelForCausalLM.from_pretrained(args.model, dtype=dtype, attn_implementation="sdpa")
        peft_config = LoraConfig(r=16, lora_alpha=32, task_type="CAUSAL_LM")
        print("[grpo] ⚠️ 无 --adapter，对基座新挂 LoRA（仅冒烟/消融用）")
    train_dataset = build_dataset(args, tok)
    reward_fn = make_execution_reward(args.corpus_dir, timeout_s=args.timeout)

    # transformers 5.17：TB 日志目录由环境变量控制（logging_dir 配置项已删），默认乱落在
    # output_dir/<时间戳子目录>；固定到 <out>/logs 与 monitor.py 的读取路径对齐
    import os
    os.environ["TENSORBOARD_LOGGING_DIR"] = str(Path(args.out) / "logs")

    cfg_kwargs = dict(
        output_dir=args.out,
        per_device_train_batch_size=args.batch_size,
        gradient_accumulation_steps=args.grad_accum,
        num_generations=args.num_generations,
        max_completion_length=args.max_completion_length,
        max_steps=args.max_steps if args.max_steps > 0 else -1,
        learning_rate=args.lr,
        lr_scheduler_type="constant_with_warmup",
        warmup_steps=5,  # transformers 5.17 已移除 warmup_ratio，只认 steps
        bf16=True,
        gradient_checkpointing=True,
        logging_steps=5,
        save_strategy="steps",
        save_steps=args.save_steps,
        seed=args.seed,
        report_to=args.report_to,  # TB 事件文件在 <out>/logs（TENSORBOARD_LOGGING_DIR）
    )
    cfg = GRPOConfig(**cfg_kwargs)
    trainer = GRPOTrainer(
        model=model,
        reward_funcs=[reward_fn],
        args=cfg,
        train_dataset=train_dataset,
        processing_class=tok,
        peft_config=peft_config,  # adapter 场景 model 已是 PeftModel，传 None 即可
    )
    if args.max_hours > 0:
        trainer.add_callback(MaxHoursCallback(args.max_hours, trainer))

    torch.cuda.reset_peak_memory_stats()
    resume_ck = None
    if args.resume:
        cks = sorted(Path(args.out).glob("checkpoint-*"),
                     key=lambda p: int(p.name.split("-")[1]))
        if cks:
            resume_ck = str(cks[-1])
            print(f"[grpo] 从 {resume_ck} 恢复（优化器/调度器/RNG 随 ckpt）")
    trainer.train(resume_from_checkpoint=resume_ck)

    peak = torch.cuda.max_memory_allocated() / 2**30
    print(f"\n[grpo] 训练完成：显存峰值 {peak:.1f} GiB（预算 <10）")
    trainer.save_model(args.out)  # PeftModel → 只落 adapter
    tok.save_pretrained(args.out)
    # 监控原始数据：log_history 逐条落盘（train/monitor.py 的输入；TB 事件在 <out>/logs/）
    hist_path = Path(args.out) / "log_history.json"
    hist_path.write_text(json.dumps(trainer.state.log_history, ensure_ascii=False, indent=1),
                         encoding="utf-8")
    print(f"[grpo] adapter 已保存: {args.out}\n[grpo] 监控数据: {hist_path}（读图: train/monitor.py {args.out}）")

    # 冒烟自判：日志里 reward 应非全零且后期 ≥ 前期（执行奖励二元，波动大，看趋势即可）
    hist = trainer.state.log_history
    rewards = [(h.get("step"), h.get("rewards/execution_reward/mean")) for h in hist
               if "rewards/execution_reward/mean" in h]
    if rewards:
        first = [v for _, v in rewards[:3] if v is not None]
        last = [v for _, v in rewards[-3:] if v is not None]
        print(f"[grpo] 奖励均值 前3点={first} 后3点={last}")
        if all(v == 0 for v in first + last):
            print("[grpo] ⚠️ 奖励全零——检查奖励函数/数据列是否对上（勿直接开全量）")
        else:
            print("[grpo] ✓ 奖励非全零，链路通")


if __name__ == "__main__":
    main()
