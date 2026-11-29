#!/usr/bin/env python3
"""llama.cpp 版本对照评测：对 llama-server 跑 val238 EX（T-EXP-LLCPP 核心脚本）。

口径与训练/评测完全一致：
  - prompt 用 tokenizer raw 渲染（apply_chat_template enable_thinking=False，等价 Ollama raw 模式，
    绕开模板层变量——只考察 llama.cpp 运行时本身）
  - 贪心解码 temperature=0，n_predict=256
  - 输出走 exec_db.extract_sql → ExecDB EX 结果集比对（val238 冻结考卷）

用法：
  python llcpp_eval.py --server http://127.0.0.1:8081 --tag b12377 --out results/llcpp_b12377.json
  python llcpp_eval.py --compare results/llcpp_b12377.json results/llcpp_latest.json --out results/llcpp_compare.json
"""
from __future__ import annotations

import argparse
import json
import sys
import time
import urllib.request
from datetime import datetime
from pathlib import Path

BUNDLE = Path(__file__).resolve().parent
sys.path.insert(0, str(BUNDLE / "eval"))
sys.path.insert(0, str(BUNDLE / "data" / "factory"))

import exec_db  # noqa: E402
import prompt as prompt_mod  # noqa: E402


def load_tokenizer(tok_dir: str):
    os_offline = {"HF_HUB_OFFLINE": "1"}
    import os
    for k, v in os_offline.items():
        os.environ[k] = v
    from transformers import AutoTokenizer
    return AutoTokenizer.from_pretrained(tok_dir)


def fetch_build_info(server: str) -> dict:
    """llama-server /props 里的构建信息（拿不到就留空，版本以 --tag 为准）。"""
    try:
        with urllib.request.urlopen(f"{server.rstrip('/')}/props", timeout=5) as r:
            p = json.loads(r.read())
        return {k: p.get(k) for k in ("model_path", "build_info", "n_ctx") if k in p}
    except Exception:
        return {}


def complete(server: str, prompt: str, n_predict: int = 256) -> str:
    payload = json.dumps({"prompt": prompt, "temperature": 0, "n_predict": n_predict,
                          "cache_prompt": True}).encode()
    req = urllib.request.Request(f"{server.rstrip('/')}/completion", data=payload,
                                 headers={"Content-Type": "application/json"}, method="POST")
    with urllib.request.urlopen(req, timeout=300) as r:
        return json.loads(r.read())["content"]


def evaluate(args) -> dict:
    tok = load_tokenizer(str(BUNDLE / "tokenizer"))
    db = exec_db.ExecDB(str(BUNDLE / "corpus"))
    recs = [json.loads(l) for l in open(BUNDLE / "data" / "val.jsonl", encoding="utf-8") if l.strip()]
    n_ok, rows, t0 = 0, [], time.time()
    for i, r in enumerate(recs, 1):
        ddl = db.corpus[r["schema_id"]]["ddl"]
        messages = [{"role": "system", "content": prompt_mod.build_system_prompt(ddl)},
                    {"role": "user", "content": r["question"]}]
        raw = complete(args.server, tok.apply_chat_template(
            messages, tokenize=False, add_generation_prompt=True, enable_thinking=False))
        sql = exec_db.extract_sql(raw)
        ordered = "order by" in r["golden_sql"].lower()
        g, _ = db.run(r["schema_id"], r["golden_sql"], timeout_s=30.0)
        p, err = db.run(r["schema_id"], sql)
        ok = p is not None and g is not None and db.ex_equal(p, g, ordered)
        n_ok += ok
        rows.append({"id": r["id"], "ok": ok, "err": err, "sql": sql[:120]})
        if i % 20 == 0:
            print(f"  {i}/{len(recs)}  EX={n_ok/i:.1%}  ({time.time()-t0:.0f}s)")
    return {"tag": args.tag, "server": args.server, "build_info": fetch_build_info(args.server),
            "ex": n_ok / len(recs), "n": len(recs), "ok": n_ok,
            "elapsed_s": round(time.time() - t0, 1), "fetched_at": datetime.now().isoformat(timespec="seconds"),
            "rows": rows}


def compare(files: list[str]) -> dict:
    runs = [json.loads(Path(f).read_text(encoding="utf-8")) for f in files]
    base = runs[0]
    return {"compare_of": [r["tag"] for r in runs], "n": base["n"],
            "ex": {r["tag"]: round(r["ex"], 4) for r in runs},
            "delta_pp": {r["tag"]: round((r["ex"] - base["ex"]) * 100, 1) for r in runs[1:]},
            "build_info": {r["tag"]: r.get("build_info") for r in runs},
            "note": "EX 同为 val238 冻结考卷 raw 口径，可直接横比；掉分若随新版本消失 = 运行时 bug 实锤"}


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--server", default="http://127.0.0.1:8080")
    ap.add_argument("--tag", default="run", help="版本标签（如 b12377 / latest）")
    ap.add_argument("--out", default=None)
    ap.add_argument("--compare", nargs="+", help="对比模式：给两个及以上评测 JSON")
    a = ap.parse_args()
    if a.compare:
        result = compare(a.compare)
    else:
        result = evaluate(a)
    out = a.out or "llcpp_result.json"
    Path(out).parent.mkdir(parents=True, exist_ok=True)
    Path(out).write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    if "ex" in result:
        print(f"\n{result['tag']}: EX={result['ex']:.1%}（{result['ok']}/{result['n']}）→ {out}")
    else:
        print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
