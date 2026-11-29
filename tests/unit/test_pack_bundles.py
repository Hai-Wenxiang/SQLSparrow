"""任务打包契约测试（tools/pack_bundles.py）。

里程碑铁律的打包侧防线：
  - _canonical_val：git 追踪的规范化考卷优先（现役 val240clean=240 题；val238 因泄漏
    已于 2026-11-20 退役，见 _canonical_val docstring），data/out/val240clean.jsonl
    只做 240 校验的兜底（工厂曾三次冲掉考卷——这里就是防第四次冲进任务包）
  - M1 快照包：MANIFEST 冻结 counts+sha256，data/val.jsonl 恒用规范化考卷
  - 依赖 checkpoint 的任务禁止预打包（达标后由训练机器现做）
  - T-ANAL-SCALING-CHART 的数据点 = M1 历史锚点（真实仓库内容钉死，val238 口径存证）
"""
from __future__ import annotations

import hashlib
import tarfile

import pytest

import pack_bundles
from pack_bundles import _canonical_val, _put, _sha256, pack


# ---------- 基础件 ----------


class TestSha256AndPut:
    def test_sha256_known_value(self, tmp_path):
        p = tmp_path / "f.txt"
        p.write_bytes(b"hello")
        assert _sha256(p) == hashlib.sha256(b"hello").hexdigest()

    def test_put_creates_parents(self, tmp_path):
        src = tmp_path / "src.txt"
        src.write_text("x", encoding="utf-8")
        dest = tmp_path / "a" / "b" / "c" / "dest.txt"
        _put(tmp_path, src, "a/b/c/dest.txt")
        assert dest.read_text(encoding="utf-8") == "x"


# ---------- _canonical_val：考卷权威 ----------


class TestCanonicalVal:
    def test_canonical_wins_over_fallback(self, tmp_path, monkeypatch):
        monkeypatch.setattr(pack_bundles, "REPO_ROOT", tmp_path)
        canon = tmp_path / "eval" / "bench"
        canon.mkdir(parents=True)
        (canon / "val240clean_canonical.jsonl").write_text("CANONICAL\n", encoding="utf-8")
        out = tmp_path / "data" / "out"
        out.mkdir(parents=True)
        (out / "val240clean.jsonl").write_text("STALE\n", encoding="utf-8")
        assert _canonical_val().read_text(encoding="utf-8") == "CANONICAL\n"

    def test_fallback_with_240_lines(self, tmp_path, monkeypatch):
        monkeypatch.setattr(pack_bundles, "REPO_ROOT", tmp_path)
        out = tmp_path / "data" / "out"
        out.mkdir(parents=True)
        (out / "val240clean.jsonl").write_text("v\n" * 240, encoding="utf-8")
        assert _canonical_val() == out / "val240clean.jsonl"

    def test_fallback_wrong_count_asserts(self, tmp_path, monkeypatch):
        # 防冲卷兜底：没有规范化副本且行数 ≠ 240 → 禁止打包
        monkeypatch.setattr(pack_bundles, "REPO_ROOT", tmp_path)
        out = tmp_path / "data" / "out"
        out.mkdir(parents=True)
        (out / "val240clean.jsonl").write_text("v\n" * 239, encoding="utf-8")
        with pytest.raises(AssertionError, match="禁止打包"):
            _canonical_val()

    def test_real_repo_has_canonical_copy(self):
        # 真仓库现状：现役规范化副本必须存在（防冲卷三修复的落地件；换卷后随 b555f52 切换）
        canon = pack_bundles.REPO_ROOT / "eval" / "bench" / "val240clean_canonical.jsonl"
        assert canon.exists()
        n = sum(1 for _ in open(canon, encoding="utf-8"))
        assert n == 240, f"现役规范化考卷被改动了：{n} 条 ≠ 240"

    def test_retired_val238_canonical_intact(self):
        # 退役卷的规范化副本 = 历史存证（val238 时代 6 个 adapter 的评测依据），只防漂改、不参与打包
        canon = pack_bundles.REPO_ROOT / "eval" / "bench" / "val238_canonical.jsonl"
        assert canon.exists()
        n = sum(1 for _ in open(canon, encoding="utf-8"))
        assert n == 238, f"历史存证考卷被改动了：{n} 条 ≠ 238"


# ---------- M1 快照包（假仓库端到端） ----------


BUNDLE_FILES = ["README_RUN_M1.md", "run_m1.sh", "run_m1_win.py", "gen_render.py"]


@pytest.fixture()
def fake_repo(tmp_path, monkeypatch):
    """迷你仓库树：M1 打包所需的全部输入（占位内容即可，结构对齐真仓库）。"""
    repo = tmp_path / "repo"
    tb = repo / "tools" / "task_bundles"
    tb.mkdir(parents=True)
    for name in BUNDLE_FILES:
        (tb / name).write_text(f"# {name}\n", encoding="utf-8")
    (repo / "requirements.lock.txt").write_text("torch==x\n", encoding="utf-8")
    (repo / "train").mkdir()
    (repo / "train" / "sft.py").write_text("# sft\n", encoding="utf-8")
    (repo / "eval").mkdir()
    for f in ("runner.py", "exec_db.py"):
        (repo / "eval" / f).write_text(f"# {f}\n", encoding="utf-8")
    fac = repo / "data" / "factory"
    fac.mkdir(parents=True)
    for f in ("prompt.py", "ex_eval.py"):
        (fac / f).write_text(f"# {f}\n", encoding="utf-8")
    out = repo / "data" / "out"
    out.mkdir(parents=True)
    (out / "train.jsonl").write_text('{"id": 1}\n{"id": 2}\n{"id": 3}\n', encoding="utf-8")
    # 两份考卷内容不同：规范化副本必须胜出
    (out / "val240clean.jsonl").write_text("STALE\n", encoding="utf-8")
    canon = repo / "eval" / "bench"
    canon.mkdir(parents=True)
    (canon / "val240clean_canonical.jsonl").write_text('{"id": "v1"}\n{"id": "v2"}\n', encoding="utf-8")
    corpus = repo / "data" / "schemas" / "corpus"
    corpus.mkdir(parents=True)
    (corpus / "s9001_a_b.sql").write_text("-- >>> DDL\n-- >>> SEEDS\n", encoding="utf-8")
    (corpus / "s9002_c_d.sql").write_text("-- >>> DDL\n-- >>> SEEDS\n", encoding="utf-8")
    monkeypatch.setattr(pack_bundles, "REPO_ROOT", repo)
    return repo


def tar_names_and_data(tar_path):
    # pack 的 arcname="." 让成员名带 "./" 前缀——统一剥掉再比对
    with tarfile.open(tar_path) as tf:
        members = [m.name[2:] if m.name.startswith("./") else m.name for m in tf.getmembers()]
        data = {(m.name[2:] if m.name.startswith("./") else m.name).replace("\\", "/"):
                tf.extractfile(m).read()
                for m in tf.getmembers() if m.isfile()}
    return set(members), data


class TestPackM1:
    def test_bundle_layout(self, fake_repo, tmp_path):
        out = pack("T-M1-SFT-PLAIN", tmp_path)
        assert out.exists() and out.name == "T-M1-SFT-PLAIN.tar.gz"
        names, data = tar_names_and_data(out)
        for expected in ("MANIFEST.txt", "README_RUN.md", "run_m1.sh",
                         "train/sft.py", "eval/runner.py", "eval/exec_db.py",
                         "data/factory/prompt.py", "data/factory/ex_eval.py",
                         "data/train.jsonl", "data/val.jsonl",
                         "corpus/s9001_a_b.sql", "corpus/s9002_c_d.sql"):
            assert expected in names, expected

    def test_val_is_canonical_copy(self, fake_repo, tmp_path):
        # 冲卷防线：包内考卷 = 规范化副本，绝不是 data/out 的兜底考卷
        # （与源文件逐字节比对，不假设换行风格）
        canon = fake_repo / "eval" / "bench" / "val240clean_canonical.jsonl"
        out = pack("T-M1-SFT-PLAIN", tmp_path)
        _, data = tar_names_and_data(out)
        assert data["data/val.jsonl"] == canon.read_bytes()
        assert data["data/val.jsonl"] != (fake_repo / "data" / "out" / "val240clean.jsonl").read_bytes()

    def test_manifest_freezes_counts_and_hashes(self, fake_repo, tmp_path):
        out = pack("T-M1-SFT-PLAIN", tmp_path)
        _, data = tar_names_and_data(out)
        manifest = data["MANIFEST.txt"].decode("utf-8")
        train_sha = _sha256(fake_repo / "data" / "out" / "train.jsonl")
        assert f"train_count: 3" in manifest
        assert f"schema_count: 2" in manifest
        assert f"train_sha256: {train_sha}" in manifest
        canon_sha = _sha256(fake_repo / "eval" / "bench" / "val240clean_canonical.jsonl")
        assert f"val_sha256: {canon_sha}" in manifest
        assert "唯一训练事实源" in manifest

    def test_snapshot_frozen_at_pack_time_not_repo_change(self, fake_repo, tmp_path):
        # 打包后改仓库源文件，包内容不变（快照语义）
        train = fake_repo / "data" / "out" / "train.jsonl"
        out = pack("T-M1-SFT-PLAIN", tmp_path)
        _, before = tar_names_and_data(out)
        frozen = train.read_bytes()
        assert frozen  # 夹具确实有内容
        train.write_text("CHANGED\n", encoding="utf-8")
        out2 = pack("T-M1-SFT-PLAIN", tmp_path / "w2")
        _, after = tar_names_and_data(out2)
        assert before["data/train.jsonl"] == frozen  # 包内 = 打包时刻的字节
        assert after["data/train.jsonl"] != frozen   # 第二次打包冻结的是新内容


# ---------- 打包调度：禁止预打包的路径 ----------


class TestPackDispatch:
    def test_unknown_tid(self, tmp_path):
        with pytest.raises(SystemExit, match="没有打包实现"):
            pack("T-DOES-NOT-EXIST", tmp_path)

    def test_grpo_completed_guard(self, tmp_path):
        # T-M1-GRPO 已收官：打包入口改为收官守卫（GRPO 新任务走 T-GRPO-V2）
        with pytest.raises(SystemExit, match="已完成收官"):
            pack("T-M1-GRPO", tmp_path)

    def test_gguf_needs_adapter_live(self, tmp_path):
        with pytest.raises(SystemExit, match="现做"):
            pack("T-M1-GGUF", tmp_path)

    def test_prepm1check_local_only(self, tmp_path):
        with pytest.raises(SystemExit, match="无需任务包"):
            pack("T-PREP-M1CHECK", tmp_path)

    def test_continuation_segments_refuse_own_bundle(self, tmp_path):
        # 去拆段化（e6e68a1）：旧段名一律拒绝，包名走单一任务 T-M2-SFT / T-M3-SFT
        for tid in ("T-M2-SFT-P2", "T-M3-SFT-P6"):
            with pytest.raises(SystemExit, match="旧拆段命名"):
                pack(tid, tmp_path)

    def test_segment_heads_share_m1_bundle(self, fake_repo, tmp_path):
        # 首段 = 同一冻结快照铁律：去拆段化后单一任务 T-M2-SFT / T-M3-SFT 走 _m1_common
        for tid in ("T-M2-SFT", "T-M3-SFT"):
            out = pack(tid, tmp_path)
            names, _ = tar_names_and_data(out)
            assert "MANIFEST.txt" in names


class TestPackScalingChart:
    def test_data_points_pinned(self, tmp_path):
        # M1 历史锚点写死在打包器里——改数字必须过测试（防手滑改历史）
        out = pack("T-ANAL-SCALING-CHART", tmp_path)
        _, data = tar_names_and_data(out)
        import json
        pts = json.loads(data["data_points.json"].decode("utf-8"))
        assert pts["overall"] == [[1078, 63.3], [2147, 65.5], [7022, 73.5]]
        assert pts["pinyin"] == [[1078, 33.3], [2147, 59.6], [7022, 71.3]]
        assert pts["base_val238"] == 39.5
        assert pts["future"]["M2"] == [12000, None] and pts["future"]["M3"] == [30000, None]
