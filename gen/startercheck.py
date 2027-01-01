#!/usr/bin/env python3
"""単体の HTML の見本の中身が、starter/src/ と同じか調べる / starter pages must contain their current source body

km1_single.py check は KM1 の部分（CSS・アイコン）が今の版かだけを見る。中身を直して作り直し忘れると、
古い中身のまま検査を通ってしまうので、ここで作り直して比べる。違えば終了コード 1。
usage: python3 gen/startercheck.py
"""
import glob, os, re, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
rd = lambda p: open(p, encoding='utf-8').read()
bad = 0
names = {os.path.basename(p) for p in glob.glob(os.path.join(ROOT, 'starter', 'src', '*.html'))}
pages = {os.path.basename(p) for p in glob.glob(os.path.join(ROOT, 'starter', '*.html'))}
for n in sorted(names | pages):
    if n not in names or n not in pages:
        print(f'FAIL {n}: starter/ と starter/src/ の片方にしかない / only in one place'); bad = 1; continue
    page = rd(os.path.join(ROOT, 'starter', n))
    title = re.search(r'<title>(.*?)</title>', page)[1]
    icons = re.search(r'data-icons="([^"]*)"', page)
    with tempfile.TemporaryDirectory() as d:
        out = os.path.join(d, n)
        cmd = [sys.executable, os.path.join(ROOT, 'gen', 'km1_single.py'), 'new', out, '--title', title, '--body', os.path.join(ROOT, 'starter', 'src', n)]
        subprocess.run(cmd + (['--icons', icons[1].replace(' ', ',')] if icons and icons[1].strip() else []), check=True, stdout=subprocess.DEVNULL)
        if rd(out) != page:
            print(f'FAIL {n}: 中身が starter/src/ と違う。km1_single.py new で作り直す / body is stale'); bad = 1
print(f'startercheck: {len(names)} 枚、FAIL {bad} / {len(names)} pages')
sys.exit(bad)
