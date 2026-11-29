"""组装与 GRPO 题池契约测试（assemble.py + make_grpo_pool.py）。

铁律钉点：
  - 按 schema 切分（绝不按样本切）——schema 级留出是考卷干净性的根基
  - judge 过滤三态（accept/reject/pending）
  - 去重口径：question 全局、SQL 按 schema
  - GRPO 题池四条规则：只小库/只难题/只用训练池/只收 accept
  - 跨文件一致性：现役考卷的 schema 必须都在 make_grpo_pool.VAL_SCHEMAS 黑名单里
    （2026-11-20 换卷后钉 val240clean=s0271~s0300，随换卷自动跟随，见换卷测试）
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import pytest

import assemble
import make_grpo_pool
from assemble import load_jsonl


# ---------- 夹具：迷你语料 + 样本 ----------


def schema_sql(sid: str) -> str:
    return (f"-- >>> DDL\nCREATE TABLE 学生(学号 INTEGER PRIMARY KEY, 姓名 TEXT);\n"
            f"-- >>> SEEDS\n" +
            "".join(f"INSERT INTO 学生 VALUES ({i}, '学生{i}');\n" for i in range(1, 6)))


@pytest.fixture()
def factory(tmp_path, monkeypatch):
    """假数据工厂目录树：assemble / make_grpo_pool 的读写全部圈在 tmp。"""
    out = tmp_path / "out"
    val_dir = out / "validated"
    val_dir.mkdir(parents=True)
    judge_dir = out / "raw" / "judge"
    judge_dir.mkdir(parents=True)
    corpus = tmp_path / "corpus"
    corpus.mkdir()
    (out / "rejected").mkdir()
    for sid in ("s0001", "s0002", "s0003", "s0004"):
        (corpus / f"{sid}_a_b.sql").write_text(schema_sql(sid), encoding="utf-8")
    meta = tmp_path / "metadata.jsonl"
    meta.write_text("\n".join(
        json.dumps({"schema_id": s, "domain": "教务", "naming": "cn", "n_tables": 1}, ensure_ascii=False)
        for s in ("s0001", "s0002", "s0003", "s0004")) + "\n", encoding="utf-8")
    monkeypatch.setattr(assemble, "REPO", tmp_path)
    monkeypatch.setattr(assemble, "OUT", out)
    monkeypatch.setattr(assemble, "JUDGE_DIR", judge_dir)
    monkeypatch.setattr(assemble, "META_OUT", meta)
    monkeypatch.setattr(assemble, "VALIDATED_OUT", val_dir / "samples_exec_valid.jsonl")
    monkeypatch.setattr(assemble, "CORPUS", corpus)
    monkeypatch.setattr(make_grpo_pool, "REPO", tmp_path)
    monkeypatch.setattr(make_grpo_pool, "VALIDATED", val_dir / "samples_exec_valid.jsonl")
    monkeypatch.setattr(make_grpo_pool, "JUDGE_DIR", judge_dir)
    monkeypatch.setattr(make_grpo_pool, "TRAIN_META", meta)
    monkeypatch.setattr(make_grpo_pool, "CORPUS", corpus)
    monkeypatch.setattr(make_grpo_pool, "OUT", out / "grpo_pool.jsonl")
    return tmp_path, out, judge_dir, val_dir / "samples_exec_valid.jsonl"


def sample(i, sid="s0001", difficulty=1, question=None, golden=None):
    return {"id": f"q{i:03d}", "schema_id": sid, "difficulty": difficulty,
            "naming": "cn", "question": question or f"查学生{i}的姓名",
            "golden_sql": golden or f"SELECT 姓名 FROM 学生 WHERE 学号 = {i % 5 + 1}",
            "result_rows": 1, "ordered": False}


def verdict(i, v="accept"):
    return {"id": f"q{i:03d}", "verdict": v}


class TestLoadJsonl:
    def test_multi_file_blank_lines(self, tmp_path):
        a = tmp_path / "a.jsonl"
        b = tmp_path / "b.jsonl"
        a.write_text('{"x": 1}\n\n', encoding="utf-8")
        b.write_text('\n{"x": 2}\n  \n', encoding="utf-8")
        assert [r["x"] for r in load_jsonl([a, b])] == [1, 2]


# ---------- assemble 主流程 ----------


class TestAssembleMain:
    def run_assemble(self, factory, argv=()):
        _, out, _, _ = factory
        monkeypatch_argv = list(argv)
        sys.argv = ["assemble.py"] + monkeypatch_argv
        rc = assemble.main()
        return rc

    def test_judge_filter_and_schema_split(self, factory):
        _, out, judge_dir, validated = factory
        # 8 条：4 个 schema 各 2 条；verdict 全覆盖：q001 reject，其余 accept
        recs = [sample(i, sid=f"s000{(i // 2) + 1}") for i in range(8)]
        validated.write_text(
            "\n".join(json.dumps(r, ensure_ascii=False) for r in recs) + "\n", encoding="utf-8")
        (judge_dir / "verdict_chunk_j1.jsonl").write_text(
            "\n".join(json.dumps(verdict(i), ensure_ascii=False) for i in range(8)
                      if i != 1) + "\n", encoding="utf-8")
        rc = self.run_assemble(factory)
        assert rc == 0
        train = [json.loads(l) for l in (out / "train.jsonl").read_text(encoding="utf-8").splitlines()]
        val = [json.loads(l) for l in (out / "val.jsonl").read_text(encoding="utf-8").splitlines()]
        # q001 被 judge 拒；最终 7 条 = 5 train + 2 val（s0004 整库留出）
        assert len(train) == 5 and len(val) == 2
        assert {r["schema_id"] for r in val} == {"s0004"}
        assert {r["schema_id"] for r in train} == {"s0001", "s0002", "s0003"}
        ids = {r["id"] for r in train} | {r["id"] for r in val}
        assert "q000" in ids and "q001" not in ids

    def test_pending_without_verdict_excluded(self, factory):
        # 现状钉死：judge 文件存在但样本无判定（pending）→ 不落盘，等下一轮互审
        _, out, judge_dir, validated = factory
        recs = [sample(1, sid="s0001"), sample(2, sid="s0002")]
        validated.write_text(
            "\n".join(json.dumps(r, ensure_ascii=False) for r in recs) + "\n", encoding="utf-8")
        (judge_dir / "verdict_chunk_j1.jsonl").write_text(
            json.dumps(verdict(1), ensure_ascii=False) + "\n", encoding="utf-8")
        self.run_assemble(factory)
        train = [json.loads(l) for l in (out / "train.jsonl").read_text(encoding="utf-8").splitlines()]
        val = [json.loads(l) for l in (out / "val.jsonl").read_text(encoding="utf-8").splitlines()]
        assert {r["id"] for r in train + val} == {"q001"}  # q002 pending 不落盘
        assert "未覆盖 1" in (out / "stats.md").read_text(encoding="utf-8")

    def test_exam_schema_whole_library_quarantined(self, factory, tmp_path):
        # 铁律（2026-11-22 用户拍板）：现役考卷库**整库**不进 train/val——考卷库的兄弟样本
        # 也不许进（同库近题=背题温床）。隔离名单从规范考卷文件动态取，换卷自动跟随。
        _, out, judge_dir, validated = factory
        recs = [sample(1, sid="s0001"), sample(2, sid="s0002"),
                sample(3, sid="s0002"), sample(4, sid="s0003")]
        validated.write_text(
            "\n".join(json.dumps(r, ensure_ascii=False) for r in recs) + "\n", encoding="utf-8")
        (judge_dir / "verdict_chunk_j1.jsonl").write_text(
            "\n".join(json.dumps(verdict(i), ensure_ascii=False) for i in (1, 2, 3, 4)) + "\n",
            encoding="utf-8")
        # 假考卷文件钉 s0002 为考卷库（eval/bench 规范化副本优先）
        canon = tmp_path / "eval" / "bench" / "val240clean_canonical.jsonl"
        canon.parent.mkdir(parents=True)
        canon.write_text(json.dumps({"id": "x001", "schema_id": "s0002"}, ensure_ascii=False) + "\n",
                         encoding="utf-8")
        self.run_assemble(factory)
        train = [json.loads(l) for l in (out / "train.jsonl").read_text(encoding="utf-8").splitlines()]
        val = [json.loads(l) for l in (out / "val.jsonl").read_text(encoding="utf-8").splitlines()]
        assert {r["schema_id"] for r in train + val} == {"s0001", "s0003"}  # s0002 整库剔除
        assert "考卷库整库隔离：剔除 2 条" in (out / "stats.md").read_text(encoding="utf-8")

    def test_schema_level_split_never_sample_level(self, factory):
        # 铁律：同一 schema 的样本必须同侧（防止金标 SQL 泄漏到 val 的兄弟样本）
        _, out, _, validated = factory
        recs = [sample(i, sid="s0001") for i in range(4)] + [sample(i, sid="s0002") for i in range(4, 8)]
        validated.write_text(
            "\n".join(json.dumps(r, ensure_ascii=False) for r in recs) + "\n", encoding="utf-8")
        self.run_assemble(factory)
        val = [json.loads(l) for l in (out / "val.jsonl").read_text(encoding="utf-8").splitlines()]
        train = [json.loads(l) for l in (out / "train.jsonl").read_text(encoding="utf-8").splitlines()]
        assert {r["schema_id"] for r in val} == {"s0002"}
        assert {r["schema_id"] for r in train} == {"s0001"}

    def test_question_dedup_global(self, factory):
        _, out, judge_dir, validated = factory
        recs = [sample(1, sid="s0001", question="查学生一的姓名"),
                sample(2, sid="s0002", question="查  学生一的姓名")]  # 归一化后相同 → 去重
        validated.write_text(
            "\n".join(json.dumps(r, ensure_ascii=False) for r in recs) + "\n", encoding="utf-8")
        self.run_assemble(factory)
        stats = (out / "stats.md").read_text(encoding="utf-8")
        assert "去重删除：1" in stats
        assert "最终 1 条" in stats

    def test_sql_dedup_within_schema_only(self, factory):
        # 同一 SQL 在不同 schema 是两条数据（不同库），不跨库去重
        _, out, judge_dir, validated = factory
        recs = [sample(1, sid="s0001", golden="SELECT 姓名 FROM 学生"),
                sample(2, sid="s0002", golden="SELECT 姓名 FROM 学生")]
        validated.write_text(
            "\n".join(json.dumps(r, ensure_ascii=False) for r in recs) + "\n", encoding="utf-8")
        self.run_assemble(factory)
        assert "最终 2 条" in (out / "stats.md").read_text(encoding="utf-8")

    def test_dedup_keeps_smaller_id(self, factory):
        # 先按 (schema_id, id) 排序再去重 → 结果确定性，留 id 小的
        # （单 schema 时 10% 下限整库切给 val → 断言落在 val 上）
        _, out, judge_dir, validated = factory
        recs = [sample(5, sid="s0001", question="相同问题"),
                sample(2, sid="s0001", question="相同问题")]
        validated.write_text(
            "\n".join(json.dumps(r, ensure_ascii=False) for r in recs) + "\n", encoding="utf-8")
        (judge_dir / "verdict_chunk_j1.jsonl").write_text(
            "\n".join(json.dumps(verdict(i), ensure_ascii=False) for i in (2, 5)) + "\n",
            encoding="utf-8")
        self.run_assemble(factory)
        val = [json.loads(l) for l in (out / "val.jsonl").read_text(encoding="utf-8").splitlines()]
        assert [r["id"] for r in val] == ["q002"]
        assert "去重删除：1" in (out / "stats.md").read_text(encoding="utf-8")

    def test_missing_validated_returns_1(self, factory):
        # 夹具里 validated 文件本就不存在——main 必须 1 而非异常
        rc = self.run_assemble(factory)
        assert rc == 1

    def test_no_judge_files_warns_but_passes(self, factory):
        # 无 judge verdict → 全量放行（仅流水线调试用）
        _, out, _, validated = factory
        recs = [sample(1), sample(2, sid="s0002")]
        validated.write_text(
            "\n".join(json.dumps(r, ensure_ascii=False) for r in recs) + "\n", encoding="utf-8")
        rc = self.run_assemble(factory)
        assert rc == 0
        assert "最终 2 条" in (out / "stats.md").read_text(encoding="utf-8")

    def test_preview_renders_messages(self, factory):
        _, out, _, validated = factory
        recs = [sample(i, sid=f"s000{(i % 3) + 1}", difficulty=(i % 5) + 1) for i in range(10)]
        validated.write_text(
            "\n".join(json.dumps(r, ensure_ascii=False) for r in recs) + "\n", encoding="utf-8")
        self.run_assemble(factory, ["--preview-size", "4"])
        preview = [json.loads(l) for l in
                   (out / "preview_50.jsonl").read_text(encoding="utf-8").splitlines()]
        assert 0 < len(preview) <= 4
        for row in preview:
            roles = [m["role"] for m in row["messages"]]
            assert roles[0] == "system" and roles[-1] == "assistant"
            assert "<schema>" in row["messages"][0]["content"]  # 渲染走 prompt.py 权威模板
            assert row["ddl"] and row["record"]

    def test_stats_reports_distribution(self, factory):
        _, out, _, validated = factory
        recs = [sample(i, sid=f"s000{(i % 2) + 1}", difficulty=3) for i in range(4)]
        validated.write_text(
            "\n".join(json.dumps(r, ensure_ascii=False) for r in recs) + "\n", encoding="utf-8")
        self.run_assemble(factory)
        stats = (out / "stats.md").read_text(encoding="utf-8")
        assert "difficulty" in stats and "教务" in stats  # domain 分布来自 metadata


# ---------- make_grpo_pool ----------


class TestMakeGrpoPool:
    def write_inputs(self, factory, recs, verdicts):
        _, out, judge_dir, validated = factory
        validated.write_text(
            "\n".join(json.dumps(r, ensure_ascii=False) for r in recs) + "\n", encoding="utf-8")
        if verdicts:
            (judge_dir / "verdict_chunk_j1.jsonl").write_text(
                "\n".join(json.dumps(v, ensure_ascii=False) for v in verdicts) + "\n",
                encoding="utf-8")

    def run_pool(self, argv=()):
        sys.argv = ["make_grpo_pool.py"] + list(argv)
        return make_grpo_pool.main()

    def test_selection_rules(self, factory):
        _, out, _, _ = factory
        recs = [
            sample(1, sid="s0001", difficulty=3),   # ✓ 全条件满足
            sample(2, sid="s0001", difficulty=1),   # ✗ 太简单
            sample(3, sid="s0002", difficulty=4),   # ✗ judge 未 accept
            sample(4, sid="s0003", difficulty=5),   # ✗ val schema（s0181 范围外——这里用 VAL_SCHEMAS 测，见下）
            sample(5, difficulty=3),                # ✓
        ]
        # s0181 在默认 corpus 里没有文件 → extract_ddl 会炸；把 val 排除单独测
        verdicts = [verdict(1), verdict(2), verdict(5)]
        self.write_inputs(factory, recs, verdicts)
        rc = self.run_pool()
        assert rc == 0
        pool = [json.loads(l) for l in (out / "grpo_pool.jsonl").read_text(encoding="utf-8").splitlines()]
        assert {r["id"] for r in pool} == {"q001", "q005"}
        assert all("ddl_chars" in r and "n_tables" in r for r in pool)

    def test_val_schema_excluded(self, factory):
        _, out, _, validated = factory
        # val schema s0181：需要 corpus 有文件才能走到排除逻辑前不炸——
        # 排除发生在 extract_ddl 之前，所以没有语料文件也安全
        rec = sample(9, sid="s0181", difficulty=4)
        self.write_inputs(factory, [rec], [verdict(9)])
        self.run_pool()
        pool = [json.loads(l) for l in (out / "grpo_pool.jsonl").read_text(encoding="utf-8").splitlines()]
        assert pool == []

    def test_big_schema_excluded(self, factory):
        _, out, _, _ = factory
        recs = [sample(1, sid="s0002", difficulty=3)]  # s0002 的 n_tables=1？——见 meta
        # metadata 里 s0002 n_tables=1，先改成 20 表再测
        meta_path = make_grpo_pool.TRAIN_META
        meta = {json.loads(l)["schema_id"]: json.loads(l)
                for l in meta_path.read_text(encoding="utf-8").splitlines()}
        meta["s0002"]["n_tables"] = 20
        meta_path.write_text(
            "\n".join(json.dumps(v, ensure_ascii=False) for v in meta.values()) + "\n",
            encoding="utf-8")
        self.write_inputs(factory, recs, [verdict(1)])
        self.run_pool()
        pool = [json.loads(l) for l in (out / "grpo_pool.jsonl").read_text(encoding="utf-8").splitlines()]
        assert pool == []  # 20 表 > max_tables=8

    def test_missing_meta_n_tables_defaults_99(self, factory):
        _, out, _, _ = factory
        # schema 不在 metadata 里 → n_tables=99 → 排除（保守方向）
        recs = [sample(1, sid="s9001", difficulty=3)]
        self.write_inputs(factory, recs, [verdict(1)])
        self.run_pool()
        pool = [json.loads(l) for l in (out / "grpo_pool.jsonl").read_text(encoding="utf-8").splitlines()]
        assert pool == []

    def test_sort_by_difficulty_then_ddl_desc(self, factory):
        _, out, _, _ = factory
        recs = [sample(1, sid="s0001", difficulty=3),
                sample(2, sid="s0001", difficulty=4),
                sample(3, sid="s0001", difficulty=3),
                sample(4, sid="s0002", difficulty=3)]
        self.write_inputs(factory, recs, [verdict(i) for i in (1, 2, 3, 4)])
        self.run_pool()
        pool = [json.loads(l) for l in (out / "grpo_pool.jsonl").read_text(encoding="utf-8").splitlines()]
        diffs = [r["difficulty"] for r in pool]
        assert diffs == sorted(diffs)
        # 同难度内 ddl_chars 降序
        for d in set(diffs):
            lens = [r["ddl_chars"] for r in pool if r["difficulty"] == d]
            assert lens == sorted(lens, reverse=True)

    def test_judge_reject_glob_excludes_bench(self, factory):
        # bench 判定文件（verdict_chunk_bench*）不被 glob 命中——bench accept 不进训练题池
        _, out, judge_dir, validated = factory
        recs = [sample(1, difficulty=3)]
        validated.write_text(json.dumps(recs[0], ensure_ascii=False) + "\n", encoding="utf-8")
        (judge_dir / "verdict_chunk_bench1.jsonl").write_text(
            json.dumps({"id": "q001", "verdict": "accept"}, ensure_ascii=False) + "\n",
            encoding="utf-8")
        self.run_pool()
        pool = [json.loads(l) for l in (out / "grpo_pool.jsonl").read_text(encoding="utf-8").splitlines()]
        assert pool == []  # bench accept 不算数


# ---------- exam_schema_ids：考卷名单动态源 ----------


class TestExamSchemaIds:
    def test_canonical_copy_wins(self, tmp_path, monkeypatch):
        import assemble as am
        monkeypatch.setattr(am, "REPO", tmp_path)
        canon = tmp_path / "eval" / "bench"
        canon.mkdir(parents=True)
        (canon / "val240clean_canonical.jsonl").write_text(
            json.dumps({"id": "x", "schema_id": "s0271"}) + "\n", encoding="utf-8")
        out = tmp_path / "data" / "out"
        out.mkdir(parents=True)
        (out / "val240clean.jsonl").write_text(
            json.dumps({"id": "y", "schema_id": "s0999"}) + "\n", encoding="utf-8")
        assert am.exam_schema_ids() == {"s0271"}  # git 副本优先（工厂冲不掉）

    def test_fallback_to_data_out(self, tmp_path, monkeypatch):
        import assemble as am
        monkeypatch.setattr(am, "REPO", tmp_path)
        out = tmp_path / "data" / "out"
        out.mkdir(parents=True)
        (out / "val240clean.jsonl").write_text(
            json.dumps({"id": "y", "schema_id": "s0300"}) + "\n", encoding="utf-8")
        assert am.exam_schema_ids() == {"s0300"}

    def test_no_exam_files_empty_set(self, tmp_path, monkeypatch):
        import assemble as am
        monkeypatch.setattr(am, "REPO", tmp_path)
        assert am.exam_schema_ids() == set()  # fresh clone 不隔离（无考卷可泄）

    def test_blank_lines_tolerated(self, tmp_path, monkeypatch):
        import assemble as am
        monkeypatch.setattr(am, "REPO", tmp_path)
        canon = tmp_path / "eval" / "bench"
        canon.mkdir(parents=True)
        (canon / "val240clean_canonical.jsonl").write_text(
            "\n  \n" + json.dumps({"schema_id": "s0271"}) + "\n", encoding="utf-8")
        assert am.exam_schema_ids() == {"s0271"}

    def test_empty_canonical_falls_through(self, tmp_path, monkeypatch):
        # canonical 存在但空（0 行）→ 继续找 data/out（候选非空才返回）
        import assemble as am
        monkeypatch.setattr(am, "REPO", tmp_path)
        canon = tmp_path / "eval" / "bench"
        canon.mkdir(parents=True)
        (canon / "val240clean_canonical.jsonl").write_text("\n\n", encoding="utf-8")
        out = tmp_path / "data" / "out"
        out.mkdir(parents=True)
        (out / "val240clean.jsonl").write_text(
            json.dumps({"schema_id": "s0288"}) + "\n", encoding="utf-8")
        assert am.exam_schema_ids() == {"s0288"}


# ---------- 跨文件一致性（真仓库，只读） ----------


class TestRealRepoConsistency:
    def test_exam_list_two_sources_agree(self):
        # 考卷库名单有两处事实源：assemble.exam_schema_ids()（从考卷文件动态取，
        # 换卷自动跟随）与 make_grpo_pool.VAL_SCHEMAS（硬编码区间，换卷要手改）——
        # 两者必须相等，否则 assemble 放行的库会被题池排除（或反过来）。
        import assemble as assemble_mod
        dynamic = assemble_mod.exam_schema_ids()
        if not dynamic:
            pytest.skip("无考卷文件（fresh clone）")
        assert dynamic == make_grpo_pool.VAL_SCHEMAS, \
            f"两处考卷名单漂移：assemble 动态={sorted(dynamic)} vs 题池硬编码=" \
            f"{sorted(make_grpo_pool.VAL_SCHEMAS)}——换卷后 make_grpo_pool 没跟上"

    def test_current_exam_schemas_inside_grpo_blacklist(self):
        # 铁律：现役考卷的每个库都必须在 GRPO 题池的 VAL_SCHEMAS 黑名单里
        # （held-out 库绝不能混进训练题池）。考卷换代时本测试先行拦截不同步。
        exam = Path("data/out/val240clean.jsonl")  # 现役考卷（2026-11-20 起，替换泄漏的 val238）
        if not exam.exists():
            pytest.skip("无现役考卷文件")
        sids = {json.loads(l)["schema_id"] for l in exam.read_text(encoding="utf-8").splitlines() if l.strip()}
        assert sids, "考卷为空？"
        leak = sids - make_grpo_pool.VAL_SCHEMAS
        assert not leak, f"现役考卷库不在 VAL_SCHEMAS 黑名单：{sorted(leak)}——换卷后题池会背题"

    def test_retired_exam_schemas_back_in_training_pool(self):
        # 退役考卷（val238，s0181~s0200）的库必须不在黑名单里（它们已回归训练池）——
        # 钉反向事实：新旧两卷的黑名单不可混用
        retired = Path("eval/bench/val238_canonical.jsonl")
        if not retired.exists():
            pytest.skip("无退役考卷存证")
        sids = {json.loads(l)["schema_id"] for l in retired.read_text(encoding="utf-8").splitlines() if l.strip()}
        overlap = sids & make_grpo_pool.VAL_SCHEMAS
        assert not overlap, f"退役考卷库仍被排除在题池外（应回归训练）：{sorted(overlap)}"

    def test_val_schema_range_definition(self):
        assert make_grpo_pool.VAL_SCHEMAS == {f"s{i:04d}" for i in range(271, 301)}

    def test_train_val_no_exam_schema_records(self):
        # 结果文件钉点（2026-11-22 用户拍板：整库隔离）：train/val 不得含现役考卷库任何样本。
        # 回归背景：11-21/22 收口曾把 s0271~s0300 隔离池 1048 条放回 train（240 道考卷题金标
        # 逐字同源）——M 系打包直接拷 train.jsonl，会把考卷原样带进训练。
        exam = Path("data/out/val240clean.jsonl")
        if not exam.exists():
            pytest.skip("无现役考卷文件")
        exam_sids = {json.loads(l)["schema_id"]
                     for l in exam.read_text(encoding="utf-8").splitlines() if l.strip()}
        assert exam_sids, "考卷为空？"
        for path in (Path("data/out/train.jsonl"), Path("data/out/val.jsonl")):
            if not path.exists():
                pytest.skip(f"无 {path}")
            leak = sorted(
                {json.loads(l)["schema_id"]
                 for l in path.read_text(encoding="utf-8").splitlines() if l.strip()} & exam_sids)
            assert not leak, f"{path} 含现役考卷库样本 {leak}——考卷隔离被冲，打包开训前必须先重跑 assemble"
