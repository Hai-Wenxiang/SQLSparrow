"""Ollama 部署端到端测试（GPU）——真实模型走完整链路：chat API → extract_sql →
建库执行 → EX 比对。

Ollama 不可达时整组 skip（CI/离线环境友好）。默认用 stock 口径（模拟 `ollama run`
裸跑，不带 think/repeat_penalty 覆盖）——这是用户真实体验的验收口径。
跑法：pytest tests/unit/test_ollama_e2e.py
"""
from __future__ import annotations

import json
import urllib.request
from pathlib import Path

import pytest

import exec_db
import prompt as prompt_mod
try:  # test_ollama_chat 属 dashboard/（整目录 gitignore）——fresh clone 跳过而非收集报错
    from test_ollama_chat import chat
except ModuleNotFoundError:
    pytest.skip("dashboard/ 为本地组件（gitignore），跳过部署端到端测试", allow_module_level=True)

REPO = Path(__file__).resolve().parents[2]
URL = "http://127.0.0.1:11434"
MODEL = "sparrowsql-v2"  # M1 主点 GGUF（已打空思考块模板补丁）
FIXTURES = REPO / "tests" / "fixtures"


def _ollama_alive() -> bool:
    try:
        with urllib.request.urlopen(f"{URL}/api/tags", timeout=3) as r:
            return r.status == 200
    except Exception:
        return False


def _model_present() -> bool:
    try:
        with urllib.request.urlopen(f"{URL}/api/tags", timeout=3) as r:
            tags = json.loads(r.read()).get("models", [])
            return any(m.get("name", "").startswith(MODEL) for m in tags)
    except Exception:
        return False


pytestmark = [
    pytest.mark.skipif(not _ollama_alive(), reason=f"Ollama 不可达（{URL}）"),
    pytest.mark.skipif(not _model_present(), reason=f"Ollama 无 {MODEL} 模型"),
]


@pytest.fixture(scope="module")
def db():
    return exec_db.ExecDB(str(FIXTURES / "smoke_corpus"), timeout_s=5.0)


def ex_check(db, record, raw_output) -> tuple[bool, str]:
    sql = exec_db.extract_sql(raw_output)
    ordered = "order by" in record["golden_sql"].lower()
    golden_rows, _ = db.run(record["schema_id"], record["golden_sql"], timeout_s=30.0)
    pred_rows, err = db.run(record["schema_id"], sql)
    if pred_rows is None or golden_rows is None:
        return False, err or "金标执行失败"
    return db.ex_equal(pred_rows, golden_rows, ordered), sql


class TestChatApiContract:
    def test_stock_chat_returns_executable_sql(self, db):
        # 裸跑口径：不带 think/repeat_penalty 覆盖 —— 模板补丁后的真实 UX
        recs = [json.loads(l) for l in
                (FIXTURES / "smoke_val.jsonl").read_text(encoding="utf-8").splitlines() if l.strip()]
        r = recs[0]
        ddl = db.corpus[r["schema_id"]]["ddl"]
        messages = [{"role": "system", "content": prompt_mod.build_system_prompt(ddl)},
                    {"role": "user", "content": r["question"]}]
        raw = chat(URL, MODEL, messages, stock=True)
        ok, sql = ex_check(db, r, raw)
        assert sql.strip(), f"空输出：{raw!r}"
        assert ok, f"EX 不一致：{sql[:120]}"

    def test_output_is_clean_sql_no_think_leak(self, db):
        # 部署验收红线：裸跑输出不得带 <think> 泄漏（模板补丁的核心验收点）
        recs = [json.loads(l) for l in
                (FIXTURES / "smoke_val.jsonl").read_text(encoding="utf-8").splitlines() if l.strip()]
        r = recs[1] if len(recs) > 1 else recs[0]
        ddl = db.corpus[r["schema_id"]]["ddl"]
        messages = [{"role": "system", "content": prompt_mod.build_system_prompt(ddl)},
                    {"role": "user", "content": r["question"]}]
        raw = chat(URL, MODEL, messages, stock=True)
        assert "<think>" not in raw[:60], f"思考标签泄漏（前 60 字符）：{raw[:60]!r}"

    def test_temperature_zero_deterministic(self, db):
        # 同题两次裸跑必须给出一致 SQL（temperature=0 的部署契约）
        recs = [json.loads(l) for l in
                (FIXTURES / "smoke_val.jsonl").read_text(encoding="utf-8").splitlines() if l.strip()]
        r = recs[0]
        ddl = db.corpus[r["schema_id"]]["ddl"]
        messages = [{"role": "system", "content": prompt_mod.build_system_prompt(ddl)},
                    {"role": "user", "content": r["question"]}]
        a = chat(URL, MODEL, messages, stock=True)
        b = chat(URL, MODEL, messages, stock=True)
        assert exec_db.extract_sql(a) == exec_db.extract_sql(b)


class TestSmokeValDeployment:
    def test_fixture_smoke_all_pass(self, db):
        # 部署冒烟验收口径：SFT 见过的 schema 应全对（deploy/test_ollama_chat.py 同款）
        recs = [json.loads(l) for l in
                (FIXTURES / "smoke_val.jsonl").read_text(encoding="utf-8").splitlines() if l.strip()]
        n_ok = 0
        for r in recs:
            ddl = db.corpus[r["schema_id"]]["ddl"]
            messages = [{"role": "system", "content": prompt_mod.build_system_prompt(ddl)},
                        {"role": "user", "content": r["question"]}]
            raw = chat(URL, MODEL, messages, stock=True)
            ok, _ = ex_check(db, r, raw)
            n_ok += ok
        assert n_ok == len(recs), f"冒烟 {n_ok}/{len(recs)}——部署链路有问题"
