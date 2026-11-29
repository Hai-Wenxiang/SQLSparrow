"""Ollama 部署自检：对指定 ollama 模型发起 chat 请求并做 EX 校验（本地/服务器通用）。

用途：Modelfile 模板语义 + 部署链路的端到端验收——模型输出若带 <think> 标签/围栏/
解释文字，extract_sql + EX 比对会立即暴露。评测集默认 tests/fixtures/smoke_val.jsonl
（SFT 冒烟见过的 schema，部署冒烟应当全对）。

用法（本地）：
  .venv/Scripts/python deploy/test_ollama_chat.py --model sparrowsql-smoke
用法（部署服务器）：
  .venv/Scripts/python deploy/test_ollama_chat.py --url http://<deploy-host>:11434 --model sparrowsql-smoke
"""
from __future__ import annotations

import argparse
import json
import sys
import urllib.request
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO_ROOT / "eval"))
sys.path.insert(0, str(REPO_ROOT / "data" / "factory"))

import exec_db  # noqa: E402  eval/exec_db.py（extract_sql + ExecDB）
import prompt as prompt_mod  # noqa: E402  data/factory/prompt.py

FIXTURES = REPO_ROOT / "tests" / "fixtures"


def chat(url: str, model: str, messages: list[dict], raw: bool = False, tok=None,
         stock: bool = False) -> str:
    if raw:
        # raw 模式：客户端用训练侧 tokenizer 精确渲染 prompt，绕开 Ollama 模板层
        # （2026-11-15：Ollama 0.40 的 chat 路径对本项目掉 ~17pp，raw 逐字对）
        exact = tok.apply_chat_template(messages, tokenize=False,
                                        add_generation_prompt=True, enable_thinking=False)
        payload = json.dumps({"model": model, "prompt": exact, "stream": False, "raw": True,
                              "options": {"temperature": 0, "num_predict": 256}}).encode()
        req = urllib.request.Request(f"{url.rstrip('/')}/api/generate", data=payload,
                                     headers={"Content-Type": "application/json"})
        with urllib.request.urlopen(req, timeout=180) as resp:
            return json.loads(resp.read())["response"]
    if stock:
        # stock 模式：完全模拟 `ollama run` 裸跑（不带 think/repeat_penalty 覆盖）——
        # 用于验证 GGUF 内嵌模板补丁后，默认聊天是否已正确（部署 UX 验收口径）
        payload = json.dumps({"model": model, "messages": messages, "stream": False,
                              "options": {"temperature": 0, "num_predict": 256}}).encode()
        req = urllib.request.Request(f"{url.rstrip('/')}/api/chat", data=payload,
                                     headers={"Content-Type": "application/json"})
        with urllib.request.urlopen(req, timeout=180) as resp:
            return json.loads(resp.read())["message"]["content"]
    payload = json.dumps({"model": model, "messages": messages, "stream": False,
                          # ⚠️ think=false 必带：Ollama 0.40 对内嵌 Qwen3 模板的 GGUF 会忽略
                          # Modelfile TEMPLATE，默认 think=true 时空 think 块不进前缀，
                          # 微调模型出分布退化为思考模式（2026-11-15 实测事故）。
                          # 若 GGUF 已打"空思考块无条件化"补丁，可改用 --stock 验证裸跑
                          "think": False,
                          "options": {"temperature": 0, "num_predict": 256,
                                      # SQL 有大量合法重复（列名/表名），Ollama 默认 1.1 会惩罚坏它
                                      "repeat_penalty": 1.0}}).encode()
    req = urllib.request.Request(f"{url.rstrip('/')}/api/chat", data=payload,
                                 headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=180) as resp:
        return json.loads(resp.read())["message"]["content"]


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--url", default="http://127.0.0.1:11434")
    ap.add_argument("--model", required=True)
    ap.add_argument("--samples", default=str(FIXTURES / "smoke_val.jsonl"))
    ap.add_argument("--corpus-dir", default=str(FIXTURES / "smoke_corpus"))
    ap.add_argument("--raw", action="store_true",
                    help="raw 模式：训练侧 tokenizer 渲染 prompt 直发 /api/generate（绕开 Ollama 模板层）")
    ap.add_argument("--model-dir", default=None,
                    help="raw 模式用的 tokenizer 来源（默认 Qwen/Qwen3-1.7B）")
    ap.add_argument("--stock", action="store_true",
                    help="裸跑口径：不带 think/repeat_penalty 覆盖，模拟 `ollama run` 默认行为"
                         "（GGUF 内嵌模板补丁的验收用）")
    a = ap.parse_args()

    tok = None
    if a.raw:
        from transformers import AutoTokenizer
        tok = AutoTokenizer.from_pretrained(a.model_dir or "Qwen/Qwen3-1.7B")
    db = exec_db.ExecDB(a.corpus_dir)
    corpus_map = db.corpus
    recs = [json.loads(l) for l in open(a.samples, encoding="utf-8") if l.strip()]
    n_ok = 0
    for r in recs:
        ddl = corpus_map[r["schema_id"]]["ddl"]
        messages = [
            {"role": "system", "content": prompt_mod.build_system_prompt(ddl)},
            {"role": "user", "content": r["question"]},
        ]
        raw = chat(a.url, a.model, messages, raw=a.raw, tok=tok, stock=a.stock)
        sql = exec_db.extract_sql(raw)
        ordered = "order by" in r["golden_sql"].lower()
        g, _ = db.run(r["schema_id"], r["golden_sql"], timeout_s=30.0)
        p, err = db.run(r["schema_id"], sql)
        ok = p is not None and g is not None and db.ex_equal(p, g, ordered)
        n_ok += ok
        flag = "PASS" if ok else "FAIL"
        print(f"[{flag}] {r['id']} {r['question'][:24]}")
        print(f"   原始输出: {raw[:90]!r}")
        print(f"   提取 SQL: {sql[:90]}{' …' if len(sql) > 90 else ''}"
              + (f"  ({err})" if err else ""))
    print(f"\n{n_ok}/{len(recs)} EX 通过（{a.url} · {a.model}）")
    sys.exit(0 if n_ok == len(recs) else 1)


if __name__ == "__main__":
    main()
