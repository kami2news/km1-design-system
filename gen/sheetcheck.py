"""KM1 sheetcheck — トークンの見本の図（assets/tokens/*.png）が tokens.json に追いついているか調べる。
Checks that the token sheet PNGs were regenerated after tokens were added, removed or changed.
図を作り直したら `python3 gen/sheetcheck.py --write` で控えを更新する（node gen/token_sheets.js のあと）。
After `node gen/token_sheets.js`, run with --write to record what the sheets were drawn from."""
import json, hashlib, os, sys
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
STAMP = os.path.join(ROOT, 'assets', 'tokens', 'drawn-from.txt')
t = json.load(open(os.path.join(ROOT, 'tokens.json'), encoding='utf-8'))
src = {k: t[k] for k in ('color', 'type', 'spacing', 'radius', 'shadow', 'size') if k in t}
h = hashlib.sha256(json.dumps(src, sort_keys=True, ensure_ascii=False).encode()).hexdigest()[:16]
if '--write' in sys.argv:
    open(STAMP, 'w').write(h + '\n'); print('sheetcheck: 控えを更新 / stamp written', h); sys.exit(0)
old = open(STAMP).read().strip() if os.path.exists(STAMP) else ''
if old != h:
    print('FAIL KM1-SHEETS トークンが変わったのに見本の図が古い / token sheets are stale: '
          '`node gen/token_sheets.js` のあと `python3 gen/sheetcheck.py --write`、PDF も作り直す')
    sys.exit(1)
print('sheetcheck: 見本の図は最新 / token sheets up to date'); sys.exit(0)
