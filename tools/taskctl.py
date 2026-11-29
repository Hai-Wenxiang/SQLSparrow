#!/usr/bin/env python3
"""SQLSparrow 任务大厅 CLI：跨机器认领/交卷/门槛同步（阿里云中继当调度中枢）。

设计（2026-11-15 用户拍板）：
  - 训练任务 = 里程碑门槛制：目标先定（M1=5K/~300schema → M2=12K → M3 条件触发），
    数据工厂达标（探针实测 data/out 行数与 corpus 文件数）才解锁；未达标=锁定不可接取。
  - 防撞车：认领 = 远端 mkdir 原子锁（同抢必有一方失败）；三态 = 未接取(open) /
    已接取未完成(claimed) / 已完成(done)；另有 locked（门槛未达标）/ reserved（专属机）。
  - 阿里云只当调度与暂存中枢（2核/1.8G内存/15G余量）：目录/锁/小包/产物 + 基座权重
    一次性暂存；**用完即删**，不跑任何计算。

远端布局（$ALI_WORK_PATH/tasks/）：
  catalog.json        任务目录（静态元数据，init 上传）
  tasks-state.json    sync 生成的实时状态（看板数据源）
  claims/<tid>/CLAIM  认领锁（mkdir 原子）+ META（谁/哪台机/何时）+ DONE（完成标记）
  bundles/*.tar.gz    任务资源包
  results/<tid>/      产物回传
  www/                静态看板（board.html + tasks-state.json 副本，供只能连阿里云的机器浏览）

用法（本地 = 训练机器/调度机器）：
  .venv/Scripts/python tools/taskctl.py init                  # 初始化远端骨架+上传目录/看板
  .venv/Scripts/python tools/taskctl.py sync                  # 门槛探针+刷新远端状态+本地看板缓存
  .venv/Scripts/python tools/taskctl.py list                  # 看大厅
  .venv/Scripts/python tools/taskctl.py pack T-EXP-LLCPP      # 打包任务资源并上传（门槛任务达标才放行）
  .venv/Scripts/python tools/taskctl.py stage-model           # 阿里云 hf-mirror 后台拉基座权重
其他机器（任何能 SSH 阿里云的机器，装有 Python 3.10+）：
  python tools/taskctl.py list
  python tools/taskctl.py claim T-XXXX --who 名字 --machine "4070笔记本"
  python tools/taskctl.py pull T-XXXX                         # 拉任务包
  python tools/taskctl.py done T-XXXX --result-dir results/   # 交卷
  python tools/taskctl.py release T-XXXX                      # 反悔放弃（未交卷前）
连接信息读仓库根 .env 的 ALI_HOST / ALI_USER / ALI_WORK_PATH（密钥免密；无密钥时 ssh 会提示输密码）。
"""
from __future__ import annotations

import argparse
import hashlib
import json
import shlex
import subprocess
import sys
import tarfile
import tempfile
from datetime import datetime
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
STATE = REPO_ROOT / "dashboard" / "state"


# ---------- 连接 ----------


def load_env() -> dict[str, str]:
    env = {}
    p = REPO_ROOT / ".env"
    if not p.exists():
        sys.exit("缺 .env（ALI_HOST/ALI_USER/ALI_WORK_PATH）")
    for line in p.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line and not line.startswith("#") and "=" in line:
            k, _, v = line.partition("=")
            env[k.strip()] = v.strip()
    for k in ("ALI_HOST", "ALI_USER", "ALI_WORK_PATH"):
        if not env.get(k):
            sys.exit(f".env 缺 {k}")
    return env


def _target(env: dict[str, str]) -> str:
    return f"{env['ALI_USER']}@{env['ALI_HOST']}"


def ssh(env: dict[str, str], cmd: str, timeout: int = 60) -> tuple[int, str]:
    """远端执行命令 → (rc, stdout)。"""
    p = subprocess.run(["ssh", "-o", "ConnectTimeout=10", _target(env), cmd],
                       capture_output=True, text=True, timeout=timeout, errors="replace")
    return p.returncode, (p.stdout or "") + (p.stderr or "")


def scp_to(env: dict[str, str], local: Path, remote: str, timeout: int = 600) -> None:
    subprocess.run(["scp", str(local), f"{_target(env)}:{remote}"],
                   check=True, timeout=timeout)


def scp_from(env: dict[str, str], remote: str, local: Path, timeout: int = 1800) -> None:
    subprocess.run(["scp", f"{_target(env)}:{remote}", str(local)],
                   check=True, timeout=timeout)


def tasks_root(env: dict[str, str]) -> str:
    return f"{env['ALI_WORK_PATH'].rstrip('/')}/tasks"


# ---------- 门槛探针（在有 data/out 的训练机器上跑） ----------


def probe_repo() -> dict:
    train = REPO_ROOT / "data" / "out" / "train.jsonl"
    val = REPO_ROOT / "data" / "out" / "val.jsonl"
    corpus = REPO_ROOT / "data" / "schemas" / "corpus"
    bench = REPO_ROOT / "data" / "schemas" / "bench"
    n_lines = lambda p: sum(1 for _ in open(p, encoding="utf-8")) if p.exists() else 0
    return {
        "train_count": n_lines(train),
        "val_count": n_lines(val),
        "schema_count": len(list(corpus.glob("*.sql"))) if corpus.exists() else 0,
        "bench_schema_count": len(list(bench.glob("s*.sql"))) if bench.exists() else 0,
        "probed_at": datetime.now().isoformat(timespec="seconds"),
    }


def eval_gate(task: dict, probe: dict, done_ids: set[str]) -> tuple[bool, str]:
    """→ (门槛是否放开, 说明)。gate.type: data_milestone / task_done / manual / none。"""
    g = task.get("gate") or {"type": "none"}
    t = g.get("type")
    if t == "none":
        return True, "无门槛（前置已就绪）"
    if t == "manual":
        return False, g.get("desc", "人工判定")
    if t == "task_done":
        miss = [x for x in g.get("tasks", []) if x not in done_ids]
        return (not miss), ("前置任务未完成: " + ", ".join(miss)) if miss else "前置任务已完成"
    if t == "data_milestone":
        fails = []
        if probe["train_count"] < g.get("train_min", 0):
            fails.append(f"train {probe['train_count']}/{g['train_min']}")
        if probe["schema_count"] < g.get("schema_min", 0):
            fails.append(f"schema {probe['schema_count']}/{g['schema_min']}")
        return (not fails), "达标 ✓" if not fails else "未达标（" + "，".join(fails) + "）"
    return False, f"未知门槛类型 {t}"


# ---------- 目录（静态任务目录 = 唯一权威元数据） ----------


def load_catalog(env: dict[str, str] | None = None) -> dict:
    """任务目录：调度脚本读本地仓库；协作者机器没有仓库 → 从服务器取。"""
    p = REPO_ROOT / "tools" / "tasks_catalog.json"
    if p.exists():
        return json.loads(p.read_text(encoding="utf-8"))
    if env:
        remote = _fetch_remote_json(env, f"{tasks_root(env)}/catalog.json")
        if remote:
            return remote
    sys.exit("缺 tasks_catalog.json（本地与远端都没有）")


def _fetch_remote_json(env: dict[str, str], remote_path: str) -> dict | None:
    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td) / "f.json"
        try:
            scp_from(env, remote_path, tmp, timeout=60)
            return json.loads(tmp.read_text(encoding="utf-8"))
        except Exception:
            return None


def remote_scan_claims(env: dict[str, str]) -> dict[str, dict]:
    """远端扫 claims/ → {tid: {claimed_at, who, machine, done, done_at}}。"""
    root = tasks_root(env)
    rc, out = ssh(env, f"find {shlex.quote(root)}/claims -mindepth 2 -maxdepth 2 "
                       f"\\( -name CLAIM -o -name META -o -name DONE \\) -printf '%p\\n' 2>/dev/null")
    claims: dict[str, dict] = {}
    if rc != 0:
        return claims
    for line in out.splitlines():
        line = line.strip()
        if not line or "/" not in line:
            continue
        tid = line.rstrip("/").split("/")[-2]
        c = claims.setdefault(tid, {})
        if line.endswith("/DONE"):
            c["done"] = True
        elif line.endswith("/META"):
            try:
                meta = json.loads(ssh(env, f"cat {shlex.quote(line)}")[1] or "{}")
                c.update({"who": meta.get("who"), "machine": meta.get("machine"),
                          "claimed_at": meta.get("at")})
            except Exception:
                pass
    for tid, c in claims.items():
        if c.get("done"):
            c["done_at"] = c.get("done_at") or datetime.now().isoformat(timespec="seconds")
    return claims


def build_state(env: dict[str, str], probe: dict | None = None) -> dict:
    """目录 + 探针 + 远端认领 → 实时状态 JSON（看板数据源）。

    探针策略：本地有 data/out（训练机器）就现探；其他机器复用服务器上次的探针结果
    （随状态文件持久化）——绝不在协作者机器上现探，避免全 0 污染门槛。
    """
    catalog = load_catalog(env)
    probe_source = "训练环境本地探针"
    if probe is None:
        if (REPO_ROOT / "data" / "out" / "train.jsonl").exists():
            probe = probe_repo()
        else:
            old = _fetch_remote_json(env, f"{tasks_root(env)}/tasks-state.json")
            if old and old.get("probe", {}).get("probed_at"):
                probe = old["probe"]
                probe_source = f"复用训练环境探针 @ {probe.get('probed_at')}"
            else:
                probe = {"train_count": 0, "val_count": 0, "schema_count": 0,
                         "bench_schema_count": 0, "probed_at": None}
                probe_source = "缺失（需在训练环境跑一次 sync）"
    claims = remote_scan_claims(env)
    done_ids = {tid for tid, c in claims.items() if c.get("done")}
    tasks = []
    for t in catalog["tasks"]:
        tid = t["id"]
        c = claims.get(tid, {})
        ok, why = eval_gate(t, probe, done_ids)
        cancelled = t.get("gate", {}).get("type") == "cancelled"
        if c.get("done"):
            status = "done"
        elif cancelled:
            status = "cancelled"
        elif c:
            status = "claimed"
        else:
            status = "open" if ok else "locked"
        tasks.append({**{k: t[k] for k in ("id", "title", "kind", "gate", "device", "eta",
                                           "run", "deliverable", "notes") if k in t},
                      "status": status,
                      "gate_why": why if status == "locked" else "",
                      "claim": {k: c[k] for k in ("who", "machine", "claimed_at") if c.get(k)} or None,
                      "done_at": c.get("done_at")})
    return {"project": "SQLSparrow", "policy": catalog.get("policy", ""),
            "state_at": datetime.now().isoformat(timespec="seconds"),
            "probe_source": probe_source, "probe": probe, "tasks": tasks}


def export_state(env: dict[str, str], state: dict) -> None:
    """状态写三处：远端 tasks/ + 远端 www/（公网看板）+ 本地看板缓存。"""
    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td) / "tasks-state.json"
        tmp.write_text(json.dumps(state, ensure_ascii=False, indent=2), encoding="utf-8")
        root = tasks_root(env)
        scp_to(env, tmp, f"{root}/tasks-state.json")
        scp_to(env, tmp, f"{root}/www/tasks-state.json")
    STATE.mkdir(parents=True, exist_ok=True)
    (STATE / "task_queue.json").write_text(json.dumps(state, ensure_ascii=False, indent=2),
                                           encoding="utf-8")


def refresh_and_export(env: dict[str, str]) -> dict:
    """变更后刷新（认领/释放/交卷/调度机器轮询共用）：重建状态并写三处。"""
    state = build_state(env)
    export_state(env, state)
    return state


# ---------- 子命令 ----------


def cmd_init(args) -> None:
    env = load_env()
    root = tasks_root(env)
    rc, out = ssh(env, f"mkdir -p {shlex.quote(root)}/claims {shlex.quote(root)}/bundles "
                       f"{shlex.quote(root)}/results {shlex.quote(root)}/www")
    if rc != 0:
        sys.exit(f"远端建目录失败：{out}")
    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td)
        cat = tmp / "catalog.json"
        cat.write_text(json.dumps(load_catalog(env), ensure_ascii=False, indent=2), encoding="utf-8")
        scp_to(env, cat, f"{root}/catalog.json")
        scp_to(env, REPO_ROOT / "tools" / "board.html", f"{root}/www/board.html")
    # 静态看板服务（只读）：6066 端口（安全组已放行 6061-6070；6066=看板，其余预留后续服务）
    unit = (f"[Unit]\nDescription=SQLSparrow task board (read-only static)\n"
            f"After=network.target\n\n[Service]\nWorkingDirectory={root}/www\n"
            f"ExecStart=/usr/bin/python3 -m http.server 6066 --bind 0.0.0.0\n"
            f"Restart=always\n\n[Install]\nWantedBy=multi-user.target\n")
    rc, out = ssh(env, f"printf %s {shlex.quote(unit)} | tee /etc/systemd/system/sparrow-board.service "
                       f">/dev/null && systemctl daemon-reload && systemctl enable sparrow-board "
                       f"&& systemctl restart sparrow-board && echo BOARD_OK || echo BOARD_FAIL")
    print("远端骨架就绪。看板服务：", "OK http://<ALI_HOST>:6066/board.html（安全组已放行 6061-6070）"
          if "BOARD_OK" in out else f"未装成（{out.strip()[:120]}）——看板仍可 ssh + taskctl list 查看")
    cmd_sync(args)


def cmd_sync(args) -> None:
    env = load_env()
    state = refresh_and_export(env)
    if not getattr(args, "quiet", False):
        print_state(state)


def print_state(state: dict) -> None:
    p = state["probe"]
    print(f"探针 @ {p['probed_at']}：train {p['train_count']} / val {p['val_count']} / "
          f"schema {p['schema_count']} / bench schema {p['bench_schema_count']}\n")
    label = {"open": "○ 未接取", "claimed": "▶ 已接取未完成", "done": "✓ 已完成",
             "locked": "🔒 锁定", "cancelled": "✂ 已取消"}
    for t in state["tasks"]:
        c = t.get("claim")
        line = f"[{label[t['status']]:>10}] {t['id']:<22} {t['title']}"
        if t["status"] == "locked" and t.get("gate_why"):
            line += f"  —— {t['gate_why']}"
        if c:
            line += f"  （{c.get('who')} @ {c.get('machine')}，{c.get('claimed_at')}）"
        print(line)


def cmd_list(args) -> None:
    env = load_env()
    root = tasks_root(env)
    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td) / "s.json"
        scp_from(env, f"{root}/tasks-state.json", tmp, timeout=60)
        print_state(json.loads(tmp.read_text(encoding="utf-8")))


def _meta_write(env: dict[str, str], tid: str, who: str, machine: str) -> None:
    root = tasks_root(env)
    meta = json.dumps({"who": who, "machine": machine,
                       "at": datetime.now().isoformat(timespec="seconds")},
                      ensure_ascii=False)
    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td) / "META"
        tmp.write_text(meta, encoding="utf-8")
        scp_to(env, tmp, f"{root}/claims/{tid}/META", timeout=60)


def cmd_claim(args) -> None:
    env = load_env()
    root = tasks_root(env)
    tid = args.tid
    # 原子认领：mkdir 失败 = 已被抢
    rc, out = ssh(env, f"mkdir {shlex.quote(root)}/claims/{shlex.quote(tid)} 2>/dev/null")
    if rc != 0:
        sys.exit(f"❌ {tid} 已被接取或不存在（认领锁已存在）。先 list 看状态。")
    _meta_write(env, tid, args.who, args.machine)
    # 变更即刷新：重建状态并写三处（任何人认领后，所有看板 20s 内可见）
    state = refresh_and_export(env)
    # 门槛复核：锁先到先得，但锁定任务的锁立即收回（里程碑制不可绕过）
    st = {t["id"]: t for t in state["tasks"]}
    tdef = st.get(tid)
    done_ids = {x["id"] for x in state["tasks"] if x["status"] == "done"}
    ok, why = eval_gate(tdef, state["probe"], done_ids) if tdef else (False, "不在任务目录")
    if not ok:
        ssh(env, f"rm -rf {shlex.quote(root)}/claims/{shlex.quote(tid)}")
        refresh_and_export(env)
        sys.exit(f"❌ {tid} 门槛未达标（{why}），已自动释放认领锁——里程碑制不可绕过。")
    print(f"✅ 已接取 {tid}（{args.who} @ {args.machine}）。大厅状态已刷新。跑法：pull → 按 README_RUN → done。")


def cmd_release(args) -> None:
    env = load_env()
    root = tasks_root(env)
    tid = args.tid
    rc, out = ssh(env, f"test -f {shlex.quote(root)}/claims/{shlex.quote(tid)}/DONE && echo DONE")
    if "DONE" in out:
        sys.exit(f"❌ {tid} 已交卷，不能释放。")
    ssh(env, f"rm -rf {shlex.quote(root)}/claims/{shlex.quote(tid)}")
    refresh_and_export(env)
    print(f"↩ 已释放 {tid}（回到未接取），大厅状态已刷新。")


def cmd_done(args) -> None:
    env = load_env()
    root = tasks_root(env)
    tid = args.tid
    result = Path(args.result_dir) if args.result_dir else None
    if result and result.exists():
        subprocess.run(["scp", "-r", str(result), f"{_target(env)}:{root}/results/{tid}"],
                       check=True, timeout=3600)
    ssh(env, f"mkdir -p {shlex.quote(root)}/claims/{shlex.quote(tid)} && "
             f"touch {shlex.quote(root)}/claims/{shlex.quote(tid)}/DONE")
    refresh_and_export(env)
    print(f"✅ {tid} 已交卷（大厅状态已刷新）"
          f"{'，产物已上传 results/' if result and result.exists() else ''}。")


def cmd_pull(args) -> None:
    env = load_env()
    root = tasks_root(env)
    out_dir = Path(args.out) if args.out else REPO_ROOT / f"task_{args.tid}"
    out_dir.mkdir(parents=True, exist_ok=True)
    bundle = f"{root}/bundles/{args.tid}.tar.gz"
    rc, out = ssh(env, f"test -f {shlex.quote(bundle)} && echo HAS")
    if "HAS" not in out:
        sys.exit(f"❌ {args.tid} 的任务包尚未上传（pack 后才有）。")
    local = out_dir / f"{args.tid}.tar.gz"
    scp_from(env, bundle, local)
    with tarfile.open(local) as tf:
        tf.extractall(out_dir, filter="data")
    print(f"📦 已拉取并解包 → {out_dir}\n下一步：看 {out_dir}/README_RUN.md")


def cmd_pack(args) -> None:
    from pack_bundles import pack  # tools/pack_bundles.py：各任务的打包实现
    env = load_env()
    root = tasks_root(env)
    state = build_state(env)
    st = {t["id"]: t for t in state["tasks"]}
    if args.tid not in st:
        sys.exit(f"目录里没有 {args.tid}")
    if st[args.tid]["status"] == "locked":
        sys.exit(f"🔒 {args.tid} 门槛未达标（{st[args.tid]['gate_why']}）——里程碑制：达标才打包。")
    with tempfile.TemporaryDirectory() as td:
        bundle = pack(args.tid, Path(td))
        remote = f"{root}/bundles/{args.tid}.tar.gz"
        scp_to(env, bundle, remote, timeout=3600)
        print(f"📦 {args.tid} 包已上传 → {remote}")


def cmd_stage_model(args) -> None:
    """阿里云后台从 hf-mirror 拉基座权重（9.3MB/s），供各机器 scp 分发。

    实现注记（12:15 排障）：多命令 `&` 内联在 ssh 里只有第一个子命令真正跑——
    改为上传 stage 脚本 + setsid 完全脱离会话，顺序下载防限速。
    """
    env = load_env()
    work = env["ALI_WORK_PATH"].rstrip("/")
    mdir = f"{work}/models/Qwen3-1.7B"
    files = ["config.json", "generation_config.json", "model-00001-of-00002.safetensors",
             "model-00002-of-00002.safetensors", "model.safetensors.index.json",
             "tokenizer.json", "tokenizer_config.json"]
    script = "\n".join(
        [f"M={mdir}", f"L={work}/models/stage.log", 'mkdir -p "$M"']
        + [f'[ -s "$M/{f}" ] || curl -fsSL --retry 3 -o "$M/{f}" '
           f'"https://hf-mirror.com/Qwen/Qwen3-1.7B/resolve/main/{f}" >> "$L" 2>&1'
           for f in files]
        + ['echo "STAGE_ALL_DONE $(du -sh $M | cut -f1)" >> "$L"'])
    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td) / "stage_model.sh"
        tmp.write_text(script, encoding="utf-8", newline="\n")
        ssh(env, f"mkdir -p {work}/models", timeout=30)  # 新机可能还没有 models/ 目录
        scp_to(env, tmp, f"{work}/models/stage_model.sh", timeout=60)
    try:
        rc, out = ssh(env, f"chmod +x {work}/models/stage_model.sh && "
                           f"setsid nohup bash {work}/models/stage_model.sh >/dev/null 2>&1 < /dev/null & "
                           f"sleep 1; echo LAUNCHED", timeout=30)
        if "LAUNCHED" not in out:
            sys.exit(f"远端拉取任务没启动（rc={rc}）：{out.strip()[:200]}")
    except subprocess.TimeoutExpired:
        # 已知坑：setsid 脱离会话后 ssh 通道偶发不退出——启动本身多半已生效，用增长验证兜底
        pass
    rc, out = ssh(env, f"pgrep -f stage_model.sh >/dev/null && echo RUNNING || echo DEAD", timeout=30)
    if "RUNNING" not in out:
        sys.exit(f"远端拉取脚本没在跑（pgrep 无进程）。查：ssh … 'tail {work}/models/stage.log'")
    print(f"⏬ 阿里云后台拉取 Qwen/Qwen3-1.7B → {mdir}（9.3MB/s，~6-10 分钟，顺序下载）。"
          f"进度：ssh … 'tail {work}/models/stage.log; du -sh {mdir}'")


def main() -> None:
    ap = argparse.ArgumentParser(description="SQLSparrow 任务大厅 CLI")
    sub = ap.add_subparsers(dest="cmd", required=True)
    for name, fn in [("init", cmd_init), ("sync", cmd_sync), ("list", cmd_list),
                     ("claim", cmd_claim), ("release", cmd_release), ("done", cmd_done),
                     ("pull", cmd_pull), ("pack", cmd_pack), ("stage-model", cmd_stage_model)]:
        sp = sub.add_parser(name)
        if name == "claim":
            sp.add_argument("tid")
            sp.add_argument("--who", required=True, help="接取人名")
            sp.add_argument("--machine", required=True, help="机器标识（如 4070笔记本）")
        elif name in ("release", "pull", "pack"):
            sp.add_argument("tid")
            if name == "pull":
                sp.add_argument("-o", "--out", default=None)
        elif name == "done":
            sp.add_argument("tid")
            sp.add_argument("--result-dir", default=None, help="产物目录（scp 上传到 results/<tid>）")
        elif name == "sync":
            sp.add_argument("--quiet", action="store_true")
        sp.set_defaults(fn=fn)
    args = ap.parse_args()
    args.fn(args)


if __name__ == "__main__":
    main()
