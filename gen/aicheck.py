#!/usr/bin/env python3
"""AI が作ったものを KM1 で調べる / Check AI-made HTML, CSS, JS and Dart against KM1

KM1 の部品の見本ではなく、KM1 を使って「作ったもの」（単体の HTML のアプリ、Flutter の画面など）を調べる。
AI が既定で出しがちな形（グラデーション、大きな丸み、浮いたカード、絵文字、宣伝文句、太字の 700、
決まりの外の値）と、KM1 の数値の決まり（色・文字の大きさ・角丸・4px 刻み・数と単位の空き）を見る。
コードと直し方の一覧は AGENTS.md 6 章。

使い方 / Usage:
  python3 gen/aicheck.py <ファイル>...        # FAIL があれば終了コード 1
  python3 gen/aicheck.py --json <ファイル>...
  python3 gen/aicheck.py --selftest           # 見本（starter/）が通り、悪い例（gen/fixtures/）が捕まるか

- <style data-km1="…"> と <svg data-km1="icons">（km1_single.py が入れる KM1 の部分）は調べない。
- 例外は、その行に `km1-allow: コード 理由` と書く（理由のない例外は認めない）。例: /* km1-allow: RADIUS 写真の丸い切り抜き */
- 機械で見られるところだけを見る。通っても、AGENTS.md 7 章の目の確認は省かない。
"""
import json, os, re, sys

G = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(G)

# ---- KM1 の値 / KM1 values -------------------------------------------------------------------------
def _norm(h):
    h = h.lower().lstrip('#')
    if len(h) in (3, 4): h = ''.join(c * 2 for c in h)
    return h[:6] if len(h) == 8 and h.endswith('ff') else h

TOKCSS = open(os.path.join(ROOT, 'tokens.css'), encoding='utf-8').read()
TOKEN_HEX = {_norm(h) for h in re.findall(r'#([0-9a-fA-F]{3,8})\b', TOKCSS)}
KM1_CLASSES = set(re.findall(r'\.(km1-[a-z0-9_-]+)', open(os.path.join(ROOT, 'components', 'bundle.css'), encoding='utf-8').read()))
KM1_CLASSES |= {'km1-num', 'km1-sr'} | set(re.findall(r'["\' ](km1-[a-z0-9_-]+)', open(os.path.join(ROOT, 'components', 'bundle.js'), encoding='utf-8').read()))
SIZES = {12, 14, 16, 20, 28, 40, 56, 68}            # 型の表（56 は Readout だけ）/ type ramp
RADII = {0, 2, 4, 6, 8, 12, 999, 9999}               # radius-*
SPACE_OK = {0, 1, 2, 6, 10}                           # 4 の倍数のほかに認める値（1px の線・nudge）
DUR_OK = {100, 150, 200, 400, 2400}                   # duration-*
FLOATING = re.compile(r'dialog|drawer|sheet|toast|menu|pop|tip|combo|dropdown|overlay|modal|grabbed|thumb', re.I)
BANNED_FONT = re.compile(r'\b(Inter|Roboto|Poppins|Montserrat|Open Sans|Lato|Nunito|Raleway|Helvetica(?: Neue)?|Arial|Georgia|Times(?: New Roman)?|Playfair[\w ]*|Noto Serif[\w ]*|Shippori[\w ]*|Zen [\w ]+|M PLUS[\w ]*|Kosugi Maru|Klee[\w ]*|Yu Mincho|Hiragino Mincho[\w ]*|MS Mincho|[^\s,"\']*明朝[^,"\']*|cursive|fantasy)\b|(?<![-\w])serif\b')
EMOJI = re.compile('[\U0001F000-\U0001FAFF☀-⛿✂-✒✖-➿⭐⭕️]')
J = '[぀-ヺー-ヿ一-鿿]'
SELF = re.compile(r'クリックできる|操作対象です|ここに(?:本文|テキスト|説明|タイトル)[^。\n]{0,10}|が入ります|サンプル(?:テキスト)?|ダミー|テキスト\s*[0-9０-９]|項目\s*[0-9０-９]|Lorem|ipsum|placeholder text|Example (?:text|title)')
HYPE = re.compile(r'ようこそ|Welcome|さあ、|始めましょう|シームレス|革新的|次世代|パワフル|魔法のよう|かんたんに|簡単に|最高の|究極の|あなただけの|もっと便利に|Let\'s|Get started|Powered by AI')
BTN_BAD = {'やめる', '中止', '取り消し', '取消', 'OK', 'Ok', 'ok', 'はい', 'いいえ', '送信する', 'Submit', 'Click here'}

# ---- 結果 / results --------------------------------------------------------------------------------
HOW = {
    'COLOR': 'KM1 のトークンの色（var(--brand)・var(--ink) など）に置き換える',
    'RAWCOLOR': '同じ値のトークンを var(--…) で書く（値が変わったときに追従しない）',
    'NAMEDCOLOR': 'white・black などの名前の色ではなく var(--surface)・var(--ink) にする',
    'GRADIENT': 'グラデーションは使わない。面は 1 色（surface か brand-band）',
    'GLASS': 'ガラス効果（backdrop-filter）は使わない',
    'SHADOW': '浮いていない面は影ではなく 1px の縁（var(--stroke)）で示す。浮く物は var(--shadow-8/16/28)',
    'TEXTSHADOW': '文字の影は使わない',
    'RADIUS': '角丸は radius-sm 2・md 4・lg 6・xl 8・xxl 12 だけ。カードも 4px',
    'FONTSIZE': '文字の大きさは 12・14・16・20・28・40・68 px だけ（AGENTS.md 3 章の表）',
    'WEIGHT': '太さは 400 と 600 だけ（700・bold は使わない）',
    'FONT': '書体は var(--font-sans)・var(--font-sans-en)・var(--font-mono) だけ。明朝・セリフ・丸ゴシック・手書き風は使わない',
    'FONTRAW': 'font-family は var(--font-sans) などのトークンで書く',
    'SPACE': '余白は 4px 刻み（2・6・10 は決まった場所だけ）。var(--space-*) で書く',
    'SPACERAW': '余白の px をトークン（var(--space-lg) など）に置き換える',
    'MOTION': '動きの時間は var(--duration-faster/fast/normal)（100・150・200 ms）',
    'HOVERMOVE': 'ホバーで持ち上げたり拡大したりしない。面の色（surface-hover）と縁で示す',
    'REDUCED': '@media (prefers-reduced-motion: reduce) で動きを止める',
    'UPPER': '英字を全部大文字にしない（sentence case）',
    'LETTER': '字間を広げない',
    'CENTER': '真ん中寄せを多用しない。空の状態も左寄せ（EmptyState）',
    'LANG': '<html lang="ja"> を付ける（書体と読み上げが切り替わる）',
    'VIEWPORT': '<meta name="viewport" content="width=device-width,initial-scale=1"> を付ける',
    'LIB': 'Tailwind・Bootstrap・Material の部品やアイコンを入れない。KM1 の bundle.css と KM1 アイコン（km1_single.py）を使う',
    'NOKM1': 'KM1 の部品のクラス（km1-btn・km1-list など）を使う。km1_single.py new から始める',
    'PRIMARY': 'primary のボタンは 1 画面に 1 つ。ほかは secondary か subtle',
    'KM1CLASS': 'KM1 にない km1- のクラス。名前を推測せず、node <KM1>/gen/km1_markup.js <部品> で出した HTML のクラスを使う',
    'ICONBTN': '文字のないボタンには aria-label を付ける',
    'ALT': '画像に alt を付ける（飾りは alt=""）',
    'EXAMPLE': '入力の例はプレースホルダに書かず、欄の説明（km1-hint）に「例：」で書く',
    'HEADING': '見出しの段を飛ばさない（h1 → h2 → h3）',
    'CARDGRID': 'カードを並べない。まとまりは見出しの太い罫と行の細い罫で区切る（km1-list・km1-lsec）',
    'EMOJI': '絵文字は使わない。意味が要るなら KM1 アイコン',
    'EXCLAIM': '感嘆符は使わない',
    'BUTTONWORD': 'ボタンは「保存」「予定を削除」のように動詞で、何が起きるかを書く。引き返すのは「キャンセル」「閉じる」「戻る」',
    'LINKTEXT': 'リンクは行き先が分かる言葉にする（「こちら」にしない）',
    'SELF': '部品や見本を説明する文を書かない。本物の内容を書く',
    'HYPE': '宣伝文句・あいさつは書かない。画面の中身を書く',
    'DIGIT': '数と単位・助数詞の間を半角あける（画面では &nbsp; / \\u00a0）',
    'UNITGAP': '数と単位を別の要素に分けるときも間を空ける（数の後ろに &nbsp; を入れるか、km1-fig__unit・km1-readout__unit を使う）',
    'YEN': '金額は「38,400 円」。¥ は付けない',
    'ZEROTIME': '時刻の先頭に 0 を付けない（9:00）',
    'MINUS': '負の数は「−」（U+2212）',
    'DARTICON': 'Icons.* は使わない。Km1BIcon(Km1BIconName.…)',
    'FAB': 'FloatingActionButton は使わない。主ボタンは見出し行の右',
    'DCOLOR': '色は Theme.of(context).extension<Km1Colors>()! から取る',
    'DSHADOW': '浮いていない面に影・elevation を付けない',
    'DNULL': 'onPressed: null で無効にせず、押したときに理由を出す',
    'DSPLASH': '波紋（Ripple）は使わない。テーマの NoSplash のまま',
    'DMATIMPORT': 'Flutter 3.47 から material.dart・cupertino.dart は非推奨。package:material_ui/material_ui.dart（と cupertino_ui）を読む。KM1 のパッケージ v1 は material_ui の型で、混ぜられない（D60）',
    'DPART': 'Flutter 標準の部品より KM1 の部品を先に使う（Card → Km1Card、ListTile → Km1ListItem、ElevatedButton → FilledButton・OutlinedButton・TextButton）',
    'DPAGE': '画面の骨組みは Km1Page（題名の行・まとまりの間 32・幅 720）。AppBar の大きな題名や手書きの Padding で組まない',
}
res = []
def out(lv, code, path, line, msg):
    res.append({'level': lv, 'code': code, 'file': path, 'line': line, 'message': msg, 'fix': HOW.get(code, '')})

def line_of(text, i): return text.count('\n', 0, i) + 1

def allowed(text, i, code):
    s = text.rfind('\n', 0, i) + 1; e = text.find('\n', i); e = len(text) if e < 0 else e
    m = re.search(r'km1-allow:\s*([A-Z, ]+)\s+\S', text[s:e])
    return bool(m and code in re.split(r'[ ,]+', m.group(1)))

def hit(lv, code, path, text, i, msg):
    if not allowed(text, i, code): out(lv, code, path, line_of(text, i), msg)

def mask(text, pattern, flags=re.S):
    """一致した所を同じ長さの空白にする（行番号を保つ）/ blank out matches, keeping line numbers"""
    return re.sub(pattern, lambda m: re.sub(r'[^\n]', ' ', m.group(0)), text, flags=flags)

def pxs(v): return [float(x) for x in re.findall(r'(-?\d+(?:\.\d+)?)px', v)]

# ---- CSS -------------------------------------------------------------------------------------------
def selector_at(css, i):
    o = css.rfind('{', 0, i); c = css.rfind('}', 0, o) if o >= 0 else -1
    return css[c + 1:o].strip() if o >= 0 else ''

def check_css(path, full, regions):
    """regions: [(start, end)] の CSS の範囲 / CSS ranges inside full"""
    raw_space = []; centers = []; has_anim = False
    for s, e in regions:
        css = full[s:e]
        for m in re.finditer(r'#([0-9a-fA-F]{3,8})\b', css):
            i = s + m.start()
            if _norm(m.group(1)) not in TOKEN_HEX: hit('FAIL', 'COLOR', path, full, i, f'KM1 にない色 #{m.group(1)}')
            else: hit('WARN', 'RAWCOLOR', path, full, i, f'色を直に書いている #{m.group(1)}')
        for m in re.finditer(r'(?<![\w-])(color|background(?:-color)?|border(?:-[a-z]+)?-?color|fill|stroke)\s*:\s*(white|black|red|blue|green|purple|violet|gray|grey|orange|yellow|pink|indigo)\b', css, re.I):
            hit('WARN', 'NAMEDCOLOR', path, full, s + m.start(), m.group(0))
        for m in re.finditer(r'(?<!var\()\b(rgba?|hsla?)\(', css):
            hit('WARN', 'RAWCOLOR', path, full, s + m.start(), f'{m.group(1)}() で色を直に書いている')
        for m in re.finditer(r'(?<!repeating-)\b(linear|radial|conic)-gradient\(', css):
            hit('FAIL', 'GRADIENT', path, full, s + m.start(), f'{m.group(1)}-gradient')
        for m in re.finditer(r'backdrop-filter\s*:', css): hit('FAIL', 'GLASS', path, full, s + m.start(), 'backdrop-filter')
        for m in re.finditer(r'(?<![\w-])box-shadow\s*:\s*([^;}]*)', css):
            v = m.group(1).strip(); sel = selector_at(css, m.start())
            if v in ('none', '') or v.startswith('inset') or v.startswith('0 0 0 '): continue
            if not v.startswith('var(--shadow-'):
                hit('FAIL', 'SHADOW', path, full, s + m.start(), f'{sel or "?"} に影 {v[:40]}')
            elif not FLOATING.search(sel):
                hit('WARN', 'SHADOW', path, full, s + m.start(), f'{sel} は浮く物に見えない（{v}）')
        for m in re.finditer(r'text-shadow\s*:\s*(?!none)', css): hit('FAIL', 'TEXTSHADOW', path, full, s + m.start(), 'text-shadow')
        for m in re.finditer(r'border(?:-[a-z]+)*-radius\s*:\s*([^;}]*)', css):
            v = m.group(1)
            if 'var(' in v and not pxs(v): continue
            bad = [p for p in pxs(v) if abs(p) not in RADII]
            if bad: hit('FAIL', 'RADIUS', path, full, s + m.start(), f'角丸 {v.strip()}' + ('（Material 風の大きな丸み）' if max(bad) >= 16 else ''))
            if re.search(r'\d(?:r?em|%)', v) and '50%' not in v: hit('FAIL', 'RADIUS', path, full, s + m.start(), f'角丸 {v.strip()}')
        for m in re.finditer(r'(?<![\w-])font-size\s*:\s*([^;}]*)', css):
            v = m.group(1)
            if v.strip().startswith('var(') or v.strip() in ('inherit', '100%'): continue
            if re.search(r'\d(?:r?em|vw|%)', v): hit('FAIL', 'FONTSIZE', path, full, s + m.start(), f'font-size {v.strip()}（px で型の表から）'); continue
            if any(p not in SIZES for p in pxs(v)): hit('FAIL', 'FONTSIZE', path, full, s + m.start(), f'font-size {v.strip()}')
        for m in re.finditer(r'(?<![\w-])font\s*:\s*(?:italic\s+)?(\d{3}|bold|normal)?\s*(\d+(?:\.\d+)?)px', css):
            if float(m.group(2)) not in SIZES: hit('FAIL', 'FONTSIZE', path, full, s + m.start(), f'font {m.group(2)}px')
            w = m.group(1) or ''
            if w in ('700', '800', '900', 'bold'): hit('FAIL', 'WEIGHT', path, full, s + m.start(), f'font {w}')
            elif w == '500': hit('WARN', 'WEIGHT', path, full, s + m.start(), 'font 500')
        for m in re.finditer(r'font-weight\s*:\s*(\w+)', css):
            w = m.group(1)
            if w in ('700', '800', '900', 'bold', 'bolder'): hit('FAIL', 'WEIGHT', path, full, s + m.start(), f'font-weight {w}')
            elif w in ('500', '300', '200', '100', 'lighter'): hit('WARN', 'WEIGHT', path, full, s + m.start(), f'font-weight {w}（300 は Readout の数字だけ）')
        for m in re.finditer(r'(?<![\w-])font(?:-family)?\s*:\s*([^;}]*)', css):
            v = m.group(1); b = BANNED_FONT.search(re.sub(r'var\([^)]*\)|sans-serif', '', v))
            if b: hit('FAIL', 'FONT', path, full, s + m.start(), f'書体 {b.group(0).strip()}')
            elif 'family' in m.group(0)[:12] and 'var(--font' not in v and v.strip() not in ('inherit',):
                hit('WARN', 'FONTRAW', path, full, s + m.start(), f'font-family {v.strip()[:40]}')
        for m in re.finditer(r'(?<![\w-])(margin|padding|gap|row-gap|column-gap|inset|top|right|bottom|left)(?:-(?:top|right|bottom|left|inline|block)(?:-start|-end)?)?\s*:\s*([^;}]*)', css):
            for p in pxs(m.group(2)):
                a = abs(p)
                if a % 4 and a not in SPACE_OK: hit('FAIL', 'SPACE', path, full, s + m.start(), f'{m.group(0).strip()[:50]}（{p:g}px は 4px 刻みでない）')
                elif a: raw_space.append(s + m.start())
        for m in re.finditer(r'(?<![\w-])(transition|animation)(?:-duration)?\s*:\s*([^;}]*)', css):
            has_anim = has_anim or m.group(1) == 'animation'
            for d, u in re.findall(r'(?<![\w.-])(\d*\.?\d+)(ms|s)\b', m.group(2)):
                ms = float(d) * (1000 if u == 's' else 1)
                if ms and ms not in DUR_OK: hit('WARN', 'MOTION', path, full, s + m.start(), f'{m.group(1)} {d}{u}')
        if '@keyframes' in css: has_anim = True
        for m in re.finditer(r':hover[^{]*\{[^}]*transform\s*:\s*[^;}]*(translate|scale)', css):
            hit('FAIL', 'HOVERMOVE', path, full, s + m.start(), 'ホバーで動かしている')
        for m in re.finditer(r'text-transform\s*:\s*uppercase', css): hit('WARN', 'UPPER', path, full, s + m.start(), 'uppercase')
        for m in re.finditer(r'letter-spacing\s*:\s*(\d*\.?\d+)(em|px)', css):
            if (m.group(2) == 'em' and float(m.group(1)) > 0.04) or (m.group(2) == 'px' and float(m.group(1)) > 0.5):
                hit('WARN', 'LETTER', path, full, s + m.start(), m.group(0))
        centers += [s + m.start() for m in re.finditer(r'text-align\s*:\s*center', css)]
    if has_anim and 'prefers-reduced-motion' not in full:
        out('FAIL', 'REDUCED', path, 1, '動きがあるのに prefers-reduced-motion の指定がない')
    if len(centers) >= 3: out('WARN', 'CENTER', path, line_of(full, centers[0]), f'text-align:center が {len(centers)} か所')
    if len(raw_space) >= 3: out('WARN', 'SPACERAW', path, line_of(full, raw_space[0]), f'余白を px で直に書いている所が {len(raw_space)} か所')

# ---- 文言 / copy -----------------------------------------------------------------------------------
def check_text(path, full, spans):
    """spans: [(start, end)] 画面に出る文字の範囲 / ranges of user-visible text"""
    for s, e in spans:
        t = re.sub(r'\\u00[aA]0|\\u202[fF]|\\xa0|&nbsp;|&#160;|&#x[aA]0;', lambda m: ' ' * len(m.group(0)), full[s:e])   # 改行しない空白の書き方 / NBSP escapes
        for rx, lv, code in ((EMOJI, 'FAIL', 'EMOJI'), (SELF, 'FAIL', 'SELF'), (HYPE, 'WARN', 'HYPE')):
            for m in rx.finditer(t): hit(lv, code, path, full, s + m.start(), f'「{m.group(0)}」')
        for m in re.finditer(rf'(?<={J})[!！]|！', t): hit('WARN', 'EXCLAIM', path, full, s + m.start(), '感嘆符')
        for m in re.finditer(rf'(?:{J}\d|\d{J})', t):
            ctx = t[max(0, m.start() - 12):m.end() + 12]
            if re.search(r'\.(?:csv|pdf|png|jpe?g|xlsx|docx|html|md)', ctx): continue
            hit('FAIL', 'DIGIT', path, full, s + m.start(), f'…{ctx.strip()}…')
        for m in re.finditer(r'[¥￥]', t): hit('FAIL', 'YEN', path, full, s + m.start(), '¥')
        for m in re.finditer(r'(?<![\d:])0\d:[0-5]\d\b', t):
            if re.search(r'value\W{0,4}$', full[max(0, s + m.start() - 16):s + m.start()], re.I): continue   # <input type=time> の値は 09:30 の形
            hit('WARN', 'ZEROTIME', path, full, s + m.start(), m.group(0))
        for m in re.finditer(r'(?<![\w-])-\d[\d,]*(?:\s| |&nbsp;)?円', t): hit('WARN', 'MINUS', path, full, s + m.start(), m.group(0))

UNITS = r'(?:円|件|分|秒|時間|日|週|か月|年|人|回|個|台|枚|冊|本|コマ|点|ページ|字|歩|km|kg|m|g|℃|%|ms|MB|GB)'
UNIT_SPAN = re.compile(r"(?:\d|\)\s*\+\s*['\"])<span\b(?![^>]*class=[\"']km1-)[^>]*>\s*" + UNITS + r"\s*</span>")
def check_unitgap(path, full):
    """「29,800<span>円</span>」「yen(n)+'<span>円</span>'」のように、数のすぐ後ろに単位だけの要素が来る形 / unit-only element glued to a number"""
    for m in UNIT_SPAN.finditer(full):
        hit('FAIL', 'UNITGAP', path, full, m.start(), m.group(0)[:60])

def literal_spans(code, base=0):
    sp = []
    for m in re.finditer(r"'((?:[^'\\\n]|\\.)*)'|\"((?:[^\"\\\n]|\\.)*)\"|`((?:[^`\\]|\\.)*)`", code):
        g = 1 if m.group(1) is not None else 2 if m.group(2) is not None else 3
        sp.append((base + m.start(g), base + m.end(g)))
    return sp

# ---- HTML ------------------------------------------------------------------------------------------
def check_html(path, text):
    full = mask(text, r'<(style|svg)\b[^>]*data-km1="[^"]*"[^>]*>.*?</\1>')
    full = mask(full, r'<!--.*?-->')
    if not re.search(r'<html\b[^>]*\blang\s*=', full, re.I): out('FAIL', 'LANG', path, 1, '<html lang> がない')
    if not re.search(r'name=["\']viewport', full): out('WARN', 'VIEWPORT', path, 1, 'viewport の指定がない')
    for rx, what in ((r'cdn\.tailwindcss|tailwind(?:\.min)?\.css', 'Tailwind'), (r'bootstrap(?:\.min)?\.(?:css|js)', 'Bootstrap'),
                     (r'fonts\.googleapis\.com/icon|material-symbols|material-icons|materialdesignicons|\bmdi-', 'Material のアイコン'),
                     (r'font-?awesome|\bfa-[a-z]', 'Font Awesome'), (r'lucide|heroicons|feather-icons|bootstrap-icons', '他のアイコン集'),
                     (r'class="[^"]*\b(?:rounded-(?:lg|xl|2xl|3xl|full)|shadow-(?:sm|md|lg|xl|2xl)|bg-gradient-to-\w+|from-\w+-\d00|text-\w+-\d00|p[xy]?-\d+)\b', 'Tailwind のクラス')):
        for m in re.finditer(rx, full, re.I): hit('FAIL', 'LIB', path, full, m.start(), what); break
    for m in re.finditer(r'fonts\.googleapis\.com/css2?\?([^"\')]*)', full):
        fams = [f.split(':')[0].replace('+', ' ') for f in re.findall(r'family=([^&]*)', m.group(1))]
        other = [f for f in fams if f not in ('Noto Sans JP', 'Hind')]
        if other: hit('FAIL', 'FONT', path, full, m.start(), 'Google Fonts の ' + '・'.join(other))
    css = [(m.start(1), m.end(1)) for m in re.finditer(r'<style\b[^>]*>(.*?)</style>', full, re.S)]
    css += [(m.start(1), m.end(1)) for m in re.finditer(r'\sstyle\s*=\s*"([^"]*)"', full)]
    n0 = len(res)
    check_css(path, full, css)
    if '@page' in full or 'km1-print' in full:   # 紙の文書は DS1 の型（pt・700）で、DS1 の pdfcheck.py が調べる
        res[n0:] = [r for r in res[n0:] if r['code'] not in ('WEIGHT', 'FONTSIZE')]
    own = {m.group(1) for m in re.finditer(r'\.(km1-[a-z0-9_-]+)', ' '.join(full[a:b] for a, b in css))}   # 画面で定めたクラス
    seen = set()
    for m in re.finditer(r'\bclass(?:Name)?\s*=\s*["\']([^"\']*)["\']', full):
        for c in m.group(1).split():
            if c.startswith('km1-') and c not in KM1_CLASSES and c not in own and c not in seen:
                seen.add(c); hit('FAIL', 'KM1CLASS', path, full, m.start(), c)
    for m in re.finditer(r"classList\.(?:add|toggle|remove)\(\s*['\"](km1-[a-z0-9_-]+)", full):
        c = m.group(1)
        if c not in KM1_CLASSES and c not in own and c not in seen:
            seen.add(c); hit('FAIL', 'KM1CLASS', path, full, m.start(), c)
    if 'km1-' not in full and 'KM1.' not in full: out('WARN', 'NOKM1', path, 1, 'KM1 の部品のクラスを 1 つも使っていない')
    np = len(re.findall(r'km1-btn--primary|appearance\s*:\s*[\'"]primary', full))
    if np > 1: out('WARN', 'PRIMARY', path, 1, f'primary のボタンが {np} 個（ダイアログなど別の画面ならよい）')
    cards = re.findall(r'class="[^"]*\bkm1-card\b(?![^"]*km1-card--accent)[^"]*"', full)
    if len(cards) >= 3: out('WARN', 'CARDGRID', path, 1, f'カードが {len(cards)} 枚')
    for m in re.finditer(r'<button\b([^>]*)>(.*?)</button>', full, re.S):
        label = re.sub(r'<[^>]+>|&nbsp;|\s', '', m.group(2))
        if not label and not re.search(r'aria-label(?:ledby)?\s*=|title\s*=', m.group(1)):
            hit('FAIL', 'ICONBTN', path, full, m.start(), '文字も aria-label もないボタン')
        if label in BTN_BAD: hit('FAIL', 'BUTTONWORD', path, full, m.start(), f'ボタン「{label}」')
    for m in re.finditer(r'<a\b[^>]*>\s*(こちら|ここ|ここをクリック|click here|here)\s*</a>', full, re.I):
        hit('FAIL', 'LINKTEXT', path, full, m.start(), f'リンク「{m.group(1)}」')
    for m in re.finditer(r'<img\b(?![^>]*\balt\s*=)[^>]*>', full): hit('FAIL', 'ALT', path, full, m.start(), '<img> に alt がない')
    for m in re.finditer(r'placeholder\s*[:=]\s*["\']\s*(?:例|e\.g\.)', full): hit('FAIL', 'EXAMPLE', path, full, m.start(), m.group(0))
    lv = [(int(m.group(1)), m.start()) for m in re.finditer(r'<h([1-6])\b', full)]
    for (a, _), (b, i) in zip(lv, lv[1:]):
        if b > a + 1: hit('WARN', 'HEADING', path, full, i, f'h{a} の次が h{b}')
    # 画面に出る文字: タグの外と、script の中の文字列 / visible text and string literals in scripts
    body = mask(full, r'<(script|style|svg)\b[^>]*>.*?</\1>')
    spans = [(m.start(), m.end()) for m in re.finditer(r'>([^<]+)<', body)]
    spans += [(m.start(1), m.end(1)) for m in re.finditer(r'\s(?:aria-label|title|alt|placeholder)\s*=\s*"([^"]*)"', body)]
    for m in re.finditer(r'<script\b(?![^>]*\bsrc=)[^>]*>(.*?)</script>', full, re.S):
        check_js(path, full, m.start(1), m.end(1))
    check_text(path, full, spans)
    check_unitgap(path, full)

def check_js(path, full, s, e):
    code = full[s:e]
    lits = literal_spans(code, s)
    check_text(path, full, lits)
    css_like = [(a, b) for a, b in lits if re.search(r'[a-z-]+\s*:\s*[^;]+', full[a:b]) and re.search(r'px|#[0-9a-f]{3}|gradient|shadow|radius', full[a:b], re.I)]
    check_css(path, full, css_like)
    for m in re.finditer(r'\b(?:borderRadius|fontSize|fontWeight|boxShadow|background)\s*:\s*([\'"]?[^,}\n]+)', code):
        k = m.group(0).split(':')[0].strip(); v = m.group(1).strip('\'" ')
        prop = re.sub(r'([A-Z])', lambda x: '-' + x.group(1).lower(), k)
        tmp = f'{prop}:{v + ("px" if re.fullmatch(r"-?\d+(?:\.\d+)?", v) and prop != "font-weight" else "")};'
        n0 = len(res)
        if allowed(full, s + m.start(), 'ANY'): continue
        check_css(path, tmp, [(0, len(tmp))])
        for r in res[n0:]: r['line'] = line_of(full, s + m.start())
        res[n0:] = [r for r in res[n0:] if not allowed(full, s + m.start(), r['code'])]

# ---- Dart ------------------------------------------------------------------------------------------
def check_dart(path, text):
    full = mask(text, r'//[^\n]*', 0)
    full = mask(full, r'/\*.*?\*/')
    for rx, lv, code, msg in ((r'(?<![\w.])Icons\.\w+', 'FAIL', 'DARTICON', 'Material のアイコン'),
                              (r'FloatingActionButton', 'FAIL', 'FAB', 'FAB'),
                              (r"package:flutter/(?:material|cupertino)\.dart", 'FAIL', 'DMATIMPORT', '非推奨の import'),
                              (r'\b(?:Linear|Radial|Sweep)Gradient\(', 'FAIL', 'GRADIENT', 'グラデーション'),
                              (r'\bBackdropFilter\b|ImageFilter\.blur', 'FAIL', 'GLASS', 'ぼかし'),
                              (r'\bBoxShadow\(|elevation\s*:\s*[1-9]', 'WARN', 'DSHADOW', '影'),
                              (r'onPressed\s*:\s*null', 'WARN', 'DNULL', 'onPressed: null'),
                              (r'InkSplash|InkRipple|InkSparkle', 'FAIL', 'DSPLASH', '波紋'),
                              (r'(?<![\w.])Colors\.(?!transparent\b)\w+', 'FAIL', 'DCOLOR', 'Colors.*'),
                              (r'FontWeight\.(?:w700|w800|w900|bold)', 'FAIL', 'WEIGHT', '太さ 700 以上'),
                              (r'FontWeight\.w500', 'WARN', 'WEIGHT', '太さ 500'),
                              (r'(?<![\w.])Card\(', 'WARN', 'DPART', 'Card'),
                              (r'(?<![\w.])ListTile\(', 'WARN', 'DPART', 'ListTile'),
                              (r'(?<![\w.])ElevatedButton(?:\.icon)?\(', 'WARN', 'DPART', 'ElevatedButton')):
        for m in re.finditer(rx, full): hit(lv, code, path, full, m.start(), f'{msg}: {m.group(0)}')
    for m in re.finditer(r'Color\(0x([0-9A-Fa-f]{8})\)', full):
        if _norm(m.group(1)[2:]) not in TOKEN_HEX: hit('FAIL', 'DCOLOR', path, full, m.start(), f'KM1 にない色 {m.group(0)}')
        else: hit('WARN', 'DCOLOR', path, full, m.start(), f'色を直に書いている {m.group(0)}')
    for m in re.finditer(r'(?:BorderRadius|Radius)\.circular\(\s*(\d+(?:\.\d+)?)\s*\)', full):
        if float(m.group(1)) not in RADII: hit('FAIL', 'RADIUS', path, full, m.start(), m.group(0))
    for m in re.finditer(r'fontSize\s*:\s*(\d+(?:\.\d+)?)', full):
        if float(m.group(1)) not in SIZES: hit('FAIL', 'FONTSIZE', path, full, m.start(), m.group(0))
    for m in re.finditer(r'fontFamily\s*:\s*[\'"]([^\'"]+)', full):
        if BANNED_FONT.search(m.group(1)): hit('FAIL', 'FONT', path, full, m.start(), m.group(1))
        else: hit('WARN', 'FONTRAW', path, full, m.start(), m.group(1))
    for m in re.finditer(r'(?:EdgeInsets\.\w+\(([^)]*)\)|SizedBox\(\s*(?:width|height)\s*:\s*(\d+(?:\.\d+)?))', full):
        nums = [float(x) for x in re.findall(r'(?<![\w.])(\d+(?:\.\d+)?)(?![\w.])', m.group(1) or m.group(2) or '')]
        bad = [n for n in nums if n % 4 and n not in SPACE_OK]
        if bad: hit('FAIL', 'SPACE', path, full, m.start(), f'{m.group(0)[:50]}（{bad[0]:g} は 4 刻みでない）')
    if re.search(r'(?<![\w.])Scaffold\(', full) and 'Km1Page(' not in full:
        out('WARN', 'DPAGE', path, line_of(full, re.search(r'(?<![\w.])Scaffold\(', full).start()), 'Scaffold があるのに Km1Page を使っていない')
    check_text(path, full, literal_spans(full))

# ---- 入口 / entry ----------------------------------------------------------------------------------
def check_file(path):
    text = open(path, encoding='utf-8').read()
    ext = os.path.splitext(path)[1].lower()
    if ext in ('.html', '.htm'): check_html(path, text)
    elif ext == '.css': check_css(path, text, [(0, len(text))])
    elif ext == '.dart': check_dart(path, text)
    elif ext in ('.js', '.jsx', '.ts', '.tsx'): check_js(path, text, 0, len(text))
    else: out('WARN', 'SKIP', path, 1, '調べられない種類のファイル（html・css・js・dart）')

def selftest():
    global res
    ok = True
    import glob
    goods = sorted(glob.glob(os.path.join(ROOT, 'starter', '*.html'))) + sorted(glob.glob(os.path.join(ROOT, 'starter', 'flutter', '*_screen.dart')))
    for good in goods:
        res = []; check_file(good)
        f = [r for r in res if r['level'] in ('FAIL', 'WARN')]
        print(('PASS' if not f else 'FAIL') + f' 見本 {os.path.relpath(good, ROOT)}: FAIL・WARN {len(f)}')
        for r in f: print('   ', r['level'], r['code'], r['line'], r['message'])
        ok &= not f
    for bad in sorted(os.listdir(os.path.join(G, 'fixtures'))):
        p = os.path.join(G, 'fixtures', bad)
        want = set(re.search(r'expect:\s*([A-Z0-9 ,]+)', open(p, encoding='utf-8').read()).group(1).replace(',', ' ').split())
        res = []; check_file(p)
        got = {r['code'] for r in res}
        miss = want - got
        print(('PASS' if not miss else 'FAIL') + f' 悪い例 {bad}: 捕まえた {len(want & got)} / {len(want)}' + (f'、見逃し {sorted(miss)}' if miss else ''))
        ok &= not miss
    return ok

def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    if '--selftest' in sys.argv: sys.exit(0 if selftest() else 1)
    if not args: print(__doc__); sys.exit(2)
    for a in args: check_file(a)
    res.sort(key=lambda r: (r['file'], r['line'], r['level']))
    if '--json' in sys.argv:
        print(json.dumps(res, ensure_ascii=False, indent=1))
    else:
        for r in res:
            print(f"{r['level']:4} {r['code']:10} {os.path.relpath(r['file'])}:{r['line']}  {r['message']}" + (f"\n{'':16}→ {r['fix']}" if r['fix'] else ''))
    nf = sum(r['level'] == 'FAIL' for r in res); nw = sum(r['level'] == 'WARN' for r in res)
    print(f'--- FAIL {nf} / WARN {nw}（機械で見られる所だけ。AGENTS.md 7 章の目の確認も行う）', file=sys.stderr if '--json' in sys.argv else sys.stdout)
    sys.exit(1 if nf else 0)

if __name__ == '__main__':
    main()
