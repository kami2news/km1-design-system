# KM1 を使って作る AI へ / For AI agents

このファイルは、AI（Claude・Copilot・Codex など）が KM1 を読んで画面・文書を作るときの入口である。人が読む本編（`README.md` の「読む順」）は判断の理由まで書いてあり長いので、AI が作るときに外せないことだけを、手順と数値にしてここに集めた。

- **値の正本は `tokens.json`、決まりの正本は各章。** このファイルと各章が食い違ったら各章が正しい。食い違いに気づいたら、作業の最後に報告する。
- **`<KM1>`** は KM1 のリポジトリの場所（このファイルがあるフォルダ）。道具は `<KM1>/gen/`、見本は `<KM1>/starter/` にある。作るものは KM1 のリポジトリの外に置き、道具だけをここから呼ぶ。
- **KM1 そのものを直す作業**（部品・トークン・文書を変える）は、このファイルではなく `CONTRIBUTING.md` と `governance.md` 7 章に従う。

## 1. なぜこのファイルがあるか / Why

適当に作った画面は、ひと目で AI が作ったと分かり、使う人の嫌悪感につながる。AI っぽさの元は 3 つある。

1. **理由のない既定値:** 角の大きな丸み、浮いたカードの影、紫のグラデーション、太字の 700、決まりの外の 15px や 18px。どれも「よく見る形」を平均して出した値で、この画面のために選んだ値ではない。
2. **全部が同じ重さ:** 同じ大きさのカードの並び、真ん中に積んだ見出し・説明・ボタン。どれが大事か分からない。
3. **飾りで中身を埋める:** 絵文字、あいさつ、宣伝文句、部品を説明する文（「ここに説明が入ります」）、アイコンの付けすぎ。

KM1 はこの 3 つを、**値は決まった段からだけ選ぶ・主役を 1 つ決める・本物の内容で書く** の 3 つで消す。迷ったら **アクセシビリティ → 見やすい → わかりやすい → 個性** の順で決める（`principles.md`）。

## 2. 最初に確かめること / Before you start

### 2.1 KM1 の対象か / Scope

| 作るもの | 使う標準 |
|---|---|
| アプリ・ツールの画面（HTML・React・Flutter・Windows・Android・iOS） | **KM1**（このファイル） |
| スライド（研究発表を含む）・Word・PDF | KM1 の対象外。文書の標準 DS1（[ds1-document-standard](https://github.com/kami2news/ds1-document-standard)）で作る |
| 何を・誰のために作るかの企画 | KP1（[kp1-kamiya-product](https://github.com/kami2news/kp1-kamiya-product)）の型を先に埋める |
| ゲームの画面 | KM1 の対象外。ゲームは別の型で作る |
| 授業・研究のレポート | KM1 の対象外。研究レポートの標準（RS1）で作る |

アプリ・ツールは、指定がなければ **Flutter** で作る（スマホ・PC・Web を 1 つで出せるため）。スマホで使わないもの、スマホ版を別に作るものは、単体の HTML でもよい。

### 2.2 読むもの / What to read

全部は読まなくてよい。作るものに合わせて、下の表の「必ず」を読んでから作る。

| 作るもの | 必ず | 必要なら |
|---|---|---|
| どれでも | このファイル、`content.md`（言葉） | `principles.md` |
| 画面（どの端末でも） | `patterns.md` の「わかりやすさ」「案内表示の組み方」「計器が合う所・合わない所」 | 同じ章のフォーム・待ち時間・ダイアログ、`tokens.md` |
| 単体の HTML | 5.1 節、`platforms.md` の「React を使わない単体の HTML」 | 使う部品の `components/<名前>/README.md` |
| React | 5.2 節、使う部品の `components/<名前>/README.md` | `components/index.d.ts` |
| Flutter | 5.3 節、見本 `starter/flutter/today_screen.dart` | `platforms.md` の「Flutter で使う」、`km1_widgets.dart` の冒頭の部品一覧 |
| 新しい製品を一から | KP1 の `product.md`（使う場面 → 要求 → 形） | `adoption.md` |
| アイコンを足す・描く | `icons.md` の 8 章 | — |

### 2.3 設計メモを先に書く / Write the design note first

コードを書く前に、次の 6 行を決めて、返事の最初（またはファイルの先頭のコメント）に書く。決められない行があるなら、作り始めない。見本は `starter/src/today.html` の先頭。

```
主役:        この画面を開いた人が最初に知りたいこと 1 つ（例: 次の予定まであと何分か）
主役の見せ方: 主役の帯 / 計器（Readout・Meter）/ 大きな数字（km1-fig）/ 一覧の先頭 のどれか 1 つ（3.3 節）
次の一歩:     primary のボタン 1 つの言葉（例: 予定を追加）
画面の型:     一覧 → 追加 / 一覧・詳細 / 一覧・まとめて操作 / フォーム / 通信できないとき（patterns.md「画面の型」）
まとまり:     見出しで分ける 2〜4 個のまとまりの名前（例: このあと・締め切り）
使う部品:     km1- のクラスか Km1 の部品の名前。KM1 にない物は「足りない」と書く
```

## 3. 使える値 / Values you may use

ここにない値は使わない。CSS は `var(--…)`、Flutter は `Km1Space`・`Km1Radius`・`Km1Text`・`Km1Colors` で書き、数値を直に書かない。

### 3.1 値の段 / Scales

| 種類 | 使える値 | 使い方 |
|---|---|---|
| 文字の大きさ | 12・14・16・20・28・40・68 px（`Readout` の数字だけ 56） | UI の 1 行 14/20、説明文 14/24、読み物 16/26、小さい字 12/18、見出し 28 → 20 → 16 の 3 段 |
| 文字の太さ | 400・600（`Readout` の数字だけ 300） | 700・bold は使わない |
| 文字の色 | `ink`・`ink-secondary` の 2 段 | 3 段目を作らない。分類色の面の上は補足も `ink` |
| 書体 | `--font-sans`（日本語）・`--font-sans-en`（数字・時刻・英語）・`--font-mono`（コードだけ） | `<html lang="ja">`。明朝・セリフ・丸ゴシック・手書き風・Inter・Roboto は使わない |
| 余白 | 4px 刻み: 4・8・12・16・20・24・32（`space-xs`〜`space-xxxl`）。6・10 はコントロールの内側、2 は詰めた行の中だけ | まとまりの中 4〜12、まとまりの間 32（`space-xxxl`）。中より間を必ず広く |
| 角丸 | 2（札）・4（標準。カード・ボタン・主役の帯）・6（Alert・ポップオーバー）・8（ダイアログ）・12・円（アバター・スイッチだけ） | 16 以上は使わない |
| 線 | 1px（境界）・2px（見出しの下の罫・フォーカス・選択の下線）・4px（外枠で選んでいる移動先の筋）。一覧の分類の帯は 8px で模様つき（D66） | 操作できる物の縁は `stroke-strong` |
| 影 | `shadow-8`（メニュー）・`shadow-16`（ポップオーバー）・`shadow-28`（ダイアログ） | 浮く物だけ。カード・ボタン・一覧には付けない |
| 部品の高さ | PC 32px、タッチ 44px（`--control-height` が自動で切り替わる） | 小さいボタン 24px（タッチでは押せる範囲を 44px に広げる） |
| 動き | 100（色）・150（消える・切り替え）・200（現れる）ms、移動は 8px まで | `prefers-reduced-motion` で止める。ホバーで持ち上げ・拡大しない |
| 1 行の長さ・幅 | 説明文は 40 字（`km1-prose`）、読み物とフォームの列は 720px（`--content-width`）で左寄せ | 広い画面でも真ん中に寄せない |

### 3.2 色 / Color

| 役割 | トークン | 決まり |
|---|---|---|
| 地 | `surface`（白）。アプリの外枠だけ `canvas` | 灰色の地に白いカードを並べない |
| 主役の帯 | `brand-band` の塗り + `on-brand` の文字、帯の中の罫は `on-brand-subtle` | 1 画面に 1 つ。ダークでも明るくしない |
| メインカラー | `brand`（紺 `#10218B`。塗り）・`brand-ink`（文字・リンク）・`brand-stroke`（縁・選択の下線）・`brand-tint`（淡い面） | 1 画面で primary のボタンは 1 つ。紺の文字だけで選択や強調を示さない（面・線・太字と組む） |
| 状態 | `danger`・`danger-ink`（エラー・取り消せない操作・今日明日の締め切り）、`warning-ink`（近い締め切り）、`success-ink`（完了）、`info-ink`（補足） | 色だけで伝えない（アイコンか文言を添える）。塗るのは `danger` と `brand` だけ |
| 分類 | `cat-*` の 18 色（`cat-teal` など） | 一覧の 8px の模様つきの帯（`km1-li__cat km1-pat`＋`data-pattern`、D66）と淡い塗りだけ。文字色・ボタンの塗りにしない。分類名を文字でも書き、模様（`CategoryMark`）も使う |
| 線 | `stroke`・`stroke-subtle`（飾りの境界）、`stroke-strong`（操作できる物の縁） | — |

コントラストは文字 4.5:1、操作の縁・アイコン・フォーカスは 3:1 以上。トークンの組み合わせで作れば満たす。

### 3.3 主役の見せ方 / How to show the main figure

| 主役の数 | 見せ方 | 例 |
|---|---|---|
| 見たら次の行動が決まる数（出発時刻・請求額・残り時間） | 主役の帯 `km1-card km1-card--accent`、数字 68/84（640px 未満は 40/52） | 次の予定まで 55 分 |
| 上限・目標と比べて読む量 | 計器 `Readout`（範囲の中の量は `Meter`） | 今月の支出と予算 |
| ただ大きく見せたい数 | 塗らない `km1-fig`（小見出し 12/18・数字 40/52・単位 20/28） | 今の気温、今月の合計 |
| 数がない画面（予定・一覧・設定・会話） | 一覧の先頭を主役にする。帯も計器も置かない | 今日の予定の一覧 |

帯と計器は 1 画面にどちらか 1 つ。上限か目標を言えない数を計器にしない。

### 3.4 選ぶ部品 / Choosing input controls

各部品の README の決まりを 1 つの表にしたもの。

| 選ぶもの | 部品 |
|---|---|
| その場で効くオン・オフ（設定） | `Switch` |
| 送信してから効くオン・オフ、同意、複数を選ぶ | `Checkbox` |
| 5 件以下から 1 つ（全部見せて比べる） | `RadioGroup` |
| 同じ中身の見せ方・並べ方を 2〜4 個から切り替える（短い言葉） | `Segmented`。見出しは `km1-label` を置き、`aria-labelledby` で結ぶ（Flutter は `Km1Field` で包み、中身の幅にして左に寄せる） |
| 6 件以上から 1 つ | `Select` |
| 数（決まった刻み） | `SpinButton`、範囲の中の量は `Slider` |

- **同じ入力を何度も求めない:** 31 日分を 1 つずつ選ばせる、のような形にしない。よくある値を既定にして、違う所だけ直させる（「平日はすべて夜のみ」を先に選び、違う日だけ変える）。原則の「設定は求める結果から選ばせ、基本の値は初期値にする」（`principles.md` 2.2）。
- **その場で保存される設定の画面:** 確定のボタンを置かない。変えたら効いたことを、スイッチの状態か短い文言で示す。設定は 1 行ずつ「左に名前と説明、右に操作」の一覧（`km1-setrow`・`Km1SettingRow`、D64）で並べ、まとまりは見出しの下の太い罫で分ける（カードや枠で囲まない）。
- **欄の確かめ方:** 欄を離れたときは、その欄だけを確かめる（触っていない欄に先にエラーを出さない）。送信したときは全部を確かめ、`ErrorSummary` を出す（`patterns.md`「入力の確認とエラー」）。

## 4. AI がやりがちな形と、KM1 での形 / Defaults to replace

作り終えたら、この表を上から見直す。左の形が 1 つでも残っていたら直す。

### 4.1 組み方 / Layout

| やりがちな形 | 何がまずいか | KM1 では |
|---|---|---|
| 同じ大きさのカードを 3 つ・4 つ並べたダッシュボード | どれが大事か分からない。どこにでもある管理画面の顔 | 主役を 1 つ（3.3 節）。残りは見出しの太い罫（2px 紺 `brand-stroke`、D66）と行の細い罫（1px `stroke-subtle`）で区切る一覧（`km1-list`・`km1-lsec`） |
| 一覧の 1 行ずつをカードにする | 箱が並んで縦の揃えが崩れる | `km1-li`。時刻は左の列、分類は 8px の模様つきの帯（D66）、状態の札は右端で、縦に一直線にそろえる |
| 真ん中に大きなアイコン・見出し・説明・ボタンを積んだ空の状態やヒーロー | 中身がないのに場所を取る | 中身が入るはずの場所に左寄せで `km1-empty`。何がないかと、本物の次の一歩を書く |
| 画面の上のあいさつ・大きな題名と説明文 | 開いた人が知りたいことではない | 題名の行 `km1-page__head` に、短い題名と「12/2（水）12:05 現在」のような今の状態 |
| primary のボタンがあちこちにある | 次にすることが分からない | primary は 1 つ。ほかは secondary か、アイコンつきの subtle |
| 浮いた丸いボタン（FAB） | Material の形 | 主な追加は題名の行の右の primary（どの幅でも） |
| PC で 720px の 1 列だけを置き、右半分が空く | 作りかけに見える | 移動先が 2 つ以上なら外枠 `.km1-shell`・`Km1Shell`（左に移動の列、右に補助の列。`patterns.md`「アプリの外枠」、D63） |
| 設定の項目を細かく全部並べる | 選ぶ人の負担になる | 求める結果（プリセット）から選ばせ、基本の値は初期値にする |
| 10 秒以上かかる処理にくるくる回る印だけ | いつ終わるか分からない | `Progress` で工程（3〜7 個、利用者の言葉）と時間の見込み |

### 4.2 見た目 / Visuals

| やりがちな形 | KM1 では |
|---|---|
| グラデーション、ガラス効果（`backdrop-filter`）、文字の影 | 使わない。面は `surface` か `brand-band` の 1 色 |
| 紫・水色・ピンクなどの新しい色、`#fff` や `white` を直に書く | 3.2 節のトークンだけ |
| 角丸 12〜24px のカード・ボタン、丸い札 | カード・ボタン・帯は 4px、札は 2px |
| カードの影、ホバーで持ち上がる・大きくなるカード | 影は浮く物だけ。ホバーは面の色（`surface-hover`）と縁で示す |
| 縁と影と色の面と色の文字を全部重ねたお知らせ | 状態の合図は 2〜3 つまで（`km1-alert` の形のまま） |
| 太字 700、英字の全部大文字、字間を広げた小見出し | 600 まで。sentence case。字間はそのまま |
| 15px・18px・22px・24px などの文字 | 3.1 節の 7 つの大きさだけ |
| 絵文字や Material Icons・Font Awesome をアイコン代わりに | KM1 アイコン（B 案）。HTML は `km1_single.py --icons`、Flutter は `Km1BIcon` |
| どの行にも同じアイコンを付ける | アイコンは意味を足す所だけ。分類は帯と分類名で示す |
| 数字をふつうの書体で、桁がずれる | 数字・時刻・日付は `km1-num`（欧文の書体・等幅の数字）。表の数は右寄せ |

### 4.3 言葉 / Copy

| やりがちな言葉 | KM1 では |
|---|---|
| 「ようこそ！」「さあ、始めましょう」「シームレスに」「もっと便利に」 | 書かない。画面の中身（「今日の予定 3 件」）を書く |
| 「ここに説明が入ります」「サンプル」「項目 1」「クリックできるカード」 | 見本や試作でも本物の内容で書く（架空の授業名・店名など） |
| 感嘆符、絵文字、キャラクター口調 | 使わない。敬体（です・ます）、UI の文字は体言止めか動詞 |
| ボタン「OK」「はい」「送信する」「やめる」「中止」 | 動詞で何が起きるか（「保存」「予定を削除」）。引き返すのは「キャンセル」、読むだけの画面を消すのは「閉じる」、前の画面へは「戻る」、済んだ操作は「元に戻す」 |
| 「詳しくはこちら」 | 行き先が分かる言葉（「提出の決まりを見る」） |
| 「3件」「10:00〜12:00まで」「¥38,400」「09:00」「-1,200円」 | 「3 件」（数と単位の間は改行しない空白 `&nbsp;`）・「38,400 円」・「9:00」・「−1,200 円」（U+2212）。日付は「12/2（水）」 |
| 数と単位を別の要素に分けて、間が消える（`29,800<span>円</span>`） | 単位を小さくするときも間を空ける。数の後ろに `&nbsp;` を入れるか、`km1-fig__unit`・`km1-readout__unit` を使う |
| 入力例をプレースホルダに書く | 欄の説明（`km1-hint`）に「例：」で書く |
| エラー「エラーが発生しました」 | 何が起きたか＋どうすればよいかを 1 文で |

### 4.4 Flutter

| やりがちな形 | KM1 では |
|---|---|
| `Icons.add` | `Km1BIcon(Km1BIconName.add)` |
| `FloatingActionButton` | 見出し行の右の `FilledButton`（テーマが KM1 の primary にする） |
| `import 'package:flutter/material.dart';` | `import 'package:material_ui/material_ui.dart';`（Cupertino は `cupertino_ui`） |
| `Colors.blue`・`Color(0xFF…)` | `Theme.of(context).extension<Km1Colors>()!.ink` など |
| `BorderRadius.circular(16)`・`fontSize: 18`・`FontWeight.bold` | `Km1Radius.md`・`Km1Text.body1Strong` など |
| `EdgeInsets.all(18)` | `EdgeInsets.all(Km1Space.lg)` |
| `onPressed: null` で無効にする | 押せる状態のまま、押したら理由を出す |
| `Card(elevation: 4)`・`BoxShadow` | 縁のある `Km1Card`。一覧は `Km1ListItem` と `Km1ListSectionHeader` |
| 波紋（`InkRipple`） | テーマの `NoSplash` のまま |

## 5. 組み方 / How to build

### 5.1 単体の HTML / Single HTML file

**CSS を書き起こさない。** KM1 の値と部品のクラスは道具で埋め込み、自分で書く CSS は主役の帯の中身くらいにとどめる。

```bash
# 1. 中身（<div class="km1-page">…</div>）を書いてから、KM1 の部分を埋め込んだ 1 ファイルを作る
python3 <KM1>/gen/km1_single.py new app.html --title "今日の予定" --body body.html --icons add,calendar
# 2. 直したあと、使ったアイコンを足して KM1 の部分を新しくする（KM1 が更新されたときも同じ）
python3 <KM1>/gen/km1_single.py update app.html
# 3. 検査（6 章）
python3 <KM1>/gen/aicheck.py app.html
```

- `--offline` を付けると Google Fonts を読まない（書体は端末のゴシックに落ちる）。
- アイコンの名前は `python3 <KM1>/gen/km1_single.py icons`。KM1 にない意味が要るときは、近いもので代えずに「足りない」と報告する。
- `--icons` で指定したアイコンは覚えておくので、JS で後から出すアイコンも `update` で消えない。
- 正解の見本は `starter/` に、画面の型ごとにある（中身は `starter/src/`）。作る画面の型に近いものの組み方を写す（形をそのまま写さない）。

  | 画面の型 | 見本 | 見どころ |
  |---|---|---|
  | 一覧（主役の帯つき） | `today.html` | 外枠 `km1-shell`（移動の列・補助の列）、`km1-page`、主役の帯、`km1-lsec`・`km1-li`。帯に出した予定は一覧に繰り返さない（D67） |
  | フォーム | `add_event.html` | 外枠 `km1-shell`、`km1-fgroup`（見出しの下に太い罫）・`km1-field`・横に並べる `km1-radiogroup--inline`・日付と時刻を 1 行にする `km1-frow`、欄を離れたらその欄だけ確かめる、保存で `km1-errsum`、左寄せの `km1-form__actions--start`（D65）。右の列にその日の予定を出し、書いた時刻がすぐ入る。重なりは止めずに知らせる（D67） |
  | 設定（その場で効く） | `settings.html` | 外枠 `km1-shell`、設定の一覧 `km1-setgroup`・`km1-setrow`（左に名前と説明、右に操作。D64）、スイッチの状態の言葉、`km1-seg`（矢印キー）、確定のボタンなし、`<dialog>` の削除の確認、`km1-alert`。右の列の「次に届く通知」が、スイッチに合わせて変わる（D67） |
  | 計器（上限と比べて読む量） | `budget.html` | `km1-readout` を主役に、分類ごとの細い `km1-meter`、超えたら文言でも（同じことを 2 回書かない）。右の列に記録と残り。分類の予算と支出の合計は計器の数と合わせる（D67） |
- 出したり消したりする要素は `hidden` 属性で切り替える（`bundle.css` が `[hidden]` を必ず消す）。`style.display` を書かない。
- 部品のクラス名は推測しない。`km1_markup.js` で出した HTML のものを使う（推測した名前は `aicheck.py` の `KM1CLASS` で止まる）。

よく使う組み方（クラスはこのまま使う。中の文言は本物にする）:

```html
<div class="km1-page">                                <!-- まとまりの間 32px、幅 720px で左寄せ -->
  <header class="km1-page__head">
    <div>
      <h1 class="km1-page__title">今日</h1>
      <p class="km1-page__sub"><span class="km1-num">12/2</span>（水）<span class="km1-num">12:05</span>&nbsp;現在</p>
    </div>
    <div class="km1-page__actions">
      <button type="button" class="km1-btn km1-btn--subtle"><svg class="km1-icon km1-icon--b" width="20" height="20" viewBox="0 0 20 20" focusable="false" aria-hidden="true"><use href="#km1-i-timetable"/></svg>時間割</button>
      <button type="button" class="km1-btn km1-btn--primary">予定を追加</button>
    </div>
  </header>

  <!-- 一覧のまとまり: 見出しの下に 2px の罫、行の間に 1px の罫 -->
  <ul role="list" class="km1-list km1-list--dividers" aria-label="締め切り">
    <li class="km1-lsec">
      <h2 id="sec-due" class="km1-lsec__head"><span class="km1-lsec__title">締め切り</span><span class="km1-lsec__count">3&nbsp;件</span></h2>
      <ul role="list" class="km1-lsec__list" aria-labelledby="sec-due">
        <li class="km1-li km1-li--cat" style="--km1-cat:var(--cat-teal)">
          <div class="km1-li__primary km1-li__primary--static">
            <span class="km1-li__time">12/3</span><span class="km1-li__cat" aria-hidden="true"></span>
            <span class="km1-li__text"><span class="km1-li__title">統計演習 レポート&nbsp;3</span><span class="km1-li__desc">授業　17:00 まで</span></span>
            <span class="km1-li__meta"><span class="km1-badge km1-badge--danger">明日</span></span>
          </div>
        </li>
      </ul>
    </li>
  </ul>
</div>
```

```html
<!-- 入力欄: ラベルは上、例は説明に。エラーは欄の下に何が起きたか＋どうするか -->
<div class="km1-field">
  <label class="km1-label" for="name">名前<span class="km1-req" aria-hidden="true"> ※必須</span></label>
  <span id="name-hint" class="km1-hint">表示名として使われます。例：山田 花子</span>
  <input id="name" class="km1-input" type="text" required aria-describedby="name-hint">
</div>

<!-- お知らせ: 種類の言葉（情報：注意：エラー：成功：）を必ず付ける -->
<div class="km1-alert km1-alert--warning" role="alert">
  <svg class="km1-alert__icon" width="20" height="20" viewBox="0 0 20 20" aria-hidden="true" focusable="false"><use href="#km1-i-status-warning-filled"/></svg>
  <div class="km1-alert__body">
    <p class="km1-alert__title"><span class="km1-alert__kind">注意：</span>提出期限が近づいています</p>
    <div class="km1-alert__text">明日&nbsp;17:00 までに提出してください。</div>
  </div>
</div>

<!-- 空の状態: 左寄せ。何がないかと次の一歩 -->
<div class="km1-empty">
  <h3 class="km1-empty__title">今日の予定はありません</h3>
  <p class="km1-empty__body">明日は&nbsp;9:00 から気象学（W5-201）です。</p>
  <div class="km1-empty__action"><button type="button" class="km1-btn km1-btn--primary">予定を追加</button></div>
</div>

<!-- ただ大きく見せたい数（塗らない） -->
<div class="km1-fig"><span class="km1-fig__label">今月の合計</span><span><span class="km1-fig__value">38,400</span><span class="km1-fig__unit">円</span></span></div>
```

ほかの部品（`Dialog`・`Toast`・`Readout`・`ErrorSummary`・`Tabs`・`Table` など）は、React の部品が描く HTML をそのまま使う。`bundle.js` を読んで写さず、道具で出す:

```bash
node <KM1>/gen/km1_markup.js Readout     # 部品の見本が描く HTML（アイコンは <use href="#km1-i-…"> に置き換え済み）
node <KM1>/gen/km1_markup.js --list      # 部品の名前
```

出た HTML の文言を本物に、id を画面の中で重ならない名前に直して使う。開閉・キーボード操作（`Dialog` の Esc とフォーカスの戻り、`Tabs` の矢印キーなど）は自分で書き、決まりは `components/<名前>/README.md` に従う。クラスを自分で作り足さない。どうしても画面だけの CSS が要るときは、値をトークンだけで書く（`starter/src/today.html` の `.next` が例）。

### 5.2 React

`tokens.css`・`components/bundle.css`・`components/bundle.js` を読み込み、`window.KM1` の部品（`Button`・`Card`・`List`・`ListSection`・`ListItem`・`Badge` など）を使う。画面の例は `components/ScreenToday/preview.html`。部品の props は `components/index.d.ts`。

### 5.3 Flutter

**準備:**
1. KM1 をパッケージで入れる。pubspec の `dependencies` に次を書き、`flutter pub get`。コードは `import 'package:km1/km1.dart';` だけで使える（テーマ・部品・アイコン）。KM1 のファイルをアプリに写さない。
   アプリの Material の部品は `import 'package:material_ui/material_ui.dart';` で読み、pubspec に `material_ui` を入れる。`package:flutter/material.dart` は Flutter 3.47 から非推奨で、型が別なので KM1 と混ぜられない（D60。`aicheck.py` の `DMATIMPORT`）。Flutter は 3.47 以上。

   ```yaml
   km1:
     git:
       url: https://github.com/kami2news/km1-design-system
       path: flutter/km1
       ref: km1-flutter-v1.8.0
   ```
2. 書体は `Noto Sans JP` を pubspec の `fonts`（`family: Noto Sans JP`、太さ 400 と 600）に同梱する。同梱しないときは端末の書体（ヒラギノ角ゴ・Yu Gothic UI・Noto Sans CJK）になり、端末ごとに字幅が変わる（`platforms.md`「書体」）。アイコンのフォントはパッケージに入っているので書かない。
3. `MaterialApp(theme: Km1Theme.light(), darkTheme: Km1Theme.dark(), themeMode: ThemeMode.system)` にする。
4. 目の確認（7 章）は `import 'package:km1/testing.dart';` の `km1SetUpFonts()` と `km1ScreenTests()` を使う。

**正解の見本は `starter/flutter/` に、画面の型ごとにある。** 作る画面の型に近いものの組み方を写す（形をそのまま写さない）。どれも先頭に設計メモがある。見本は KM1 の中で検査するため `import 'km1_widgets.dart';` などで書いてあるので、アプリでは `import 'package:km1/km1.dart';` 1 行に置き換える（`package:material_ui/material_ui.dart` はそのまま）。

| 画面の型 | 見本 | 見どころ |
|---|---|---|
| 一覧（主役の帯つき） | `today_screen.dart` | 外枠 `Km1Shell`、`Km1Page`、主役の帯、見出しの太い罫と行の細い罫、時刻の列・分類の帯・札。帯に出した予定は一覧に繰り返さない（D67） |
| フォーム | `add_event_screen.dart` | 外枠 `Km1Shell`、`Km1FormGroup`・`Km1Field`・`Km1RadioRow`・`Km1FieldRow`、欄を離れたらその欄だけ確かめる、保存で `Km1ErrorSummary`、`Km1FormActions(align: Km1ActionsAlign.start)`（D65）、右の列にその日の予定（D67） |
| 設定（その場で効く） | `settings_screen.dart` | 外枠 `Km1Shell`、`Km1SettingGroup`・`Km1SettingRow`（左に名前と説明、右に操作。D64）、確定のボタンなし、取り消せない削除の確認、`Km1Alert`、右の列に「次に届く通知」（D67） |
| 計器（上限と比べて読む量） | `budget_screen.dart` | `Km1Readout` を主役に、分類ごとの `Km1Meter(compact: true)`、超えたら計器の下に文言で（狭い幅で折れないよう 1 行に）。外枠 `Km1Shell(asideWide: true)` の右に記録と残り、合計は記録から計算（D67） |

**画面の骨組みは `Km1Page`**（HTML の `.km1-page` と同じ）。`AppBar` の大きな題名や、手で書いた `Padding`・`SizedBox` で組まない。

```dart
Scaffold(
  body: SafeArea(
    child: Km1Page(
      title: '今日',
      subtitle: '12/2（水）12:05\u00a0現在',          // 今の状態。説明文は書かない
      actions: [                                       // primary は 1 つ。狭い幅では題名の下の右に回る
        TextButton.icon(onPressed: openTimetable, icon: const Km1BIcon(Km1BIconName.timetable, inherit: true), label: const Text('時間割')),
        FilledButton(onPressed: addEvent, child: const Text('予定を追加')),
      ],
      children: [                                      // まとまり。間は 32。幅 720 で左寄せ
        Km1Card(accent: true, title: '次の予定', child: next),
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Km1ListSectionHeader(title: '締め切り', count: 3),   // 見出しの下に太い罫
          Km1ListItem(time: '12/3', title: '統計演習 レポート\u00a03', description: '授業　17:00 まで',
              category: Km1Category.teal, metaWidget: const Km1Badge('明日', appearance: Km1BadgeAppearance.danger)),
          Divider(height: 1, thickness: 1, color: context.km1.strokeSubtle),   // 行の間に細い罫
          // …
        ]),
      ],
    ),
  ),
)
```

`Km1Page` の中の `Km1ListItem`・`Km1ListSectionHeader` は、左右の余白が 0 になり、題名と縦にそろう。中で `ListView` などが自分で縦に流れるときは `scrollable: false`、表や時間割のように 720 より広く使うときは `wide: true`。

**HTML のクラスと Flutter の部品**（どちらで作っても同じ見た目になる組み合わせ）:

| HTML | Flutter |
|---|---|
| `km1-shell`・`km1-shell__nav`・`km1-shell__main`・`km1-shell__aside` | `Km1Shell(appName:, destinations:, selectedIndex:, onSelect:, body:, aside:)` |
| `km1-page`・`km1-page__head` | `Km1Page` |
| `km1-setgroup`・`km1-setrow`（設定の一覧） | `Km1SettingGroup(title:, children:)`・`Km1SettingRow(title:, description:, control:)`（スイッチは `switchValue:`・`onSwitch:`。アプリ独自のスイッチの絵にするときは `switchBuilder:`） |
| `km1-btn--primary`・`--secondary`・`--subtle` | `FilledButton`・`OutlinedButton`・`TextButton.icon`（subtle はアイコンつき） |
| `km1-card`・`km1-card--accent` | `Km1Card`・`Km1Card(accent: true)` |
| `km1-lsec__head` | `Km1ListSectionHeader` |
| `km1-li`（時刻・分類の帯・札） | `Km1ListItem(time:, category:, metaWidget:)` |
| `km1-badge--danger` など | `Km1Badge(appearance: Km1BadgeAppearance.danger)` |
| `km1-empty` | `Km1EmptyState` |
| `km1-fig`（塗らない大きな数） | `Km1Figure(label:, value:, unit:, caption:)` |
| `km1-alert` | `Km1Alert(status: Km1AlertStatus.warning, title:, body:)` |
| `km1-field`・`km1-input` | `Km1Field(label:, required:, hint:, error:, child: TextField(...))`。赤い縁は `InputDecoration(error: const SizedBox.shrink())`。まとまりは `Km1FormGroup` |
| `km1-errsum` | `Km1ErrorSummary` |
| `km1-radiogroup--inline`・`km1-frow`・`km1-form__actions--start` | `Km1RadioRow`・`Km1FieldRow`・`Km1FormActions(align: Km1ActionsAlign.start)` |
| `km1-select`（6 件以上から 1 つ） | `Km1Select(items:, labelOf:, value:, onChanged:)`。見出しは外の `Km1Field` に |
| `km1-acc`・`km1-toolbar` | `Km1Accordion`・`Km1AccordionItem`・`Km1Toolbar(label:, children:)` |
| `Readout`・`Meter`・`Progress` | `Km1Readout`・`Km1Meter`・`Km1Progress` |
| `km1-link` | `Km1Link('行き先が分かる言葉', onTap:, external:)`。開く処理（`url_launcher` など）は呼ぶ側 |
| KM1 アイコン（`<use href="#km1-i-…">`） | `Km1BIcon(Km1BIconName.…)`。部品の中では `inherit: true` |

- 色は `context.km1`（`Km1Colors`）、余白は `Km1Space`、角丸は `Km1Radius`、文字は `Km1Text`、動きは `Km1Motion`、画面幅は `Km1Breakpoint`。数値を直に書かない。
- 部品は KM1 のもの（一覧は `km1_widgets.dart` の冒頭）を先に使い、ないものだけ Flutter 標準の部品（テーマが KM1 にする）を使う。4.4 節の形を書かない。
- 画面に出す文字の数と単位の間は `\u00a0`（`'3\u00a0件'`）。

**撮る（7 章の目の確認）:** パッケージの `package:km1/testing.dart` を使う。

```dart
// test/screens_test.dart
import 'package:km1/testing.dart';
void main() {
  km1SetUpFonts();
  km1ScreenTests('today', () => const TodayScreen());   // 320・375・768・1280 × ライト・ダーク。例外・はみ出しで失敗
}
```

```bash
KM1_SHOTS=1 KM1_FONT_JP=<Noto Sans JP の ttf・otf・ttc か、そのフォルダ> flutter test --update-goldens
# → test/shots/today_<幅>_<light|dark>.png。全部開いて見る。test/shots/ は .gitignore に入れる
```

`check:` を渡すと、幅ごとの確かめ（題名と一覧の左端がそろう、primary が 1 つ、押す所の高さなど）を足せる。例は `verify/flutter/test/starter_test.dart`。

- **一覧の行の右に置く札は短く:** 全角 4 字まで（「明日」「あと 3 日」。`List` の README、D62）。長い札や、時刻の範囲（「17:00〜21:30」）を題名と並べると 320px で折れる。時刻の範囲は題名に入れ、札は行から外して主役の帯で示す。

### 5.4 PowerPoint・Word・PDF

KM1 の対象外。文書の標準 DS1（https://github.com/kami2news/ds1-document-standard）の `README.md` から読み、DS1 のひな形と検査で作る。色と文字の値は DS1 も KM1 のトークンを使う。

## 6. 渡す前の検査 / Checks before handing over

道具は KM1 のリポジトリの `gen/` にある。作ったものの場所から、KM1 のリポジトリの道具を呼ぶ（`<KM1>` は KM1 のリポジトリの場所）。

```bash
python3 <KM1>/gen/aicheck.py <作ったファイル>...  # HTML・CSS・JS・Dart。FAIL を 0 にする（Flutter は lib/ の自分の .dart を全部）
python3 <KM1>/gen/km1_single.py check <単体の HTML>  # KM1 の部分が今の版か
node <KM1>/gen/shoot_page.js <単体の HTML>        # 7 章の幅とダークで撮る（横のはみ出し・JS のエラーも調べる）
```

- `aicheck.py` の出力は、1 件ごとに「何が外れたか」と「→ 直し方」を出す。コードの意味は 4 章の表と同じ（`COLOR`・`GRADIENT`・`SHADOW`・`RADIUS`・`FONTSIZE`・`WEIGHT`・`FONT`・`SPACE`・`EMOJI`・`HYPE`・`SELF`・`BUTTONWORD`・`DIGIT` など）。
- WARN は直すか、残す理由を報告に書く。理由のある例外は、その行に `km1-allow: コード 理由` と書けば止まらない（例: `/* km1-allow: RADIUS 写真を丸く切り抜く */`）。理由のない `km1-allow` は書かない。
- 検査に通ることと見やすいことは別。7 章の目の確認を必ず行う。

## 7. 目の確認 / Look before you hand over

画面を **320・375・768・1280px** の幅と **ダーク** で撮って見る。Flutter は 5.3 節の「撮る」。単体の HTML は `node <KM1>/gen/shoot_page.js <ファイル>` が、ページと同じ場所の `shots/` に 6 枚撮る（375px はタッチとして 44px の部品で開く）。撮った画像は全部開いて見る。撮るだけで見ないのは、確認したことにならない。撮れない環境なら、撮っていないと報告する。

1. 主役が 1 つで、いちばん大きく濃いか。ほかのまとまりが同じ重さで並んでいないか。
2. 時刻の列・分類の帯・題名・右端の札が、縦に一直線にそろっているか（1px のずれも目立つ組み方）。
3. まとまりの中より、まとまりの間の方が広いか。
4. 同じ値・同じ件を 1 画面に 2 回出していないか（帯と一覧、見出しと計器）。曜日・合計・残りは計算して確かめたか。
5. 文言が全部本物の内容か。部品や画面の説明をしていないか。
6. 状態を色だけで伝えていないか（文言かアイコンがあるか）。
7. 狭い幅で、ボタンの文字が 2 行にならず、横にはみ出していないか。
8. ダークで主役の帯が明るくなっていないか、へこんだ穴のような面がないか。
9. キーボード（Tab・Enter・Esc）だけで全部操作でき、フォーカスが見えるか。
10. 10 秒以上かかる処理に、工程と時間の見込みが出るか。

## 8. 迷ったとき / When unsure

- **KM1 にない部品・値・アイコンが要る:** 決まりの外の値で作らない。いまある部品の組み合わせで作り、報告の「足りなかったもの」に書く（持ち主が `adoption.md` の台帳に入れる）。
- **決まりどうしがぶつかる・判断しきれない:** 優先の順番（アクセシビリティ → 見やすい → わかりやすい → 個性）で仮に決めて作業を続け、最後にまとめて報告する。途中で止めない。
- **依頼が KM1 とぶつかる**（「グラデーションにして」など）: 依頼を先にし、KM1 から外れた所を報告に書く。
- **報告の形:** 「設計メモ（2.3 節）」「検査の結果（FAIL・WARN の数）」「目で確かめた幅」「KM1 から外れた所と理由」「足りなかったもの」。
