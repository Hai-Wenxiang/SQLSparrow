"""真数据资产不变量测试（只读，全量，秒级）。

守护的是仓库里最值钱的静态资产——语料库与现役考卷：
  - corpus：全部可装载、schema_id 唯一、DDL 非空、每库可建可查（执行核心全链路）
  - 现役考卷 val240clean：sha256 与 MANIFEST 一致（冻结不被冲）、schema 范围正确、
    金标全部可执行/非空/双跑确定（EX 链路在真数据上的自洽）
  - train/val 工作集：schema_id 全部在 corpus 内、id 唯一
任何一条红 = 数据资产被意外改动，打包/训练前必须先查。
"""
from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

import pytest

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "eval"))
sys.path.insert(0, str(REPO / "data" / "factory"))

CORPUS_DIR = REPO / "data" / "schemas" / "corpus"
EXAM = REPO / "data" / "out" / "val240clean.jsonl"
MANIFEST = REPO / "data" / "out" / "val240clean.MANIFEST.txt"


@pytest.fixture(scope="module")
def corpus_map():
    import exec_db
    return exec_db.load_corpus_map(str(CORPUS_DIR))


@pytest.fixture(scope="module")
def db(corpus_map):
    import exec_db
    return exec_db.ExecDB(str(CORPUS_DIR), timeout_s=5.0)


def exam_records():
    if not EXAM.exists():
        pytest.skip("无现役考卷")
    return [json.loads(l) for l in EXAM.read_text(encoding="utf-8").splitlines() if l.strip()]


class TestCorpusIntegrity:
    def test_count_floor_500(self):
        # 守护意图：库池只增不减（掉了就是语料被动过）。v1.2 起 schema 按波增长
        # （2026-11-25 新领域第一波 540），等式钉改为下限钉；每波增长以门禁
        # 全量回归（validate_schemas --quarantine）+ 本套不变量为准。
        n = len(list(CORPUS_DIR.glob("*.sql")))
        assert n >= 500, f"corpus {n} 个 .sql < 500——语料意外丢失"

    def test_all_load_and_unique(self, corpus_map):
        assert len(corpus_map) >= 500  # 装载即校验（标记/重复/空 DDL 都在装载时炸）

    def test_every_schema_builds_and_has_tables(self, db, corpus_map):
        # 500 库全量建库 + 至少 3 表（多样性矩阵下限）
        thin = []
        for sid in corpus_map:
            rows, err = db.run(sid, "SELECT COUNT(*) FROM sqlite_master WHERE type='table'")
            assert err == "", f"{sid} 建库失败: {err}"
            if rows[0][0] < 3:
                thin.append((sid, rows[0][0]))
        assert not thin, f"低于 3 表下限的库：{thin[:10]}"

    def test_every_table_has_seeds(self, db, corpus_map):
        # 种子行数下限 5（工厂门禁一的口径在真数据上复核）
        empty = []
        for sid in corpus_map:
            rows, err = db.run(sid, "SELECT name FROM sqlite_master WHERE type='table'")
            for (t,) in rows:
                n, e2 = db.run(sid, f'SELECT COUNT(*) FROM "{t}"')
                if e2 or n[0][0] < 5:
                    empty.append((sid, t, n[0][0] if not e2 else e2))
        assert not empty, f"种子行数 <5 的表（前 10）：{empty[:10]}"


class TestExamFrozen:
    def test_sha256_matches_manifest(self):
        # 冻结铁律：考卷字节与 MANIFEST 逐位一致（d01165e 换卷时冻结的值）
        if not MANIFEST.exists():
            pytest.skip("无考卷 MANIFEST")
        manifest = MANIFEST.read_text(encoding="utf-8", errors="replace")
        expected = next(l.split("sha256:")[1].strip() for l in manifest.splitlines()
                        if l.startswith("sha256:"))
        actual = hashlib.sha256(EXAM.read_bytes()).hexdigest()
        assert actual == expected, "考卷 sha256 与 MANIFEST 不一致——考卷被改动（冲卷）或 MANIFEST 未同步"

    def test_line_count(self):
        assert len(exam_records()) == 240

    def test_schema_range(self):
        # 现役考卷库 = s0271~s0300（val_s0271-300_pool 分层抽样）
        sids = {r["schema_id"] for r in exam_records()}
        assert sids <= {f"s{i:04d}" for i in range(271, 301)}, sorted(sids)[:5]

    def test_ids_unique(self):
        ids = [r["id"] for r in exam_records()]
        assert len(ids) == len(set(ids))

    def test_golden_all_executable_nonempty_deterministic(self, db):
        # 考卷金标全量双跑：可执行、非空、两次结果一致（EX 判卷的先决条件）
        bad = []
        for r in exam_records():
            g1, e1 = db.run(r["schema_id"], r["golden_sql"], timeout_s=30.0)
            if e1 or not g1:
                bad.append((r["id"], e1 or "空结果"))
                continue
            g2, e2 = db.run(r["schema_id"], r["golden_sql"], timeout_s=30.0)
            ordered = "order by" in r["golden_sql"].lower()
            if e2 or not db.ex_equal(g1, g2, ordered):
                bad.append((r["id"], "双跑不一致"))
        assert not bad, f"考卷金标缺陷（前 10）：{bad[:10]}"

    def test_exam_schemas_exist_in_corpus(self, corpus_map):
        missing = {r["schema_id"] for r in exam_records()} - set(corpus_map)
        assert not missing, f"考卷引用了 corpus 没有的库：{sorted(missing)}"


class TestWorkingSet:
    """train/val 工作集只读复核（组装管线产物的基本卫生）。"""

    @staticmethod
    def _records(name):
        p = REPO / "data" / "out" / name
        if not p.exists():
            pytest.skip(f"无 {name}")
        return [json.loads(l) for l in p.read_text(encoding="utf-8").splitlines() if l.strip()]

    @pytest.mark.parametrize("fname", ["train.jsonl", "val.jsonl"])
    def test_schema_ids_in_corpus(self, fname, corpus_map):
        missing = {r["schema_id"] for r in self._records(fname)} - set(corpus_map)
        assert not missing, f"{fname} 引用缺失库：{sorted(missing)[:5]}"

    @pytest.mark.parametrize("fname", ["train.jsonl", "val.jsonl"])
    def test_ids_unique(self, fname):
        ids = [r["id"] for r in self._records(fname)]
        dups = len(ids) - len(set(ids))
        assert dups == 0, f"{fname} 有 {dups} 个重复 id"

    def test_train_val_disjoint_schemas(self):
        # 工作集切分铁律：train 与 val 的库不相交（schema 级留出）
        t = {r["schema_id"] for r in self._records("train.jsonl")}
        v = {r["schema_id"] for r in self._records("val.jsonl")}
        overlap = t & v
        assert not overlap, f"train/val 库重叠 {sorted(overlap)[:5]}——切分被破坏"


class TestRealChainEndToEnd:
    def test_runner_golden_backend_full_exam(self, tmp_path, monkeypatch):
        # 评测 runner 全链路跑真考卷：金标后端 EX 必须 100%（判卷链路自洽的终极验证）
        import argparse
        import runner
        out = tmp_path / "report.json"
        args = argparse.Namespace(
            samples=str(EXAM), corpus_dir=str(CORPUS_DIR), backend="golden",
            model="Qwen/Qwen3-1.7B", adapter=None, batch_size=16, max_new_tokens=8,
            timeout=30.0, limit=0, out=str(out))
        report = runner.evaluate(args)
        assert report["overall"]["ex"] == 1.0, \
            f"金标后端在真考卷上非 100%：{report['overall']}"
        assert report["overall"]["total"] == 240
        # 失败样例应为空
        assert report["failures"] == []

    @pytest.mark.parametrize("idx", [0, 60, 120, 180, 239])
    def test_render_real_records(self, idx, corpus_map):
        # 真记录 × 真 DDL 走权威渲染器：角色序列与 repair 链结构正确
        import prompt
        r = exam_records()[idx]
        msgs = prompt.render_sample(r, corpus_map[r["schema_id"]]["ddl"])
        assert msgs[0]["role"] == "system" and "<schema>" in msgs[0]["content"]
        roles = [m["role"] for m in msgs]
        if r.get("repair"):
            assert roles == ["system"] + ["user", "assistant", "user"] * len(r["repair"]) + ["assistant"]
        else:
            assert roles == ["system", "user", "assistant"]
        assert msgs[-1]["content"] == r["golden_sql"]
