#!/usr/bin/env node
/* 部品の HTML の形を出す / Print the plain HTML that a KM1 component renders
 単体の HTML（React なし）で KM1 の部品を使うとき、bundle.js を読んで DOM を写す代わりに使う（AGENTS.md 5.1）。
 部品の見本（components/<名前>/preview.html）を React で描き、できた DOM を整えて出す。
 アイコンの <svg> は、km1_single.py の埋め込みを指す <use href="#km1-i-名前"/> に置き換える。

 使い方 / Usage:
   node gen/km1_markup.js <部品の名前>        例: node gen/km1_markup.js Readout
   node gen/km1_markup.js --list              見本のある部品の名前
 出したものは形の見本。文言は本物の内容に、id は画面の中で重ならない名前に直して使う。
 JS で動く部品（Dialog・Toast・Tabs など）は、開閉・キーボード操作を自分で書く。その決まりは部品の README.md。
 前もって / Prerequisite: (cd gen && npm ci)、Google Chrome（CHROME で場所を指定できる） */
const path = require('path'), fs = require('fs'), os = require('os');
const ROOT = path.join(__dirname, '..');
const NM = process.env.KM1_NODE_MODULES || path.join(__dirname, 'node_modules');
const puppeteer = require(path.join(NM, 'puppeteer-core'));
const arg = process.argv[2];
const names = fs.readdirSync(path.join(ROOT, 'components')).filter(n => fs.existsSync(path.join(ROOT, 'components', n, 'preview.html'))).sort();
if (!arg || arg === '--list') { console.log(names.join('\n')); process.exit(arg ? 0 : 2); }
const comp = names.find(n => n.toLowerCase() === arg.toLowerCase());
if (!comp) { console.error(`見本のない部品 / no preview: ${arg}（--list で一覧）`); process.exit(2); }

// アイコンの形 → 名前 / icon path → name
const icons = JSON.parse(fs.readFileSync(path.join(ROOT, 'icons', 'km1-icons.json'), 'utf8')).icons;
const byPath = {};
for (const [n, ic] of Object.entries(icons)) {
  for (const [k, d] of Object.entries(ic.paths || {})) byPath[d] = n + (k.endsWith('filled') ? '-filled' : '');
  for (const d of Object.values((ic.b && ic.b.ink) || {})) byPath[d] = n;
}
const chrome = process.env.CHROME || ['/usr/bin/google-chrome', '/usr/bin/chromium', '/usr/bin/chromium-browser',
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'].find(p => fs.existsSync(p));

(async () => {
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'km1-markup-'));
  const body = fs.readFileSync(path.join(ROOT, 'components', comp, 'preview.html'), 'utf8');
  const asset = f => 'file://' + f;
  fs.writeFileSync(path.join(tmp, 'p.html'), `<!doctype html><html lang="ja"><head><meta charset="utf-8">
<link rel="stylesheet" href="${asset(path.join(ROOT, 'tokens.css'))}"><link rel="stylesheet" href="${asset(path.join(ROOT, 'components', 'bundle.css'))}">
<script src="${asset(path.join(NM, 'react', 'umd', 'react.production.min.js'))}"></script>
<script src="${asset(path.join(NM, 'react-dom', 'umd', 'react-dom.production.min.js'))}"></script>
<script src="${asset(path.join(ROOT, 'components', 'bundle.js'))}"></script></head><body>${body}</body></html>`);
  const b = await puppeteer.launch({ executablePath: chrome, args: ['--no-sandbox', '--allow-file-access-from-files'] });
  const p = await b.newPage();
  await p.goto('file://' + path.join(tmp, 'p.html')); await new Promise(r => setTimeout(r, 500));
  const html = await p.evaluate(() => { const r = document.getElementById('r') || document.body;
    r.querySelectorAll('style,script').forEach(e => e.remove()); return r.innerHTML; });
  await b.close(); fs.rmSync(tmp, { recursive: true, force: true });

  // アイコンを <use> に / icons to <use>
  let s = html.replace(/<svg([^>]*)>(.*?)<\/svg>/gs, (m, attrs, inner) => {
    const ds = [...inner.matchAll(/ d="([^"]+)"/g)].map(x => x[1]);
    const name = ds.map(d => byPath[d]).find(Boolean);
    if (!name) return ds.length ? `<svg${attrs}><!-- 部品が描く図形 / drawn by the component --></svg>` : m;
    return `<svg${attrs.replace(/\s(?:fill|stroke)="[^"]*"/g, '')}><use href="#km1-i-${name}"/></svg>`;
  });
  s = s.replace(/&nbsp;/g, '&nbsp;');
  // 字下げ / indent
  const VOID = /^<(input|img|br|hr|meta|link|use|path|stop|col|source)\b/i;
  const out = []; let depth = 0;
  for (const line of s.replace(/>\s*</g, '>\n<').split('\n')) {
    const t = line.trim(); if (!t) continue;
    const tags = t.match(/<\/?[a-z][^>]*>/gi) || [];
    let opens = 0, closes = 0, lead = 0, leading = true;
    for (const g of tags) {
      if (g.startsWith('</')) { closes++; if (leading) lead++; }
      else { leading = false; if (!VOID.test(g) && !g.endsWith('/>')) opens++; }
    }
    out.push('  '.repeat(Math.max(0, depth - lead)) + t);
    depth = Math.max(0, depth + opens - closes);
  }
  console.log(`<!-- ${comp} の見本が描く HTML（KM1 ${new Date().toISOString().slice(0, 10)} の bundle.js から）。文言・id は直して使う。決まりは components/${comp}/README.md -->`);
  console.log(out.join('\n'));
  const used = [...new Set([...s.matchAll(/#km1-i-([a-z0-9-]+?)(?:-filled)?"/g)].map(m => m[1]))];
  if (used.length) console.log(`<!-- 使うアイコン: km1_single.py に --icons ${used.join(',')} -->`);
})();
