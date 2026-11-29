"""tests/unit 共享夹具：仓库各代码目录挂进 sys.path（口径同 train/reward.py 自检）。

被测模块多用裸 import（exec_db → ex_eval 等），依赖使用方先加 path——
这里统一加齐，测试文件只管 import。
"""
from __future__ import annotations

import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
for _p in (REPO, REPO / "eval", REPO / "data" / "factory", REPO / "train",
           REPO / "tools", REPO / "dashboard", REPO / "export", REPO / "deploy"):
    if str(_p) not in sys.path:
        sys.path.insert(0, str(_p))
