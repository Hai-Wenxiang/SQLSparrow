# GRPO-v2 · 运行手册（M2 最强基座上的强化学习）

> 目标：在 M2 checkpoint（val240clean 76.2%，当前最强）上跑难题池 GRPO 500 步，
> 产出「RL 在更强基座上的增益数字」——与 M1-GRPO（+0.9pp @ 71.2% 基座）构成两点对照。

## 包内容

| 路径 | 说明 |
|---|---|
| `base_adapter/` | M2 最终 adapter（你的训练起点，叠在基座权重上） |
| `data/grpo_pool.jsonl` | 难题池 6414 条（val240clean 对齐版：考卷库已剔除，防背题） |
| `train/grpo.py` `train/reward.py` `train/monitor.py` | 训练/奖励/监控三件套 |
| `eval/` + `data/val240clean.jsonl` + `corpus/` | 评测链（冻结考卷 val240clean） |
| `requirements.lock.txt` | 锁版环境 |

## 步骤

1. **拉基座权重**（~3.4GB，一次性）：
   `scp -r root@<ALI_HOST>:/root/workspace/proj03/models/Qwen3-1.7B base`
2. **环境**：venv 双索引装锁版（torch==2.14.1+cu130 必须来自 pytorch 官方索引；装完自检
   `python -c "import torch;print(torch.__version__,torch.cuda.is_available())"` → 2.14.1+cu130 True）
3. **训练**（500 步 ≈1h @ 5060Ti；3060 约 2h）：
   ```bash
   python train/grpo.py --model base --adapter base_adapter \
     --data data/grpo_pool.jsonl --corpus-dir corpus \
     --out checkpoints/grpo-v2 --num-generations 8 \
     --batch-size 1 --grad-accum 8 --save-steps 25 --max-steps 500
   ```
   ⚠️ 必须 batch1×accum8（长 prompt logits 教训）；OOM 雪上加霜时先降 --num-generations 4
4. **监控**：`python train/monitor.py --run checkpoints/grpo-v2` → curves.png；
   盯 frac_reward_zero_std（难题池健康值 ~0.38 起）与熵（无塌缩）
5. **评测**：`python eval/runner.py --backend transformers --model base \
   --adapter checkpoints/grpo-v2 --samples data/val240clean.jsonl \
   --corpus-dir corpus --out results/val240clean_grpo_v2.json`
6. **交卷**：`python tools/taskctl.py done T-GRPO-V2 --result-dir results/`
   （另将 curves.png/log_history.json 放入 results/；adapter 留本地，v0.2 发布要用再单独说）

## 判读（写进交卷 notes）

- 增益 = grpo-v2 EX − 76.2%（M2 基座同卷）；对照点：M1-GRPO +0.9pp @ 71.2%
- 增益随基座变强而缩小 → RL 边际递减证据；持平或涨 → RL 有独立价值，v0.2 加大剂量
- monitor 三指标任一异常（熵塌缩/零方差组 >80%/奖励负增长）在 notes 里如实记录
