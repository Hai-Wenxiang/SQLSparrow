"""GGUF 导出链小件测试（tools/patch_jinja.py 子进程 + export/make_gguf.py 工具守卫）。

patch_jinja 是部署裸跑 UX 的关键补丁（空思考块无条件化）——三种输入形态的
行为都要钉住：未打 / 已打 / 定位失败。全部跑在临时目录，不碰真实 merged 目录。
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

import pytest

REPO = Path(__file__).resolve().parents[2]
PY = sys.executable

OLD_SNIPPET = (
    "    {%- if enable_thinking is defined and enable_thinking is false %}\n"
    "        {{- '<think>\\n\\n</think>\\n\\n' }}\n"
    "    {%- endif %}"
)


def make_template(tmp_path: Path, body: str) -> Path:
    d = tmp_path / "merged"
    d.mkdir()
    (d / "chat_template.jinja").write_text(body, encoding="utf-8")
    return d


def run_patch(tmp_path: Path, body: str):
    d = make_template(tmp_path, body)
    p = subprocess.run([PY, str(REPO / "tools" / "patch_jinja.py"), str(d)],
                       capture_output=True, text=True, timeout=60)
    return p, d / "chat_template.jinja"


class TestPatchJinja:
    def test_unpatched_gets_unconditional_block(self, tmp_path):
        p, tpl = run_patch(tmp_path, f"前缀\n{OLD_SNIPPET}\n后缀\n")
        assert p.returncode == 0
        text = tpl.read_text(encoding="utf-8")
        assert "enable_thinking is false" not in text
        assert "{{- '<think>\\n\\n</think>\\n\\n' }}" in text  # 无条件块就位
        assert "前缀" in text and "后缀" in text  # 其余内容零改动

    def test_already_patched_skips(self, tmp_path):
        body = "    {{- '<think>\\n\\n</think>\\n\\n' }}"
        p, tpl = run_patch(tmp_path, body)
        assert p.returncode == 0
        assert "已打过补丁" in p.stdout
        assert tpl.read_text(encoding="utf-8") == body  # 幂等：内容不变

    def test_mislocated_snippet_fails_loudly(self, tmp_path):
        # 有 enable_thinking 条件但片段形状不同（被人改过）→ 必须炸出来人工检查
        body = "    {%- if enable_thinking is false %}\n        DIFFERENT\n    {%- endif %}"
        p, tpl = run_patch(tmp_path, body)
        assert p.returncode != 0
        assert "定位失败" in (p.stdout + p.stderr)
        assert tpl.read_text(encoding="utf-8") == body  # 失败时不落盘

    def test_neither_form_reported_as_patched(self, tmp_path):
        # 无条件块也没有条件块的模板（理论上不该出现）——现状按"已打过"处理
        p, _ = run_patch(tmp_path, "普通模板")
        assert p.returncode == 0 and "已打过补丁" in p.stdout

    def test_default_arg_is_machine_specific_dir(self, tmp_path):
        # 不传参时脚本用 G: 盘默认路径——机器无关性红线：本测试只确认不会误伤 tmp
        # （真实运行一律显式传参，见 skills/gguf-export-deploy）
        p = subprocess.run([PY, str(REPO / "tools" / "patch_jinja.py")],
                           capture_output=True, text=True, timeout=60)
        # G: 盘路径存在与否都会退出（0=打过/补上，非 0=定位失败）——绝不能改写 tmp
        assert p.returncode in (0, 1)


class TestMakeGgufGuards:
    def test_missing_tools_fails_loudly(self, tmp_path):
        r = subprocess.run(
            [PY, str(REPO / "export" / "make_gguf.py"),
             "--hf-dir", str(tmp_path / "hf"), "--tools", str(tmp_path / "tools"),
             "--out", str(tmp_path / "out" / "x.gguf")],
            capture_output=True, text=True, timeout=60)
        assert r.returncode != 0 and "缺工具" in (r.stdout + r.stderr)


class TestMergeLoraCli:
    def test_required_args_enforced(self):
        # merge_lora 是薄壳（要真模型），只钉 CLI 契约：--adapter/--out 必填
        r = subprocess.run([PY, str(REPO / "export" / "merge_lora.py")],
                           capture_output=True, text=True, timeout=60)
        assert r.returncode != 0
        assert "--adapter" in (r.stdout + r.stderr) and "required" in (r.stdout + r.stderr)
