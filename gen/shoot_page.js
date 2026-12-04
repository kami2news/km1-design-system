#!/usr/bin/env node
/* 作った画面を目の確認の幅で撮る / Screenshot a page at the widths used for the visual check (AGENTS.md 7)
 使い方 / Usage: node gen/shoot_page.js <ページ.html> [出力フォルダ]
   出力フォルダを省くと、ページと同じ場所の shots/ に置く。
   撮るもの: 320・375・768・1280px のライト、375・1280px のダーク（全体）。375px はタッチ（44px の部品）として開く。
   あわせて調べること: 横のはみ出し、JS のエラー、読み込めなかったファイル。どれかあれば終了コード 1。
 前もって / Prerequisite: (cd gen && npm ci)、Google Chrome（CHROME で場所を指定できる） */
const path = require('path'), fs = require('fs');
const puppeteer = require(path.join(__dirname, 'node_modules', 'puppeteer-core'));
const [file, outArg] = process.argv.slice(2);
if (!file) { console.error('使い方 / usage: node gen/shoot_page.js <page.html> [outdir]'); process.exit(2); }
const page = path.resolve(file), out = path.resolve(outArg || path.join(path.dirname(page), 'shots'));
const chrome = process.env.CHROME || ['/usr/bin/google-chrome', '/usr/bin/chromium', '/usr/bin/chromium-browser',
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'].find(p => fs.existsSync(p));
const SHOTS = [[320, 'light', true], [375, 'light', true], [768, 'light', false], [1280, 'light', false], [375, 'dark', true], [1280, 'dark', false]];
(async () => {
  fs.mkdirSync(out, { recursive: true });
  const b = await puppeteer.launch({ executablePath: chrome, args: ['--no-sandbox'] });
  let bad = 0; const name = path.basename(page, '.html');
  for (const [w, theme, touch] of SHOTS) {
    const p = await b.newPage(); const errs = [];
    p.on('pageerror', e => errs.push('JS: ' + e.message));
    p.on('requestfailed', r => { if (!r.url().startsWith('https://fonts.')) errs.push('読み込めない / failed: ' + r.url()); });
    await p.setViewport({ width: w, height: 800, hasTouch: touch, isMobile: touch });
    await p.emulateMediaFeatures([{ name: 'prefers-color-scheme', value: theme }]);
    await p.goto('file://' + page, { waitUntil: 'load' }); await new Promise(r => setTimeout(r, 600));
    const over = await p.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
    const f = path.join(out, `${name}-${w}-${theme}.png`);
    await p.screenshot({ path: f, fullPage: true });
    const msg = [over > 0 ? `横に ${over}px はみ出し / overflows` : '', ...errs].filter(Boolean);
    console.log(`${msg.length ? 'FAIL' : 'OK  '} ${w}px ${theme}${touch ? '（タッチ）' : ''} → ${path.relative(process.cwd(), f)}${msg.length ? '  ' + msg.join(' / ') : ''}`);
    if (msg.length) bad = 1; await p.close();
  }
  await b.close();
  console.log('撮った画像を全部開いて、AGENTS.md 7 章の 10 項目を見る / open every image and go through AGENTS.md §7');
  process.exit(bad);
})();
