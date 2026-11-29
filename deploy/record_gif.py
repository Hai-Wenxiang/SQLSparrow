"""README 首屏 GIF 一键录制：驱动 Gradio demo 走「问 → 答 → 执行 → 结果」全程，逐帧合成 GIF。

录制的就是用户会看到的一切（demo 页面真实交互，mock 模式下执行结果也是真的），
非模拟截图拼贴。帧率/时长参数按 README 首屏 GIF 的习惯（~10 秒、小体积）预置。

依赖（仅录制机需要，demo 运行机不需要；装进当前 venv 即可）：
  pip install playwright pillow
  playwright install chromium

用法：
  1) 起 demo：  .venv/Scripts/python deploy/app.py --mode ollama --model sparrowsql
                （正式模型未就绪时 mock 模式也能录，执行面板同样出真数据）
  2) 录制：    .venv/Scripts/python deploy/record_gif.py --out docs/assets/demo.gif
  3) README 引用：![SQLSparrow demo](docs/assets/demo.gif)
"""
from __future__ import annotations

import argparse
import io
import time
from pathlib import Path

from PIL import Image

QUESTION = "卖得最贵的商品叫什么名字？"
VIEWPORT = {"width": 1280, "height": 840}
SCALE = 2          # device_scale_factor，2x 出图清晰
FRAME_MS = 350     # GIF 每帧时长


def main() -> None:
    ap = argparse.ArgumentParser(description="SQLSparrow demo GIF 录制")
    ap.add_argument("--url", default="http://127.0.0.1:7860")
    ap.add_argument("--out", default="docs/assets/demo.gif")
    ap.add_argument("--question", default=QUESTION)
    a = ap.parse_args()

    try:
        from playwright.sync_api import sync_playwright
    except ImportError:
        raise SystemExit("缺依赖：pip install playwright pillow && playwright install chromium")

    out = Path(a.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    frames: list[Image.Image] = []

    with sync_playwright() as p:
        browser = p.chromium.launch()
        page = browser.new_page(viewport=VIEWPORT, device_scale_factor=SCALE)
        page.goto(a.url, wait_until="networkidle")

        def snap(n: int = 1) -> None:
            for _ in range(n):
                frames.append(Image.open(io.BytesIO(page.screenshot())).convert("P", palette=Image.ADAPTIVE))
                time.sleep(FRAME_MS / 1000)

        # ① 首屏停稳（示例问题、schema 面板入镜）
        page.wait_for_selector("textarea")
        snap(6)
        # ② 打字机效果输入问题
        box = page.locator("textarea").last
        box.click()
        for ch in a.question:
            box.type(ch, delay=60)
            if len(frames) % 2 == 0:
                snap(1)
        snap(2)
        # ③ 发送并等模型回复 + 执行结果表
        page.get_by_role("button", name="发送").click()
        try:
            page.wait_for_selector("table", timeout=120_000)
            page.locator("table").first.scroll_into_view_if_needed()
            time.sleep(1.2)
        except Exception:
            print("⚠️ 未等到结果表（模型超时/连接失败），按已捕获帧继续")
        snap(14)
        browser.close()

    head, *tail = frames
    head.save(out, save_all=True, append_images=tail, duration=FRAME_MS, loop=0, optimize=True)
    print(f"✅ {len(frames)} 帧 → {out}（{out.stat().st_size / 1024:.0f} KiB）")


if __name__ == "__main__":
    main()
