# M2 发布件 · 运行手册（T-DOC-GGUF-M2）

## 前置
- 在调度机器（训练机器）跑：M2 checkpoint 在 `task_T-M2-SFT-P1/checkpoints/sft-plain_full/`（包外本地路径）
- 无 GPU 可跑（merge 全 CPU ~35min，量化 13.8s）；部署服务器 Ollama 已有 M1 版（升级覆盖）

## 步骤
1. 导出：`python export/merge_lora.py`（M2 adapter）→ convert_hf_to_gguf → `llama-quantize` Q4_K_M
2. 补丁：`python tools/patch_jinja.py <merged目录>`（内嵌模板空 think 块无条件化——裸跑 UX）
3. 部署：scp Q4_K_M 到部署服务器 → `ollama create sparrowsql -f Modelfile` → `python deploy/test_ollama_chat.py --model sparrowsql`（think:false 口径自检）
4. 录制：本地起 `python deploy/app.py --mode ollama --model sparrowsql` → `python deploy/record_gif.py --out docs/assets/demo.gif`
5. 交卷：`python tools/taskctl.py done T-DOC-GGUF-M2 --result-dir results/`（GGUF 路径+自检 EX+gif）

## 硬规矩
- 部署口径 EX 预期低于 transformers 口径（llama.cpp 运行时结论）——如实写报告，不粉饰
