"""GRPO 训练侧纯逻辑契约测试（train/grpo.py 的 build_dataset——题池进训练前的最后一道转换）。

钉住：
  - repair 链样本不进题池（v1 只训直答，多轮 rollout 留 v2）
  - 缺 schema 的样本跳过且计数
  - prompt 预渲染契约：字符串形态 + enable_thinking=False（空 think 块在生成前缀里，
    模型续写即 SQL——这是 11-15 实测"对话格式思考占满"事故的防线）
  - ordered 列自动判定（金标含 ORDER BY）
  - 空数据集炸出来而非静默空训

tokenizer 用本地离线 Qwen3（与 test_sft 同源）；无则整组 skip。
"""
from __future__ import annotations

import argparse
import json
import os
from pathlib import Path

import pytest

import grpo
from grpo import build_dataset, parse_args as grpo_parse_args

CORPUS = """-- >>> DDL
CREATE TABLE 学生(学号 INTEGER PRIMARY KEY, 姓名 TEXT, 班级 TEXT);
-- >>> SEEDS
INSERT INTO 学生 VALUES (1, '张三', '一班');
"""


def _load_tok():
    os.environ.setdefault("HF_HUB_OFFLINE", "1")
    try:
        from transformers import AutoTokenizer
    except ImportError:
        pytest.skip("无 transformers")
    env_dir = os.environ.get("SQLSPARROW_TOK_DIR")
    if env_dir and (Path(env_dir) / "tokenizer.json").exists():
        return AutoTokenizer.from_pretrained(env_dir)
    pytest.skip("本地无离线 Qwen3 tokenizer")


@pytest.fixture(scope="module")
def tok():
    return _load_tok()


@pytest.fixture()
def env(tmp_path):
    """假 corpus + data 文件，返回 (args Namespace, data_path, corpus_dir)。"""
    corpus = tmp_path / "corpus"
    corpus.mkdir()
    (corpus / "s9001_jiaowu_cn.sql").write_text(CORPUS, encoding="utf-8")
    data = tmp_path / "pool.jsonl"
    return corpus, data


def mk_args(corpus, data, **kw):
    base = dict(model="x", adapter=None, data=str(data), corpus_dir=str(corpus),
                out="x", max_steps=-1, num_generations=8, batch_size=8, grad_accum=1,
                save_steps=500, max_completion_length=192, lr=1e-6, timeout=5.0,
                report_to="none", max_hours=0, resume=False, seed=42)
    base.update(kw)
    return argparse.Namespace(**base)


def rec(i, sid="s9001", repair=None, golden=None):
    return {"id": f"q{i:03d}", "schema_id": sid, "difficulty": 3, "naming": "cn",
            "question": f"查学生{i}的班级",
            "golden_sql": golden or f"SELECT 班级 FROM 学生 WHERE 学号 = {i}",
            **({"repair": repair} if repair else {})}


def write(data: Path, records):
    data.write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in records) + "\n",
                    encoding="utf-8")


class TestBuildDataset:
    def test_repair_records_excluded(self, env, tok, capsys):
        corpus, data = env
        write(data, [rec(1), rec(2, repair=[{"wrong_sql": "SELECT 1", "user_feedback": "错",
                                             "repaired_sql": "SELECT 2"}])])
        ds = build_dataset(mk_args(corpus, data), tok)
        assert len(ds) == 1  # 只剩直答样本
        assert "跳过 1 条" in capsys.readouterr().out

    def test_missing_schema_skipped(self, env, tok, capsys):
        corpus, data = env
        write(data, [rec(1), rec(2, sid="s9999")])
        ds = build_dataset(mk_args(corpus, data), tok)
        assert len(ds) == 1
        assert "跳过 1 条" in capsys.readouterr().out

    def test_blank_lines_skipped(self, env, tok):
        corpus, data = env
        data.write_text("\n\n" + json.dumps(rec(1), ensure_ascii=False) + "\n  \n",
                        encoding="utf-8")
        assert len(build_dataset(mk_args(corpus, data), tok)) == 1

    def test_prompt_prerendered_with_empty_think(self, env, tok):
        # 核心契约：prompt 是预渲染字符串，以空 think 块收尾（TRL 对话格式会让
        # Qwen3 默认开思考 → max_completion_length 被思考占满 → 奖励全零）
        corpus, data = env
        write(data, [rec(1)])
        ds = build_dataset(mk_args(corpus, data), tok)
        p = ds[0]["prompt"]
        assert isinstance(p, str)
        assert p.endswith("<think>\n\n</think>\n\n")
        assert "<|im_start|>system" in p and "<schema>" in p  # system 带本库 DDL
        assert "查学生1的班级" in p

    def test_prompt_matches_sft_training_rendering(self, env, tok):
        # 与 SFT 训练同一渲染口径（prompt.py 唯一权威）——训练-强化两阶段分布一致
        import prompt as prompt_mod
        corpus, data = env
        write(data, [rec(1)])
        ds = build_dataset(mk_args(corpus, data), tok)
        # DDL 切分口径对齐 build_dataset（带 -- 前缀的完整标记）
        ddl = CORPUS.split("-- >>> DDL", 1)[1].split("-- >>> SEEDS", 1)[0].strip()
        msgs = [{"role": "system", "content": prompt_mod.build_system_prompt(ddl)},
                {"role": "user", "content": "查学生1的班级"}]
        expected = tok.apply_chat_template(msgs, tokenize=False,
                                           add_generation_prompt=True, enable_thinking=False)
        assert ds[0]["prompt"] == expected

    def test_reward_columns_present(self, env, tok):
        corpus, data = env
        write(data, [rec(1)])
        row = build_dataset(mk_args(corpus, data), tok)[0]
        assert {"prompt", "golden_sql", "schema_id", "ordered"} <= set(row)
        assert row["golden_sql"].startswith("SELECT 班级")
        assert row["schema_id"] == "s9001"

    def test_ordered_auto_detection(self, env, tok):
        corpus, data = env
        write(data, [
            rec(1, golden="SELECT 姓名 FROM 学生 ORDER BY 学号"),
            rec(2, golden="SELECT 姓名 FROM 学生"),
            rec(3, golden="select 姓名 from 学生 order by 学号 desc"),  # 大小写不敏感
        ])
        ds = build_dataset(mk_args(corpus, data), tok)
        assert [row["ordered"] for row in ds] == [True, False, True]

    def test_empty_dataset_raises(self, env, tok):
        corpus, data = env
        write(data, [rec(1, repair=[{"wrong_sql": "x", "user_feedback": "错",
                                     "repaired_sql": "y"}])])  # 全被过滤
        with pytest.raises(SystemExit, match="数据集为空"):
            build_dataset(mk_args(corpus, data), tok)


class TestGrpoParseArgs:
    def test_defaults(self, monkeypatch):
        monkeypatch.setattr("sys.argv", ["grpo.py", "--data", "d", "--corpus-dir", "c",
                                         "--out", "o"])
        a = grpo_parse_args()
        assert a.model == "Qwen/Qwen3-1.7B"
        assert a.num_generations == 8 and a.max_completion_length == 192
        assert a.lr == 1e-6 and a.timeout == 5.0
        assert a.max_steps == -1 and a.max_hours == 0
        assert a.resume is False and a.seed == 42

    def test_required_args(self, monkeypatch):
        monkeypatch.setattr("sys.argv", ["grpo.py"])
        with pytest.raises(SystemExit):
            grpo_parse_args()
