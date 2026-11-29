#!/usr/bin/env python3
"""各任务的资源打包实现（tools/taskctl.py 的 pack 子命令调用）。

pack(tid, workdir) → tar.gz 路径。快照类任务在打包时冻结数据并记录 sha256
（里程碑铁律：达标时刻的快照才是训练事实源，见 MANIFEST.txt）。

布局约定：包内保持仓库相对结构（train/ eval/ data/factory/ corpus/），
sft.py 与 runner.py 的 REPO_ROOT=sys.path 逻辑零改动即可跑。
"""
from __future__ import annotations

import hashlib
import os
import json
import shutil
import tarfile
from datetime import datetime
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
BUNDLE_SRC = REPO_ROOT / "tools" / "task_bundles"

# M1 数据快照（三臂共用同一冻结快照）
M1_TIDS = {"T-M1-SFT-PLAIN", "T-M1-SFT-CHAIN", "T-M1-SFT-PLAIN-SUB"}
# 长任务分段：首段需要打冻结快照包；续段复用首段包（同一快照铁律），checkpoint 走 results/ 交接
SEGMENT_HEAD_TIDS = {"T-M2-SFT", "T-M3-SFT"}  # 去拆段化（e6e68a1）：M2/M3 各为单一任务，首段共享 M1 冻结快照包

LLCPP_GGUF = Path(os.environ.get("SQLSPARROW_LLCPP_GGUF", "llcpp-gguf-missing"))
LLCPP_SRC = Path(os.environ.get("SQLSPARROW_LLCPP_SRC", "llcpp-src-missing"))  # 两版源码 tarball


def _sha256(p: Path) -> str:
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def _put(stage: Path, src: Path, dest: str) -> None:
    target = stage / dest
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, target)


def _canonical_val() -> Path:
    """冻结考卷唯一权威：现役考卷 val240clean（git 追踪副本，工厂冲不掉）。

    换卷史：val238（s0181-200 留出）2026-11-20 退役——第四轮加题把留出库泄漏进 train，
    6 个历史 adapter 已用 val240clean 同卷重评（eval/results/val240clean/）。
    """
    canon = REPO_ROOT / "eval" / "bench" / "val240clean_canonical.jsonl"
    if canon.exists():
        return canon
    fallback = REPO_ROOT / "data" / "out" / "val240clean.jsonl"
    n = sum(1 for _ in open(fallback, encoding="utf-8"))
    assert n == 240, f"val240clean={n} 条且无规范化副本——考卷状态异常，禁止打包"
    return fallback


def _probe_snapshot() -> dict:
    train = REPO_ROOT / "data" / "out" / "train.jsonl"
    corpus = REPO_ROOT / "data" / "schemas" / "corpus"
    return {"frozen_at": datetime.now().isoformat(timespec="seconds"),
            "train_sha256": _sha256(train),
            "train_count": sum(1 for _ in open(train, encoding="utf-8")),
            "schema_count": len(list(corpus.glob("*.sql"))),
            "val_count": sum(1 for _ in open(_canonical_val(), encoding="utf-8"))}


def _m1_common(stage: Path) -> dict:
    """M1 三臂共用：脚本 + 冻结快照 + 语料 + MANIFEST。"""
    (stage / "data").mkdir(parents=True, exist_ok=True)
    _put(stage, REPO_ROOT / "tools" / "task_bundles" / "README_RUN_M1.md", "README_RUN.md")
    _put(stage, REPO_ROOT / "tools" / "task_bundles" / "run_m1.sh", "run_m1.sh")
    _put(stage, REPO_ROOT / "tools" / "task_bundles" / "run_m1_win.py", "run_m1_win.py")
    _put(stage, REPO_ROOT / "tools" / "task_bundles" / "gen_render.py", "gen_render.py")
    _put(stage, REPO_ROOT / "requirements.lock.txt", "requirements.lock.txt")
    _put(stage, REPO_ROOT / "train" / "sft.py", "train/sft.py")
    _put(stage, REPO_ROOT / "eval" / "runner.py", "eval/runner.py")
    _put(stage, REPO_ROOT / "eval" / "exec_db.py", "eval/exec_db.py")
    _put(stage, REPO_ROOT / "data" / "factory" / "prompt.py", "data/factory/prompt.py")
    _put(stage, REPO_ROOT / "data" / "factory" / "ex_eval.py", "data/factory/ex_eval.py")
    # 冻结快照：train 来自 data/out（当前里程碑存量），val 恒用规范化考卷
    _put(stage, REPO_ROOT / "data" / "out" / "train.jsonl", "data/train.jsonl")
    _put(stage, _canonical_val(), "data/val.jsonl")
    corpus = REPO_ROOT / "data" / "schemas" / "corpus"
    for f in sorted(corpus.glob("*.sql")):
        _put(stage, f, f"corpus/{f.name}")
    info = _probe_snapshot()
    manifest = "\n".join(
        [f"frozen_at: {info['frozen_at']}",
         f"train_count: {info['train_count']}",
         f"schema_count: {info['schema_count']}",
         f"train_sha256: {info['train_sha256']}",
         f"val_sha256: {_sha256(stage / 'data' / 'val.jsonl')}",
         "",
         "铁律：本快照 = M1 唯一训练事实源（里程碑门槛制）。三臂（plain_full/plain_sub/chain_sub）",
         "共用同一份冻结数据，MANIFEST 校验不一致禁止开训。评测一律用 data/val.jsonl（冻结考卷 val240clean）。"])
    (stage / "MANIFEST.txt").write_text(manifest + "\n", encoding="utf-8")
    return info


def _tar(workdir: Path, stage: Path, tid: str) -> Path:
    out = workdir / f"{tid}.tar.gz"
    with tarfile.open(out, "w:gz") as tf:
        tf.add(stage, arcname=".")
    return out


def pack(tid: str, workdir: Path) -> Path:
    stage = workdir / "stage"
    if tid in M1_TIDS or tid in SEGMENT_HEAD_TIDS:
        _m1_common(stage)
        return _tar(workdir, stage, tid)

    if tid == "T-EXP-LLCPP":
        if not LLCPP_GGUF.exists():
            raise SystemExit(f"缺 GGUF：{LLCPP_GGUF}")
        if not LLCPP_SRC.exists() or not any(LLCPP_SRC.glob("llama.cpp-*.tar.gz")):
            raise SystemExit(f"缺 llama.cpp 源码包：{LLCPP_SRC}/llama.cpp-b*.tar.gz"
                             "（gh-proxy 下载 b12377+b12391 两版，见 docs/任务大厅.md）")
        _put(stage, REPO_ROOT / "tools" / "task_bundles" / "README_RUN_LLCPP.md", "README_RUN.md")
        _put(stage, REPO_ROOT / "tools" / "task_bundles" / "run_llcpp.sh", "run_llcpp.sh")
        _put(stage, REPO_ROOT / "tools" / "task_bundles" / "run_llcpp_win.py", "run_llcpp_win.py")
        _put(stage, REPO_ROOT / "tools" / "task_bundles" / "llcpp_eval.py", "llcpp_eval.py")
        _put(stage, REPO_ROOT / "tools" / "task_bundles" / "requirements_llcpp.txt",
             "requirements_llcpp.txt")
        _put(stage, REPO_ROOT / "eval" / "exec_db.py", "eval/exec_db.py")
        _put(stage, REPO_ROOT / "data" / "factory" / "ex_eval.py", "data/factory/ex_eval.py")
        _put(stage, REPO_ROOT / "data" / "factory" / "prompt.py", "data/factory/prompt.py")
        _put(stage, _canonical_val(), "data/val.jsonl")
        for f in sorted((REPO_ROOT / "data" / "schemas" / "corpus").glob("*.sql")):
            _put(stage, f, f"corpus/{f.name}")
        # tokenizer（raw prompt 渲染用，无需完整基座）
        tok_dir = _find_qwen17b_dir()
        copied = []
        for name in ("tokenizer.json", "tokenizer_config.json", "config.json",
                     "generation_config.json"):
            if (tok_dir / name).exists():
                _put(stage, tok_dir / name, f"tokenizer/{name}")
                copied.append(name)
        if "tokenizer.json" not in copied:
            raise SystemExit(f"{tok_dir} 里没有 tokenizer.json（快照目录不对？）")
        _put(stage, LLCPP_GGUF, "model/sparrowsql-v0.1-Q4_K_M.gguf")
        for f in sorted(LLCPP_SRC.glob("llama.cpp-*.tar.gz")):
            (stage / "src").mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, stage / "src" / f.name)
        return _tar(workdir, stage, tid)



    if tid == "T-ANAL-SCALING-CHART":
        pts = {"overall": [[1078, 63.3], [2147, 65.5], [7022, 73.5]],
               "pinyin": [[1078, 33.3], [2147, 59.6], [7022, 71.3]],
               "base_val238": 39.5,
               "future": {"M2": [12000, None], "M3": [30000, None]}}
        stage.mkdir(parents=True, exist_ok=True)
        (stage / "data_points.json").write_text(json.dumps(pts, ensure_ascii=False, indent=2),
                                                encoding="utf-8")
        return _tar(workdir, stage, tid)

    if tid == "T-DOC-BILIBILI-SCRIPT":
        _put(stage, REPO_ROOT / "tools" / "task_bundles" / "OUTLINE_ZHIHU.md", "OUTLINE_ZHIHU.md")
        draft = REPO_ROOT / "docs" / "知乎长文素材-zhishu_draft.md"
        if draft.exists():
            _put(stage, draft, "zhishu_draft.md")
        for name in ("achievements.json", "plan.json", "data_board.json"):
            _put(stage, REPO_ROOT / "dashboard" / "state" / name, f"materials/{name}")
        dp = REPO_ROOT / "docs" / "assets" / "data_points.json"
        if dp.exists():
            _put(stage, dp, "materials/data_points.json")
        return _tar(workdir, stage, tid)

    if tid == "T-DOC-ZHIHU-FULL":
        _put(stage, REPO_ROOT / "tools" / "task_bundles" / "OUTLINE_ZHIHU.md", "OUTLINE.md")
        _put(stage, REPO_ROOT / "docs" / "知乎长文素材-zhishu_draft.md", "zhishu_draft.md")
        for name in ("achievements.json", "plan.json", "data_board.json"):
            _put(stage, REPO_ROOT / "dashboard" / "state" / name, f"materials/{name}")
        for f in (REPO_ROOT / "docs").glob("*.md"):
            _put(stage, f, f"materials/docs_{f.name}")
        return _tar(workdir, stage, tid)

    if tid in ("T-DOC-README-EN", "T-DOC-REDDIT-DRAFT", "T-DOC-MODELCARD"):
        _put(stage, REPO_ROOT / "README.md", "README.md")
        for f in ("m1-plain-full-val716.json", "sft-v15-newval238.json",
                  "baseline-qwen3-1.7b-zeroshot-m1val238.json"):
            src = REPO_ROOT / "eval" / "results" / f
            if src.exists():
                _put(stage, src, f"eval_numbers/{f}")
        if (REPO_ROOT / "deploy" / "Modelfile.sparrowsql").exists():
            _put(stage, REPO_ROOT / "deploy" / "Modelfile.sparrowsql", "Modelfile.sparrowsql")
        if tid == "T-DOC-MODELCARD":
            _put(stage, REPO_ROOT / "LICENSE", "LICENSE")
        return _tar(workdir, stage, tid)

    if tid == "T-ENG-REPRO-TEST":
        _put(stage, REPO_ROOT / "requirements.lock.txt", "requirements.lock.txt")
        _put(stage, REPO_ROOT / "tools" / "task_bundles" / "README_RUN_M1.md", "README_RUN.md")
        _put(stage, REPO_ROOT / "train" / "sft.py", "train/sft.py")
        _put(stage, REPO_ROOT / "data" / "factory" / "prompt.py", "data/factory/prompt.py")
        _put(stage, REPO_ROOT / "eval" / "runner.py", "eval/runner.py")
        _put(stage, REPO_ROOT / "eval" / "exec_db.py", "eval/exec_db.py")
        _put(stage, REPO_ROOT / "data" / "factory" / "ex_eval.py", "data/factory/ex_eval.py")
        fx = REPO_ROOT / "tests" / "fixtures"
        for f in fx.glob("smoke_train.jsonl"):
            _put(stage, f, f"tests/fixtures/{f.name}")
        for f in fx.glob("smoke_corpus/*.sql"):
            _put(stage, f, f"tests/fixtures/smoke_corpus/{f.name}")
        return _tar(workdir, stage, tid)

    if tid == "T-GRPO-V2":
        # M2 最终 adapter（调度机器本地 task 解包目录）+ 难题池 + GRPO 三件套 + 评测链
        m2_adapter = REPO_ROOT / "task_T-M2-SFT-P1" / "checkpoints" / "sft-plain_full"
        need = ["adapter_model.safetensors", "adapter_config.json"]
        if not all((m2_adapter / n).exists() for n in need):
            raise SystemExit(f"缺 M2 adapter：{m2_adapter}（M2-P1 的最终 checkpoint）")
        (stage / "base_adapter").mkdir(parents=True, exist_ok=True)
        for n in need + ["tokenizer.json", "tokenizer_config.json"]:
            if (m2_adapter / n).exists():
                shutil.copy2(m2_adapter / n, stage / "base_adapter" / n)
        _put(stage, REPO_ROOT / "data" / "out" / "grpo_pool.jsonl", "data/grpo_pool.jsonl")
        for f in ("grpo.py", "reward.py", "monitor.py"):
            _put(stage, REPO_ROOT / "train" / f, f"train/{f}")
        _put(stage, REPO_ROOT / "eval" / "runner.py", "eval/runner.py")
        _put(stage, REPO_ROOT / "eval" / "exec_db.py", "eval/exec_db.py")
        _put(stage, REPO_ROOT / "data" / "factory" / "ex_eval.py", "data/factory/ex_eval.py")
        _put(stage, REPO_ROOT / "data" / "factory" / "prompt.py", "data/factory/prompt.py")
        _put(stage, _canonical_val(), "data/val240clean.jsonl")
        for f in sorted((REPO_ROOT / "data" / "schemas" / "corpus").glob("*.sql")):
            _put(stage, f, f"corpus/{f.name}")
        _put(stage, REPO_ROOT / "requirements.lock.txt", "requirements.lock.txt")
        _put(stage, REPO_ROOT / "tools" / "task_bundles" / "README_RUN_GRPOV2.md", "README_RUN_GRPOV2.md")
        return _tar(workdir, stage, tid)

    if tid == "T-M1-GRPO":
        raise SystemExit("T-M1-GRPO 已完成收官（grpo-m1 归档 eval/results/grpo-m1/）；"
                         "GRPO 新任务 = T-GRPO-V2（M2 基座）。")
    if tid.startswith(("T-M2-SFT-P", "T-M3-SFT-P")) and tid not in SEGMENT_HEAD_TIDS:
        raise SystemExit(f"{tid} 是旧拆段命名（已合并）：M2/M3 各为单一任务，包名 T-M2-SFT / T-M3-SFT。")
    if tid == "T-M1-GGUF":
        raise SystemExit("T-M1-GGUF 的包依赖 M1 adapter，达标后现做。")
    if tid == "T-DOC-EXAM-SWITCH":
        (stage / "assets").mkdir(parents=True, exist_ok=True)
        nums = {"val240clean_series": {"base17": 37.5, "base4b": 51.7, "v1": 51.2, "v15": 65.4,
                                        "M1_plain_full": 71.2, "M1_plain_sub": 73.8,
                                        "M1_chain_sub": 72.9, "grpo_m1": 72.1, "M2": 76.2},
                "n": 240, "exam": "val240clean", "note": "换血唯一数字来源；禁止自行推算"}
        (stage / "assets" / "exam_numbers.json").write_text(
            json.dumps(nums, ensure_ascii=False, indent=2), encoding="utf-8")
        for name in ("MODEL_CARD-draft.md", "REDDIT-draft.md", "README_EN-draft.md",
                     "M1错例归因-errcase_m1.md"):
            src = REPO_ROOT / "docs" / name
            if src.exists():
                _put(stage, src, f"assets/{name}")
        dp = REPO_ROOT / "docs" / "assets" / "data_points.json"
        if dp.exists():
            _put(stage, dp, "assets/data_points.json")
        ps = REPO_ROOT / "docs" / "assets" / "plot_scaling.py"
        if ps.exists():
            _put(stage, ps, "assets/plot_scaling.py")
        return _tar(workdir, stage, tid)

    if tid in ("T-DOC-GGUF-M2", "T-DOC-GGUF-REL"):  # 同一流水线资源包（M2/M3 导出共用）
        _put(stage, REPO_ROOT / "tools" / "task_bundles" / "README_RUN_GGUFM2.md", "README_RUN.md")
        for f in ("merge_lora.py", "make_gguf.py"):
            src = REPO_ROOT / "export" / f
            if src.exists():
                _put(stage, src, f"export/{f}")
        pj = REPO_ROOT / "tools" / "patch_jinja.py"
        if pj.exists():
            _put(stage, pj, "tools/patch_jinja.py")
        mf = REPO_ROOT / "deploy" / "Modelfile.sparrowsql"
        if mf.exists():
            _put(stage, mf, "deploy/Modelfile.sparrowsql")
        for f in ("test_ollama_chat.py", "app.py"):
            src = REPO_ROOT / "deploy" / f
            if src.exists():
                _put(stage, src, f"deploy/{f}")
        rg = REPO_ROOT / "deploy" / "record_gif.py"
        if rg.exists():
            _put(stage, rg, "deploy/record_gif.py")
        _put(stage, _canonical_val(), "data/val240clean.jsonl")
        for f in sorted((REPO_ROOT / "data" / "schemas" / "corpus").glob("*.sql")):
            _put(stage, f, f"corpus/{f.name}")
        return _tar(workdir, stage, tid)

    if tid == "T-PREP-M1CHECK":
        raise SystemExit("T-PREP-M1CHECK 在训练机器本地干跑（见目录 run 字段），无需任务包。")
    raise SystemExit(f"{tid} 没有打包实现（门槛任务达标后由训练机器 pack）。")


def _find_qwen17b_dir() -> Path:
    """本地 hf-cache 里的 Qwen3-1.7B 快照（tokenizer 文件来源）。"""
    import os
    for base in [os.environ.get("HF_HOME", ""), str(Path.home() / ".cache" / "huggingface"),
                 os.environ.get("HF_HOME", ""), os.path.expanduser("~/.cache/huggingface")]:
        if not base:
            continue
        hits = list(Path(base).glob("**/models--Qwen--Qwen3-1.7B/snapshots/*"))
        if hits:
            return hits[0]
    raise SystemExit("本地找不到 Qwen3-1.7B 的 hf-cache 快照（tokenizer 来源）")
