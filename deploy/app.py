"""SQLSparrow 演示界面（阶段 5 交付物之一）：聊天问 SQL + 执行结果实时展示。

模式：
  - mock：不调模型，返回固定示例 SQL 但在演示库上真实执行（UI/GIF 联调用，装好就能跑）
  - ollama：调 Ollama API（本地 127.0.0.1:11434 或部署服务器），模板语义见
    deploy/Modelfile.sparrowsql——system 里按题注入 <schema> 段，与训练口径一致

与 11-15 量化/部署排查结论对齐（详见 dashboard plan p5 notes）：
  - chat 路径必带 think:false（Ollama 0.40 忽略 Modelfile TEMPLATE、用 GGUF 内嵌模板，
    默认 think=true 时空 think 块不进前缀，微调模型出分布退化为思考模式）
  - repeat_penalty=1.0（SQL 有大量合法重复，Ollama 默认 1.1 会惩罚坏它）
  - 输出走 eval/exec_db.extract_sql（剥 think 块/围栏/解释文字）再展示与执行

用法：
  .venv/Scripts/python deploy/app.py            # 默认 mock 模式，http://127.0.0.1:7860
  .venv/Scripts/python deploy/app.py --mode ollama --model sparrowsql

README 首屏 GIF 录制：deploy/record_gif.py（一键脚本）。
"""
from __future__ import annotations

import argparse
import json
import sqlite3
import sys
import urllib.request
from pathlib import Path

import gradio as gr

REPO_ROOT = Path(__file__).resolve().parent.parent
CORPUS_DIR = REPO_ROOT / "data" / "schemas" / "corpus"
DEMO_SCHEMA = Path(__file__).resolve().parent / "demo_schema.sql"

# 复用训练/评测侧的权威口径：SYSTEM 模板（data/factory/prompt.py）+ SQL 提取（eval/exec_db.py）
sys.path.insert(0, str(REPO_ROOT / "eval"))
sys.path.insert(0, str(REPO_ROOT / "data" / "factory"))
import exec_db  # noqa: E402
import prompt as prompt_mod  # noqa: E402

MOCK_SQL = 'SELECT "商品名称", "售价" FROM "商品" ORDER BY "售价" DESC LIMIT 5;'

EXAMPLE_QUESTIONS = [
    "卖得最贵的商品叫什么名字？",
    "每类商品的平均售价是多少？",
    "各城市客户的下单总数量排行？",
    "库存不到 200 的商品有哪些？",
]


# ---------- schema 装载 ----------


def load_corpus_choices() -> list[str]:
    return [p.name for p in sorted(CORPUS_DIR.glob("*.sql"))] if CORPUS_DIR.exists() else []


def split_ddl(text: str) -> tuple[str, str]:
    """(DDL 段给 prompt, 全文给建库)——与 train/sft.py 同一约定。"""
    if "-- >>> DDL" in text and "-- >>> SEEDS" in text:
        ddl = text.split("-- >>> DDL", 1)[1].split("-- >>> SEEDS", 1)[0].strip()
        return ddl, text
    return text.strip(), text  # 手动粘贴的纯 DDL


def on_corpus_select(name: str) -> str:
    if not name:
        return ""
    return (CORPUS_DIR / name).read_text(encoding="utf-8")


def build_system(schema_text: str) -> tuple[str, str]:
    """→ (system 消息, 建库文本)。schema 为空时退化为无 schema 提问（演示容错）。"""
    if not schema_text.strip():
        return prompt_mod.build_system_prompt("（未提供）"), ""
    ddl, full = split_ddl(schema_text)
    return prompt_mod.build_system_prompt(ddl), full


# ---------- 模型调用 ----------


def call_ollama(base_url: str, model: str, messages: list[dict]) -> str:
    payload = json.dumps({
        "model": model, "messages": messages, "stream": False,
        # ⚠️ think=false 与 repeat_penalty=1.0 必带，理由见模块 docstring（11-15 实测事故）
        "think": False,
        "options": {"temperature": 0, "num_predict": 256, "repeat_penalty": 1.0},
    }).encode("utf-8")
    req = urllib.request.Request(
        f"{base_url.rstrip('/')}/api/chat", data=payload,
        headers={"Content-Type": "application/json"}, method="POST",
    )
    with urllib.request.urlopen(req, timeout=180) as resp:
        return json.loads(resp.read())["message"]["content"]


def call_mock(history: list[dict]) -> str:
    return MOCK_SQL  # 固定返回；在演示库上真实执行，GIF 可全程录真执行结果


# ---------- SQL 执行 ----------


def run_sql(schema_text: str, sql: str) -> tuple[list[list], str]:
    """在 schema 种子库上执行 → (rows, 错误说明)。仅 SELECT（只读连接）。"""
    if not sql.strip():
        return [], "（无 SQL）"
    if not schema_text.strip():
        return [], "（未提供 schema，无法执行）"
    _, full = split_ddl(schema_text)
    conn = sqlite3.connect(":memory:")
    try:
        conn.executescript(full)
        conn.execute("PRAGMA query_only = ON")
        cur = conn.execute(sql)
        cols = [d[0] for d in cur.description] if cur.description else []
        rows = [[str(v) for v in r] for r in cur.fetchmany(20)]
        return ([cols] + rows) if cols else rows, ""
    except sqlite3.Error as e:
        return [], f"执行失败：{e}"
    finally:
        conn.close()


# ---------- 聊天主逻辑 ----------


def chat(message: str, history: list[dict], mode: str, ollama_url: str, model: str,
         schema_text: str, do_exec: bool):
    """返回 (新 history, 执行结果 DataFrame, 执行信息)。"""
    if not message.strip():
        return history, [], "（未输入问题）"
    system_msg, full = build_system(schema_text)
    if mode == "ollama":
        api_messages = [{"role": "system", "content": system_msg}]
        api_messages += [{"role": h["role"], "content": h["content"]} for h in history
                         if h.get("role") in ("user", "assistant")]
        api_messages.append({"role": "user", "content": message})
        try:
            raw_reply = call_ollama(ollama_url, model, api_messages)
        except Exception as e:  # 连接失败别把整个 UI 拖崩
            raw_reply = f"⚠️ Ollama 调用失败：{e}"
        reply = exec_db.extract_sql(raw_reply) if "⚠️" not in raw_reply else raw_reply
    else:
        reply = call_mock(history)

    # 展示带围栏更好读；执行/对比用提取后的裸 SQL
    history = history + [
        {"role": "user", "content": message},
        {"role": "assistant", "content": f"```sql\n{reply}\n```"},
    ]
    rows, err = run_sql(schema_text, reply) if do_exec else ([], "（未勾选执行）")
    info = err or f"返回 {max(len(rows) - 1, 0)} 行（最多展示 20）"
    return history, rows, info


def build_ui(default_mode: str = "mock", default_model: str = "sparrowsql") -> gr.Blocks:
    demo_schema_text = DEMO_SCHEMA.read_text(encoding="utf-8")
    with gr.Blocks(title="SQLSparrow · 中文 Text-to-SQL") as demo:
        gr.Markdown(
            "## 🐦 SQLSparrow · 中文 Text-to-SQL 演示\n"
            "自然语言问 → SQL 答 → 种子库上直接执行看结果。"
            "默认载入演示库，也可从训练语料库下拉切换 schema。")
        with gr.Row():
            with gr.Column(scale=1):
                mode = gr.Radio(["mock", "ollama"], value=default_mode, label="模式",
                                info="mock=不调模型（SQL 为固定演示）；ollama=调真实模型")
                ollama_url = gr.Textbox(value="http://127.0.0.1:11434", label="Ollama 地址")
                model = gr.Textbox(value=default_model, label="Ollama 模型名")
                corpus = gr.Dropdown(choices=load_corpus_choices(), label="从语料库选 schema（可选）",
                                     info="真实工厂语料（en/pinyin/cn/mixed 四风格）")
                schema_box = gr.Textbox(lines=10, label="Schema（DDL+SEEDS，可手改）",
                                        value=demo_schema_text,
                                        placeholder="粘贴 schema 文本，或从上方下拉选择")
                corpus.change(on_corpus_select, corpus, schema_box)
                do_exec = gr.Checkbox(value=True, label="自动执行生成的 SQL（只读）")
            with gr.Column(scale=2):
                chatbot = gr.Chatbot(height=420, label="对话")  # gradio 6：messages 格式即默认
                msg = gr.Textbox(placeholder="例如：卖得最贵的商品叫什么名字？", label="你的问题")
                gr.Examples(examples=EXAMPLE_QUESTIONS, inputs=[msg], label="示例问题")
                with gr.Row():
                    send = gr.Button("发送", variant="primary")
                    clear = gr.Button("清空")
                result = gr.Dataframe(label="执行结果", interactive=False)
                info = gr.Markdown("—")
        send.click(chat, [msg, chatbot, mode, ollama_url, model, schema_box, do_exec],
                   [chatbot, result, info])
        msg.submit(chat, [msg, chatbot, mode, ollama_url, model, schema_box, do_exec],
                   [chatbot, result, info])
        clear.click(lambda: ([], [], "—"), None, [chatbot, result, info])
    return demo


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description="SQLSparrow 演示界面")
    ap.add_argument("--mode", choices=["mock", "ollama"], default="mock")
    ap.add_argument("--model", default="sparrowsql")
    ap.add_argument("--port", type=int, default=7860)
    a = ap.parse_args()
    build_ui(default_mode=a.mode, default_model=a.model).launch(server_name="127.0.0.1", server_port=a.port, inbrowser=True,
                      theme=gr.themes.Soft())  # gradio 6：theme 移到 launch()
