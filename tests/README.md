# SQLSparrow 测试套件

纯逻辑单测（无 GPU / 无外联）+ GPU 端到端（Ollama 在跑才生效）。

## 跑法

```bash
# 全量（纯逻辑 + GPU e2e；Ollama 不可达时 e2e 自动 skip）
.venv/Scripts/python.exe -m pytest tests/unit

# 只跑纯逻辑（秒级）
.venv/Scripts/python.exe -m pytest tests/unit -k "not ollama"

# 并行压 CPU（火力全开）
.venv/Scripts/python.exe -m pytest tests/unit -p xdist -n auto

# 强制重跑 GPU e2e（部署链路验收）
.venv/Scripts/python.exe -m pytest tests/unit/test_ollama_e2e.py -v
```

配置在根目录 `pytest.ini`（testpaths / 120s 单测超时 / xfail_strict）。

## 覆盖面（按契约重要性）

| 文件 | 钉什么 |
|---|---|
| `test_ex_eval.py` | **EX 口径**（判卷/评测/奖励三处共用的最关键契约）：无序多重集合 vs 有序序列、float 4 位归一、类型不宽容、去重归一化 |
| `test_exec_db.py` | 执行核心：extract_sql（think 块/围栏兜底）、非 SELECT 门禁、query_only 防写、超时中断、中文/拼音 schema |
| `test_reward.py` | GRPO 奖励方向性：金标=1.0、一切错误/作弊=0.0、ordered 自动判定、TRL 适配层 |
| `test_runner.py` + `test_prompt.py` | 评测 runner 全链路（golden 后端离线跑通）+ SYSTEM 模板渲染（唯一权威来源） |
| `test_taskctl.py` | 任务大厅：门槛矩阵（里程碑制）、三态推导、探针复用策略（协作者机绝不现探）、真实 catalog 完整性 |
| `test_pack_bundles.py` | 打包铁律：规范化考卷优先（防冲卷）、MANIFEST 冻结快照、依赖 checkpoint 的任务禁止预打包 |
| `test_server.py` | 看板服务：里程碑四态生命周期、产能速度探针窗口、HTTP 路由与写回（全部 mock 外联） |
| `test_factory_validate.py` | 数据工厂门禁一+二：AST 难度硬匹配、不确定性黑名单、ORDER BY 全序验证、repair 链五步校验 |
| `test_factory_assemble.py` | 组装：schema 级切分铁律、judge 三态、去重口径、GRPO 题池四规则、**现役考卷库 ⊆ 题池黑名单** + **两处考卷名单事实源不许漂移**（assemble 动态取 vs make_grpo_pool 硬编码） |
| `test_ollama_e2e.py` | GPU 端到端：chat API → extract_sql → 建库执行 → EX；裸跑输出无 think 泄漏、temperature=0 确定性 |
| `test_fixtures.py` | 复现验证基件健康：smoke_corpus 建库/标记齐、样本契约、金标链路自洽（含 fixtures 难度标签旧口径留档） |
| `test_scan_state.py` | 服务器自愈定时器：门槛矩阵、META 键对齐（at→claimed_at）、done_at 取 mtime 不漂移、探针缺失保守全锁、原子双写 |
| `test_sft.py` | **SFT loss-mask 契约**：前缀全 mask、空 think 块不计损失、repair 链 wrong_sql 不学、PadCollator 右填充（真 Qwen3 tokenizer 离线） |
| `test_grpo.py` | GRPO 题池转换：repair 排除、prompt 预渲染（空 think 前缀=11-15 思考占满事故的防线）、ordered 自动判定、与 SFT 同渲染口径 |
| `test_gen_render.py` | 消融三臂渲染器：plain_full/plain_sub/chain_sub 配对铁律（同子集唯一差异=推理链）、空臂拒训、产物→render_sample 链式 |
| `test_llcpp_eval.py` | llama.cpp 版本对照 compare：基线 delta_pp 方向（掉分随新版本消失=运行时 bug 实锤） |
| `test_real_data.py` | **真数据资产不变量**（只读全量秒级）：500 库可建可查+种子≥5、考卷 sha256 冻结+金标双跑确定、train/val 引用有效+库不相交、真考卷金标后端 EX=100% |
| `test_prompt.py` | SYSTEM 模板 **sha256 金丝雀**（三方头号契约，改动强制显式过锚）+ 渲染结构 |

## 红线（改代码前先看）

- **测试绝不写真实 `dashboard/state/`、`data/out/`**——所有会落盘的入口都 monkeypatch 到 tmp_path。
- **测试绝不外联**（SSH / 阿里云 / HF）——taskctl / server 的网络层全部 mock。
- **依赖 `dashboard/`（整目录 gitignore，conf-001）的三个文件**在 fresh clone 上不报收集错误：
  test_server / test_ollama_e2e **整组 skip**（ModuleNotFoundError → pytest.skip）；
  test_eval_results 只对真正需要 server 的用例 skipif 降级（锚点测试不依赖 server，fresh clone 照跑）。
- 钉"现状"的测试带注释说明为何（如 `test_union_counts_as_join`、`test_paren_wrapped_gate_passes_but_sqlite_rejects`）——改行为先改注释再改断言。

## 2026-11-22 训练侧与基础设施补测

- **589+ 个 test 函数 / 23 个文件，全绿**；新增 6 个测试文件 + 修 **第 4、5 两个真缺陷**。
- **修第 4 个真缺陷**：`scan_state.py`（阿里云每 5 分钟的自愈定时器）遇 META 是合法
  JSON 但非对象（字符串/数组标量）时，`"at" in c` 退化成子串检查、`c.pop` 崩掉整个
  定时器——修复：非 dict 一律按无 META 处理。
- **修第 5 个真缺陷**：`audit_bench.ORDER_WORDS` 位置/时间短语误报（"提前一个月下单"/
  "面前三个人"被当排序语义）→ B 旗漏报，不公平 ORDER BY 题溜过终审——负向后行断言
  排除 提/面/眼/目/日/前 前缀，正反例双向钉死。
- 新覆盖：
  - `test_sft.py`——训练正确性命门：loss 只落最终金标 SQL+im_end，空 think 块与
    repair 链 wrong_sql 全 mask（模型不该学会输出错误 SQL）
  - `test_grpo.py`——题池转换契约 + prompt 预渲染与 SFT 逐字节同口径 + 64 条混合批压力
  - `test_scan_state.py`——服务器自愈定时器全量（含 done_at mtime 稳定性）
  - `test_gen_render.py`——消融三臂配对铁律（"无链版胜出"结论的数据侧源头）+ 链式
  - `test_llcpp_eval.py`——版本对照 compare 的 delta 方向
  - `test_real_data.py`——真数据资产不变量（500 库/考卷冻结/工作集卫生/金标后端 100%）
  - `test_taskctl.py` 补 remote_scan_claims（mock ssh）+ cmd_claim 门槛复核-收回 +
    catalog 里程碑数字钉死（M1=5K/300、M2=12K/500、M3=斜率 manual）+ 续跑段链式
  - `test_factory_assemble.py` 补两处考卷名单事实源一致性 + exam_schema_ids 直测
  - `test_server.py` 补 collect_git 真临时仓库集成（numstat/二进制/中文路径/body 解析）、
    缓存并发（stale 立即返 + 后台刷新）、_refresh_tasks_if_stale 防炸路径、force=1 透传
  - `test_prompt.py` 补 SYSTEM 模板 sha256 金丝雀
  - `test_app_and_bench.py` 补 call_ollama 载荷契约（think:false + repeat_penalty:1.0 必带）
- 注意：`train/sft.py` 正被训练会话在飞迭代（--resume-from），本套测试只钉纯函数——
  训练侧改动不应破坏 loss-mask 契约，破坏即真回归。

## 2026-11-21 换卷适配补测

- **考卷换代适配**（d01165e 泄漏修正，val238→val240clean）：test_eval_results.py 升级为双卷口径
  （val238 六锚点=历史存证档防漂改；val240clean 八锚点=现役档，含 scaling / GRPO 正增益 /
  消融无增益三条故事约束）；test_factory_assemble.py 题池黑名单改钉现役考卷。
- **修第 3 个真缺陷**：`make_grpo_pool.VAL_SCHEMAS` 仍指退役卷 s0181~s0200——题池黑名单
  没跟上换卷（s0271~s0300 的题会混进 GRPO 题池=背题泄漏）。已修 + 测试钉死。
  ✅ 后续收口（11-22）：`pack_bundles._canonical_val()` 已切 val240clean（b555f52，规范化副本
  `eval/bench/val240clean_canonical.jsonl` 入库追踪）——测试同步换卷适配（238→240，8 红→绿），
  MANIFEST 尾行考卷指引同步修正；val238_canonical 保留为历史存证（只防漂改、不参与打包）。
- 发现（留档未动）：smoke_train fixtures 的难度标签是工厂 v1 旧口径（d1 带 COUNT、d2 无 join），
  过不了现行门禁——复现验证链路不校验难度标签故不阻塞，重生成交数据会话。

## 2026-11-19 夜间补测记录

- 460+ 条用例；修出 **1 个真门禁漏洞**（`check_nondeterministic`：sqlglot 把 strftime→TimeToStr，
  `'now'` 参数漏网；unixepoch() 无参漏网）→ 已修补 + 反扫存量 12698 条零命中（纯预防性）。
- 顺带修 `audit_bench.ORDER_WORDS`：`前三名`（中文数字）原本不匹配 `前\d+` → 已扩展。
- 全量 val238 部署链路对照（本地 3060，同权重同 prompt 字节；复现脚本在本地
  `checking_dir/run_*.py`，过程产物不入库）：

  | 环节 | EX | 相对上一环 |
  |---|---|---|
  | transformers bf16（sft-v2-m1-merged，本地 3060 复现） | **72.7%** | 锚点（GPU 机器原值 73.5%，跨机差 0.8pp） |
  | llama.cpp 直连 f16（llama-server） | 63.9% | 运行时层 **-9.6pp** |
  | llama.cpp 直连 Q4_K_M | 58.8% | Q4 量化 **-5.1pp** |
  | Ollama raw（Q4） | 58.4% | Ollama 封装 **-0.4pp（≈零）** |
  | Ollama stock（Q4，用户裸跑口径） | 58.4% | 参数/模板层 **0**（三口径逐字节相同） |

  - 未补丁 GGUF（v0.1 代）裸跑全灭：f16 3.4 / q8 2.1 / q4 6.3%，raw 恢复 42.4 / 41.2 / 36.1%
    → **空思考块补丁价值 ≈ +36pp**；量化阶梯（raw）：f16 42.4 → q8 41.2 → q4 36.1。
  - qwen3-17b-official 官方模板裸跑 0.4%（思考模式 + 256 token 截断）。
  - 失败签名：`no such column: b.xmmc` 式拼音列名幻觉（量化磨掉 schema 记忆）。
  - **现役考卷口径**（2026-11-22 补测，val240clean）：部署 GGUF 裸跑 55.4%
    （vs transformers 71.3%，部署差距 -15.9pp——与退役卷时代 ~15pp 归因链一致，
    结论可迁移）。
- GPU e2e 测试（test_ollama_e2e.py）：裸跑无 think 泄漏、temperature=0 确定性、冒烟全对。
