# M1 训练任务 · 运行手册（plain_full / plain_sub / chain_sub 三臂）

> 任务大厅认领后才跑（防撞车）：`python tools/taskctl.py claim <任务ID> --who 名字 --machine 机器标识`
> 铁律：本包 data/ 是**冻结快照**（MANIFEST.txt 有 sha256 与条数），只许读不许改；评测一律用 data/val.jsonl（冻结考卷 val238）。

## 0. 前置自查

| 项 | 要求 | 不满足时 |
|---|---|---|
| GPU | **≥8GB 可跑**（降配档 batch1×accum4，见 §0.2）· ≥12GB 标准配方（`nvidia-smi` 确认） | 8GB 以下挑 CPU 任务 |
| NVIDIA 驱动 | `nvidia-smi` 右上角 **CUDA Version ≥ 13.0**（cu130 轮子要求 r580+ 驱动） | NVIDIA 官网升驱动后回来 |
| 系统 | **三选一**：Linux x64 / Windows 原生 / WSL2——Windows 原生用 `run_m1_win.py`（项目训练机器就是 Windows 3060 原生训练的实证）；macOS 未适配 | — |
| Python | 3.12（`python3 --version`；Ubuntu 24.04 自带，缺 venv 模块：`sudo apt install -y python3.12-venv`） | python.org 装 3.12（Windows 勾 Add to PATH，**原生跑 run_m1_win.py，无需 WSL2**） |
| 磁盘 | ≥40GB 空闲（权重 3.4G + venv ~8G + checkpoint） | 清盘或换机 |
| 网络 | 能 SSH 阿里云（拉权重/交卷）+ 能达 pypi 清华/pytorch 官方索引（装依赖）；训练全程离线 | 真·只连阿里云 → 找调度机器走离线 wheels（见下） |

### 0.1 依赖说明（为什么安装命令长这样）

- 训练栈约 6GB，**不用手装**——驱动脚本第 2 步自动建 venv 并按 requirements.lock.txt 锁版安装
  （Linux `run_m1.sh` / Windows 原生 `run_m1_win.py`）。
- **双索引是必须的**：锁里 `torch==2.14.1+cu130` 只存在于 pytorch 官方索引（`download.pytorch.org/whl/cu130`），
  清华镜像没有 `+cu130` 本地版本；纯清华安装会失败或被 unsloth 偷换成 CPU 版（著名坑，脚本带自检断言）。
- 锁文件生成于 Windows 训练机器：Windows 原生照原样装（含 triton-windows）；
  Linux 侧 run_m1.sh 会自动剔除 Windows 专属包再装。
- 手动重装/自检命令（脚本失败时用）：

```bash
grep -viE '^triton-windows' requirements.lock.txt > requirements.linux.lock
python3 -m venv .venv
.venv/bin/pip install -r requirements.linux.lock \
  --index-url https://download.pytorch.org/whl/cu130 \
  --extra-index-url https://pypi.tuna.tsinghua.edu.cn/simple
.venv/bin/python -c "import torch;print(torch.__version__,torch.cuda.is_available())"
# 期望输出：2.14.1+cu130 True
```

- **离线备选（真·只连阿里云的机器）**：告诉调度机器你的系统（Ubuntu 版本/CUDA）和 GPU 型号，
  调度机器在本地 `pip download -r requirements.linux.lock` 打包 wheels 传阿里云，你 `pip install
  --no-index --find-links wheels/ -r requirements.linux.lock` 离线装。

### 0.2 显存不够怎么办（先看这段再申请机器）

**结论先行：训练时内存不能替代显存；正确的省显存姿势是梯度累积降配。**

| 你的卡 | 怎么跑 | 代价 |
|---|---|---|
| ≥12GB（3060 级） | 标准配方 batch4×accum1 | 基准时长 |
| ~10GB | `--batch-size 2 --grad-accum 2` | 慢 ~15% |
| ~8GB（4060 级） | `--batch-size 1 --grad-accum 4` | 慢 ~25-40% |
| <8GB | 别硬撑，挑 CPU 任务（T-EXP-LLCPP / T-DOC-ZHIHU） | — |

（两个驱动脚本都吃这套参数：Linux `bash run_m1.sh <arm>`，Windows `python run_m1_win.py <arm> --batch-size 1 --grad-accum 4`。原理见下。）

原理：梯度累积把「每步 batch 变小、多步再更新一次」，等效 batch 和收敛性不变，
只省**激活值**显存（权重/优化器部分 QLoRA NF4+paged adamw 本来就小）。
实测锚点：batch4×seq2048 = 11.9GB（v1.5 实测），batch1 预计 ~7-8GB（首个 8GB 卡跑完请在
results/notes.md 记实际峰值，给后来人当锚点）。

**为什么不用内存 offload 硬扛训练**：offload 后 offload 掉的层前向+反向全落 CPU，
实测量级慢 1-2 个数量级——8.7h 的夜变 3-9 天，GPU 利用率还极低。训练任务的
显存是刚性的，换更小的 batch 才是正解。

**推理/评测类任务相反，内存可以救**：transformers `device_map="auto"` 自动把放不下的层
分到内存（慢 5-10x，4B 评分 16G 卡 1h → 8G 卡 ~4-6h）；llama.cpp/ollama 原生 GPU/内存
混合（T-EXP-LLCPP 在纯 CPU 上都能跑）。所以「显存小」的机器优先领评测/实验类任务。

## 1. 拉任务包与本 CLI

调度机器会发给你两样东西：`tools/taskctl.py` 和 `.env`（只需 ALI_HOST / ALI_USER / ALI_WORK_PATH 三行；
密钥认证另配，见《docs/任务大厅.md》）。放到任意目录后：

```bash
python tools/taskctl.py claim T-M1-SFT-PLAIN --who 张三 --machine "4070笔记本"
python tools/taskctl.py pull T-M1-SFT-PLAIN          # 解包到 task_T-M1-SFT-PLAIN/
cd task_T-M1-SFT-PLAIN
```

## 2. 拉基座权重（阿里云暂存，~3.4GB，一次性）

```bash
scp -r <ALI_USER>@<ALI_HOST>:<ALI_WORK_PATH>/models/Qwen3-1.7B base
```

## 3. 开训 + 评测（一条命令，无人值守）

```bash
bash run_m1.sh plain_full     # T-M1-SFT-PLAIN 用：M1 主点，全量 5K
bash run_m1.sh chain_sub      # T-M1-SFT-CHAIN 用：推理链消融臂
bash run_m1.sh plain_sub      # T-M1-SFT-PLAIN-SUB 用：严格对照臂（两臂完成后解锁）
```

**Windows 原生**（PowerShell，无需 WSL2）：

```powershell
python run_m1_win.py plain_full   # arm 参数与 Linux 版一致；OOM 降配同下表
python run_m1_win.py chain_sub
python run_m1_win.py plain_sub
```

### 分段跑（长任务跨夜，效果与连续一致）

run_m1.sh 透传 `EXTRA_SFT_ARGS`，run_m1_win.py 原生有同名参数。段边界由**时钟**（--max-hours）决定，
不由步数决定——cosine 调度器按总步数归一化，改 --max-steps 切段会改变轨迹，**禁止**：

```bash
# 夜 1：满 9h 在步边界干净停车（checkpoint 含优化器/调度器/RNG，无损）
EXTRA_SFT_ARGS="--max-hours 9" bash run_m1.sh plain_full
# 夜 2（同一台机器）：同一条命令 + --resume，跑完剩余步数
EXTRA_SFT_ARGS="--max-hours 9 --resume" bash run_m1.sh plain_full
# Windows：python run_m1_win.py plain_full --max-hours 9 [--resume]
```

**跨机器交接**：checkpoint 在 `checkpoints/<arm>/checkpoint-XXXX/`（含优化器状态，~200-300MB）。
换机器时：上段执行者 `cp -r checkpoints/<arm>/checkpoint-* results/` 后 `done --result-dir results/`；
下段执行者从大厅 `results/<tid>/checkpoint-*/` 下载到本地**同路径** `checkpoints/<arm>/` 下再 --resume。
同机续跑不需要经服务器。段间数据快照/超参/批次必须一致（用同一个包就是一致的）。

脚本自动做：三臂渲染（同源快照）→ venv 锁版环境 → QLoRA 训练（sft-v1.5 同配方 2ep/batch4/seq2048）
→ val238 冻结考卷评测 → `results/val238_<arm>.json`。
预计时长见任务大厅该任务的 eta 字段（3060 约 8.7h，4070/5060Ti 级约 4-5h）。

## 4. 交卷

```bash
python tools/taskctl.py done T-M1-SFT-PLAIN --result-dir results/    # adapter 在 checkpoints/，太大不上传
```

产物要求：`results/val238_<arm>.json`（评测 JSON 必交）+ 训练 loss 曲线截图或终端摘录（可选）。
adapter 如需上传（GRPO 任务要用）单独和调度机器说，走 `results/<tid>/adapter/`。

## 5. 约定

- 跑一半要放弃：`taskctl release <任务ID>`（别挂着不跑也不放）。
- 遇到 OOM/环境问题：先记进 results/notes.md 再 release，换人接手时少踩坑。
- 三臂 MANIFEST 校验不一致（data/train.jsonl sha256 不符）禁止开训。
