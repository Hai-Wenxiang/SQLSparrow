# -*- coding: utf-8 -*-
"""发布信息统一检查器 v1：全类扫描（敏感/角色词/措辞/数字/链接/提交元数据）"""
import json
import re
import subprocess
import sys

FAIL = []
WARN = []

# ── 泄密/内部 pattern（FAIL 级）──
FAIL_PATS = re.compile(
    r'ywk|/data2|data/ywk|100\.88\.1\.121|118\.31\.59\.94|39\.96\.204\.226'
    r'|192\.168\.1\.104|DESKTOP-BJ13AUD|yinweikai|MyProj02|ModelData'
    r'|C:\\Users\\Hanshu|fd7a:115c:a1e0::801|Ikun|internal-docs'
    r'|<data-drive>'
    r'|管理机|工厂机|中控机|备用训练|临时机|训练机(?!器)|另一台'
    r'|施工中|work in progress|W1,|（W1'
    r'|sina\.com.*(密码|password)| Ikun123'
)
# 允许豁免（合成数据/合法身份）的路径
EXCLUDE_PATH = ('data/snapshots/', 'data/schemas/', 'internal-docs/', '.env')

files = subprocess.run(['git', 'ls-files'], capture_output=True, text=True).stdout.splitlines()
for f in files:
    if f.startswith(EXCLUDE_PATH):
        continue
    try:
        t = open(f, encoding='utf-8').read()
    except (UnicodeDecodeError, OSError):
        continue
    for i, line in enumerate(t.splitlines(), 1):
        for m in FAIL_PATS.finditer(line):
            FAIL.append(f'{f}:{i} [{m.group(0)}] {line.strip()[:90]}')
    # 本机 残留
    for i, line in enumerate(t.splitlines(), 1):
        if '本机' in line:
            FAIL.append(f'{f}:{i} [本机] {line.strip()[:90]}')

# ── 用户名 hanshu（区别于公开身份 Hai-Wenxiang/Hanshu12138）──
r = subprocess.run(['git', 'grep', '-l', '-i', 'hanshu', '--', ':!data/snapshots', ':!data/schemas'],
                   capture_output=True, text=True)
for f in r.stdout.splitlines():
    WARN.append(f'用户名 hanshu 出现于 {f}（人工判定是否合法上下文）')

# ── 密钥形态 ──
r = subprocess.run(['git', 'grep', '-l', '-E', 'LTAI[A-Z0-9]|AKIA[A-Z0-9]|ghp_[A-Za-z0-9]{20,}|hf_[A-Za-z0-9]{20,}|BEGIN .*PRIVATE KEY',
                    '--', ':!data/snapshots', ':!data/schemas', ':!tests', ':!tools/release_scan.py'], capture_output=True, text=True)
for f in r.stdout.splitlines():
    FAIL.append(f'密钥形态命中: {f}')

# ── 提交元数据（公开仓全部提交）──
r = subprocess.run(['git', 'log', 'origin/main', '--format=%ae|%ce'],
                   capture_output=True, text=True)
bad_mails = set()
for line in r.stdout.splitlines():
    for mail in line.split('|'):
        if mail != 'yinweikai2000@sina.com':
            bad_mails.add(mail)
if bad_mails:
    FAIL.append(f'提交邮箱越界: {bad_mails}')

# ── 中英 README 数字互恰 ──
zh = open('README.md', encoding='utf-8').read()
en = open('docs/README_EN.md', encoding='utf-8').read()
for v in ('51.2', '65.4', '71.2', '76.2', '81.7', '37.5', '80.0', '1.7pp', '85.4', '94.7'):
    inv = (v in zh) ^ (v in en)
    if inv and v not in ('1.7pp',):
        WARN.append(f'数字 {v} 中英单侧出现（zh={v in zh}, en={v in en}）——人工判定')

# ── 链接目标存在性（README/EN/MODEL_CARD 相对链接）──
for doc in ('README.md', 'docs/README_EN.md', 'docs/MODEL_CARD.md'):
    t = open(doc, encoding='utf-8').read()
    for m in re.finditer(r'\]\((\./[^)#]+|[a-z_]+/[^)#]+)\)', t):
        p = m.group(1)
        if p.startswith('./'):
            p = p[2:]
        import os
        if not os.path.exists(p) and not os.path.exists(os.path.join(os.path.dirname(doc), m.group(1))):
            FAIL.append(f'{doc}: 链接目标缺失 {m.group(1)}')

print('=== FAIL ===')
for f in FAIL:
    print(' ✗', f)
print('=== WARN ===')
for w in WARN:
    print(' !', w)
print(f'=== 轮次结论: {"PASS" if not FAIL else "FAIL(" + str(len(FAIL)) + ")"} | warn {len(WARN)} ===')
sys.exit(1 if FAIL else 0)
