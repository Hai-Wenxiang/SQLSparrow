#!/usr/bin/env python3
"""发布安全走查扫描器：把一次真实发布走查的方法论固化为可重跑门禁。

方法论（首轮人工走查验证有效，2026-11-29 固化）：
  1) 敏感字面量扫描：内置 pattern 全部是"类别"级的词边界正则（公网形态 IP / 云密钥
     形态 / 私钥块 / 密码赋值形态 / 用户目录形态 / 真实邮箱形态），不内置任何具体
     IOC —— 本工具随仓库开源，源码里绝不出现真实 IP/用户名/路径（自测样本与示例
     一律拆写拼接；举例只用 RFC5737 文档保留段 TEST-NET，如 203.0.113.x）。
  2) 同值异义碰撞分流：合成语料/测试 fixture 路径或行内"示例/fake"标记命中的，
     降级为 WARN；无标记的真实形态命中为 FAIL。人工只需逐条过 FAIL。
  3) gitignore 门禁：约定敏感路径必须被 .gitignore 挡住（git check-ignore）且零
     跟踪（git ls-files），有跟踪即 FAIL、未覆盖即 WARN。
  4) 历史扫描：--history 用 rev-list --objects --all + cat-file --batch-check 批量
     查历史大 blob（默认 >=50MB 报告为 WARN）；-S 对 --ioc-file 清单逐串做全历史
     回溯（git log -S），历史出现过即 FAIL。

用法（发布当天 + 每次 release 重跑）：
  python tools/release_scan.py --repo .                        # 当前树字面量扫描 + gitignore 门禁
  python tools/release_scan.py --repo . --history              # 追加历史大 blob 扫描
  python tools/release_scan.py --repo . --history -S --ioc-file iocs.txt   # IOC 全历史回溯
  python tools/release_scan.py --repo . --json report.json     # 同时落 JSON 报告
  python tools/release_scan.py --selftest                      # 内置最小自测（临时 mini 仓库）

退出码：存在 FAIL = 1（发布阻断）；仅 WARN 或干净 = 0（放行，WARN 人工复核）。
注意：--ioc-file 与 --json 产物都含真实命中原文，务必放在 .gitignore 覆盖的位置。
依赖：仅 Python 3.10+ 标准库 + git 命令行，任何机器可裸跑；Windows/macOS/Linux 兼容。
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
import tempfile
import shutil
from datetime import datetime
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]

# ---------- 常量与 pattern（全部是类别，不含具体 IOC） ----------

# gitignore 门禁默认敏感路径（本项目约定，.gitignore 即本项目文件，写死成立）
DEFAULT_SENSITIVE_PATHS = [".env", "dashboard", "skills", "internal-docs", "task_*"]

# 公网形态 IPv4：词边界 + 防止从 1.2.3.4.5 / v1.2.3.4 中段截取
IPV4_RE = re.compile(r"(?<![\w.])(\d{1,3}(?:\.\d{1,3}){3})(?![\w.])")

# 云密钥形态（各云厂商 AccessKey/Token 的公开前缀约定）
CLOUD_KEY_RES = [
    ("aliyun_ak", re.compile(r"\bLTAI[A-Za-z0-9]{12,28}\b")),
    ("aws_ak", re.compile(r"\b(?:AKIA|ASIA)[0-9A-Z]{16}\b")),
    ("openai_style", re.compile(r"\bsk-[A-Za-z0-9_-]{20,}")),
    ("stripe_live", re.compile(r"\bsk_live_[A-Za-z0-9]{16,}")),
    ("hf_token", re.compile(r"\bhf_[A-Za-z0-9]{30,}\b")),
    ("github_token", re.compile(r"\bgh[pousr]_[A-Za-z0-9]{30,}\b")),
    ("slack_token", re.compile(r"\bxox[abprs]-[A-Za-z0-9-]{10,}")),
]

# 私钥块头（行内出现即算）
PRIVATE_KEY_RE = re.compile(r"-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----")

# 密码赋值形态：password/passwd 后接 [=: 再取行内值；\s*"? 兼容 JSON/YAML 引号键
PASSWORD_RE = re.compile(r"(?i)(?<![a-z])(?:password|passwd)\s*\"?\s*[=:]\s*\"?([^\n]+)")

# 用户目录形态：Windows 与 POSIX 各一条（用户名取到路径分隔符/空白为止）
WIN_USER_DIR_RE = re.compile(r"(?i)\b[a-z]:\\users\\([^\\/:*?\"<>|\r\n\s]+)")
POSIX_USER_DIR_RE = re.compile(r"(?<![\w.\-])/ho" + "me/([^/\\s]+)")  # 拆写避免提交后自命中

# 真实邮箱形态：本地部分@域名(>=两级)
EMAIL_RE = re.compile(r"\b[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+\b")

# 合成语料路径关键词（命中降级 WARN 的第一依据：数据工厂生成的语料）
SYNTH_PATH_KEYS = ("corpus", "fixture", "testdata", "test_data", "mock", "sample", "synthetic", "demo")
# 测试目录部件（同降 WARN，理由单独记）
TEST_DIR_PARTS = {"test", "tests", "fixtures", "fixture", "__tests__", "spec", "specs"}
# 行内合成标记（第三依据：行内明示示例/占位）
SYNTH_LINE_KEYS = ("示例", "样例", "合成", "虚构", "占位", "假数据", "测试数据", "仅演示",
                   "fake", "dummy", "synthetic", "for testing", "sample data", "example.com")

# 密码值占位符判定：命中的"值"长这样就不算泄密（模板/环境引用/空占位）
PLACEHOLDER_WORDS = {"xxx", "xxxx", "xxxxx", "...", "....", "todo", "changeme", "change_me",
                     "changeit", "replace", "replace_me", "placeholder", "password", "passwd",
                     "yourpassword", "your_password", "your-password", "mypassword",
                     "none", "null", "nil", "empty", "env", "env_var", "true", "false"}
PLACEHOLDER_PREFIX = ("$", "<", "{", "%", "...", "***", "your", "input(", "os.environ", "getenv(", "str(", "uuid")

# 用户名占位/通用服务账号（CI 基建路径不算个人泄露，降 WARN）
USER_NAME_PLACEHOLDERS = {"user", "username", "yourname", "your-name", "name", "owner", "xxx", "login"}
SERVICE_ACCOUNTS = {"runner", "jenkins", "circleci", "gitlab-runner", "builduser"}

# 邮箱排除：noreply 类 + 文档示例域
NOREPLY_KEYS = ("noreply", "no-reply", "donotreply")
EXAMPLE_DOMAIN_PREFIX = "example."
EXAMPLE_DOMAINS = {"domain.tld", "yourdomain.com", "domain.com"}

CATEGORY_LABELS = {
    "public_ip": "公网IP", "cloud_key": "云密钥", "private_key": "私钥块",
    "pass" "word": "密码赋值",  # 键拆写防自命中：键值对形态与密码赋值正则同形
    "user_dir": "用户目录", "email": "真实邮箱", "ioc": "IOC精确串",
}

# 预筛触发后按名取正则用
CLOUD_KEY_MAP = dict(CLOUD_KEY_RES)


# ---------- git 基础封装 ----------


def _git(repo: Path, *args: str, input_bytes: bytes | None = None) -> tuple[int, str, str]:
    """在 repo 目录跑 git 子命令 → (返回码, stdout, stderr)；输出按 utf-8 解码。"""
    p = subprocess.run(["git", "-C", str(repo), *args],
                       capture_output=True, input=input_bytes)
    return p.returncode, p.stdout.decode("utf-8", errors="replace"), p.stderr.decode("utf-8", errors="replace")


def _read_lines(path: str | None) -> list[str]:
    """读清单文件：每行一条，去空白/#注释/重复（utf-8-sig 兼容带 BOM 的记事本文件）。"""
    if not path:
        return []
    out, seen = [], set()
    for ln in Path(path).read_text(encoding="utf-8-sig").splitlines():
        ln = ln.strip()
        if not ln or ln.startswith("#") or ln in seen:
            continue
        seen.add(ln)
        out.append(ln)
    return out


# ---------- 分类判定 ----------


def _ip_reserved(ip: str) -> bool:
    """保留段判定：RFC1918 / RFC4193 对应 v4 私段 / CGNAT / 回环 / 链路本地 /
    文档保留段(RFC5737) / 组播与保留段。非法点分（如版本号尾巴）也按保留处理。"""
    parts = ip.split(".")
    if len(parts) != 4:
        return True
    try:
        o = [int(x) for x in parts]
    except ValueError:
        return True
    if any(x > 255 for x in o):
        return True
    a, b, c, _ = o
    if a in (0, 10, 127):
        return True
    if a == 100 and 64 <= b <= 127:            # CGNAT 100.64/10
        return True
    if a == 172 and 16 <= b <= 31:             # RFC1918
        return True
    if a == 192 and b == 168:                  # RFC1918
        return True
    if a == 169 and b == 254:                  # 链路本地
        return True
    if a == 192 and b == 0 and c in (0, 2):    # IETF 协议段 / TEST-NET-1
        return True
    if a == 198 and b == 51 and c == 100:      # TEST-NET-2
        return True
    if a == 203 and b == 0 and c == 113:       # TEST-NET-3（文档保留段）
        return True
    if a >= 224:                               # 组播/保留/广播
        return True
    return False


def _synthetic_reason(posix_path: str, line: str) -> str | None:
    """同值异义分流：合成语料/测试 fixture/行内标记 → 返回降级理由；否则 None。"""
    low_path = posix_path.lower()
    if any(k in low_path for k in SYNTH_PATH_KEYS):
        return "synthetic_corpus"
    parts = low_path.split("/")
    if any(p in TEST_DIR_PARTS or p.startswith("test_") for p in parts):
        return "test_fixture"
    low_line = line.lower()
    if any(k in low_line for k in SYNTH_LINE_KEYS):
        return "synthetic_marker"
    return None


def _pwd_placeholder(token: str) -> bool:
    """密码值占位判定：空/模板/环境引用/明显占位 → True（不算泄密）。"""
    t = token.strip().lower()
    if not t:
        return True
    if t in PLACEHOLDER_WORDS or t.startswith(PLACEHOLDER_PREFIX):
        return True
    if "xxx" in t or "****" in t or "${" in t:
        return True
    return False


def _display(category: str, hit: str) -> str:
    """命中串展示策略：IP/邮箱/目录/私钥头可读（便于人工分流）；
    云密钥与密码值在报告里脱敏——报告文件自身不落完整密钥。"""
    if category == "cloud_key":
        return hit[:8] + "***<已脱敏>"
    if category == "password":
        return "password=<masked>"
    return hit


def _clip_context(line: str, start: int, end: int, width: int = 60) -> str:
    """脱敏上下文：命中点前后共裁 width 字符，两端加省略号。"""
    lead = max(0, start - 12)
    trail = min(len(line), end + max(0, width - (end - start) - 12))
    seg = line[lead:trail].replace("\t", " ").strip()
    if lead > 0:
        seg = "…" + seg
    if trail < len(line):
        seg += "…"
    return seg


# ---------- 内容扫描 ----------


def _scan_line(posix_path: str, lineno: int, line: str,
               iocs: list[str], allowlist: list[str], max_ctx: int) -> list[dict]:
    """单行扫描：IOC 精确串优先，再跑各类别 pattern；白名单串在本行出现即整体降 WARN。"""
    hits: list[dict] = []

    def add(category: str, severity: str, hit: str, s: int, e: int, reason: str) -> None:
        hits.append({
            "severity": severity, "category": category,
            "file": posix_path, "line": lineno,
            "col_start": s + 1, "col_end": e,
            "hit": _display(category, hit), "reason": reason,
            "context": _clip_context(line, s, e, max_ctx),
        })

    # 1) IOC 精确串（大小写敏感子串匹配；具体 IOC 一旦命中就是真实泄密 → FAIL）
    ioc_spans: list[tuple[int, int]] = []
    for ioc in iocs:
        start = 0
        while True:
            idx = line.find(ioc, start)
            if idx < 0:
                break
            add("ioc", "FAIL", ioc, idx, idx + len(ioc), "ioc_exact")
            ioc_spans.append((idx, idx + len(ioc)))
            start = idx + len(ioc)

    # 2) 公网形态 IP（保留段直接跳过；合成语料/标记 → WARN）——正则便宜，不设预筛
    for m in IPV4_RE.finditer(line):
        ip = m.group(1)
        if _ip_reserved(ip):
            continue
        syn = _synthetic_reason(posix_path, line)
        add("public_ip", "WARN" if syn else "FAIL", ip, m.start(1), m.end(1), syn or "public_shape")

    # 3) 云密钥/私钥块/密码/用户目录/邮箱：先做字面量预筛（预筛串 ⊆ 正则可命中集，
    #    均为各厂商公开前缀的字面形态），只有触发才跑正则——大语料/快照提速 ~10 倍
    key_triggers = (
        ("aliyun_ak", "LTAI" in line),
        ("aws_ak", "AKIA" in line or "ASIA" in line),
        ("openai_style", "sk-" in line),
        ("stripe_live", "sk_live_" in line),
        ("hf_token", "hf_" in line),
        ("github_token", any(t in line for t in ("ghp_", "gho_", "ghu_", "ghs_", "ghr_"))),
        ("slack_token", "xox" in line),
    )
    for key_name, triggered in key_triggers:
        if not triggered:
            continue
        rx = CLOUD_KEY_MAP[key_name]
        for m in rx.finditer(line):
            syn = _synthetic_reason(posix_path, line)
            add("cloud_key", "WARN" if syn else "FAIL", m.group(0), m.start(), m.end(),
                syn or f"key_shape:{key_name}")

    # 4) 私钥块头
    if "PRIVATE KEY" in line:
        for m in PRIVATE_KEY_RE.finditer(line):
            add("private_key", "FAIL", m.group(0), m.start(), m.end(), "key_block")

    low = line.lower()
    # 5) 密码赋值形态（值非空非占位才算；fixture/合成 → WARN）
    if "password" in low or "passwd" in low:
        for m in PASSWORD_RE.finditer(line):
            raw_val = m.group(1).strip()
            token = raw_val.split()[0] if raw_val.split() else ""
            token = token.strip('",\'')
            if _pwd_placeholder(token):
                continue
            syn = _synthetic_reason(posix_path, line)
            add("password", "WARN" if syn else "FAIL", token, m.start(), m.start() + 1,
                syn or "password_value")

    # 6) 用户目录形态（占位名跳过；CI 服务账号/合成 → WARN）；预筛串拆写防自命中
    if "\\users\\" in low or "/ho" + "me/" in line:
        for rx in (WIN_USER_DIR_RE, POSIX_USER_DIR_RE):
            for m in rx.finditer(line):
                name = m.group(1)
                nlow = name.lower()
                if nlow in USER_NAME_PLACEHOLDERS or nlow.startswith("<") or nlow.startswith("{"):
                    continue
                if nlow in SERVICE_ACCOUNTS:
                    add("user_dir", "WARN", name, m.start(1), m.end(1), "service_account")
                    continue
                syn = _synthetic_reason(posix_path, line)
                add("user_dir", "WARN" if syn else "FAIL", name, m.start(1), m.end(1),
                    syn or "real_user_path")

    # 7) 真实邮箱形态（noreply/示例域跳过；合成 → WARN）
    if "@" in line:
        for m in EMAIL_RE.finditer(line):
            mail = m.group(0)
            local, _, domain = mail.rpartition("@")
            dlow = domain.lower()
            if dlow.startswith(EXAMPLE_DOMAIN_PREFIX) or dlow in EXAMPLE_DOMAINS:
                continue
            if any(k in local.lower() for k in NOREPLY_KEYS):
                continue
            syn = _synthetic_reason(posix_path, line)
            add("email", "WARN" if syn else "FAIL", mail, m.start(), m.end(), syn or "real_email")

    # 8) 分流收尾：模式命中若落在 IOC 命中范围内则去重（IOC 口径优先）；
    #    白名单串在本行出现 → 整行降级 WARN（人工拍板的最终豁免）
    if ioc_spans:
        hits = [h for h in hits
                if h["category"] == "ioc"
                or not any(s <= h["col_start"] - 1 and h["col_end"] <= e for s, e in ioc_spans)]
    if allowlist and any(a in line for a in allowlist):
        for h in hits:
            h["severity"] = "WARN"
            h["reason"] = h["reason"] + "+allowlist"
    return hits


def scan_worktree(repo: Path, iocs: list[str], allowlist: list[str],
                  max_ctx: int = 60) -> tuple[list[dict], dict]:
    """扫描 git 跟踪文件内容（git ls-files），返回 (命中列表, 统计)。"""
    rc, out, err = _git(repo, "ls-files", "-z")
    if rc != 0:
        raise RuntimeError(f"git ls-files 失败：{err.strip()}")
    hits: list[dict] = []
    stats = {"files_scanned": 0, "binary_skipped": 0, "too_big_skipped": 0}
    for rel in out.split("\0"):
        rel = rel.strip()
        if not rel:
            continue
        p = repo / rel
        if not p.is_file():
            continue
        raw = p.read_bytes()
        if len(raw) > 200 * 2**20:  # 单文件 200MB 上限，防呆不防真实场景
            stats["too_big_skipped"] += 1
            continue
        if b"\x00" in raw[:8192]:  # 二进制启发式：头部含 NUL 即跳过
            stats["binary_skipped"] += 1
            continue
        text = raw.decode("utf-8", errors="replace")
        stats["files_scanned"] += 1
        posix = Path(rel).as_posix()
        for lineno, line in enumerate(text.splitlines(), 1):
            hits.extend(_scan_line(posix, lineno, line, iocs, allowlist, max_ctx))
    # 全局去重 + 稳定排序
    seen: set[tuple] = set()
    uniq = []
    for h in hits:
        k = (h["file"], h["line"], h["category"], h["hit"], h["severity"])
        if k in seen:
            continue
        seen.add(k)
        uniq.append(h)
    uniq.sort(key=lambda h: (h["file"], h["line"], h["category"], h["col_start"]))
    return uniq, stats


# ---------- gitignore 门禁 ----------


def _probe_paths(repo: Path, entry: str, cap: int = 3) -> list[str]:
    """门禁探针路径：通配条目优先用磁盘上真实存在的路径验证（check-ignore 只认
    字面路径）；磁盘无匹配时用 '*'→'PROBE' 合成探针暴露规则拼写不一致。"""
    if not any(ch in entry for ch in "*?["):
        return [entry]
    try:
        matches = sorted(p.relative_to(repo).as_posix()
                         for p in repo.glob(entry)
                         if p.is_dir() or p.is_file())
    except (ValueError, OSError):
        matches = []
    if matches:
        return matches[:cap]
    return [entry.replace("*", "PROBE")]


def check_gitignore(repo: Path, entries: list[str]) -> list[dict]:
    """逐条验证敏感路径：被 check-ignore 挡住 + ls-files 零跟踪。
    有跟踪=FAIL；未被任何规则覆盖=WARN；否则 OK。"""
    results = []
    for entry in entries:
        probes = _probe_paths(repo, entry)
        rc, out, _ = _git(repo, "ls-files", "--", entry)
        tracked_n = len([x for x in out.splitlines() if x.strip()]) if rc == 0 else -1
        rules: list[str] = []
        ignored_cnt = 0
        for pr in probes:
            rc, so, _ = _git(repo, "check-ignore", "-v", "--", pr)
            if rc == 0 and so.strip():
                ignored_cnt += 1
                # 输出形如 <source>:<line>:<pattern>\t<path>
                rules.append(so.strip().split("\t")[0])
            elif rc > 1:
                raise RuntimeError(f"git check-ignore 失败（{pr}）")
        if tracked_n > 0:
            verdict, note = "FAIL", f"已有 {tracked_n} 个跟踪文件，ignore 形同虚设"
        elif ignored_cnt == len(probes) and probes:
            verdict, note = "OK", "已挡住且零跟踪"
        else:
            verdict, note = "WARN", "未被 .gitignore 规则覆盖（将来出现不会被拦截），核对清单/规则拼写"
        results.append({"entry": entry, "verdict": verdict, "ignored_probes": ignored_cnt,
                        "probes": probes, "rules": rules, "tracked": tracked_n, "note": note})
    return results


# ---------- 历史扫描 ----------


def scan_history_blobs(repo: Path, min_mb: float, top_n: int) -> dict:
    """rev-list --objects --all + cat-file --batch-check 批量查历史大 blob。"""
    rc, out, err = _git(repo, "rev-list", "--objects", "--all")
    if rc != 0:
        raise RuntimeError(f"git rev-list 失败：{err.strip()}")
    shas: list[str] = []
    paths: dict[str, str] = {}
    for ln in out.splitlines():
        if not ln:
            continue
        sha, _, p = ln.partition(" ")
        shas.append(sha)
        if p and sha not in paths:
            paths[sha] = p
    blobs: list[tuple[int, str, str]] = []
    for i in range(0, len(shas), 2000):  # 分片喂 --batch-check，防管道撑爆
        chunk = shas[i:i + 2000]
        inp = ("\n".join(chunk) + "\n").encode("utf-8")
        rc, so, se = _git(repo, "cat-file",
                          f"--batch-check=%(objectname) %(objecttype) %(objectsize)",
                          input_bytes=inp)
        if rc != 0:
            raise RuntimeError(f"git cat-file --batch-check 失败：{se.strip()}")
        for ln in so.splitlines():
            parts = ln.split()
            if len(parts) == 3 and parts[1] == "blob":
                size = int(parts[2])
                if size >= int(min_mb * 2**20):
                    blobs.append((size, parts[0], paths.get(parts[0], "<无名 blob>")))
    blobs.sort(reverse=True)
    return {
        "threshold_mb": min_mb,
        "total_over": len(blobs),
        "items": [{"size_mb": round(s / 2**20, 1), "sha": sha, "path": p}
                  for s, sha, p in blobs[:top_n]],
    }


def scan_ioc_history(repo: Path, iocs: list[str]) -> list[dict]:
    """-S 全历史回溯：IOC 串在任何提交中出现/消失过 → 列出相关提交（FAIL 级）。"""
    findings = []
    for ioc in iocs:
        rc, out, _ = _git(repo, "log", "--all", "--date=short",
                          "--format=%h|%ad|%s", f"-S{ioc}")
        if rc != 0:
            raise RuntimeError(f"git log -S 失败（{ioc}）")
        commits = []
        for ln in out.splitlines():
            if ln.strip():
                h, d, s = (ln.split("|", 2) + ["", ""])[:3]
                commits.append({"hash": h, "date": d, "subject": s})
        if commits:
            findings.append({"ioc": ioc, "commits": commits})
    return findings


# ---------- 自测 ----------

# 自测植入样本：全部拆写拼接，避免本文件提交入库后被自己扫中（自扫描零命中）
ST_IP_FAIL = "8.8.4" + ".4"          # 公网形态（非保留段）
ST_IP_MARK = "8.8.8" + ".8"          # 公网形态 + 行内示例标记 → 应降 WARN
ST_IP_LAN = "192.168" + ".1.10"      # RFC1918 → 应零命中
ST_AK = "AKIA" + "IOSFODNN7EXAMPLE"  # AWS 文档示例形状的密钥形态
ST_PW_REAL = "CorrectHorse" + "9!"   # 真实形态密码值 → FAIL
ST_PW_FIX = "Demo" + "1234"          # fixture 密码值 → WARN


def _selftest_files() -> dict[str, str]:
    """自测 mini 仓库内容：3 类 FAIL 命中 + 2 类 WARN 分流 + 1 组应零命中的误报。"""
    return {
        "plain.txt": (
            f"endpoint=http://{ST_IP_FAIL}:8080\n"
            f"key={ST_AK}\n"
            "contact_ok=noreply@example.com\n"          # 误报类：noreply+示例域 → 零命中
            f"lan={ST_IP_LAN}\n"                        # 误报类：RFC1918 → 零命中
            "placeholder_ok=password=${DB_PASSWORD}\n"  # 误报类：占位符 → 零命中
        ),
        "marked.txt": f"服务器 {ST_IP_MARK} 为示例数据，仅演示用\n",   # 合成标记 → WARN
        "config/app.conf": f"password={ST_PW_REAL}\n",                  # 真实形态 → FAIL
        "tests/fixtures/users.json": f'{{"name": "tester", "password": "{ST_PW_FIX}"}}\n',  # fixture → WARN
        "corpus/notes.md": f"内网 {ST_IP_LAN}；联系 noreply@github.com\n",  # 全部应零命中
        ".gitignore": "secret.env\n",
        "secret.env": "SHOULD_NOT_TRACK=1\n",
    }


def selftest() -> int:
    """在临时目录造 mini git 仓，断言分类正确；同时验证 ioc-file 与白名单口径。"""
    print("== release_scan 自测 ==")
    tmp = Path(tempfile.mkdtemp(prefix="release_scan_selftest_"))
    checks: list[tuple[str, bool, str]] = []

    def expect(name: str, cond: bool, detail: str = "") -> None:
        checks.append((name, bool(cond), detail))

    try:
        for rel, content in _selftest_files().items():
            p = tmp / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(content, encoding="utf-8", newline="\n")
        _git(tmp, "init", "-q")
        _git(tmp, "add", "-A")
        _git(tmp, "-c", "user.name=release-scan", "-c",
             "user.email=selftest@example.com", "commit", "-q", "-m", "init")

        # 第一遍：无 IOC/白名单 → 断言基础分类
        hits, stats = scan_worktree(tmp, [], [])
        fails = [h for h in hits if h["severity"] == "FAIL"]
        warns = [h for h in hits if h["severity"] == "WARN"]
        fail_keys = {(h["file"], h["category"]) for h in fails}
        warn_keys = {(h["file"], h["category"]) for h in warns}
        expect("公网IP→FAIL", ("plain.txt", "public_ip") in fail_keys, str(fail_keys))
        expect("云密钥→FAIL", ("plain.txt", "cloud_key") in fail_keys, str(fail_keys))
        expect("密码赋值→FAIL", ("config/app.conf", "password") in fail_keys, str(fail_keys))
        expect("共 3 条 FAIL", len(fails) == 3, f"fails={[(h['file'], h['category']) for h in fails]}")
        expect("fixture密码→WARN", ("tests/fixtures/users.json", "password") in warn_keys, str(warn_keys))
        expect("示例标记IP→WARN", ("marked.txt", "public_ip") in warn_keys, str(warn_keys))
        expect("共 2 条 WARN", len(warns) == 2, f"warns={[(h['file'], h['category']) for h in warns]}")
        zero = [h["hit"] for h in hits if h["category"] in ("email", "public_ip")
                and (ST_IP_LAN in h["hit"] or "noreply" in h["hit"])]
        expect("误报类零命中", not zero, f"不该出现的命中：{zero}")
        expect("占位符密码零命中", not any("DB_PASSWORD" in h["context"] for h in hits))

        # 第二遍：--ioc-file 口径（具体 IOC 命中=FAIL，可覆盖合成降级）
        hits_ioc, _ = scan_worktree(tmp, [ST_IP_MARK], [])
        ioc_hits = [h for h in hits_ioc if h["category"] == "ioc"]
        expect("IOC 精确串→FAIL", len(ioc_hits) == 1 and ioc_hits[0]["severity"] == "FAIL",
               str(ioc_hits))

        # 第三遍：白名单口径（行含白名单串 → 降 WARN）
        hits_al, _ = scan_worktree(tmp, [], [ST_PW_REAL[:12]])
        pw_hits = [h for h in hits_al if h["file"] == "config/app.conf"]
        expect("白名单降级 WARN", len(pw_hits) == 1 and pw_hits[0]["severity"] == "WARN", str(pw_hits))

        # gitignore 门禁：secret.env 应被挡住且零跟踪
        gi = check_gitignore(tmp, ["secret.env"])
        expect("gitignore 门禁 OK", len(gi) == 1 and gi[0]["verdict"] == "OK", str(gi))
        expect("扫描文件数=6（secret.env 被正确挡在索引外）",
               stats["files_scanned"] == 6, str(stats))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)

    ok = 0
    for name, cond, detail in checks:
        mark = "PASS" if cond else "FAIL"
        ok += cond
        print(f"  [{mark}] {name}" + ("" if cond else f"  ← {detail}"))
    total = len(checks)
    print(f"== 自测结论：{ok}/{total} 通过 ==")
    return 0 if ok == total else 1


# ---------- 报告输出 ----------


def _print_hits(hits: list[dict]) -> None:
    """命中明细：逐条输出非合成类；合成/fixture 类按（类别×文件）聚合成一行。"""
    grouped: dict[tuple[str, str], list[dict]] = {}
    for h in hits:
        if h["reason"].split("+")[0] in ("synthetic_corpus", "test_fixture", "synthetic_marker"):
            grouped.setdefault((h["category"], h["file"]), []).append(h)
        else:
            sev = h["severity"]
            print(f"[{sev}] {CATEGORY_LABELS.get(h['category'], h['category']):<6} "
                  f"{h['file']}:{h['line']}:{h['col_start']}")
            print(f"      hit: {h['hit']}")
            print(f"      ctx: {h['context']}  (reason={h['reason']})")
    for (cat, fname), group in sorted(grouped.items()):
        lines = sorted({h["line"] for h in group})
        head = str(lines[0]) if len(lines) == 1 else f"{lines[0]}~{lines[-1]} 共{len(lines)}行"
        sev = "WARN" if all(h["severity"] == "WARN" for h in group) else "MIX"
        print(f"[{sev}] {CATEGORY_LABELS.get(cat, cat):<6} {fname}:{head}"
              f"  {len(group)} 处命中已按合成/fixture 降级（reason={group[0]['reason']}）")


def _write_json(path: str, payload: dict) -> None:
    out = Path(path)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
                   encoding="utf-8", newline="\n")


# ---------- 主流程 ----------


def main(argv: list[str] | None = None) -> int:
    for stream in (sys.stdout, sys.stderr):  # 管道输出时避免 GBK 编码炸裂
        try:
            stream.reconfigure(encoding="utf-8", errors="replace")
        except Exception:
            pass
    ap = argparse.ArgumentParser(
        description="发布安全走查扫描器（字面量扫描 + gitignore 门禁 + 历史扫描）",
        epilog="示例：python tools/release_scan.py --repo . --history --json report.json\n"
               "IOC 清单每行一条精确串（特定 IP/用户名；测试可用 TEST-NET 保留段 203.0.113.x）；"
               "该文件与 JSON 报告均含真实命中原文，务必置于 .gitignore 覆盖范围。",
        formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--repo", default=str(REPO_ROOT), help="目标仓库根目录（默认：本脚本所在仓库）")
    ap.add_argument("--ioc-file", help="具体 IOC 清单（每行一条精确串，如特定 IP/用户名），命中即 FAIL；"
                                       "此文件含真实 IOC，应被 .gitignore 挡住，绝不提交")
    ap.add_argument("--allowlist-file", help="误报白名单（每行一个精确字符串），命中行包含任一白名单串即降级 WARN")
    ap.add_argument("--json", help="同时输出 JSON 报告到该路径（ensure_ascii=False）")
    ap.add_argument("--sensitive-paths", default=",".join(DEFAULT_SENSITIVE_PATHS),
                    help="gitignore 门禁路径清单（逗号分隔，支持通配；默认本项目约定五项）")
    ap.add_argument("--history", action="store_true", help="追加历史扫描：全历史大 blob（rev-list+cat-file 批查）")
    ap.add_argument("-S", "--pickaxe", action="store_true",
                    help="对 --ioc-file 清单逐串全历史回溯（git log -S），出现过即 FAIL；需 --ioc-file")
    ap.add_argument("--large-blob-mb", type=float, default=50.0, help="历史大 blob 报告阈值 MB（默认 50）")
    ap.add_argument("--top-n", type=int, default=20, help="历史大 blob 最多列 N 条（默认 20）")
    ap.add_argument("--max-context", type=int, default=60, help="命中上下文截断宽度（默认 60 字符）")
    ap.add_argument("--selftest", action="store_true", help="内置最小自测（临时 mini 仓库断言分类正确）")
    args = ap.parse_args(argv)

    if args.selftest:
        return selftest()

    repo = Path(args.repo).resolve()
    rc, _, err = _git(repo, "rev-parse", "--show-toplevel")
    if rc != 0:
        print(f"错误：{repo} 不是 git 仓库（{err.strip()}）")
        return 2
    iocs = _read_lines(args.ioc_file)
    if args.pickaxe and not iocs:
        print("错误：-S 需要配合 --ioc-file（回溯串从清单读取）")
        return 2
    allow = _read_lines(args.allowlist_file)
    entries = [x.strip() for x in args.sensitive_paths.split(",") if x.strip()]

    print(f"== release_scan @ {repo.as_posix()} ==")
    print(f"    IOC 清单：{len(iocs)} 条    白名单：{len(allow)} 条    门禁路径：{len(entries)} 项")

    # 1) 当前树字面量扫描
    hits, stats = scan_worktree(repo, iocs, allow, args.max_context)
    print(f"\n-- 内容扫描：{stats['files_scanned']} 个跟踪文件"
          f"（二进制跳过 {stats['binary_skipped']}，超大跳过 {stats['too_big_skipped']}）--")
    _print_hits(hits)

    # 2) gitignore 门禁
    gi = check_gitignore(repo, entries)
    print(f"\n-- gitignore 门禁 --")
    for g in gi:
        rule = f"，规则 {g['rules'][0]}" if g["rules"] else ""
        print(f"  [{g['verdict']}] {g['entry']:<16} {g['note']}{rule}")
        if g["tracked"] > 0:
            print(f"         ↑ 被跟踪文件需 git rm --cached 处理后重扫")

    # 3) 历史扫描
    blob_report: dict | None = None
    ioc_hist: list[dict] = []
    if args.history:
        blob_report = scan_history_blobs(repo, args.large_blob_mb, args.top_n)
        print(f"\n-- 历史大 blob（>={args.large_blob_mb:g}MB）：{blob_report['total_over']} 条 --")
        for it in blob_report["items"]:
            print(f"  [WARN] {it['size_mb']:>8.1f}MB  {it['path']}  ({it['sha'][:12]})")
    if args.pickaxe:
        ioc_hist = scan_ioc_history(repo, iocs)
        print(f"\n-- -S 历史回溯：{len(iocs)} 个 IOC，命中 {len(ioc_hist)} 个 --")
        for f in ioc_hist:
            print(f"  [FAIL] IOC「{f['ioc']}」历史出现于 {len(f['commits'])} 个提交：")
            for c in f["commits"][:10]:
                print(f"         {c['hash']} {c['date']} {c['subject']}")

    # 4) 汇总与退出码
    fail_n = (sum(1 for h in hits if h["severity"] == "FAIL")
              + sum(1 for g in gi if g["verdict"] == "FAIL")
              + len(ioc_hist))
    warn_n = (sum(1 for h in hits if h["severity"] == "WARN")
              + sum(1 for g in gi if g["verdict"] == "WARN")
              + (blob_report["total_over"] if blob_report else 0))
    exit_code = 1 if fail_n else 0
    verdict = "存在 FAIL → 发布阻断" if fail_n else ("仅 WARN → 放行，人工复核" if warn_n else "干净 → 放行")
    print(f"\n== 结论：FAIL={fail_n} WARN={warn_n} → 退出码 {exit_code}（{verdict}）==")

    if args.json:
        _write_json(args.json, {
            "tool": "release_scan",
            "repo": repo.as_posix(),
            "generated_at": datetime.now().isoformat(timespec="seconds"),
            "summary": {"fail": fail_n, "warn": warn_n, "exit_code": exit_code, **stats},
            "gitignore": gi,
            "content_hits": hits,
            "history": {"large_blobs": blob_report, "ioc_history": ioc_hist},
        })
        print(f"JSON 报告：{Path(args.json).resolve()}")
    return exit_code


if __name__ == "__main__":
    sys.exit(main())
