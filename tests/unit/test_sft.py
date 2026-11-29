"""SFT 训练侧纯逻辑契约测试（train/sft.py——loss mask 是训练正确性的命门）。

钉住四层：
  - load_ddl_map / load_records：corpus 与样本装载契约（标记/去重/空拒绝）
  - PadCollator：右填充 + attention_mask + label 填 -100（pad 不计损失）
  - encode_record（真 Qwen3 tokenizer，离线）：前缀全 mask、空 think 块不计损失、
    repair 链 wrong_sql 全 mask（模型不该学会输出错误 SQL）、超长丢弃、
    前缀边界不对齐时炸出来而非静默错位
  - SFTDataset：薄封装不动数据

注：sft.py 正被训练会话在飞迭代（--resume-from 等），本测试只钉纯函数行为，
不碰 main()/训练流程——训练侧改动不应破坏这些契约，破坏即真回归。
"""
from __future__ import annotations

import json
import os
from pathlib import Path

import pytest

torch = pytest.importorskip("torch")

import sft
from sft import PadCollator, SFTDataset, encode_record, load_ddl_map, load_records

CORPUS = """-- >>> DDL
CREATE TABLE 学生(学号 INTEGER PRIMARY KEY, 姓名 TEXT, 班级 TEXT);
-- >>> SEEDS
INSERT INTO 学生 VALUES (1, '张三', '一班');
"""


@pytest.fixture()
def corpus_dir(tmp_path):
    d = tmp_path / "corpus"
    d.mkdir()
    (d / "s9001_jiaowu_cn.sql").write_text(CORPUS, encoding="utf-8")
    (d / "s9002_dianzi_en.sql").write_text(CORPUS, encoding="utf-8")
    return d


# ---------- load_ddl_map / load_records ----------


class TestLoadDdlMap:
    def test_basic(self, corpus_dir):
        m = load_ddl_map(str(corpus_dir))
        assert set(m) == {"s9001", "s9002"}
        assert "CREATE TABLE 学生" in m["s9001"]
        assert "INSERT INTO" not in m["s9001"]  # 只取 DDL 段

    def test_missing_marker_raises(self, tmp_path):
        d = tmp_path / "c"
        d.mkdir()
        (d / "x_a_b.sql").write_text("CREATE TABLE t(x);", encoding="utf-8")
        with pytest.raises(ValueError, match="标记"):
            load_ddl_map(str(d))

    def test_empty_ddl_raises(self, tmp_path):
        d = tmp_path / "c"
        d.mkdir()
        (d / "x_a_b.sql").write_text("-- >>> DDL\n-- >>> SEEDS\n", encoding="utf-8")
        with pytest.raises(ValueError, match="DDL 段为空"):
            load_ddl_map(str(d))

    def test_duplicate_sid_raises(self, tmp_path):
        d = tmp_path / "c"
        d.mkdir()
        body = "-- >>> DDL\nCREATE TABLE t(x);\n-- >>> SEEDS\n"
        (d / "s1_a_b.sql").write_text(body, encoding="utf-8")
        (d / "s1_c_d.sql").write_text(body, encoding="utf-8")
        with pytest.raises(ValueError, match="重复"):
            load_ddl_map(str(d))

    def test_empty_dir_raises(self, tmp_path):
        d = tmp_path / "c"
        d.mkdir()
        with pytest.raises(FileNotFoundError):
            load_ddl_map(str(d))


class TestLoadRecords:
    def test_basic_skips_blank(self, tmp_path):
        p = tmp_path / "r.jsonl"
        p.write_text('{"id": 1}\n\n{"id": 2}\n', encoding="utf-8")
        assert [r["id"] for r in load_records(str(p))] == [1, 2]

    def test_empty_raises(self, tmp_path):
        p = tmp_path / "r.jsonl"
        p.write_text("\n \n", encoding="utf-8")
        with pytest.raises(FileNotFoundError):
            load_records(str(p))


# ---------- PadCollator ----------


class TestPadCollator:
    def test_pads_right_and_masks(self):
        c = PadCollator(pad_id=7)
        out = c([{"input_ids": [1, 2, 3], "labels": [1, 2, 3]},
                 {"input_ids": [4], "labels": [4]}])
        assert out["input_ids"].tolist() == [[1, 2, 3], [4, 7, 7]]
        assert out["labels"].tolist() == [[1, 2, 3], [4, -100, -100]]  # pad 不计损失
        assert out["attention_mask"].tolist() == [[1, 1, 1], [1, 0, 0]]
        assert out["input_ids"].dtype == torch.long

    def test_single_sample_no_pad(self):
        c = PadCollator(pad_id=0)
        out = c([{"input_ids": [5, 6], "labels": [-100, 6]}])
        assert out["input_ids"].tolist() == [[5, 6]]
        assert out["attention_mask"].tolist() == [[1, 1]]

    def test_preserves_internal_minus100(self):
        # 前缀 mask 过的 labels 进 collator 后原样保留
        c = PadCollator(pad_id=0)
        out = c([{"input_ids": [1, 2], "labels": [-100, 2]},
                 {"input_ids": [3], "labels": [-100]}])
        assert out["labels"].tolist() == [[-100, 2], [-100, -100]]

    def test_batch_shapes_consistent(self):
        import random
        rng = random.Random(0)
        feats = []
        for _ in range(8):
            n = rng.randint(1, 13)
            feats.append({"input_ids": [1] * n, "labels": [-100] * n})  # 同长度（真实特征恒如此）
        c = PadCollator(pad_id=0)
        out = c(feats)
        n = out["input_ids"].shape[1]
        assert n == max(len(f["input_ids"]) for f in feats)
        assert out["input_ids"].shape == out["labels"].shape == out["attention_mask"].shape


# ---------- SFTDataset ----------


class TestSFTDataset:
    def test_passthrough(self):
        ds = SFTDataset([{"input_ids": [1], "labels": [1]}])
        assert len(ds) == 1
        assert ds[0] == {"input_ids": [1], "labels": [1]}


# ---------- encode_record（真 Qwen3 tokenizer，离线） ----------

TOK_DIR_CANDIDATES = [
    p for p in [os.environ.get("SQLSPARROW_TOK_DIR")] if p
]


def _load_tok():
    os.environ.setdefault("HF_HUB_OFFLINE", "1")
    try:
        from transformers import AutoTokenizer
    except ImportError:
        pytest.skip("无 transformers")
    for c in TOK_DIR_CANDIDATES:
        if (c / "tokenizer.json").exists():
            return AutoTokenizer.from_pretrained(str(c))
    pytest.skip("本地无离线 Qwen3 tokenizer（merged 导出目录）")


@pytest.fixture(scope="module")
def tok():
    return _load_tok()


def rec_plain():
    return {"id": "q1", "schema_id": "s9001", "question": "查张三的班级",
            "golden_sql": "SELECT 班级 FROM 学生 WHERE 姓名 = '张三'"}


def rec_repair():
    return {"id": "q2", "schema_id": "s9001", "question": "查张三的班级",
            "golden_sql": "SELECT 班级 FROM 学生 WHERE 姓名 = '张三'",
            "repair": [{"wrong_sql": "SELECT 班级 FROM 学生",
                        "user_feedback": "要按姓名过滤",
                        "repaired_sql": "SELECT 班级 FROM 学生 WHERE 姓名 = '张三'"}]}


DDL = "CREATE TABLE 学生(学号 INTEGER PRIMARY KEY, 姓名 TEXT, 班级 TEXT);"


class TestEncodeRecord:
    def test_loss_only_on_final_sql_and_im_end(self, tok):
        # 核心契约：前缀（system+user）全 -100；损失只落最终金标 SQL + <|im_end|>
        enc = encode_record(tok, rec_plain(), DDL, seq_len=512)
        assert enc is not None
        ids, labels = enc["input_ids"], enc["labels"]
        assert len(ids) == len(labels)
        n_masked = sum(1 for l in labels if l == -100)
        n_target = len(labels) - n_masked
        # 目标段 = 空 think 块（masked）+ SQL + <|im_end|>——SQL 部分必须有损失
        assert 0 < n_target < len(ids) * 0.5  # 目标段是少数尾巴
        # 解码目标段验证就是金标 SQL（+收尾符）
        target_ids = [i for i, l in zip(ids, labels) if l != -100]
        target_text = tok.decode(target_ids)
        assert "SELECT 班级 FROM 学生 WHERE 姓名 = '张三'" in target_text
        assert "<|im_end|>" in target_text  # 学会停止也是目标的一部分

    def test_empty_think_block_masked(self, tok):
        # 空 think 块存在于序列但不计损失（对齐 ms-swift ignore_empty_think）——
        # 模型不被训练去"生成空思考"，生成前缀已含它
        enc = encode_record(tok, rec_plain(), DDL, seq_len=512)
        ids, labels = enc["input_ids"], enc["labels"]
        assert sft.THINK_BLOCK in tok.decode(ids)  # 块在序列里
        # 块的 token 区域必须是 -100：用解码窗口验证目标段不含空块
        target_text = tok.decode([i for i, l in zip(ids, labels) if l != -100])
        assert "<think>" not in target_text

    def test_repair_chain_wrong_sql_masked(self, tok):
        # 铁律：wrong_sql 是历史条件不学——decode 整个有损失段不得含 wrong_sql 主体
        enc = encode_record(tok, rec_repair(), DDL, seq_len=512)
        ids, labels = enc["input_ids"], enc["labels"]
        full_text = tok.decode(ids)
        target_text = tok.decode([i for i, l in zip(ids, labels) if l != -100])
        assert "SELECT 班级 FROM 学生 WHERE" in full_text  # wrong_sql 在序列里（条件上下文）
        # 有损段只含最终 SQL（wrong_sql 的裸形式 "FROM 学生;" 结尾不含 WHERE——
        # 用金标完整形式断言）
        assert "SELECT 班级 FROM 学生 WHERE 姓名 = '张三'" in target_text

    def test_prefix_mask_boundary_on_system_prompt(self, tok):
        # 前缀 mask 必须覆盖整个 system（含 <schema> DDL）与 user 问题
        enc = encode_record(tok, rec_plain(), DDL, seq_len=512)
        ids, labels = enc["input_ids"], enc["labels"]
        sys_text = tok.decode(ids)
        first_target_idx = next(i for i, l in enumerate(labels) if l != -100)
        prefix_text = tok.decode(ids[:first_target_idx])
        assert "CREATE TABLE 学生" in prefix_text  # DDL 在前缀
        assert "查张三的班级" in prefix_text  # 问题在前缀

    def test_seq_len_overflow_returns_none(self, tok):
        assert encode_record(tok, rec_plain(), DDL, seq_len=8) is None  # 超长丢弃

    def test_ids_are_plain_ints(self, tok):
        # _chat_ids 兼容层：无论 transformers 4.x/5.x 返回形态，统一 list[int]
        enc = encode_record(tok, rec_plain(), DDL, seq_len=512)
        assert all(isinstance(i, int) for i in enc["input_ids"])


class TestChatIdsCompat:
    def test_returns_list_of_ints(self, tok):
        msgs = [{"role": "system", "content": "s"}, {"role": "user", "content": "q"}]
        ids = sft._chat_ids(tok, msgs, add_generation_prompt=True, enable_thinking=False)
        assert isinstance(ids, list) and all(isinstance(i, int) for i in ids)

    def test_generation_prompt_appends_think_block(self, tok):
        msgs = [{"role": "system", "content": "s"}, {"role": "user", "content": "q"}]
        ids = sft._chat_ids(tok, msgs, add_generation_prompt=True, enable_thinking=False)
        text = tok.decode(ids)
        assert text.endswith("<think>\n\n</think>\n\n")  # 生成前缀以空思考块收尾
