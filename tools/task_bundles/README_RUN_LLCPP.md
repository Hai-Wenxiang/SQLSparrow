# llama.cpp 版本对照实验 · 运行手册（T-EXP-LLCPP）

> 背景：11-15 排查确认 llama.cpp/Ollama 运行时对 Qwen3 本任务掉 ~16pp
> （merged-fp16@transformers 64.2% vs GGUF 后 43-47%），转换管线无辜。
> 本任务用**同一份 GGUF**在**两个 llama.cpp 版本**上跑同一份 val238 冻结考卷，
> 定位是否版本 bug —— 是的话就是我们的上游 issue + 开源贡献点。

## 前置

| 项 | 要求 |
|---|---|
| 系统 | **三选一**：Linux x64 / Windows 10+ 原生 / WSL2（口径完全一致，结果可横向对比） |
| 构建工具 | Linux/WSL2：`sudo apt install build-essential cmake unzip`；Windows 原生：CMake + VS 2022 Build Tools C++ 工作负载（winget 命令见任务卡，~7GB） |
| Python | 3.10+ 带 venv 模块（Ubuntu 缺就 `sudo apt install python3-venv`）；只需 transformers tokenizer + 评测，**不装训练栈无 torch**（脚本自动装，走清华镜像 ~50MB） |
| 网络 | SSH 阿里云 + pypi 清华镜像可达（GitHub 不需要，源码在包里） |
| 算力 | 无 GPU 可跑（1.7B Q4 CPU 推理，~2-4h）；有 GPU 更快；显存不足无所谓（llama.cpp 自动 GPU/内存分层） |
| 磁盘 | ≥10GB（源码+构建产物+GGUF） |

## 步骤

```bash
python tools/taskctl.py claim T-EXP-LLCPP --who 名字 --machine 机器标识
python tools/taskctl.py pull T-EXP-LLCPP
cd task_T-EXP-LLCPP
```

**Linux / WSL2：**

```bash
bash run_llcpp.sh          # 全自动：解压两版 → 构建 → 各起 llama-server → val238 → 对比 JSON
```

**Windows 原生（PowerShell/cmd，无需 WSL）：**

```powershell
# 一次性：装 CMake + VS Build Tools（C++ 工作负载，~7GB）
winget install Microsoft.VisualStudio.2022.BuildTools --override "--add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
# 一键（解源码 → MSVC 构建两版 ~20-40min → 起服务 → val238 → 对比）
python run_llcpp_win.py          # 复用上次构建：python run_llcpp_win.py --skip-build
```

**交卷（两种系统相同）：**

```bash
python tools/taskctl.py done T-EXP-LLCPP --result-dir results/
```

## 产物

- `results/llcpp_<版本A>.json` / `results/llcpp_<版本B>.json`：各自 EX + 逐条明细
- `results/llcpp_compare.json`：EX 对比 + delta_pp + build 信息

**判读**：EX 同为 val238 冻结考卷 raw 口径（贪心、模板层变量已排除），可直接横比。
若新版显著恢复（接近 transformers 口径 64.2%）→ 旧版运行时 bug 实锤；
若两版都掉 → llama.cpp 对 Qwen3 架构的实现问题，issue 换角度写。
