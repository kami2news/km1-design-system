"""KM1 csscheck — bundle.css で、部品の根の class が二か所で定義されていないか調べる。
Checks that a component root class (.km1-x, no __ or --) is defined in only one place in bundle.css.
二つ目の定義は、別の部品が同じ名前を使ってしまった印（例: Pagination と PeriodPager の .km1-pager）。
A second definition usually means two components picked the same name.
意図して上書きしているものは ALLOW に理由と一緒に書く / intentional overrides go in ALLOW with a reason."""
import re, sys, os, collections
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
ALLOW = {
    '.km1-btn': 'D47 の見た目の上書き / D47 visual override',
    '.km1-btn--sm': 'D47 の見た目の上書き / D47 visual override',
    '.km1-btn--danger': 'D47 の見た目の上書き / D47 visual override',
    '.km1-hint': 'フォームの補足の上書き / form hint override',
    '.km1-card': 'D47 の見た目の上書き / D47 visual override',
}
def strip_at(t):
    t = re.sub(r'/\*.*?\*/', '', t, flags=re.S); out = []; i = 0
    while i < len(t):
        if t[i] == '@':
            j = t.find('{', i); d = 1; k = j + 1
            while d and k < len(t): d += (t[k] == '{') - (t[k] == '}'); k += 1
            i = k; continue
        out.append(t[i]); i += 1
    return ''.join(out)
css = strip_at(open(os.path.join(ROOT, 'components', 'bundle.css'), encoding='utf-8').read())
cnt = collections.Counter()
for m in re.finditer(r'([^{}]+)\{[^}]*\}', css):
    for sel in m.group(1).split(','):
        sel = sel.strip()
        if re.fullmatch(r'\.km1-[a-z0-9]+(?:-[a-z0-9]+)*(?:--[a-z0-9-]+)?', sel): cnt[sel] += 1
bad = [k for k, v in cnt.items() if v > 1 and k not in ALLOW]
for k in bad: print('FAIL KM1-CSSDUP', k, '— 二か所で定義 / defined twice')
print(f'csscheck: {len(cnt)} 個の class、FAIL {len(bad)} / {len(cnt)} classes, FAIL {len(bad)}')
sys.exit(1 if bad else 0)
