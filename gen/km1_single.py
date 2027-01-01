#!/usr/bin/env python3
"""KM1 の単体 HTML を作る・新しくする / Build or refresh a single-file KM1 HTML page

単体の HTML（1 ファイルで動くアプリ・ツール）に、KM1 の値（tokens.css）・部品のクラス（bundle.css）・
B 案のアイコンを埋め込む。埋め込んだ所は <style data-km1="…"> と <svg data-km1="icons"> で囲むので、
あとから KM1 が変わっても --update で中身だけ入れ替えられる。AI が CSS を手で書き起こすと値がずれるので、
必ずこの道具で KM1 の部分を入れる（AGENTS.md 4 章）。

使い方 / Usage:
  python3 gen/km1_single.py new  <出力.html> --title "題名" [--body 中身.html] [--icons add,calendar] [--offline]
  python3 gen/km1_single.py update <ファイル.html> [--icons add,calendar] [--offline]   # KM1 の部分を今の版に
  python3 gen/km1_single.py check  <ファイル.html>                                       # 古ければ終了コード 1
  python3 gen/km1_single.py icons                                                        # 使えるアイコンの名前

- アイコンは <svg class="km1-icon km1-icon--b" width="20" height="20" aria-hidden="true"><use href="#km1-i-add"/></svg> で出す。
- --offline: bundle.css の先頭の Google Fonts の @import を外す（書体は端末の標準のゴシックに落ちる）。
- update は、ページの中で使っている #km1-i-* と、前に --icons で指定した名前（data-icons）を合わせて入れ直す。
  JS で後から出すアイコンは、本文に #km1-i-名前 が無くても --icons で一度指定すれば残る。
"""
import argparse, html, json, os, re, sys

G = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(G)
TOKENS = os.path.join(ROOT, 'tokens.css')
BUNDLE = os.path.join(ROOT, 'components', 'bundle.css')
ICONS = os.path.join(ROOT, 'icons', 'km1-icons.json')
IMPORT = re.compile(r'@import url\("https://fonts\.googleapis\.com[^"]*"\);\s*')
BLOCK = re.compile(r'<(style|svg) data-km1="(tokens|bundle|icons)"[^>]*>.*?</\1>', re.S)


def read(p):
    with open(p, encoding='utf-8') as f: return f.read()


def icon_data():
    d = json.loads(read(ICONS))
    return d['icons'], d.get('aliases', {})


def css_blocks(offline):
    tok = read(TOKENS)
    bun = read(BUNDLE)
    if offline: bun = IMPORT.sub('', bun, count=1)
    return (f'<style data-km1="tokens">\n{tok.strip()}\n</style>',
            f'<style data-km1="bundle"{" data-offline" if offline else ""}>\n{bun.strip()}\n</style>')


def icon_block(names):
    icons, aliases = icon_data()
    out, miss = [], []
    for n in sorted(set(names)):
        key = aliases.get(n, n)
        ic = icons.get(key)
        if not ic: miss.append(n); continue
        b = ic.get('b')
        if b and (b.get('ink') or {}).get('20'):
            parts = []
            if (b.get('tint') or {}).get('20'):
                y0, y1 = b.get('tintY', [2, 18])
                parts.append(f'<linearGradient id="km1-g-{n}" gradientUnits="userSpaceOnUse" x1="0" y1="{y0}" x2="0" y2="{y1}">'
                             '<stop style="stop-color:var(--icon-tint-start)"/><stop offset="1" style="stop-color:var(--icon-tint-end)"/></linearGradient>')
                # <use> の中には外の .km1-icon--b の指定が届かないので、色の段は直接書く / outer selectors don't reach into <use>
                parts.append(f'<path class="km1-tint" d="{b["tint"]["20"]}" fill="url(#km1-g-{n})"/>')
            parts.append(f'<path d="{b["ink"]["20"]}" fill="currentColor"/>')
        else:
            parts = [f'<path d="{ic["paths"]["20-regular"]}" fill="currentColor"/>']
        out.append(f'<symbol id="km1-i-{n}" viewBox="0 0 20 20">{"".join(parts)}</symbol>')
        if ic['paths'].get('20-filled'):
            out.append(f'<symbol id="km1-i-{n}-filled" viewBox="0 0 20 20"><path d="{ic["paths"]["20-filled"]}" fill="currentColor"/></symbol>')
    if miss: sys.exit('KM1 にないアイコン / unknown icons: ' + ', '.join(miss) + '（`km1_single.py icons` で一覧）')
    # display:none だと中の色の段（gradient）が効かないので、大きさ 0 で隠す
    # 指定した名前を data-icons に残す。本文でまだ使っていないアイコンも、update・check で消さない
    return (f'<svg data-km1="icons" data-icons="{",".join(sorted(set(names)))}" aria-hidden="true" focusable="false" width="0" height="0" '
            'style="position:absolute;width:0;height:0;overflow:hidden">' + ''.join(out) + '</svg>')


def used_icons(text):
    return {m.group(1) for m in re.finditer(r'#km1-i-([a-z0-9-]+?)(?:-filled)?["\')]', text)}


def page(title, body, names, offline):
    t, b = css_blocks(offline)
    # 中身の <style> は head に移す / move the fragment's own <style> into <head>
    own = '\n'.join(m.group(0).strip() for m in re.finditer(r'<style(?![^>]*data-km1)[^>]*>.*?</style>', body, re.S))
    body = re.sub(r'\s*<style(?![^>]*data-km1)[^>]*>.*?</style>\s*', '\n', body, flags=re.S)
    # 外枠（.km1-shell・.km1-task、D67）を使う画面は外枠が main を持つので、.app で包まない / shell pages bring their own main
    def wrap(b):
        b = b.strip()
        return b if 'km1-shell' in b or 'km1-task' in b else '<main class="app">\n' + b + '\n</main>'
    return f'''<!doctype html>
<html lang="ja">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{html.escape(title)}</title>
<!-- KM1 の部分（data-km1）は手で直さない。新しくするときは python3 gen/km1_single.py update このファイル -->
{t}
{b}
<style>
/* この画面だけの組み方。値は var(--…) のトークンだけを使う（AGENTS.md 3 章） */
html{{background:var(--surface)}}
body{{margin:0;min-height:100vh;background:var(--surface);color:var(--ink)}}
.app{{box-sizing:border-box;padding:var(--space-xxl) var(--space-lg)}}
@media (min-width:640px){{.app{{padding:var(--space-xxxl) var(--space-xxl)}}}}
</style>
{own}
</head>
<body>
{icon_block(names)}
{wrap(body)}
</body>
</html>
'''


def refresh(text, names, offline):
    t, b = css_blocks(offline)
    rep = {'tokens': t, 'bundle': b, 'icons': icon_block(names)}
    found = set()
    def sub(m):
        found.add(m.group(2)); return rep[m.group(2)]
    text = BLOCK.sub(sub, text)
    lost = {'tokens', 'bundle', 'icons'} - found
    if lost:
        sys.exit('KM1 の部分が見つからない / missing KM1 blocks: ' + ', '.join(sorted(lost)) +
                 '。km1_single.py new で作ったファイルか、<style data-km1="tokens"> などの囲みがあるか確かめる')
    return text


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('cmd', choices=['new', 'update', 'check', 'icons'])
    ap.add_argument('file', nargs='?')
    ap.add_argument('--title', default='')
    ap.add_argument('--body')
    ap.add_argument('--icons', default='')
    ap.add_argument('--offline', action='store_true')
    a = ap.parse_args()
    want = {x.strip() for x in a.icons.split(',') if x.strip()}

    if a.cmd == 'icons':
        icons, aliases = icon_data()
        for k, v in icons.items(): print(f'{k:20} {v["ja"]} / {v["en"]}')
        return
    if not a.file: ap.error('ファイルを指定する / file required')

    if a.cmd == 'new':
        if not a.title: ap.error('--title が要る（画面の中身を表す名前） / --title required')
        body = read(a.body) if a.body else ('<div class="km1-page">\n<div class="km1-page__head"><h1 class="km1-page__title">'
                                            + html.escape(a.title) + '</h1></div>\n</div>')
        text = page(a.title, body, want | used_icons(body), a.offline)
        with open(a.file, 'w', encoding='utf-8') as f: f.write(text)
        print(f'作った / wrote {a.file}')
        return

    text = read(a.file)
    offline = a.offline or 'data-offline' in text
    m = re.search(r'<svg data-km1="icons"[^>]*\bdata-icons="([^"]*)"', text)
    kept = {x for x in (m.group(1).split(',') if m else []) if x}
    names = want | kept | used_icons(BLOCK.sub('', text))
    new = refresh(text, names, offline)
    if a.cmd == 'check':
        if new != text:
            print(f'FAIL {a.file}: KM1 の部分が今の版と違う。python3 gen/km1_single.py update {a.file} / KM1 blocks are stale')
            sys.exit(1)
        print(f'PASS {a.file}: KM1 の部分は今の版')
        return
    with open(a.file, 'w', encoding='utf-8') as f: f.write(new)
    print(f'新しくした / updated {a.file}（アイコン {len(names)} 個）')


if __name__ == '__main__':
    main()
