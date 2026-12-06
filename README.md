# KM1 デザインシステム / KM1 Design System

KM1 は、自分が作るアプリと Web の**画面（UI）**の見た目と使い勝手をそろえるための標準である。目的は使いやすさを上げること。適当に作るとひと目で AI が作ったと分かる画面になり、使う人の嫌悪感につながるので、形の 1 つ 1 つに理由を持たせる。

**位置づけ:** KM1 は個人の標準で、特定の企業・団体の承認を受けたものではない。ライセンスは MIT（`LICENSE`）。第三者の素材の扱いは「表記とライセンス」（`notices.md`）。

## 3 つの標準の分け方 / Scope

2026-12-04 に KM1 を画面専用にし、文書と企画を別の標準に分けた（D58）。

| 標準 | 扱うもの | 場所 |
|---|---|---|
| **KM1**（ここ） | アプリと Web の画面（HTML・React・Flutter・Windows・Android・iOS） | このリポジトリ |
| **DS1** | PDF・Word・PowerPoint（研究発表のスライドを含む）。色と文字の値は KM1 から借りる | [kami2news/ds1-document-standard](https://github.com/kami2news/ds1-document-standard) |
| **KP1** | プロダクトデザイン（何を・誰の・どの場面のために作るか） | [kami2news/kp1-kamiya-product](https://github.com/kami2news/kp1-kamiya-product) |

ゲームの画面と、授業・研究のレポート（RS1）も KM1 の対象外。

説明は日本語で書く。英語は見出しと部品の名前だけ（D42）。数値と単位の間は半角あける。

## KM1 の軸 / The axes

**前提はアクセシビリティ。軸は「見やすい」「わかりやすい」「理由を言える」の 3 つ。** 迷ったら、アクセシビリティ → 見やすい → わかりやすい → 個性 の順で決める。KM1 は 2 層でできていて、土台は確立した規則に従って個性を抑え、その上の味付けの層で KM1 らしさを出す。詳しくは「原則」（`principles.md`）。

## 読む順 / How to read

KM1 は上から順に「画面 → 部品 → 値」の 3 層でできている。新しい製品は KP1 の型を埋めてから KM1 へ進む。

**AI に作らせるとき:** AI は `AGENTS.md`（AI が作るときの入口。読むもの・使える値・やりがちな形と KM1 での形・検査）から読む。Claude は `CLAUDE.md` から同じものを読む。

| 章 | ファイル | 中身 |
|---|---|---|
| AI が作るとき | `AGENTS.md` | 設計メモ・使える値の早見表・AI がやりがちな形と KM1 での形・組み方・検査（D54） |
| 原則 | `principles.md` | 目的・前提・3 つの軸・優先の順番・土台と味付け・従う規格 |
| 画面の組み立て | `patterns.md` | わかりやすさ・画面幅・移動・画面の型・フォーム・状態・待ち時間・動き |
| 部品 | `components/README.md` | 部品のカタログ（各部品の `README.md` に使い方と理由、見本の画像つき）。PDF は別冊「部品カタログ」 |
| 言葉 | `content.md` | 文言・敬体・実行しない側の言葉・数字と日付の書き方 |
| 基礎 | `tokens.md` | 色・文字・余白・角丸・影・線・状態・密度・操作領域・書体 |
| アイコン | `icons.md` | KM1 のアイコンの中身・使い方・描き方、ロゴと表示バッジ |
| プラットフォーム | `platforms.md` | Web・Flutter・WinUI 3・Compose・SwiftUI での使い方と端末ごとの作法 |
| 広告 | `ads.md` | 広告を置かない画面・置き場所と量・「広告」の札と枠・押し間違いを防ぐ・全画面と報酬つきの広告（D67） |
| グラフ | `dataviz.md` | グラフとデータの見せ方（提案） |
| 運用 | `governance.md` | 判断の記録・変え方・互換性・期限・理由の確認 |
| 検証 | `verification.md` | 自動の検査の流し方と記録、実機・読み上げの手順 |
| 対応表 | `coverage.md` | 部品ごとの Web・Flutter・ネイティブの対応 |
| 適用記録 | `adoption.md` | 製品への適用と、足りなかったものの台帳 |
| 仕様案 | `proposals.md` | まだ採用していない部品と値の案 |
| 表記とライセンス | `notices.md` | KM1 と第三者の素材のライセンス、外に配るときの文言 |
| 参考文献 | `references.md` | 決まりの根拠と参考にした資料の一覧（各章の出典はここを指す） |
| 記録 | `m1.md`・`changelog.md` | 過去の統合仕様と変更履歴 |
| 変更の進め方 | `CONTRIBUTING.md` | 変更・公開（Release）の手順 |

## すぐ使う / Quick start

- **Web（React）:** `tokens.css` と `components/bundle.css`・`components/bundle.js` を読み込む。見本のある部品 64 個（公開している部品は全部で 74 個）と、フォームの状態をまとめる `useForm`、選択の状態をまとめる `useSelection` を `window.KM1` に収録。
- **React を使わない単体の HTML:** `python3 gen/km1_single.py new app.html --title "題名" --body 中身.html` で、`tokens.css`・`bundle.css`・使うアイコンを埋め込んだ 1 ファイルを作る。見本は `starter/today.html`。手順は「プラットフォーム」の「Web」と `AGENTS.md` 5 章。
- **作ったものの検査:** `python3 gen/aicheck.py <ファイル>` が、KM1 の値から外れた所と AI がやりがちな形（グラデーション・大きな丸み・浮いたカード・絵文字・宣伝文句など）を、直し方つきで出す。
- **Flutter:** パッケージで入れる。pubspec に `km1: git: {url: https://github.com/kami2news/km1-design-system, path: flutter/km1, ref: km1-flutter-v1.7.0}` と書き、`import 'package:km1/km1.dart';`、`MaterialApp(theme: Km1Theme.light(), darkTheme: Km1Theme.dark())`。詳しくは「プラットフォーム」の「Flutter」。
- **WinUI 3・Jetpack Compose・SwiftUI:** `KM1.xaml`・`Km1Theme.kt`・`KM1Theme.swift`（テーマだけ。実験的）。
- **Word・PowerPoint・PDF:** KM1 ではなく [DS1](https://github.com/kami2news/ds1-document-standard) で作る。
- **値を変える:** `tokens.json` が正本。直したら `gen/` の道具で生成物を作り直し、`bash gen/check_all.sh` で全部の検査を流す（「検証」）。

## ファイル / Files

| 場所 | 内容 |
|---|---|
| `tokens.json` / `tokens.css` | トークン（正本は JSON、CSS は生成物） |
| `dist/tokens/` | W3C Design Tokens（DTCG）形式のトークン。ライトとダークで 1 ファイルずつ（生成物） |
| `components/` | Web の部品（各部品の `README.md` と `preview.html`、`bundle.css`・`bundle.js`・`index.d.ts`）と部品カタログ `components/README.md` |
| `km1_theme.dart` / `km1_widgets.dart` | Flutter のテーマと KM1 専用部品（正本） |
| `flutter/km1/` | Flutter のパッケージ（上の正本とアイコンの写し。`gen/flutter_pkg.py` が作る。版は `flutter/version.json`） |
| `KM1.xaml` / `Km1Theme.kt` / `KM1Theme.swift` | WinUI 3・Jetpack Compose・SwiftUI のテーマ |
| `icons/` | アイコンの元データ・生成物・フォント（`km1-icons.json`、`sprite-20.svg`、`km1_icons.dart`、`km1_icons_b.dart`、`KM1Icons.ttf`）と一覧の図 `icon-list.svg` |
| `assets/tokens/` | トークンの見本の図（「基礎」に掲載） |
| `brand/`・`dist/logo/` | ロゴと表示バッジの生成の道具と、SVG・PNG |
| `dist/` | 配布物: KM1 の冊子の PDF（本編と部品カタログ。組みは DS1 の道具）、`KM1_icons.zip` |
| `gen/` | 生成と検査の道具（`check_all.sh` が入口）。作ったものの検査 `aicheck.py`、単体の HTML を作る `km1_single.py`、部品の HTML を出す `km1_markup.js`、作った画面を撮る `shoot_page.js` |
| `starter/` | 単体の HTML の見本（`today.html`）と、その中身（`src/today.html`） |
| `AGENTS.md`・`CLAUDE.md` | AI が KM1 で作るときの入口 |
| `verify/` | Windows 実機用の検証セット |
| `*.md` | 本編の文書（上の「読む順」） |

**ライセンス:** KM1 は MIT License（`LICENSE`）。アイコンを配るときは、もとにした絵のライセンス `LICENSE-Fluent.txt` も一緒に付ける（「表記とライセンス」）。
