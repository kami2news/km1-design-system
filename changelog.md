# 変更履歴 / Changelog

## 2027-01-01 — 画面の顔を変える（D67〜D75、提案）/ A new face for screens (proposed)

KM1 で作った画面がどれも同じ顔で、AI が作ったように見えたため、飾りではなく組み方を変えた。

- **刷り色:** `form-rule`・`form-rule-strong`・`form-cell` を足した。一覧・設定・記入欄・表・時間の目盛りの罫と見出しのセルに使う（前は `stroke` と灰色のセル）。
- **外枠（既定の見た目が変わる）:** `.km1-shell`・`Km1Shell` は、1024px 以上で左の淡い列をやめ、上に移動先の 1 行（44px。左端に紺の名札）。1 つの作業だけの画面に `.km1-task`・`Km1Task` を足した。Flutter の `Km1Shell.sidebarWidth`・`asideWidth`・`asideWidthWide` を消し、`barHeight` を足した。
- **左の筋をやめた:** `TimeGrid`・`Timetable` の予定、一覧で選んだ行、縦の `Nav`、`ErrorSummary`。縁は 4 辺とも 1px。
- **面:** `.km1-panes`（`--2`・`--main`・`--index`）・`.km1-pane`、Flutter の `Km1Panes`・`Km1Pane`・`Km1PaneHead`。面の頭は 20/28。`Km1Pane` は題名を省ける（`semanticLabel`）、高さいっぱいに伸ばせる（`fill`）。
- **見出しセル:** 一覧（`.km1-lsec`・`Km1ListGroup`）、設定（`.km1-setgroup`・`Km1SettingGroup`）、フォーム（`.km1-form--cells`・`Km1FormCells`）、項目と中身（`.km1-cells`）、表の見出しの行。見出しの下の太い紺の罫はなくした。
- **行:** 面の中では 1 段。時刻は 14/20 の右寄せ。いま・次の行は `.km1-li--now`・`Km1ListItem(now: true)`。
- **`TimeGrid`:** `flush`（面の中に 1 日分）、`state`（済み・次）、`until`（残り。時間と分への直しは部品がする）、`showFree`（空きの長さ）、Flutter の `onPick`（空いている所を押す）と `till`（日をまたぐ予定の終わり）。入りきらない行はつぶさずに隠し、場所を時刻より先に出す。
- **読む・答える:** `.km1-read`・`.km1-read__lead`。
- **見本:** 今日（手帳の見開き）・予定を追加（申込書と、その日の目盛り）・設定（次に届く通知つき）・家計簿（通帳）・問題を解く（問題集の見開き）を組み直した。HTML と Flutter の両方。数字は計算して合わせ、空・長い・多い・重なる・日をまたぐ中身でも崩れないことを試験にした。
- **見本の日付の間違い:** `ScreenAddEvent`・`Dialog`・`Card` の見本で、曜日が日付と合っていなかった。直した。
- **見本の検査:** `gen/startercheck.py` を足した。`starter/*.html` の中身が `starter/src/` と同じかを見る（`budget.html` の中身が古いまま検査を通っていた）。
- **Flutter のパッケージ:** 2.0.0（既定の見た目と定数が変わるため）。前の見た目で使うアプリは `km1-flutter-v1.7.0` に固定したままでよい。

## 2026-12-05 — Flutter の △ の部品を上げる、2 段目（G3）/ Flutter parity, part 2

- **`Km1Accordion`・`Km1AccordionItem`:** 細い罫で区切り、左の山形が開くと下を向く。見出しは 14/20・600、読み上げに開閉の状態。
- **`Km1Toolbar`:** 縁と角丸 4 の帯。左右の矢印キーで中を移り、読み上げの名前を付ける。
- **テーマ:** スライダー（4px の線、白い丸に 2px の紺の縁のつまみ `Km1SliderThumb`）、回る印と線の進み具合（紺と stroke）。
- **対応表:** `Slider`・`Accordion`・`Toolbar` を ◎、`Spinner` を ◯。残る △ は `Combobox` だけ。
- **Flutter のパッケージ:** 1.7.0。

## 2026-12-05 — Flutter の △ の部品を上げる（G2・G3）/ Flutter parity

- **入力欄の縁:** テーマの縁を `Km1InputBorder` に（4 辺は stroke、下辺だけ strokeStrong、フォーカスで 2px の brandStroke。Web の `.km1-input` と同じ）。G2 を解消。
- **`Km1Select`:** 6 件以上から 1 つを選ぶ欄。`DropdownMenu` を KM1 の縁・山形のアイコン・一覧にしたもの。
- **浮く物のテーマ:** `menuTheme`・`dropdownMenuTheme`・`menuButtonTheme`・`popupMenuTheme`・`tooltipTheme`（面 surface・縁 stroke・角丸 4・項目の高さ・12px の文字）。
- **対応表:** `Input`・`Select`・`Nav` を ◎、`Menu`・`Popover`・`Tooltip` を ◯ に。
- **Flutter のパッケージ:** 1.6.0。

## 2026-12-05 — 設定の行のスイッチの絵をアプリの部品に替える / Km1SettingRow.switchBuilder

- **`Km1SettingRow(switchBuilder:)`:** スイッチの絵だけをアプリの部品に替える（独自のテーマのスイッチを持つアプリ向け。スケジュール確認アプリで、設定のスイッチだけほかと形が違ったため）。状態の言葉・行のどこでも押せること・読み上げの状態（toggled）は KM1 が付ける。
- **Flutter のパッケージ:** 1.5.0。

## 2026-12-04 — KM1 の紺の筋と分類の模様（D66）/ Navy rules and category patterns

- **紺の筋:** `.km1-lsec__head`・`.km1-fgroup__title`・`.km1-setgroup__title` と Flutter の見出しの太い罫を `brand-stroke` に。外枠の左の列で選んでいる移動先に紺の筋（Flutter は前から）。
- **分類の模様:** `.km1-li__cat` を 8×20px にし、`km1-pat`＋`data-pattern` で模様。React `ListItem` は分類色から自動（`pattern` で変更、`KM1.categoryPattern`）。Flutter `Km1ListItem` も自動（`categoryPattern`、`km1PatternFor`）。
- **Flutter のパッケージ:** 1.4.0。

## 2026-12-04 — 画面のフォームを詰める（D65）/ Tighter page forms

- **まとまり:** `.km1-fgroup__title`・`Km1FormGroup` の見出しの下に太い罫。グループの間 48→32px、欄の間 24→20px。
- **横に並べる選択肢:** `.km1-radiogroup--inline`（React `RadioGroup inline`）・`Km1RadioRow`。
- **短い欄を 1 行に:** `.km1-frow`・`.km1-frow__sep`・`.km1-frow__errors`・`.km1-input--date`・`.km1-input--time`、Flutter `Km1FieldRow`。
- **ボタン:** 画面のフォームは左寄せで主ボタンが先（`.km1-form__actions--start`・`FormActions align="start"`・`Km1FormActions(align: Km1ActionsAlign.start)`）。既定（右寄せ）は変えない。
- **見本:** `starter/add_event.html`・`add_event_screen.dart` を外枠に入れ、日付と時刻は端末の入力欄に。
- **Flutter のパッケージ:** 1.3.0。

## 2026-12-04 — 設定の一覧（D64）/ Settings list

- **設定の一覧:** Web の `.km1-setgroup`・`.km1-setrow`（`__text`・`__name`・`__desc`・`__control`・`__switch`）と Flutter の `Km1SettingGroup`・`Km1SettingRow`。1 行ずつ左に名前と説明、右に操作。見出しの下に太い罫、行の間に細い罫。狭い列ではスイッチ以外の操作が下に回る。
- **見本:** `starter/settings.html` と `starter/flutter/settings_screen.dart` を外枠と設定の一覧で組み直した。
- **Flutter のパッケージ:** 1.2.0。

## 2026-12-04 — アプリの外枠（D63）/ App shell

- **外枠:** Web の `.km1-shell`（`__nav`・`__main`・`__aside`、`--aside`）と Flutter の `Km1Shell`・`Km1ShellDestination`。1024px 以上は左に移動の列（240）、右に補助の列（280、1366px 以上は 320）。1024px 未満は下に移動のタブ。PC で画面の半分が空いていたのを直した。
- **見本:** `starter/today.html` と `starter/flutter/today_screen.dart` を外枠に入れた（補助の列は「明日の予定」）。主役の帯は、外枠の中では中身の列の幅で切り替える（`@container`）。
- **道具:** `km1_single.py` は、外枠を使う画面を `.app` で包まない。
- **部品の直し:** `Km1ListSectionHeader` の見出しが狭い列ではみ出していたので、省略して収めるようにした。
- **決まり:** 主な追加のボタンはどの幅でも題名の行の右（`patterns.md`「ナビゲーション」を直した）。
- **Flutter のパッケージ:** 1.1.0（`Km1Shell` を足した）。

## 2026-12-04 — 曖昧だった決まりを 3 つ決める（D62）/ Three rules settled

- **一覧の札:** 右端の札は全角 4 字まで。時刻の範囲や長い状態は題名か説明へ（A15）。
- **削除の確認の強さ:** 元に戻せるなら確認なしで `Toast` の「元に戻す」、元に戻せない 1〜数件は確認のダイアログ、元に戻せず大量か共有のものは名前を打たせる（A12）。
- **文字の大きさの設定:** OS の設定を先に。アプリに置くなら 100・115・130・150% の 4 段を `Segmented` で選び、OS の倍率に掛ける（A11）。

## 2026-12-04 — アイコンを 5 つ足す（D61）/ Five new icons

- `video-call`（ビデオ会議）・`devices`（端末）・`task-open`（未完了の丸）・`find-time`（空き時間を探す）・`repeat`（繰り返し）。適用の台帳の A5〜A9 を解消。全部で 155 個。
- Web（`bundle.js`）・Flutter（`Km1BIconName`・`Km1Icons`、パッケージ）・配布の zip・一覧の図をまとめて作り直した。
- `iconcheck.py` が `material_ui`・`cupertino_ui` の import を外のものとして扱うようにした（D60 の後に組み立てが落ちていた）。

## 2026-12-04 — material_ui に移す（D60）/ Migrate to material_ui

- **移行:** Flutter 3.47 から非推奨の `package:flutter/material.dart`・`cupertino.dart` をやめ、`package:material_ui/material_ui.dart`・`cupertino_ui` を読む。正本（`km1_theme.dart`・`km1_widgets.dart`・アイコン）、見本、検証アプリ、パッケージをまとめて移した。`Radio.groupValue` の非推奨も `RadioGroup` に直し、解析の指摘は 0 件になった。
- **パッケージ v1.0.0:** Flutter 3.47 以上。アプリも `material_ui` を読む必要がある（`material.dart` の `ThemeData` とは別の型で混ぜられない）。移していないアプリはタグ `km1-flutter-v0.1.0` を使いつづけられる。
- **検査:** `aicheck.py` に `DMATIMPORT`（`material.dart`・`cupertino.dart` の import を落とす）。CI の `flutter analyze` は「情報」でも落とす。
- **台帳:** A14 を解消。

## 2026-12-04 — Flutter のパッケージ（D59）/ Flutter package

- **パッケージ `flutter/km1`:** アプリの pubspec に git の依存で書けば、`import 'package:km1/km1.dart';` でテーマ・部品・アイコンが使える。ファイルを手で写す必要がなくなった。版は `flutter/version.json`（今は 0.1.0）、タグ `km1-flutter-v0.1.0` で固定する。
- **アイコンのフォント:** パッケージの中から読む（`fontPackage: 'km1'`）。アプリの pubspec にアイコンのフォントを書かない。
- **目の確認の道具:** `starter/flutter/km1_shots.dart` を写す代わりに `package:km1/testing.dart`。
- **作り方と検査:** パッケージは直下の正本の写しで、`gen/flutter_pkg.py` が作る。`check_all.sh` が古さを止め、CI がパッケージの解析とテスト（依存として入れたときに使えるか）を流す。
- **これから:** `material_ui` への移行（A14）は v1.0.0 で行う。`material_ui` と `material.dart` の `ThemeData` は別の型で混ぜられないので、アプリは v1.0.0 に上げるときに `import` をまとめて置き換える。

## 2026-12-04 — KM1 を画面専用にし、DS1 と KP1 を分けた（D58）/ KM1 is now UI-only

- **範囲:** KM1 はアプリと Web の画面（UI）だけを扱う。
- **DS1（文書の標準）:** PDF・Word・PowerPoint の規定と道具を https://github.com/kami2news/ds1-document-standard に移した。`documents.md`（KM1-DOC-001）→ DS1 の `pdf.md`（DS1-001）、`office.md`（KM1-DOC-002・003）→ DS1 の `office.md`（DS1-002・003）。`office/`・`pdf/`、ひな形と見本（`KM1_文書.dotx` → `DS1_文書.dotx`、`KM1_スライド.potx` → `DS1_スライド.potx` ほか）、`KM1_表示バッジ.pptx`、`KM1_グラフの模様.zip` も DS1 へ。
- **KP1（プロダクトデザイン）:** `product.md` を https://github.com/kami2news/kp1-kamiya-product に移した（KP1-001）。
- **KM1 の冊子の PDF:** 本編から「プロダクトデザイン」「PDF」「Word と PowerPoint」の章を外して作り直した。PDF の組みと検査は DS1 の道具を使う（`DS1_DIR`、既定は隣の `../ds1-document-standard`）。
- **検査:** `check_all.sh` と CI から Office と PDF の作った例の検査を外した（DS1 で流す）。KM1 の冊子の PDF の検査は DS1 の `pdfcheck.py` で流す。

## 2026-12-04 — 計器の画面の見本 / Gauge starters

- **見本「今月の支出」:** Flutter の `starter/flutter/budget_screen.dart` と単体 HTML の `starter/budget.html`。主役は予算に対する支出の計器（`Km1Readout`・`km1-readout`）で、主役の帯は置かない。分類ごとの予算は細い計器（`Km1Meter(compact: true)`・`km1-meter--compact`）、予算を超えた分類は計器の下に「予算超え 2,800 円」と文言でも書く（値の横に重ねて書かない）。最近の記録は一覧で、金額は本文の大きさ・等幅の数字。
- **これで見本は 4 つの型（一覧・フォーム・設定・計器）**を、Flutter と単体 HTML の両方にそろえた。`AGENTS.md` の見本の表に足した。
- 確かめたこと: Flutter は 4 つの幅とダークで例外・はみ出しなし（作る途中で 320・375px の行のはみ出しを見つけて直した）、超えた分類の文言。HTML は aicheck FAIL・WARN 0、axe 違反 0、6 つの幅とテーマではみ出しなし。

## 2026-12-04 — Flutter の見本を画面の型ごとに・Km1Link（D57）/ Flutter starters per screen type

- **`Km1Link`:** いつも下線のリンク（ホバーで線が太く、フォーカスは 2 の枠、押す所の高さは端末の決まり、別の画面で開くときはアイコンと読み上げの注記）。開く処理は呼ぶ側。`coverage.md` G1 を解消。Flutter の KM1 専用の部品は 53。
- **見本 `starter/flutter/add_event_screen.dart`（フォーム）:** `Km1Field`・`Km1FormGroup`・`Km1FormGrid`・`Km1FormActions`。欄を離れたらその欄だけ確かめ、直している最中は毎回確かめ、保存で全部を確かめて `Km1ErrorSummary` を出す。種類は 4 つなのでラジオ（`RadioGroup`、Flutter 3.35 以降）。
- **見本 `starter/flutter/settings_screen.dart`（設定）:** 1 行ずつ「名前と説明」＋スイッチ（行を押しても切り替わる）、`Km1Segmented` は `Km1Field` で見える見出しを付けて中身の幅に、確定のボタンは置かない、取り消せない削除は見出しに対象の名前・実行は danger・フォーカスはキャンセルから、済んだら `Km1Alert`。
- **`AGENTS.md` 5.3:** 見本を画面の型ごとの表にし、HTML のクラスとの対応表に `km1-link` を足した。
- **単体 HTML の見本も型ごとに:** `starter/add_event.html`（フォーム）と `starter/settings.html`（設定）を足した。Flutter の見本と同じ画面・同じ決まりで組み、`aicheck.py` FAIL・WARN 0、axe の違反 0、6 つの幅とテーマではみ出しなし、操作（欄ごとの確かめ・保存で一覧・スイッチ・矢印キーの切り替え・削除の確認と Esc でフォーカスが戻る）を確かめた。
- **`bundle.css`:** `[hidden]` を必ず消す（`km1-alert`・`km1-errsum` などが display を持つので、`hidden` 属性が効かず最初から出ていた）。欄の中の `km1-seg` は中身の幅にする（右に空の枠が広がっていた）。`km1_single.py` の土台は `html` にも面の色を塗る。
- **`aicheck.py` の `KM1CLASS`:** `bundle.css`・`bundle.js` にない `km1-` のクラスを止める（見本を作る途中で `km1-formgrid` と推測して外した。正しくは `km1-fgrid`）。`--selftest` は `starter/` の見本すべて（HTML と Flutter）が FAIL・WARN 0 かも見る。
- **CI:** `starter/flutter/*_screen.dart` を検証アプリに写す。`verify/flutter/test/starters_test.dart` が 4 つの幅とダーク・確かめ方・その場で効く設定・削除の確認・リンクの読み上げを見る。

## 2026-12-04 — Flutter での AI の試しで見つけた所を直す（D56）/ Fixes from the Flutter trial

- **試し:** 別の AI（Sonnet・Haiku）に、`AGENTS.md` のことは伝えずに KM1 のリポジトリだけを渡し、Flutter で「立て替え精算」（2 画面）と「今週のシフト」を作らせた。2 つとも `AGENTS.md` を見つけ、`Km1Page` と見本の組み方で作り、`aicheck.py` は FAIL 0・WARN 0 だった。外れたのは下の所。
- **`Km1Figure`・`Km1Field`:** HTML の `.km1-fig`（塗らない大きな数）と `.km1-field`（ラベル・補足・欄・エラー）を Flutter にも足した。2 つとも自作していた。Flutter の KM1 専用の部品は 52。
- **目の確認の道具 `starter/flutter/km1_shots.dart`:** 自分のアプリの `test/` に写し、`km1ScreenTests('名前', () => 画面)` で 4 つの幅とダークを組み立てる。`KM1_SHOTS=1` で本物の書体の画像を書く。`verify` のテストもこれを使う。
- **`AGENTS.md`:** Flutter の準備に書体（Noto Sans JP を同梱）と撮る道具を足した。道具の呼び方を `<KM1>/gen/…` にそろえた（Haiku が `gen/` を見つけられなかった）。行の右の札は短く（320px で時刻が折れた）。
- **台帳:** `adoption.md` に A14（`material.dart` の非推奨と `material_ui` への移行）と A15（行の札の長さ）を足した。

## 2026-12-04 — Flutter を AI が作れる水準にする（D55）/ Flutter for AI agents

- **実装先の既定:** アプリ・ツールは、指定がなければ Flutter で作る（スマホで使わないもの・スマホ版を別に作るものは単体の HTML でもよい）。`AGENTS.md` 2.1 節。
- **`Km1Page`:** 画面の骨組み（題名の行・まとまりの間 32・幅 720 で左寄せ。狭い幅では操作が題名の下の右に回る）。HTML の `.km1-page` と同じ。中の `Km1ListItem`・`Km1ListSectionHeader` は左右の余白を 0 にして題名とそろえる。
- **`Km1Alert`:** 状態の帯（種類の言葉・アイコン・tint の面、閉じるボタンは余白に食い込ませる、注意とエラーはすぐ読み上げる）。`coverage.md` G1 の `Alert` 分を解消。Flutter の KM1 専用の部品は 50。
- **見本 `starter/flutter/today_screen.dart`:** HTML の見本と同じ「今日」の画面。CI が検証アプリに写し、`verify/flutter/test/starter_test.dart` が 320・375・768・1280 とダークで組み立て、題名と一覧の左端がそろうこと、720 を超えないこと、primary が 1 つで高さが足りることを見る。`KM1_SHOTS=1` と本物の書体を渡すと、目の確認の画像を書き出す。
- **`AGENTS.md` 5.3 節:** Flutter の組み方を書き直した（準備・見本・`Km1Page` の使い方・HTML のクラスと Flutter の部品の対応表・撮り方）。
- **`aicheck.py`:** Flutter の `DPART`（`Card`・`ListTile`・`ElevatedButton` より KM1 の部品）と `DPAGE`（`Scaffold` があるのに `Km1Page` がない）を足した。
- **細かい直し:** `Km1ListSectionHeader` の件数を「3\u00a0件」（改行しない空白）にした。

## 2026-12-02 — 別の AI での試しで見つけた所を直す / Fixes from an AI trial

- **試し:** 別の AI（Sonnet 2・Haiku 1）に、`AGENTS.md` のことは伝えずに KM1 のリポジトリだけを渡し、家計簿・設定・シフト希望のフォームを単体の HTML で作らせた。3 つとも `CLAUDE.md` から `AGENTS.md` を見つけ、設計メモ・`km1_single.py`・`aicheck.py` を使い、FAIL 0 だった。外れたのは下の所。
- **撮る道具 `gen/shoot_page.js`:** 目の確認の幅（320・375・768・1280px、375px はタッチ）とダークで撮り、横のはみ出し・JS のエラーも調べる。2 つの AI は撮る仕組みを自分で書き、1 つは撮らずに済ませていた。
- **部品の HTML を出す道具 `gen/km1_markup.js`:** React の部品が描く HTML を、アイコンを `<use>` に置き換えて出す。3 つとも `bundle.js` を読んで `Readout`・`Toast`・`ErrorSummary` の DOM を手で写していた。
- **検査 `UNITGAP`:** 数と単位を別の要素に分けて間が消える形（`29,800<span>円</span>`）を `aicheck.py` が止める。家計簿の一覧で「29,800円」が 2px しか空いていなかった。
- **`AGENTS.md`:** 選ぶ部品の表（3.4 節）、同じ入力を何度も求めない、その場で保存される設定には確定のボタンを置かない、欄を離れたらその欄だけ確かめる、見本は一覧の画面なので形を写さない、を足した。
- **道具の不具合:** `km1_single.py` が、`--icons` で指定したが本文で使っていないアイコンを「古い」と判定していた（指定を `data-icons` に残すようにした）。`nbsp.py` が `' km1-new'` のクラス名を単位の km と見なして JS を壊していた。
- **台帳:** `adoption.md` に A10〜A13（割合の棒・文字の大きさの設定・削除の確認の強さ・日ごとの繰り返し入力）を足した。

## 2026-12-02 — AI が KM1 で正しく作れるようにする（D54）/ Making KM1 usable by AI

- **入口:** `AGENTS.md` を足した。AI が作るときに読むものを作るものごとに絞り、作る前の設計メモ（主役・主役の見せ方・次の一歩・画面の型・まとまり・使う部品）、使える値の早見表、AI がやりがちな形と KM1 での形の対照（組み方・見た目・言葉・Flutter）、組み方の見本、検査、目の確認、迷ったときの決め方をまとめた。Claude は `CLAUDE.md` から読む。
- **検査 `gen/aicheck.py`:** KM1 で作ったもの（単体の HTML・CSS・JS・Dart）を調べる。KM1 にない色・グラデーション・ガラス効果・浮いていない面の影・角丸・文字の大きさと太さ・書体・4px 刻みでない余白・ホバーの持ち上げ・動きを減らす設定・Tailwind や Material のアイコン・カードの並び・primary の数・絵文字・感嘆符・宣伝文句・見本を説明する文・ボタンの言葉・「こちら」・数と単位の空き・¥・時刻の 0・負の記号、Flutter の `Icons.*`・FAB・`Colors.*`・`onPressed: null` など。1 件ごとに直し方を出す。理由のある例外は行に `km1-allow: コード 理由`。悪い例（`gen/fixtures/`）を全部捕まえることを `--selftest` で確かめ、`check_all.sh` に入れた。
- **単体の HTML `gen/km1_single.py`:** `tokens.css`・`bundle.css`・使う B 案のアイコンを埋め込んだ 1 ファイルを作る（`new`）、KM1 の部分を今の版に入れ替える（`update`）、古いか調べる（`check`）。AI が CSS を手で書き起こして値がずれるのを防ぐ。
- **見本 `starter/today.html`:** React を使わない単体の HTML で組んだ「今日」の画面。設計メモを先頭に書き、`aicheck.py` で FAIL 0・WARN 0。
- **画面の骨組み:** `bundle.css` に `.km1-page`（まとまりの間 32px・幅 720px で左寄せ）、`.km1-page__head`・`__title`（28/36・600）・`__sub`・`__actions` を足した。題名の行は画面ごとに手で書くと値がずれていた。

## 2026-12-02 — 作成サンプルで見つけた手直し / Fixes found by building sample screens

- 部品で実際の画面（ノートパソコン選び・家計簿）を組み、見つけた 3 つを直した。
- `FilterBar`: スマホでは件数と並べ替えを 1 行に、かけている条件をその下に並べる（件数の横に条件が折り返して、並べ替えが離れていた）。Flutter も同じ組み方にした。
- `CompareTray`: スマホでは「比べる n / 4」と操作を 1 行に、選んだ物をその下で横に動かす（帯が 3 段になって画面を大きくふさいでいた）。Flutter も同じ。
- `FilterPanel`: 件数の単位 `unit`（「台」など）を足した。`onApply` を渡さないと確定のボタンを出さない（PC の横の欄で、変えたらすぐ効くとき）。

## 2026-12-01 — 絞り込みと比較（D53）/ Filtering and comparison

- **絞り込み:** `FilterBar` を足した。検索・条件のボタン・件数・かけている条件・並べ替えを 1 か所にまとめ、件数と効いている条件は太い罫の上に必ず出す。効いている条件のボタンは紺の塗りで「価格：〜15 万円」と中身まで書く。
- **条件の欄:** `FilterPanel` を足した。選択肢ごとに件数を出し、0 件の選択肢は押せない。下のボタンは「24 件を表示」。
- **比較:** `CompareTray`（2〜4 個を集める帯）と `CompareTable`（横に並べて比べる表）を足した。良い値は太字の紺と「最も軽い」などの文字、同じ値の行は薄く、「違いだけ表示」で隠せる。数の行には目盛りの棒（D52）。
- **Chip:** 選んだ状態を淡い紺から紺の塗りに変えた（`Segmented` と同じ）。
- **決まり:** `patterns.md` に「絞り込みと比較」を足した（絞る → 比べる → 決める、0 件にしない、条件は URL に残す）。
- **検査:** 部品の見本の画像が空（1 色）のまま PDF の部品カタログに入るのを `gen/pngcheck.py` で止める（作業中に一度、比較の表の画像が空のまま PDF に入りかけた）。CI の apt で、使わない Microsoft の置き場を外した。
- **Flutter:** `Km1FilterBar`・`Km1FilterPanel`・`Km1CompareTray`・`Km1CompareTable`、`Km1FilterChip` の選んだ状態、テスト `d53_test.dart`。

## 2026-12-01 — 計器と動く数（D52）/ Instrument readings and rolling numbers

- **KM1 の個性:** 同じ家計簿の画面を 3 案（計器・組版・動く案内）で作って比べ、「計器」と「変わった数だけ動く」を KM1 の個性にした。
- **目盛り:** `Meter` の棒の下に目盛り（10% ごとに短い線、0・50・100% に長い線）を付け、棒の角を丸めない細い 6px にした。上限を超えたら右端に赤い上限の線が立つ。
- **計器の読み `Readout`:** 量を、上限・目標に対する目盛りの上の位置で見せる新しい部品。細い数字（`readout` 56/64・300）と細い罫。主役の帯とはどちらか 1 つ。
- **動く数:** 値が変わった桁だけが回って止まる `RollingNumber`（400ms・`curve-settle`）。新しく来た行は `ListItem isNew` で淡い紺が 1 回だけ残って消える（2400ms）。最初の表示では動かさず、動きを減らす設定では止まる。流れ続ける文字は使わない。
- **使う所を絞る:** 計器は上限か目標を言える量（予算・目標・容量・測った値の範囲）だけに使う。予定・一覧・会話・文章・時刻には使わない。表は `patterns.md`「計器が合う所・合わない所」。
- **トークン:** `duration-slow`・`duration-highlight`・`curve-settle`・文字の `readout` を足した。
- **Flutter:** `Km1Meter` の目盛りと伸びる棒、`Km1Readout`・`Km1RollingNumber`・`Km1NewHighlight`、テスト `d52_test.dart`。

## 2026-12-01 — 実在の画面と PDF で確かめる / Re-making real screens and PDFs

- **作り直して確かめた:** よくあるアプリの画面（乗換・天気・家計簿・会話）と PDF（請求書・取扱説明書・申込書）を KM1 で作り直し、足りないものを 3 回に分けて足した。
- **不具合と主役の帯（D49）:** `Button` の `icon` にアイコンの名前を渡せるようにした。中立の塗り `fill-neutral` を足した。主役の帯は「その数で次にすることが決まる」ときだけ使う。図と説明の組 `.km1-fig` を足した。短い文書の題名を `h1` にし、章は `h2` から。
- **部品とアイコン（D50）:** `Segmented`（切り替え）・`PeriodPager`（月や週を送る）・`Meter`（予算や気温の幅）・`Timeline`（乗換・経過）・`ScrollStrip`（1 時間ごとの天気）・`Conversation`（会話）と `formatYen` を足した。Flutter にも同じものを足した（`Km1Segmented` ほか）。アイコンに天気 4 つ・電車・歩くを足して 150 個になった。金額の書き方を `content.md` §5 に書いた。CSS の部品の名前の重なりを `csscheck.py` で落とす。
- **PDF の型（D51）:** 請求書・見積書、危険・警告・注意、図つきの手順、紙に書いてもらう用紙、最後のページのはみ出しの決まりを `documents.md` に足し、`km1-print.css` にクラスを足した。作った例 `pdf/sample-invoice.html`・`sample-manual.html`・`sample-form.html` を足し、`check_all.sh` は `pdf/sample-*.html` をすべて PDF にして検査する。
- D48 の変更（PR #27 の後に入れたもの）もこの版に入っている。

## 2026-12-01 — 作った例の穴を塞ぐ / Closing gaps found in a real sample

- **再発しないように（D48）:** 架空の売上報告を作って見つかった問題を、決まりと検査に入れた。
  - 数と単位・言葉と数の間は改行しない空白。`gen/nbsp.py` で入れ、見本・`bundle.js`（実行時につなぐ「' 件'」など）を直した。KM1 自身の PDF は作るときに自動で入る。`gen/textcheck.py` と `pdfcheck.py` の `KM-UNITBRK` で落とす。
  - 短い文書（本文 4 ページ以下）は表紙なし・章で改ページしない（`body.short`・`.titleblock`・`.colophon`）。`KM-SPARSE` で空きページを落とす。
  - 表紙は塗らない。紺の大きな面は主役の帯 1 つだけ（`textcheck.py` の `LEAD`・`COVER`）。
  - グラフは言いたい 1 本だけ `brand`、ほかは新しいトークン `chart-context`（灰 #8a8a8a、背景と 3:1 以上）。
  - 表の行の見出しは本文の太さ、合計の行の上は太い罫。注記は囲まず罫で区切る。
  - 「%」の前の空白をやめた（「40%」）。
  - 作った例 `pdf/sample-report.html` を毎回 PDF にして検査する（`check_all.sh` の 16 項目）。

## 2026-11-30 — 案内表示 / Signage direction

- **見た目の方向を「案内表示」にした（D47）:** 3 案を比べて A 案を採った。地は白にし、まとまりはカードでなく見出しの太い罫と行の細い罫で区切る。主役の帯（`Card appearance="accent"`）は紺の塗りに白い大きな数字。塗る札は `danger` と `brand` だけにし、角を 2px にした。ほかの状態は文字の色。`ListItem` に時刻の列（`time`）を足し、分類は題名の前の短い帯にした。見出しは 16px に太い罫、件数は欧文の書体。カードは影をやめて縁と角 4px に戻した。
- トークン `brand-band`・`on-brand-subtle` を足した。`canvas` はアプリの外枠だけに使う。
- Flutter も同じ決まりにした: `Km1Card`（主役の帯・縁 1px・角 4px・影なし）、`Km1Badge`（塗りは brand と danger だけ・角 2px）、`Km1ListItem` の `time` の列と分類のしるし、`Km1ListSectionHeader` の太い罫、`cardTheme` の影をやめた。
- PDF も同じ決まりにした（`pdf/km1-print.css`）: 見出しは `ink` に罫、表は縦の罫なし・見出し行の下に太い罫・合計の行の上に罫・数字は右そろえ（`.num`）、表紙は紺の帯に白い題名、主役の帯（`.lead`）、状態（`.tag-now`・`.tag-soon`）、分類の印（`.cat`）。作った例として架空の売上報告 `pdf/sample-report.html` を足した。表紙の帯の余白が 2 ページ目にはみ出す不具合も直した。

## 2026-11-30 — Flutter も色と面に / Flutter color and surfaces

- **Flutter を D44 に合わせる（D46）:** `Km1Card`（`accent` つき）と `Km1Badge` を足した。`Km1ListItem` に分類の帯（`category`）と右側の部品（`metaWidget`）を足した。進み具合の溝は塗りにし、`cardTheme` は薄い縁と小さな影にした。
- **比べる元の画像の作り直し（D45）:** goldens ワークフローを作業中のブランチで動かすと、作った画像をそのブランチに自動で commit するようにした。main では動かない。

## 2026-11-30 — 色と面 / Color and surfaces

- **安っぽさとわかりにくさを直す（D44）:** 画面の地 `canvas` を足し、カードは影と薄い縁にした。主役 1 つだけ色の面にする強調のカード（`Card appearance="accent"`）を足した。バッジは枠をやめて淡い塗り＋濃い文字にし、中立の `neutral` を足した。`ListItem` に分類の帯（`category`）を足した。進み具合の溝は線でなく塗りにした。選んでいる行は灰色でなく `brand-tint` にした。
- 「今日」の画面の例を作り直し、一覧・カード・バッジ・オフラインの見本も新しい使い方にした。Flutter は次の更新で合わせる（比べる元の画像を作り直す必要があるため）。

## 2026-11-30 — React は 18 のまま / Stay on React 18

- 依存の自動更新が React 19 を提案したが（PR #10）、19 には見本の描画に使う UMD 版がなく検査が落ちた。18 に固定し、自動更新でも上げないようにした（D43）。

## 2026-11-30 — 動きの値をトークンに / Motion tokens

- **動きのトークン:** 時間（`duration-*`）と曲線（`curve-*`）を `tokens.json` の族 `duration`・`easing` に移した（D12・P4 を採用）。値は前と同じ。`bundle.css` の宣言を外し、`tokens.css`・Flutter の `Km1Motion`・WinUI・Compose・SwiftUI・DTCG に自動で出る。`bundle.css` に宣言が戻ると `tokens_check.py` が落ちる。

## 2026-11-30 — 名前を KM1 に・英語を見出しだけに / KM1 names and Japanese-only text

- **Web の名前:** 部品の入れ物を `window.Fluent2` から `window.KM1` に、クラスの頭を `f2-` から `km1-` に変えた（D41）。古い名前は残していない。Web の部品を使うときは、読み込む側の名前も書き換える。
- **英語を減らす:** 文書の英語は見出しと部品の名前だけにした。本文の英訳の行・表の英訳・トークンの用途の英訳を消した（D42）。外に配る英文の表記（「表記とライセンス」の引用）は、そのまま使う文なので残す。
- **後片づけ:** 作業途中の古い見本画像の控え（git stash）を消した。

## 2026-11-27 — 精度の監査を広げる・画面として見る / Wider audit and whole-screen review

- **精度の監査:** 測る幅に タブレット（768px）を足して 3 つにし、項目に 押せる大きさ（24px）・押せる範囲の重なり・間隔のそろえそこない・「…」なしで切れる文字 の 4 つを足した（全 16 項目、408 枚・約 18,000 要素）。見つかったものをすべて直し、外れは 0 件（D38・D40）。
- **締め切り:** 週の予定で、締め切りが重なる予定の上に全幅で描かれ、下の予定が押せず読めなかった。見えている高さ（24px）を時間の幅として列分けに入れ、横に並べる。Web と Flutter（D40）。
- **写真の格子:** 選ぶモードでは、タイル全体が 1 つのチェックになる（List と同じ D31）。Web と Flutter。
- **小さな直し:** 表のセルの中だけのリンクの押せる高さを 24px に。週の予定の 1 日の列を 128px 以上に（時間割と同じ）。予定の中の題名が「…」を出す前に切れていたのを直した。早見図の条件の文が狭い幅で押しつぶされないよう、答えを次の行に回す。
- **画面として見る:** 授業の編集画面は、スマホで一覧と詳細が縦に積まれていて「画面の組み立て」の一覧・詳細の決まり（狭い画面は別の画面にして戻る）と違っていた。640px 未満では一覧から始め、行で詳細へ、「授業の一覧に戻る」で一覧の同じ行へフォーカスを返す。オフラインの画面の見本は、本物の接続に従っていたため見本ではオフラインの状態が出なかった。オフライン（未送信 1 件）から始める。検査のシナリオ S2・S3 も合わせた（D40）。
- **Flutter:** `Km1ExpansionEditorGroup` を足し、並べた 1 行の編集欄がとなりと縁を共有するようにした（Web と同じ）。
- **pypdf 7（PR #15）:** pypdf 7.1.1 で PDF を作り直し、本編 169 ページ・目次 44 項目が 6.17 と同じで、PDF の検査も通ることを確かめた。

## 2026-11-26 — 参考文献のまとめページ / References page

- **参考文献（`references.md`）:** 各章に散らばっていた出典を 1 ページにまとめ、土台とライセンス・アクセシビリティの規格・使いやすさ・プラットフォーム・参考にしたデザインシステム・PDF・スライド・道具の 8 節に分けた。どの資料をどこに使っているかと章を書いた。各章の出典の行は、この節を指す 1 行にした。PDF の本編とサイトにも入れた。

## 2026-11-26 — 文書の組み直し / Documentation restructure

- **章立て:** 読む順を 4 層（何を作るか → 画面 → 部品 → 値）にそろえた。README は入口と地図だけにし、原則 → プロダクトデザイン → 画面の組み立て → 部品 → 言葉 → 基礎 → アイコン → プラットフォーム → グラフ・PDF・Office → 運用 → 記録、の順にした。PDF の本編とサイトも同じ順（部品の章は第 5 章、別冊の案内）（D39）。
- **移したもの:** README の「内容の原則」と「画面の組み立て」の言葉・日付の書き方を新しい章「言葉」（`content.md`）に。README の「視覚の基礎」と「画面の組み立て」の文字の強弱・和文の改行を「基礎」（`tokens.md`）に。アイコンの規則を「アイコン」に、Flutter と単体の HTML の使い方を「プラットフォーム」に、これまでの点検の記録を「検証」の 7・8 章に。
- **ほかの組織の名前:** 決まりの理由として書いていた Science Tokyo・EPSON・デジタル庁の名前を外し、理由をそれ自体で書き直した（赤と緑の組を避ける → 色の見え方によっては同じ色に見えるため、など）。メインカラーは KM1 の色として書く（D13）。Fluent 2 は「原則」の土台と、アイコンのもとの絵（MIT）のライセンスとしてだけ書く。「表記とライセンス」の固定の文言、Office のひな形と PDF の奥付も、組織の名前を挙げない文にした。
- **食い違いの直し:** Android と iOS のネイティブの手順が Fluent のアイコンを入れるように書いていたのを、ほかの端末と同じ KM1 のアイコンの SVG に直した。

## 2026-11-26 — 精度の監査 / Precision audit

- **測って直す:** 目で見る評価をやめ、全 136 枚の見本を PC（1280px）とスマホ（375px）で描き、約 12,000 個の要素の実際の値を KM1 の決まりと照らす `gen/precision_audit.js` を作った。見るのは 12 項目（文字の組・折り返した文の行の高さ・短い文字の押しつぶし・12px 未満・太さ・色・余白・角丸・縁・書体・1 行の長さ・左端のずれ）。最初の 77 件（測り方の誤りを除いたもの）をすべて直し、検査（`check_all.sh`）に入れた（D38）。
- **スマホの崩れ:** 時間割は授業名が 1 字ずつ縦に折れていたので、1 日の列を 128px 以上にして横に送り、時限の列を左に留めた。1 行の編集欄の読み取り専用の行は、理由の文が右の列を広げて学籍番号が 2 行に割れていたので、理由を値の下に置いた。トーストは狭い画面で「元に戻す」を次の行に回す。今日の画面の締め切りは「レポート 3」の「3」だけが次の行に落ちていたので、改行しない空白にし、時刻を下の行にした（D37）。Flutter の時間割も同じ幅にした。
- **1px のずれ:** 写真の格子で、選んだものだけ縁が 2px になり中身が 1px ずれていた。縁は 1px のまま外に 1px の線を足す（Web と Flutter）。
- **決まりの外の値:** トーストの「元に戻す」を紺の文字から枠のボタンに（D32）、カードと進み具合の説明を 14/24 に、記録の文に 40em の上限、字下げ 28px → 24px、角丸 3px → `radius-sm`、Consolas の直書き → `--font-mono`。

## 2026-11-26 — 評価 5 回目: ダーク・操作バー・見出しの段 / Review 5

- **ダークの淡い面:** brand・info・danger・success・warning の tint のダーク値を、暗い面（#1F1F1F）にその色を 16% 混ぜた彩度の低い色にした（例: danger #3B0509 → #3E2E2F）。お知らせが濃い 4 色のかたまりに見えなくなり、選択中のナビの面も暗い穴に見えなくなった。原色に `*-dark-tint` を 5 つ足した（D35）。
- **選択中の操作バー:** 紺の枠をやめ、淡い紺の面と件数で示す。Web と Flutter（D34）。
- **見出しの段:** 授業の編集画面で、一覧の見出し（16 px）を詳しい内容の見出しと同じ 20 px にした。同じ順位の見出しは同じ大きさ（D36）。

## 2026-11-26 — CI を通す / CI fixes

- **ギャラリーの承認済み画像を登録:** 2026-11-19 にギャラリー 4 枚（スマホ・PC × ライト・ダーク）の比較を足したが、画像が入っておらず Flutter のテストが 4 件落ちていた。goldens ワークフローで作り、4 枚を目で確かめて `verify/flutter/test/goldens/` に入れた（部品の位置・色・ライトとダークの塗り分け。文字はテスト用の書体で四角になる）。同じ実行で作ったアイコン 6 枚は、登録済みのものと 1 バイトも違わなかった。
- **ギャラリーの画像を作り直し（このブランチ）:** 評価 2〜5 回目と KM1 の軸の変更（Chip の角、EmptyState の左寄せとアイコンなし、文字の大きさ、補足の灰、ダークの淡い面）で Flutter のギャラリーが変わるので、goldens ワークフローで作り直し、変わった箇所が上の変更どおりであることを目で確かめて差し替えた。アイコン 6 枚は変わらない。

## 2026-11-26 — RS1 と完全に分ける / Separated from RS1

- **対象外を明記:** 授業・研究で提出するレポート・レジュメ・論文は KM1 の対象外にし（`documents.md` 冒頭・`README.md`）、KM1 と RS1 は互いの値や部品に頼らないことにした。`office.md` の RS1 への言及 2 か所は KM1 自身の決まりとして書き直した。
- **研究発表の中身の順番（KM1-DOC-003 §4.7）:** RS1 にあった、文献の紹介と研究の進捗のスライドの順番を KM1 に移した。研究発表のスライドは見た目も中身の順番も KM1 で決める。

## 2026-11-26 — 評価 4 回目: 2 種類の「選ぶ」・枠なしボタン・Flutter のナビ / Review 4

- **一覧:** 行の左のチェック（まとめて選ぶ）と行の本体（開く）が同時に出ていたのをやめた。ふだんは押すと開き、「まとめて選ぶ」で選ぶモードに入ると、行全体が 1 つのチェックボックスになる。Web の `ListItem` と Flutter の `Km1ListItem` の両方を直し、授業の編集画面と検査のシナリオも合わせた（D31）。
- **枠なしボタン:** `subtle` には必ずアイコンを付ける。ボタンの見本、選択中の操作バー（すべて選択・選択を解除）、ボトムシートの広げる・戻すにアイコンを足した。`reasoncheck.py` はアイコンのない `subtle` を FAIL にする（D32）。
- **Flutter のナビ:** `NavigationBar`・`NavigationRail` のテーマを足し、選択中を淡い紺の面・太字・塗りのアイコンにして Web とそろえた（D33）。

## 2026-11-25 — 評価 3 回目: ボタンの種類・理由の行・同じ値の重なり / Review 3

- **ボタン:** 6 種類を `primary`・`secondary`・`subtle`・`danger` の 4 種類にした。古い `outline`・`transparent` は近いものに読み替える。「キャンセル」は枠のボタン。ボタンの見本を、本物の場面（保存の組・ツールバー・削除・大きさ）で並べ直した。Flutter の `TextButton` は紺の文字をやめて `subtle` と同じにした（D28）。
- **理由の行:** 残っていた 41 部品の README に「理由 / Why」を書き、全 67 部品そろった。行がない部品は `reasoncheck.py` が FAIL にする（D29）。
- **同じ値を 2 回出さない:** 授業の編集画面で、名前の下の要約（「月 2 限・W9-324」）が「登録内容」と重なっていたので消した。削除の確認は `danger` にし、本文に消す授業の名前を出す（D26・D30）。`reasoncheck.py` は削除を `primary` にした見本も FAIL にする。

## 2026-11-24 — 評価 2 回目: 合図の重ねすぎ・消す操作・入力例・数字の書き方 / Review 2

- **ナビ:** 選択中の合図が 4 つ（面・線・太字・塗りのアイコン）重なっていたので、線をやめて 3 つにした（下のナビの上の線、縦のナビの左の線）（D25）。
- **ダイアログ:** 見本の削除の確認を、見出しに対象の名前（「『環境化学 第 8 回』を削除しますか？」）、本文に日時、実行は `danger`、キャンセルは `transparent` にした。`Button` の説明に `danger` を足した（D26）。
- **入力例:** プレースホルダの「例: …」をやめ、`hint` に「例：…」で書くようにした（D27）。
- **数字の書き方:** 見本 22 個の文言で、数字と単位・助数詞の間を半角あけた（「第 8 回」「1 限」「3 件」）。ファイル名はそのまま（D27）。

## 2026-11-24 — 文字の強弱（普遍的な UI の評価から）/ Type contrast, from a general UI review

- **文字の大きさ:** 型の表を 12 段から 10 段に減らし、大きさは 7 つ（12・14・16・20・28・40・68 px）にした。見出しは `title`（28）・`subtitle-1`（20）・`subtitle-2`（16）の 3 段。`title-1`・`title-2`・`title-3`・`caption-2`（10 px）はなくした。Flutter・Compose・SwiftUI の割り当ても合わせた（D22）。
- **行の高さ:** 2 行以上になりうる文を 1.5 倍以上にした。`body-1-para`（14/24）を新しく作り、お知らせ・ダイアログ・空の状態・アコーディオン・ドロワー・フォームの説明など 13 か所に使った。`body-2` は 16/26、`caption-1` は 12/18、`subtitle-2` は 16/24、`display` は 68/84。1 行で終わる UI は 14/20 のまま（D23）。
- **1 行の長さ:** 折り返す説明文は 40em まで。自分で書く文には `f2-prose`（D23）。
- **文字の濃さ:** `ink-secondary` を #424242 → #616161（ダーク #D6D6D6 → #ADADAD）にし、濃さは `ink` との 2 段だけにした。`ink-tertiary` は同じ値の別名。Office（Word・PowerPoint）の補足の灰色も #616161 にした（D24）。
- **紺:** 紺の文字色だけで選択を示さない決まりを足し、下のナビの選択中にも淡い紺の面を敷いた（D24）。
- **見本:** 見本の 13 px と 32 px を型の表の大きさに直した。

## 2026-11-24 — KM1 の軸と、理由のない形の見直し / KM1's axes, and removing forms without a reason

- **原則:** KM1 が大切にすることを決めた。前提はアクセシビリティ（誰でも使える）、軸は「見やすい」「わかりやすい」「理由を言える」、優先はアクセシビリティ → 見やすい → わかりやすい → 個性。KM1 を土台（Fluent 2 などに従い個性を抑える）と味付け（KM1 の個性を寸法や値で書く）の 2 層に分けた（「デザイン原則」、D15）。
- **わかりやすさ:** 「画面の組み立て」に「わかりやすさ」節を足した。画面は開いた人が最初に知りたいことから作る、主役は 1 つ、余白でまとまりを見せる、本物の言葉で書く、いつも同じ場所、空・読み込み中・エラーは次の一歩から、和文は文節で改行する。
- **理由の確認:** 「運用」7 章に、部品と画面を足す・変えるときの手続きを足した。`README.md` に「理由 / Why」の行を書き、問いに答え、AI が作る平均的な画面に多い型を疑う。機械で見られる部分は `gen/reasoncheck.py`（`check_all.sh` に追加）。理由の行は Alert・Card・EmptyState・ScreenToday から書き始め、残りは件数を WARN で出す。
- **Card:** 影をやめ、`stroke` の縁だけにした。押せるカードはホバーで面と縁を濃くする。Flutter はもともと縁だけ（D16）。`shadow-2` の用途は「小さく浮くもの」に変えた。
- **Alert:** 色の縁と、種類の言葉の色をやめた。色は面だけ、状態はアイコンと言葉の 2 つで伝える（D17）。
- **EmptyState:** 左寄せにし、アイコンを既定で外した。本文は本物の次の一歩を書く。Web と Flutter（`Km1EmptyState`。`bIcon` は既定なしに）をそろえた（D18）。
- **和文の改行:** KM1 の部品に `word-break: auto-phrase`・`line-break: strict`、見出しに `text-wrap: balance`、本文に `text-wrap: pretty` を入れた。
- **画面の例:** スケジュール確認アプリの「今日」の画面（ScreenToday）を足した。次の予定を主役にし、まとまりを余白で分けた例。
- **押せるかを形で分ける:** Chip の角を丸から `radius-md`（4px）に変えた。押せるものは角丸、押せない印（Badge）と人（Avatar）は丸（D19）。Web と Flutter。
- **待ちの部品の使い分け:** 「待ち時間」の表に Skeleton を入れた。形が分かる 1〜10 秒は Skeleton、形がない 1〜10 秒は Spinner、10 秒以上は Progress。
- **部品は保管する:** 使う画面がまだない部品も、理由が言えれば外さない（D20）。Breadcrumb と Slider に理由の行を書いた。
- **記録と早見図:** M1 との比較 7 個・IconTrial・Density・SelectionGuide を部品の群から外し、「記録と早見図」の群にまとめた。消さずに保管し、部品の数には数えない（D21）。
- **画面の例の作り直し:** ScreenAddEvent（主役は日ごとの予定の並びと足した行）、ScreenListEdit（主役は選んだ授業の名前と要点、直せる項目は 1 つのまとまり）、ScreenOffline（主役は未送信の予定と件数）を、開いた人が最初に知りたいことから作り直した。利用シナリオの検査はそのまま通る。
- **ExpansionEditor:** 続けて置くと縁がつながって 1 つのまとまりになり、項目名の列を 10em にそろえた。直せない項目も値の位置がそろう。
  Flutter（`Km1ExpansionEditor`）は項目名の列を 140 にそろえた。縁をつなげて 1 つのまとまりにするのは、まだ Web だけ（Flutter は間が `space-sm` あく）。
- **見本の文言:** Card の「クリックできるカード／全体が操作対象です」を本物の内容に替えた。
- **判断の期限:** 確認日を過ぎた D6 と D9 を、6 章の「決まらないときの既定」どおりに閉じた（D6 は D12 に統合、D9 は今の値を続ける）。

## 2026-11-19 — ロゴと表示バッジ / Logo and attribution badge

- **ロゴ:** KM1 のロゴを、アプリアイコンのしるし（「KM1」と表紙の帯）と同じ形で、色を入れ替えた白地に青（黒の細い縁つき）に決めた。切り抜かれないので中身はアイコンより大きく（文字の幅 84%、24px 未満は極太の字形）し、小さく置いても潰れないようにした。アプリアイコンは紺地に白のまま。横組み（しるし＋「KM1」）と、ライト・ダーク・単色の版を足した。
- **表示バッジ:** KM1 に従って作ったものに付ける「Designed with KM1」（日本語の画面は「KM1 で設計」）を決めた。「Designed by」（KM1 が設計したと読める）と「Powered by」（動かす仕組みを指す）は使わない。高さ 24px、縁 1px、しるし 20px、文字 12px。置き場所はフッター・「このアプリについて」・文書の最後のページ。
- **道具とファイル:** `brand/km1_logo.py` が `dist/logo/` に SVG と PNG（1・2・3 倍）を書き出す。決まりは「アイコン」§10。
- **PowerPoint の表示バッジ:** GitHub の KM1 へのリンクと代替テキストが付いた表示バッジ（英語・日本語）としるしだけのボタンを `KM1_表示バッジ.pptx` に入れた。コピーして貼るとリンクも移る。見本のスライドの最後にも置いた。置き場所は `office.md` §4.5。`officecheck.py` は名前が `km1-badge` で始まる画像をグリッドの検査から除く。
  *`KM1_表示バッジ.pptx` holds linked badges and a mark button to copy into slides; the sample deck shows one on its last slide.*

## 2026-11-19 — 外部レビューへの対応 / Review follow-ups

- **Flutter の画像比較を本当の検査に:** CI が `flutter test --update-goldens` で毎回画像を作り直しており、違いを見逃していた。通常の CI は承認済みの画像と比べて違えば失敗にし、作り直しは手で動かす「goldens」ワークフローだけにした（成果物を目で確かめてから commit）。承認済みの画像を入れるまでは比較を飛ばして警告を出す。手順は `verification.md` 6 章。
- **SortableList:** id を渡さずに 2 つ置くと説明の id（`sort-help`）が重なっていたのを、ほかの部品と同じく自動で振るようにした。Esc は「移動を終える」だけで動かした並びが残っていたのを、説明どおり持ち上げる前の並びに戻して読み上げるようにした。
- **再発防止のテスト:** 自分で id を作る 14 部品を全部 2 つずつ置き、id が重ならないこと・aria の参照先がすべてあることを確かめるテストと、SortableList の Esc のテストを足した。前の版の `bundle.js` では 3 つ不合格になる。
- **検証の記録を実際に合わせた:** Flutter の解析とテストは CI で済み（F1）、画像比較（F2）と実機（F3）は未実施、と分けた。`platforms.md` に段階（安定〔パイロット〕・パイロット・実験的）を付け、ビルドしたことのない WinUI・Compose・SwiftUI は「実験的」にした。
- **色の組み合わせの検査:** 意味づけの色の 36 組（ライト・ダークで 72）を WCAG の比で調べる `gen/contrast_check.py` を足し、`check_all.sh` に入れた。すべて合格。
- **DTCG 形式のトークン:** `tokens.json` から W3C Design Tokens 形式のファイルをライト・ダーク 1 つずつ作る `gen/tokens_dtcg.py` を足した（`dist/tokens/`、生成物で差分を検査）。正本は `tokens.json` のまま。
- **文献紹介で使ってわかったこと（§4.3・4.4・4.6）:** 転載した図の決まりを「映して 14 pt」から「印刷の大きさの 2 倍以上で載せ、届かない文字は日本語のラベルで補う」に言い換え、切り出した画像には元の dpi を入れる約束にした（前の検査は画像の dpi で判定が変わり、高い解像度で切り出すと文字が小さくても素通りしていた）。検査は名前が `fig` の画像だけを調べる。表紙の下の欄を 12 列・3 行にして、文献紹介の書誌が入るようにした。書誌（表紙・区切り・参考文献のスライド・名前が `ref` の枠）は文字数に数えない。図を 2 枚並べるときの高さ 332 と縦横の比の表（6＋6 は 1.27 以上、縦長の図は 5＋7）を足した。図の説明は 1 行が基本で、何・どこ・いつ・単位が入らないときだけ 2 行まで、残りはノートで話す。
- **画像比較の登録と拡張:** 承認済みの画像を登録した（アイコンの一覧 6 枚）。最初の候補では、テストで KM1Icons の書体が読み込まれず塗りのアイコンが □ になっていたのを直し、画像に画面の背景色を入れた。部品を並べたギャラリーの画像 4 枚（スマホ・PC × ライト・ダーク）も比べるようにした。
- **Flutter の版を固定:** 必須の検査と画像の作成は同じ版に固定し、最新の stable は必須でない参考のジョブで試す（stable の更新だけで必須の検査が落ちないように）。
- **公開の手順:** タグは付け直さない（同じ日の 2 回目は `.2`）、タグごとに GitHub の Release を作り `dist/` を添付する、と決め、`CONTRIBUTING.md` に手順を書いた。`CODEOWNERS` と Dependabot（npm・pip・Actions を週 1 回）を足した。

## 2026-11-19 — スライドの文字の大きさと割り付け / Slide type sizes and layout grid

- **文字を大きく（KM1-DOC-003 §4.1）:** 投影して読む前提にし、題名 28→32pt、本文 20→24pt、補足・英語・表・グラフ 16→20pt、柱 12→14pt にした。内容の文字は 20pt 以上、14pt は柱の行だけ。どれも KM1 の型の表の値（title-1・title-3・subtitle-1・body-1）で、行送りもトークンの値。題名は 1 行（全角 27 字まで）、縮めて入れない。
- **空間の定義（§4.2〜4.3）:** 余白（左右 48・上 40・題名と本文の間 24・柱 20・下 24）、本文の領域 864 × 368、12 列のグリッド（列 50・溝 24）と縦の 2 段（172 ＋ 172）を決め、図・表・カードを領域に合わせる・文字だけのスライドは上から詰める・箇条書きは 6 項目まで・余白の役割の順、を決まりにした。
- **レイアウト:** 「KM1 図と説明」（8 ＋ 4 列）を足して 6 つにした。見本はグリッドの説明のスライドを足し、カード・グラフ・表を本文の領域いっぱいに置き直した。
- **グラフの模様:** Office の既定の模様（`dkHorz` など、8 × 8 画素の固定の柄）をやめ、Web の模様と同じ形の画像（繰り返し 12pt・線 4pt）を並べて塗るようにした。画像は `office/km1_patterns.py` で作り（アクセント 6 色 × 8 模様）、`dist/KM1_グラフの模様.zip` で配る。見本に模様の一覧のスライドを足した。グラフの棒は画像を「積み重ね」（`c:pictureOptions`）で並べる。並べる指定だけでは、Claude のプレビューと LibreOffice がグラフの中の画像を引き伸ばし、横線 1 本が棒いっぱいに広がったため。
  *Replaced Office preset patterns with tiled KM1 pattern images (12pt repeat, 4pt stripes), shipped as `KM1_グラフの模様.zip`; added a pattern overview slide.*
- **見づらさを規定で防ぐ（§4.1〜4.6、別のチャットの修正案 A〜C）:** 文字のカードは中身＋上下 24 の高さにし、説明は見出しのすぐ下（段の高さいっぱいは図と大きな数字のカードだけ）。カードの文字は 24pt、20pt は図の説明・表・グラフ・補足だけ。1 枚の文字は全角 100 字程度・説明のまとまりは 3 つまで・1 枚 45〜60 秒。転載した図は中の文字が 14pt 以上になる大きさで、数値の図は描き直す。紺の強調は 1 枚に 1 か所で、見出しは黒の太字。助数詞の前と、和文と数字の間には空白を入れず（「4回」「12月」）、数値と単位の間は pt・px・% も含めて半角の空白をあける（「4 m」「24 pt」、理系の標準）。大きな数字のカードも中身の高さにした（数字と説明を離さない）。横長の図の縦の分け方、図の説明の書き方、中身の 5 つの型、人の確認 4 項目を足した。
- **見やすさの見直し（世の中の指針を参考に）:** 「題名で主張し、本文で根拠を見せる」（Penn State の assertion–evidence）を中身の型の基本にし、「文」は最後の手段にした。図と説明の分け方を 8＋4 列から 7＋5 列にし、24 pt の文が折り返す列は全角 12 字以上・行末に 1〜2 字だけ落とさない決まりにした。中身が本文の領域の 4 割未満のスライドは、まとめるか根拠の図を足す（東北大学の発表資料チェックリストの「空白が過度に多いスライド」）。英語の併記は話すスライドではノートに移す。見本の 3・5〜8 枚目を作り直した（3 枚目は模式図、6 枚目は大きな数字 1 つ）。
- **検査:** `officecheck.py` に、14pt が柱の行の外にないか、本文の領域からのはみ出し（FAIL）、題名の行への食い込み・グリッドからのずれ・題名の長さ・箇条書きの数・図だけのスライドの下半分の空き（注意）、「自動調整」での縮小（FAIL）、1 枚の文字数・文字のカードの埋まり方・紺の強調の数・助数詞の前の空白・単位の前の空白がない・縮めた図・細い列の折り返し・行末の 1〜2 字・中身の少なさ（注意）を足した。前の見本はこの検査で FAIL 5・注意 13 になる。

## 2026-11-18 — 正本を GitHub に移す / Source of truth moved to GitHub

- **正本:** このリポジトリ（`kami2news/km1-design-system`）を正本にし、claude.ai のデザインシステムは使わない。配布物は `dist/`。
- **構成:** 公開用の `.txt` と `project/` の前提を外した。名前・勤め先を消す表が入った PDF の道具は入れず、`gen/build_pdf.py` で PDF 2 冊を作り直した。
- **道具:** `km1_pptx.js` がテーマの色を自分で書く。`gen/render_previews.py` と `gen/package.json` で見本を描き、`sizecheck.py` が単独で動く（FAIL 0）。
- **M1 比較:** 再現図をファイルにした（Grid・List は元の PNG、ほか 5 つは出典の寸法から SVG で描き直し）。
- **カタログと一覧:** `components/README.md`（16 のグループ別、ライトとダークの見本）、`icons/icon-list.svg`、トークンの図 `assets/tokens/`（`tokens.md` に掲載）を追加。claude.ai の閲覧画面が見せていたものをファイルにした。
- **PDF:** `gen/build_pdf.py` を「PDF の規定」どおりに作り直した: 表紙に全 2 冊の組、ページ番号つきの目次、2 冊で通しの章番号（本編の第 11 章は別冊の案内）、変更履歴、奥付、見本は等倍で空白の行で分割、Dialog などは開いた状態、作る前に寸法と件数の検査。本編 142 ページ・別冊 119 ページ、どちらも FAIL 0。
- **適用記録:** スケジュール確認アプリのアイコンの点検（KM1 の 144 個の版に取り込み直し）を台帳に記録し、KM1 に無いアイコン 5 つ（オンライン会議・端末・未完了の丸・空き時間を探す・毎週以外の繰り返し）を不足の台帳 A5〜A9 に足した。どれも見た製品は 1 つで、2 つ目の製品での確認待ち。
- **メインカラーの書き方（D13）:** `#10218B` を「EPSON ブルー」と断定するのをやめ、「EPSON の青を参考にして選んだ紺」と書くようにした。原典の確認待ちの扱い（principles・governance・notices）も外した。値は変えていない。
- **第三者表記:** `bundle.js` に React と Fluent UI のコードが入っていないことを確かめ、未確認の項目から外した。
- **スライドのひな形:** テーマを書き込む処理を自前にしたとき、書体の組の名前が「KM1」から「Office」に戻っていた（書体は游ゴシックのまま）。「KM1」に直し、テーマが 2026-11-15 の版と同じになったことを確かめた。
- **検証セット:** 別のリポジトリ `km1-verify`（2026-11-15）の Windows 実機用の検証セットを `verify/` に移した。中の KM1 のファイルは持たず、`make_kit.py` が本体の今のファイルから組み立てる。`km1-verify` は消す。
- **外部レビューへの対応:** ListItem は無効のとき押しても動かないようにした（ボタンとリンクの両方）。ErrorSummary・StepFlow は固定の id をやめ、自動で振るか `id` で決められるようにした（2 つ置いても重ならない）。TimeGrid の予定の読み上げの名前を、見えている文字の順のあとに日付にした（Web・Flutter、WCAG 2.5.3）。TagPicker の入力欄にフォーカスの枠を足した。スクリムを `--opacity-scrim` の参照にした。`bundle.css` の先頭に書体の土台（`html` の書体、フォーム部品の `font:inherit`）を足し、README に導入の約束として書いた。
- **検査を再現できる形に:** `gen/web_test.js`（axe・キーボード・320px・再発防止・利用シナリオ 3 つ）と `gen/check_all.sh`（全部の検査）を足し、GitHub の CI で push のたびに流す（Flutter の解析とテストも）。依存を `requirements.txt`・`gen/package.json`・`office/package.json` で固定し、`puppeteer-core` を 25 に上げて `npm audit` の指摘を 0 にした。`sync_counts.py` は管理外のファイルを読まないようにした。版ごとに Git のタグ `km1-YYYY-MM-DD` を付ける。
- **ライセンス（D14）:** KM1 本体を MIT License にした（`LICENSE`）。README と notices に書き、PDF の奥付とアイコンの zip にも入れた。PDF と Office には名前を書かず、ライセンスの一文（notices 2.6）だけを載せる。Microsoft の MIT の年（2020 年）を notices 2.3 に入れ、未確認から外した。
- **Office の表記:** notices で決めていた非公認の表記（2.1）がひな形と見本に入っていなかったので、ライセンスの一文と一緒に入れた。見本は最後のページかノート、ひな形は本文に入れず、PowerPoint はノート、Word はファイルの説明に入れる。
- **Flutter の CI:** 初回の CI で、最新の Flutter（3.50）では `km1_theme.dart` の画面切り替えの指定（`CupertinoPageTransitionsBuilder`）がエラーになると分かった。`material.dart` が含まなくなったため、`cupertino.dart` から読むように生成元を直した。`material.dart` の非推奨（`material_ui` への移行）は platforms に今後の課題として書き、CI ではその情報だけ落とさない。

## 2026-11-15 — 点検への対応（実機検証とブランド色の命名を除く） / Review follow-ups

- **部品の対応表を追加:** `coverage.md`（KM1-COV-001）。Web 60・Flutter 30 の全名と、ネイティブはテーマだけであること、不足 G1〜G5（Flutter の Alert・Link の対応が無いことを含む）を記録。
- **出典と帰属:** `notices.md`（KM1-LIC-001）。無関係の明記、デジタル庁の帰属と改変の断り、アイコン（MIT）と書体（OFL）の表記、出典の確認の表。README に位置づけを追記し、`documents.md` §5 と PDF ひな形に奥付を追加。
- **グラフ・不足領域:** `dataviz.md`（KM1-VIZ-001、提案）と `proposals.md`（期間入力・ツリー・グラフ・動きのトークン・連続色）。いずれも仕様案で、部品やトークンはまだ変えていない。
- **導入の記録:** `adoption.md`（KM1-ADO-001）。スケジュール確認・kami2pos での使い方と、文書から読み取った穴 A1〜A4（実際の利用からの記録ではない）。`product.md` §6 から参照。
- **保留の期限:** `governance.md` に D10（書体の自前配信）・D11（仕様案）・D12（動きのトークン、D6 の代案）を追記し、§6 に開いている判断の確認日と「決まらないときの既定」を追加。日付は仮置きで、持ち主が変えてよい。`gen/govcheck.py` で期限を検査。
- **書体:** `tokens.md` §7 に読み込みと代替の規則（KM1-TYP-002）、`gen/fonttest.html`（端末で使える書体を見るページ）、`fontcheck.py` の警告、`fontcheck_render.js` の `OFFLINE=1`、`verification.md` §5 と C1。
- **数の食い違いを直した:** README の英語の行が Flutter の部品を 28 と書いていたのを 30 に。`gen/sync_counts.py` に coverage.md の数・名前の照合と、古い部品数の走査を追加。
- **いじらなかったもの:** 実機・Flutter・ネイティブの検証（点検の 1）と、ブランド色 `#10218B` の原典・命名（点検の 4）は意図して触っていない。
- **限り:** `gen/` のスクリプトは、KM1 のフォルダ全体に対してはまだ流していない。構文の確認と、合成データでの動作確認だけ。手元で `sync_counts.py --check`・`govcheck.py`・`fontcheck.py` を流すこと。

## 2026-11-14 — 部品カタログの無駄な空白 / Wasted blank space in the catalog

- **BottomSheet の不具合を直した:** 幅 640px 以上で中央のダイアログとして開くとき、中身が少なくても画面の高さの 80% まで伸び、選択肢とボタンのあいだに大きな空白ができていた（`position:fixed`・`inset:0`・`margin:auto` の組み合わせで高さが引き伸ばされていた）。高さを `fit-content` にして、中身の高さで開くようにした。実際の画面でも同じ空白が出ていた。
- **カタログの撮り方:** 中央寄せの見本（空の状態など）の左側の空白も切るようにした（中身から 16px だけ残す）。開いた状態で撮る Dialog・Drawer・BottomSheet は、内容に合わせた小さめの画面で撮り、暗い幕だけの部分を減らした。Toast は、ボタンのすぐ下に出す形で撮る（画面の中央に出るため、ボタンとのあいだが大きく空いていた）。カタログは 121 ページから 120 ページになった。
- Drawer の中の、選択肢と下のボタンのあいだの空白は、画面の高さいっぱいに出る横の引き出しの形どおりなので残す。

## 2026-11-14 — 部品カタログの改ページと、アイコンの説明の食い違い / Catalog page breaks and icon text

持ち主のレビュー（KM1 B 案（調整版）の採用の確認と、直すところ 3 点）に対応した。

- **カタログの改ページ:** 1 ページに入らない見本を等間隔で切っていたため、アイコンの一覧（「状態の色」「お金〜添付」の行など）がページの境目で切れていた。切る位置を、行と行のあいだの空白（背景だけが 10px 以上続く所）にした。どの見本にも効く。
- **説明の食い違い:** 淡い面のあるアイコンを「60 個」としていたのを、実物どおり 63 個に（8 個を足したときに 3 個増えていた）。部品カタログの「Alert の状態の記号は今までどおり」を「4 種とも B 案。Alert の中では状態の色の塗りの形」に。`sync_counts.py` がアイコンの総数と淡い面の数も `km1-icons.json` から合わせ、ずれを検査で見つけるようにした。
- **線の太さの書き方:** 「アイコン」1 章の大きさの表にあった「線 1px」「線 1.5px」を外し、線の太さは 8 章の描き方の決まり（16px は実寸 約 1.3px、20px は 1.45px、24px は 約 1.55px）だけで決めることにした。
- 変更の記録にある「137 個」は、その時点の数なので残す。

## 2026-11-14 — アイコンを全部 B 案に（塗りの形・状態の記号）と 8 個の追加 / All icons in B, plus eight new ones

- **Alert の状態の記号 4 個を B 案で描いた:** お知らせ（丸に i）・完了（丸にチェック）・注意（三角に !）・エラー（丸に !）。形で区別でき、色は状態の色のまま。
- **塗りの形（Filled）も B 案から作るようにした:** Fluent の塗りの形を B 案の通常表示と並べて比べたところ、別の絵になるものが多かった（並べ替えが矢印 1 本になる、砂時計・ログアウト・整理券・密度・元に戻すの形が違う など）。そのため、同じ原図から決まり（閉じた形は塗る、中の記号はくり抜く、外の線は 1.2 倍）で作るようにした（「アイコン」8.6）。Fluent の形は、比べるための 20px だけ残す。
- これで Flutter のアイコンフォント（`Km1Icons.*`）の字形も B 案の形（1 色）になった。`Icon(Km1Icons.deadline)` でも B 案の形が出る。
- **利用先の調査から 8 個を足した:** `task-list`（タスク）・`notification-off`（通知オフ）・`lock-open`（ロック解除）・`timer`（タイマー）・`sparkle`（自動処理）・`view-month`（月の表示）・`text-size`（文字の大きさ）・`filter-dismiss`（絞り込みを解除）。調べた範囲と足さなかったものは「アイコン」9 章。全部で 144 個。
- Alert の「閉じる」ボタンが × を直接描いていたので、`dismiss` に直した。
- `iconcheck.py`: B 案の形は 20 の格子の余白 1 で調べるようにした（Fluent の生きている範囲ではなく）。

## 2026-11-14 — 整合性の点検 / Consistency check

点検した範囲: 公開している `.txt` と元のファイル、アイコン（一覧・Web・Flutter・型定義・部品の中の参照）、部品の数（`inventory.json`・文書・Flutter の一覧）、トークン（`tokens.json` と生成物、文書に書いた色の値、`var()` の参照）、文書のリンクとファイル名、文書に出てくる Flutter・Kotlin・Swift・Web の名前、決まりの番号、書体、PDF・Office。

- Flutter の部品の一覧（`km1_widgets.dart` の見出し）に `Km1CategoryMark`・`Km1CategoryLegend` が抜けていた。足して、Flutter 専用の部品は 30 個（文書・PDF の数も 28 → 30）。`sync_counts.py` が、見出しの一覧とファイルの中の公開している部品の一致も調べるようにした。
- `km1_widgets.dart` の前提と README の Flutter の入れ方に `km1_icons_b.dart` がなかった。足した。
- IconTrial の説明に、淡い面が「予定・フォルダ・通知だけ」という古い決まりが残っていた。今の決まり（面が形の理解を助けるもの、60 個）に直した。
- 公開している全部のファイルを、手元の正本と同じ内容で出し直した。
- 問題なし: `.txt` と元のファイル、アイコンの名前（136 個・別名 1）、トークンと生成物、文書に書いた色の値（163 個のトークン）、リンク、決まりの番号（8 つ、すべて見出しで定義）、書体、PDF（2 冊）、寸法。`var()` で見つからない名前は、どれも部品が実行時に入れる値だった。

## 2026-11-14 — Flutter のアイコンのファイルを単独で組み込めるように / Flutter icon file builds on its own

- `km1_icons_b.dart` が、`km1_widgets.dart` にある `context.km1` を使っていたため、アイコンのファイルだけを組み込むとコンパイルできなかった（アプリ側からの報告）。色を `Theme.of(context).extension<Km1Colors>()`（なければ `Km1Colors.light`）で `km1_theme.dart` から直接読むように、生成の道具（`km1_bdart.py`）を直した。組み込みに要るのは `km1_icons_b.dart`・`km1_icons.dart`・`KM1Icons.ttf`・`km1_theme.dart` だけ。アプリ側の補助ファイル（`km1_context.dart` など）は要らなくなる。
- `iconcheck.py` に、Flutter のアイコンのファイルが `km1_theme.dart`・`km1_icons.dart` だけで組み込めるか（ほかの KM1 のファイルの名前や `context.km1…` を使っていないか）を調べる項目を足した。古い形のファイルで FAIL になることも確かめた。

## 2026-11-14 — 書体の決まり（KM1-TYP-001）と保守 / Typeface rule and maintenance

- 書体の決まりを `tokens.md` 7 章に書いた。KM1 はゴシック体だけ。華美なセリフ体、行書・草書・楷書・筆文字、手書き風・装飾書体は使わない。明朝体とふつうのセリフ体も、ゴシックの 1 系統で揃えるため使わない（例外は他者のロゴだけ）。太さは 400 と 600、和文に斜体を使わない、並びの最後は `sans-serif`、SVG の文字は書体を明示する。
- 等幅の並びから Courier New を外し、Cascadia Mono → Consolas → Noto Sans Mono CJK JP → Menlo にした。日本語の並びに Hiragino Sans を足した（Flutter の並びと揃えた）。
- Office のテーマで、言語ごとの補助の書体に残っていた既定の明朝・セリフ体・手書き風をゴシック系に置き換えた（繁体字・アラビア文字・ヘブライ文字・ベトナム語・タイ文字・インドの文字など）。`officecheck.py` が見出し・本文の欧文の書体と、補助の書体も調べるようにした。
- 書体の検査 `gen/fontcheck.py`（ソース・Office・PDF）と `gen/fontcheck_render.js`（Chrome で実際に描かれた書体）を足した。手元の検証に T1（Office と各 OS の書体）を足した。
- 保守: 文書が名前を出していた道具（`sizecheck.py`・`tokens_check.py`・`sync_counts.py`・`native.py` など）を `gen/` に置き、決め打ちのフォルダの場所をやめて `KM1_PROJECT` で指定できるようにした。

## 2026-11-14 — 使う側が意図したアイコンを出せるように / Making the intended icon come out

- 「予定」と「空の予定」は通常表示で同じ絵柄だった。意味も同じ（予定の絵。「ない」ことは文言で伝える）なので `calendar` に 1 つにまとめ、`calendar-empty` は別名として残した（Web は `calendar` を出し、Flutter の `Km1Icons.calendarEmpty…` は非推奨）。空の状態の見本と Flutter の `Km1EmptyState` は `calendar` の B 案を出す（`bIcon`）。全部で 136 個（B 案 132・Alert の記号 4）。
- Flutter の標準の書き方を `Km1BIcon(Km1BIconName.deadline)` に直した。`Icon(Km1Icons.deadline)` はフォントの字形なので Fluent の形が出る（Filled 用）。
- 淡い面の決まりを実際に合わせた（「閉じたもののうち、面が形の理解を助けるもの」、§4 の表に面の有無の列）。配布の zip を作る前に古い SVG を消すようにし、外したアイコン（`all-day`・`time-now`・`calendar-empty`）の SVG が残らないようにした。

## 2026-11-14 — アイコンを 137 個に、Flutter の部品も B 案に / 137 icons; Flutter parts use B icons

- 配布用の zip を `KM1_icons.zip` 1 つにまとめた（中は `icons/`・`office/`・`appicon/`、ライセンスと説明は一番上に 1 つ）。

- B 案のアイコンを 58 個足した（全部で 137 個、うち B 案 133 個）。お店・会計（カート・レシート・店・商品・割引・お金・財布・カード払い・QR コード・整理券・待ち・電卓・バーコード）、予定（予定を追加・リマインダー・メモ）、やりとりと共通の操作（添付・送信・電話・ログイン／ログアウト・再読み込み・リスト／グリッド／表・グラフ・しおり・クラウド・Wi-Fi・ライト／ダーク・拡大／縮小・再生・マイク・音量・地図・建物・学校・本・鍵・保護・アーカイブ・連絡先・交通・天気など）。Filled はそれぞれ Fluent の形。
- Flutter の部品（`km1_widgets.dart`）の中のアイコン 18 か所を `Km1BIcon` に切り替えた。部品の中では `inherit: true` でまわりの色に従う。状態の記号（エラー）と、塗りの旗はそのまま。

## 2026-11-13 — KM1 B 案を全アイコンに / KM1 B style for all icons

- 持ち主の指示で、B 案（調整版）を基準に残りのアイコンも描き直した。通常表示（Regular）は 75 個すべて KM1 が描いた B 案（線 1.45、`icon-ink`、閉じた「もの」の形にだけ淡い面）。選択・強調の Filled は Fluent の形、Alert の状態の記号 4 個は Fluent のまま。
- 予定の仲間（締め切り・今日が期限・仮・中止・毎週・日／週／一覧・時間割）は、右下の丸い印をやめ、予定の枠の中に記号を置く形にした。オフラインと非表示は斜線の周りをくり抜く。
- 描画データを線から輪郭に変えた（大きさごとに輪郭を計算し、Web・Flutter・SVG・Office が同じ形を塗る）。原図は `icons/km1_bdefs.py`。
- 部品の中のアイコン（閉じる・矢印・チェック・並べ替えなど）も B 案になった。色は部品の文字色に従うので、チェックボックスの白いチェックなどは今までどおり。

## 2026-11-13 — KM1 B 案（調整版）のアイコンを試験導入 / Trial of KM1 B icons

- 「KM1 アイコン作成指示書」の B 案（調整版）で、検索・予定・フォルダ・削除・警告・通知の 6 種の通常表示を KM1 が描いた形にした。線は 20px で 1.45（検索 1.35）、予定・フォルダ・通知に淡い縦のグラデーション。選択・強調の Filled と、Alert の中の状態の記号は今までどおり。
- 色のトークンを 3 つ足した: `icon-ink`（ライト #657283・ダーク #9AA7B8）、`icon-tint-start`、`icon-tint-end`。コントラストはどれも 3:1 以上（`iconcheck.py` で確認）。
- Web: `Icon` と、部品の中の `icon16`・`icon20` が B 案で描く。グラデーションの ID はアイコンごとに一意。状態（ホバー・押下・選択・無効・強い背景）では親の文字色に従い、選択は Filled、強制カラーでは面を描かない。比べる用に `variant:'fluent'`、全体を戻す `setIconStyle('fluent')`。検索欄の虫めがねも B 案になった。
- Flutter: 同じ原図から `Km1BIcon` を作る `icons/km1_bdart.py` と `km1_icons_b.dart`。配布用の SVG・スプライト・Office の素材も B 案に。16px の通知は振り子を小さく下げる光学調整をした。
- カタログに「IconTrial」（導入前と導入後、16・20・24px、状態、今ある部品の中）を足した。

## 2026-11-13 — アイコンをこれまでの部品になじむ形に / Icons that match existing parts

- 最初に KM1 が描いた 22 個は、これまでの部品と並べると塗りが重く、形が記号的すぎて浮いた（持ち主の確認）。Fluent System Icons に同じ意味のものがあるものはすべて Fluent の形に替えた（締め切り＝`calendar_clock`、今日が期限＝`calendar_error`、仮＝`calendar_question_mark`、中止＝`calendar_cancel`、毎週＝`calendar_arrow_repeat_all`、日／週／一覧＝`calendar_day`／`calendar_work_week`／`calendar_agenda`、勤務＝`shifts`、教室の変更＝`door_arrow_right`、提出＝`document_arrow_up`、試験＝`clipboard_task`、状態＝`info`／`checkmark_circle`／`warning`／`error_circle`、密度＝`line_horizontal_5`／`4`／`3`）。KM1 の名前はそのまま。
- KM1 が描くのは Fluent にないものだけにし、描くときは Fluent の絵を土台にする決まりにした。いま KM1 が描いているのは時間割（Fluent の `calendar_empty` に曜日 × 時限のマス）だけ。`time-now` と `all-day` はアイコンから外した。状態の記号を形で分ける決まり（八角形など）はやめた。全部で 78 個。
- Fluent にその大きさがない 4 つ（`room-change` の 24px、`density-compact` の 16・24px、`density-regular` の 24px）は 20px の形を拡大・縮小して補い、検査で注意として出す。

## 2026-11-13 — KM1 のアイコン / KM1 icons (KM1-ICO-001)

- アイコンを **KM1 の名前で引く 1 つのセット**にした（80 個）。KM1 が描いたもの 22 個（予定・時間割・締め切りの仲間 15、状態の記号 4、密度 3）と、Fluent System Icons（MIT）から形をそのまま取り込んだもの 58 個。各アイコンに 16・20・24px の Regular と Filled がある。
- 描き方の決まり（20px の格子、1px の線、生きている範囲、塗りのくり抜き、予定の枠の仲間、状態は形でも分ける）を「アイコン」の章（`icons.md`）にした。本編の章を 1 つ足し、部品は第 12 章、変更履歴は第 13 章になった。
- **状態の記号を形でも分けた:** お知らせ＝角丸の四角、完了＝円、注意＝三角、エラー＝八角形。`Alert` と入力欄のエラーの記号が新しい形になった。
- Web: `Icon` 部品と `ICONS`。部品の中の矢印・閉じる・チェックなども KM1 のアイコンに置き換えた（見た目は同じ形）。Flutter: アイコンフォント `KM1Icons.ttf` と `Km1Icons`。`km1_widgets.dart` は `fluentui_system_icons` を使わなくなった（pubspec にフォントを登録する）。Office: SVG と PNG の素材集。ネイティブ（Windows・iOS）は SVG を取り込む決まりにした。
- **アプリアイコン:** KM1 のしるし（紺に白の「KM1」と表紙の帯）を決め、Web・Android・iOS・Windows の大きさを全部書き出す `km1_appicon.py` を作った。絵柄は直径 60% の円に収め、コントラスト 3:1 未満なら作らない。ほかのアプリは色と絵柄を変えるだけで使える。
- 検査 `iconcheck.py`（16・20・24px の両方の種類があるか、枠からのはみ出し、生きている範囲、名前、出典、Flutter のフォントの字形の数）。カタログに「Icon」「AppIcon」のカードを足した。
- 見本の個人情報を減らした: 入力欄の見本の部署名を一般的なものに、時間割の見本の勤務先を「駅前店」にした。

## 2026-11-13 — 分類を色 × 模様に / Categories as color × pattern (KM1-COL-001)

- 分類の区別に模様を足した。8 つの模様（塗り・横線・縦線・斜線・格子・斜め格子・点・市松）と 18 色で 144 通り。色が見分けにくい人、白黒の印刷、ハイコントラスト表示でも区別が残る。
- 模様は文字の下に描かない決まりにし、使う場所を分類のしるし・凡例・グラフの塗りに限った。予定のブロックは淡い塗りと帯のままで、題名の前にしるしを出す。
- 部品: `CategoryMark`・`CategoryLegend`・`categoryStyle(i)`・`PATTERNS`。`Timetable`・`TimeGrid` の項目に `pattern` を足した（省けば今までどおり）。Flutter は `Km1Pattern`・`Km1PatternPainter`・`Km1CategoryMark`・`Km1CategoryLegend`・`km1CategoryStyleAt`、`Km1Slot`・`Km1TimeGridEvent` に `pattern`。
- 見本カード「CategoryPattern」（144 通りの表、既定の割り当て、白黒での見え方、グラフの塗り）を足し、時間割と週の予定の見本に模様と凡例を付けた。週の予定の見本の 1 時間の高さを、README の決まりどおり 56px に直した（48px になっていた）。
- Office: グラフの系列が 2 つ以上なら模様も付ける決まりと、PowerPoint の模様の対応（`dkHorz` など）を足した。スライド見本に模様つきのグラフを足し、グラフの軸の線を KM1 の色（#616161）にした。`officecheck.py` はグラフの色も調べる。

## 2026-11-13 — 本編と部品カタログの 2 冊に / Two-volume set

- 部品の章を別冊「KM1 部品カタログ」（`KM1_部品カタログ.pdf`、全ページ横向き）に分け、本編「KM1 デザイン標準」（縦）と 2 冊で 1 組にした。表紙に「全 2 冊・本編／別冊」と組のファイル名を書き、版の日付をそろえ、`gen/pdf.py` が 1 回で 2 冊とも作って両方を検査する。本編の第 11 章は別冊の案内（載せている部品の一覧と寸法の決まりの場所）。章の番号は 2 冊で通し。
- 「PDF の規定」§5 に「分冊」の決まりを足した。

## 2026-11-13 — 部品の寸法を定義どおりに、Word と PowerPoint の規定 / Component sizes, Word and PowerPoint

**部品の寸法**
- 全部の見本を PC とスマホの幅で開いて測り、定義からずれていた部品を直した: アコーディオンの見出し・一覧の行・ExpansionEditor が 36px（上下の余白 8px）→ 32px（6px）、Alert などの閉じるボタンが親の高さで 37px に伸びていた → 32 × 32px、タグを外す × が 28px → 24px（`control-sm`）、2 行の一覧の行が 54px → 52px（題名と説明の間 4px）、StepFlow の番号の行の高さを型の表の 16px に。Flutter の `Km1ListItem`・`Km1ExpansionEditor` も同じ余白に。
- 「トークン › 部品の寸法」の表を足し、`gen/sizecheck.py` が全部の見本をこの表と照らす。表にない値があれば PDF を作らない。
- PDF の部品の章: 見本はすべて等倍。縦に長い見本は縮めずに等倍のまま分けて載せる。PDF の上で実際の倍率が 99.8〜100.2% であることを測って確かめた。

**Word と PowerPoint / Word and PowerPoint**
- KM1-DOC-002（Word）と KM1-DOC-003（PowerPoint）を `office.md` に足した。書体は游ゴシック、色はテーマを KM1 に、文字の大きさは Word は PDF の規定と同じ、スライドは 1pt＝1px で KM1 の型の表の値だけ。
- ひな形 `KM1_文書.dotx`・`KM1_スライド.potx` と見本、それを作る `office/km1_docx.js`・`km1_pptx.js`、検査 `office/officecheck.py` を足した。
- PDF に「8. Word と PowerPoint の規定」の章を足し、後ろの章の番号を詰めた（抜けていた 10・11 もなくした）。

## 2026-11-13 — デザイン標準とビジュアルカタログを 1 冊に / One PDF

- 別に作っていた「KM1 ビジュアルカタログ」をやめ、デザイン標準の「部品」の章を横向きのページにした。
- 部品の見本は**等倍**（画面の 1px ＝ 0.26mm、96dpi 相当）で載せる。ボタンは 32px の高さのまま紙に出るので、部品どうしの大きさを比べられる。縦が 1 ページに入らない画面の例・比較などだけ縮め、縮めたときは見本の下に倍率を書く。見本は中身の大きさで切り抜き、説明は見本の下に 3 段で詰める。メニュー・ポップオーバーは開いた状態で撮る。
- 「PDF の規定」: 1 冊の中で章ごとに向きを変えてよいこと、その作り方（CSS の名前つきページ）を足した。

## 2026-11-13 — 設計レビューへの対応 / Review fixes

**直したこと**
- Dialog・Drawer・BottomSheet のボタンの並び: 幅 479px 以下で CSS が見た目だけを逆にしていたのをやめ、`FormActions` と同じく DOM の順ごと入れ替えるようにした。Tab の順と見た目の順がいつも一致する（WCAG 1.3.2・2.4.3）。公開 API は変わらない。
- 余白の規則の食い違い: 12px（`space-md`）を「コントロールの内側・カードの中の小さなまとまり・compact 密度のコンテナの内側」に使えると明記した（基本値は変えない）。
- 古い部品数: `gen/sync_counts.py` が `inventory.json` に数をまとめ、README・プラットフォーム・PDF の表紙の数を書き換える。PDF を作るときに食い違いがあれば止まる。
- Table の compact: 中にリンク・ボタン・入力がある行も、操作領域の高さを保つ（`:has()`）。表示専用の行と、選べる行・操作がある行の違いを明記した。
- List: 今開いている行（一覧・詳細の画面）に印を付ける（`current` を button の行にも）。

**追加**
- 「検証」（`verification.md`）: 記録欄、利用シナリオ 3 つ、OS ごとの手順、大量データの測定と「1 画面 500 行まで」の規則。
- 「運用の決まり」（`governance.md`）: 判断の 6 つの状態、判断の記録 9 件、判断を変える手続き、互換性、出典の確認の状態（`#10218B` の原典は未確認）。
- 「画面の組み立て › 画面の型」と見本「画面の例」3 つ（ScreenAddEvent・ScreenListEdit・ScreenOffline）。
- 「トークン」: 用途トークンの状態（定義済・適用済）、作業の目的による密度の選び方。`layout-section-gap` を StepFlow で使い始めた。
- `Button` に `form`（外にある form を送るとき）。
- 「KM1 ビジュアルカタログ」（横向き A4・見本ごとに 1 ページ）を仕様書とは別に作る（`gen/catalog.py`）。→ 同じ日に、デザイン標準の「部品」の章へ統合した（上の項）。

**点検** — README の「利用シナリオと見直し」。未確認: 実機、読み上げソフト、各 OS のビルド。

## 2026-11-13 — トークンの構造と密度（KM1-TOK-001）/ Token structure and density

**追加**
- 「トークン」（`tokens.md`）: 三つの段、用途別の余白、影響の範囲の表、密度、OS ごとの操作領域、Spectrum 2 から取り込んだもの・取り込まなかったもの。
- `tokens.json` に `spacingRole`（用途別の余白 8 個）と `platformTarget`（OS ごとの操作領域 6 個）。どちらも新しい基本値ではなく、`ref` の基本トークンを指す。
- 密度: Card・Table・SortableList の `density`（compact・regular・spacious）と、入れ物の `data-density`。Flutter は `Km1Density`、`Km1Table`・`Km1SortableList` の `density`。
- 生成物: tokens.css・Flutter（`Km1SpaceRole`・`Km1Density`・`Km1PlatformTarget`）・WinUI・Compose・SwiftUI に用途別の余白と操作領域。
- 道具: `gen/tokens_check.py`（値と参照先の照合、影響の範囲の表）。見本「Density」（3 つの密度を並べて比べる）。

**変更（今までの書き方のまま動く）/ Changed (backward compatible)**
- Flutter の `Km1Theme.targetFor()` と SwiftUI の `hitTarget` が、直接書いていた 48・44 の代わりにトークンから生成した値を使う（値は同じ）。
- Flutter の `Km1Table` の選択のチェックの欄に、操作領域の最小の高さを明示した（密度で行が詰まっても下回らない）。

**変えなかったこと**
- 基本トークンの値、色、書体、文字の階層、アイコン、角丸、ライト・ダーク、部品の公開 API（`density` を足しただけ）。既定（regular）の見た目は、全 65 の見本で画素単位で同じ（動きのある部品はアニメーションを止めて比較）。

**点検** — 「トークン」と README を参照。未確認: 実機・読み上げソフト、Flutter と各 OS のビルド。

## 2026-11-13 — KM1 × M1（KM1-M1-001）/ Material Design 1 integration

**追加**
- 「KM1 × M1」（`m1.md`）: 取り込む原則、M1 の 26 部品・20 パターンとの対応表、添付の案の訂正 16 件、部品の選び方、見た目の比較、判断を仰ぐ事項、テスト、差分。
- Web: `List`・`ListItem`・`ListSection`・`ListSectionHeader`、`ContextualActionBar`・`useSelection`、`ExpansionEditor`、`StepFlow`、`BottomSheet`、`ImageGrid`。
- Flutter: `Km1ListItem`・`Km1ListSectionHeader`・`Km1ContextualActionBar`・`Km1ExpansionEditor`・`Km1StepFlow`（`Km1Step`）・`showKm1BottomSheet`・`Km1ImageGrid`（`Km1ImageItem`）。
- 見本: 「M1 比較」7 枚（原型の再現と KM1 案の並置）と部品の選び方の早見図。
- パターン: 「通信できないとき」「権限を求めるとき」。
- アイコン: image、cloud off、edit、chevron up（Fluent System Icons 16 regular）。

**変更（今までの書き方のまま動く）/ Changed (backward compatible)**
- `Table` の一括操作を `ContextualActionBar` で描くようにした。見た目と文言は同じ。「選択を解除」のあとフォーカスが消える不具合を直した。
- フォームの章: 3 工程以上は `StepFlow`、1 項目ずつの設定は `ExpansionEditor` へ案内。
- デザイン原則: M1 から取り込むものを明記。

**変えなかったこと**
- トークン、FAB と Ripple の禁止、ブランド色、入力方法で決まる高さ。

**点検** — 新しい部品の動き 50 項目（320・360・1366px、ダーク 1024px）、axe 回帰 118 ページで違反 0。未確認: 実機、読み上げソフト、強制カラーの実表示、Flutter のビルド。

## 2026-11-13 — PDF の規定（KM1-DOC-001）/ PDF documents

**追加**
- 「PDF の規定」（`documents.md`）: PDF にするかの判断、判型と余白、文字、色と印刷、文書の組み立て、文書情報、個人情報、作り方（HTML・Word・Google ドキュメント）、検査、長期保存。
- 道具（`pdf/`）: `km1-print.css`（ひな形）、`template.html`（見本）、`km1_finish.py`（XMP・リンクの説明・しおりの修正）、`pdfcheck.py`（機械の検査。PDF/UA-1 の Matterhorn Protocol の一部と KM1 独自の項目）。

**変更**
- KM1 自身の PDF を規定に合わせた: 図に代替テキスト、XMP、リンクの説明を追加。柱と英語の行の色をトークン（`ink-tertiary`）に揃えた。`pdfcheck.py` で FAIL 0。PDF/UA への準拠はまだ名乗らない（PAC・veraPDF で未検査）。

## 2026-11-13 — フォームの組み立て（KM1-PAT-001）/ Form layout

**追加**
- 「画面の組み立て › フォーム」: 1 列が基本、2 列の条件、間隔、グループ、条件で出る欄、入力の確認とエラー、ボタン、密度、Flutter での対応。
- 部品: `FormGroup`、`FormActions`、`FormGrid`（と `FormItem`）、`ConditionalField`、`ErrorSummary`、フック `useForm`。
- Flutter: `Km1Form`、`Km1FormGroup`、`Km1FormGrid`、`Km1FullSpan`、`Km1ConditionalField`、`Km1ErrorSummary`（`Km1FormError`）、`Km1FormActions`。
- アイコン `errorCircle`（Fluent System Icons の error_circle_16_regular）。

**変更（今までの書き方はそのまま動く）/ Changed (backward compatible)**
- `Input`・`Select`・`Textarea`・`Checkbox` が `name`・`onBlur` を受け取る。`Input` は `autoComplete`・`inputMode` も。
- `RadioGroup` が `id`・`hint`・`error` を受け取る。エラーは `aria-invalid` と `aria-describedby` で組に結ぶ。
- `Input` の見本の名前を架空の名前に変えた。 *The `Input` preview now uses a fictional name.*

**変えなかったこと（Carbon と違う所）/ Kept as is (differs from Carbon)**
- ボタンの位置（PC は主ボタンが右、スマホは主ボタンが上）、「※必須」の印、送信ボタンを無効にしないこと。理由は「画面の組み立て › フォーム」。
- Carbon の Fluid スタイルと密度の切り替えは採らない。 *Carbon's Fluid style and a density switch are not adopted.*
- 新しいトークンは足していない。 *No new tokens.*

**点検** — README の「フォーム（KM1-PAT-001）の点検」。未確認: 実機、スクリーンリーダー、強制カラーの実表示、Flutter のビルド。

## 2026-11-12 — 各 OS 向けのテーマ / Native themes

- WinUI 3（`KM1.xaml`）、Jetpack Compose（`Km1Theme.kt`）、SwiftUI（`KM1Theme.swift`）を `tokens.json` から生成。
- 部品を 40 個に増やし、Flutter の KM1 専用部品を 14 個にした。
