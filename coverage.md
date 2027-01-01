# 対応表 / Coverage

KM1-COV-001。どの部品が、どのプラットフォームで、どこまで使えるかの一覧。「実装」と「検証」は別に書く。作ってあっても、確かめ済みとは限らない。

## 1. 印の読み方 / Legend

| 印 | 意味 |
|---|---|
| ◎ | KM1 専用の実装がある（Web は `bundle.js`、Flutter は `km1_widgets.dart`）/ A dedicated KM1 implementation |
| ◯ | 標準の部品に KM1 のテーマを当てると、KM1 の見た目と作法になる |
| △ | 色と形は合うが、細部に標準の作法が残る |
| — | 対応する部品がない |
| 要確認 | `platforms.md` に対応の記載がない |

## 2. プラットフォームごとの状態 / Status per platform

| 対象 | 実装の単位 | 部品 | 検証（`verification.md` の番号）/ Verification |
|---|---|---|---|
| Web | `components/bundle.js`・`bundle.css` | 見本のある部品 64（公開 74） | headless Chrome の自動検査と利用シナリオは済み（W1）。実際のブラウザは未実施（W2） |
| Flutter | `km1_theme.dart`・`km1_widgets.dart` | KM1 専用の 68 部品と、テーマを当てた標準の部品 | 文法と API 名の照合のみ。解析・ビルド・実際の画面は未実施（F1） |
| WinUI 3 | `KM1.xaml` | 部品なし。標準のボタンやスイッチが KM1 の紺になる | 文法とキー名の照合のみ。ビルド未実施（N2） |
| Jetpack Compose | `Km1Theme.kt` | `Km1PrimaryButton` だけ | 文法と関数名の照合のみ。ビルド未実施（A1） |
| SwiftUI | `KM1Theme.swift` | `Km1PrimaryButtonStyle` だけ | 文法のみ。ビルド未実施（I1・M1） |

ネイティブ 3 つ（WinUI 3・Compose・SwiftUI）の部品は、下の表の `Button` を除いてすべて「—」。色・文字・余白・操作領域のトークンとアイコンの SVG だけを渡している。

## 3. 部品ごとの対応 / Per component

「公開 60」のうち `ICONS`・`PATTERNS` はデータ、`FormItem` は `FormGroup` の内部の部品。部品の数として数えるときは、この内訳に気をつける。

### 操作 / Actions

| 部品 | Web | Flutter | 備考 |
|---|---|---|---|
| `Button` | ◎ | ◯ `FilledButton`・`OutlinedButton`・`TextButton` | WinUI は標準のボタンが KM1 の紺になる。Compose・SwiftUI は主ボタンだけ |
| `Link` | ◎ | ◎ `Km1Link` | いつも下線、ホバーで線が太く、別の画面で開くときはアイコンと読み上げの注記（D57） |
| `Menu` | ◎ | ◯ `MenuAnchor`（テーマが面・縁・角丸 4・項目の高さを KM1 に） | 2026-12-05 に △ から上げた（G3） |
| `Toolbar` | ◎ | ◎ `Km1Toolbar`（縁・角丸 4、左右の矢印キーで中を移る、読み上げの名前） | 2026-12-05 に △ から上げた（G3） |
| `Chip` | ◎ | ◎ `Km1FilterChip` | |

### 入力 / Forms

| 部品 | Web | Flutter | 備考 |
|---|---|---|---|
| `Input` | ◎ | ◎ `TextField`（テーマの `Km1InputBorder` で「下辺だけ強調」、フォーカスで 2px の紺） | 2026-12-05 に △ から上げた（G2） |
| `Textarea` | ◎ | ◯ `TextField` | |
| `SearchBox` | ◎ | ◯ `TextField` と検索アイコン | `SearchBar` は使わない |
| `Select` | ◎ | ◎ `Km1Select`（`DropdownMenu` を KM1 の縁・山形・一覧に） | 2026-12-05 に △ から上げた（G3） |
| `Combobox` | ◎ | △ `Autocomplete` | |
| `Checkbox` | ◎ | ◯ `CheckboxListTile` | |
| `RadioGroup` | ◎ | ◯ `RadioListTile`、横に並べるのは ◎ `Km1RadioRow`（D65） | |
| `Switch` | ◎ | ◯ `SwitchListTile` | |
| `Slider` | ◎ | ◎ `Slider`（テーマ: 4px の線、白い丸に 2px の紺の縁のつまみ `Km1SliderThumb`） | 2026-12-05 に △ から上げた（G3） |
| `SpinButton` | ◎ | ◯ `TextField` と `IconButton` | |
| `TagPicker` | ◎ | ◎ `Km1TagPicker` | |
| `FileUpload` | ◎ | ◎ `Km1FileList` | 選ぶ処理はアプリ側 |

### フォームの組み立て / Form layout

| 部品 | Web | Flutter | 備考 |
|---|---|---|---|
| `FormGroup` | ◎ | ◎ `Km1FormGroup`・`Km1Form` | `Km1Form` は全体の器 |
| `FormActions` | ◎ | ◎ `Km1FormActions` | 画面のフォームは左寄せ・主ボタンが先（`align`、D65） |
| `FieldRow`（短い欄を 1 行に） | ◎ `.km1-frow` のクラス | ◎ `Km1FieldRow` | 日付・開始〜終了など。狭い幅では日付が 1 行を使う（D65） |
| `FormGrid` | ◎ | ◎ `Km1FormGrid`・`Km1FullSpan` | |
| `ConditionalField` | ◎ | ◎ `Km1ConditionalField` | |
| `ErrorSummary` | ◎ | ◎ `Km1ErrorSummary` | |
| `FormItem` | ◎ | — | Web の内部の部品 |

### 移動 / Navigation

| 部品 | Web | Flutter | 備考 |
|---|---|---|---|
| `Nav` | ◎ | ◎ `Km1Shell`（PC は左の移動の列、狭い幅は下のタブ） | 単体の `NavigationBar`・`NavigationRail` は色のみ（D63 から外枠で使う） |
| `Tabs` | ◎ | ◯ `TabBar` | |
| `Breadcrumb` | ◎ | ◎ `Km1Breadcrumb` | |
| `Pagination` | ◎ | ◎ `Km1Pagination` | |
| `Segmented` | ◎ | ◎ `Km1Segmented` | 同じ内容の見え方を変える。中身ごと替えるなら `Tabs`（D50） |

### お知らせ / Feedback

| 部品 | Web | Flutter | 備考 |
|---|---|---|---|
| `Alert` | ◎ | ◎ `Km1Alert` | 種類の言葉・アイコン・tint の面。danger と warning はすぐ読み上げる（G1 の Alert 分は解消） |
| `Toast` | ◎ | ◯ `SnackBar` | |
| `Progress` | ◎ | ◎ `Km1Progress` | 工程と時間の見込みを出せる |
| `Meter` | ◎ | ◎ `Km1Meter` | 範囲の中の量（予算・気温の幅）。目盛りつき、超えたら赤と上限の線（D50・D52） |
| `Readout`・`RollingNumber`・新しい行（`isNew`） | ◎ | ◎ `Km1Readout`・`Km1RollingNumber`・`Km1NewHighlight` | 計器の読み。量を目盛りの上の位置で見せる。変わった数だけ回る（D52） |
| `FilterBar`・`FilterPanel` | ◎ | ◎ `Km1FilterBar`・`Km1FilterPanel` | 絞り込み。件数・効いている条件・並べ替えをまとめる。選択肢ごとに件数（D53） |
| `CompareTray`・`CompareTable` | ◎ | ◎ `Km1CompareTray`・`Km1CompareTable` | 2〜4 個を比べる。良い値は文字で印、違いだけ表示（D53）。Flutter は表全体が横に動く |
| `Spinner` | ◎ | ◯ `CircularProgressIndicator`（テーマ: 紺と stroke の輪）。文言は自分で付ける | 2026-12-05 に △ から上げた |
| `Skeleton` | ◎ | ◎ `Km1Skeleton` | |
| `EmptyState` | ◎ | ◎ `Km1EmptyState` | |
| `Badge` | ◎ | ◎ `Km1Badge` | 淡い塗り＋濃い文字（D46） |

### 重ねる・まとめる / Overlays and containers

| 部品 | Web | Flutter | 備考 |
|---|---|---|---|
| `Dialog` | ◎ | ◯ `showDialog` と `AlertDialog` | |
| `Drawer` | ◎ | ◯ `Drawer` | |
| `BottomSheet` | ◎ | ◯ `showKm1BottomSheet` | 640 以上は `Dialog` |
| `Popover` | ◎ | ◯ `MenuAnchor`（テーマが面・縁・角丸 4）か小さい `showDialog` | |
| `Tooltip` | ◎ | ◯ `Tooltip`（テーマが面 surface・縁・角丸 4・shadow-8・12px の文字、出るまで 0.5 秒） | 2026-12-05 に △ から上げた |
| `Page`（画面の骨組み） | ◎ `.km1-page` のクラス | ◎ `Km1Page` | 面の頭（題名 20/28・今の状態・操作）・まとまりの間 20・幅 720 で左寄せ（D54・D67） |
| `Panes`・`Pane`（面） | ◎ `.km1-panes`・`.km1-pane` のクラス | ◎ `Km1Panes`・`Km1Pane`・`Km1PaneHead` | 画面を線で 1〜3 に仕切る。幅 880 未満は上下に並ぶ。`Km1Pane` は題名を省ける（`semanticLabel`）・高さいっぱいに伸ばせる（`fill`）（D67） |
| 見出しセル | ◎ `.km1-lsec`・`.km1-form--cells`・`.km1-cells` のクラス | ◎ `Km1ListGroup`・`Km1FormCells` | 見出しは左の淡いセル。狭いと上に回る（D68） |
| `Shell`（アプリの外枠） | ◎ `.km1-shell` のクラス | ◎ `Km1Shell` | 1024px 以上は上に移動先の 1 行、未満は下に移動のタブ。行き来する画面に使う（D67） |
| `Task`（1 つの作業の外枠） | ◎ `.km1-task` のクラス | ◎ `Km1Task` | 戻る先・題名・進みだけ。記入・問題・手続きに使う（D67） |
| `SettingRow`（設定の一覧） | ◎ `.km1-setgroup`・`.km1-setrow` のクラス | ◎ `Km1SettingGroup`・`Km1SettingRow` | まとまりの名前は左のセル、右に名前と補足・操作（D64・D68）。狭い列ではスイッチ以外が下に回る |
| `Figure`（塗らない大きな数） | ◎ `.km1-fig` のクラス | ◎ `Km1Figure` | 小見出し 12/18・数 40/52・単位 20/28（D56） |
| `Field`（ラベル・補足・欄・エラー） | ◎ `.km1-field` のクラス | ◎ `Km1Field` | `TextField` などを包む。赤い縁は `InputDecoration(error: SizedBox.shrink())`（D56） |
| `Card` | ◎ | ◎ `Km1Card` | `accent` つき。`Card`（テーマ）も薄い縁＋小さな影（D46） |
| `Accordion` | ◎ | ◎ `Km1Accordion`・`Km1AccordionItem`（細い罫、左の山形、見出し 600、読み上げの開閉の状態） | 2026-12-05 に △ から上げた（G3） |

### データ・一覧と選択 / Data, lists and selection

| 部品 | Web | Flutter | 備考 |
|---|---|---|---|
| `Table` | ◎ | ◎ `Km1Table` | |
| `Timeline` | ◎ | ◎ `Km1Timeline` | 乗換・配送・履歴（D50） |
| `ScrollStrip` | ◎ | ◎ `Km1ScrollStrip` | 1 時間ごとの天気など（D50） |
| `Conversation`・`Message`・`DayDivider` | ◎ | ◎ `Km1Conversation`・`Km1Message`・`Km1DayDivider` | 自分は紺、相手は中立の塗り（D50） |
| `SortableList` | ◎ | ◎ `Km1SortableList` | |
| `Avatar` | ◎ | ◎ `Km1Avatar` | |
| `List` | ◎ | ◎ `Km1ListItem` | `ListView` と組み合わせる |
| `ListItem` | ◎ | ◎ `Km1ListItem` | |
| `ListSection` | ◎ | ◎ `Km1ListSectionHeader` | 固定は `SliverPersistentHeader` |
| `ListSectionHeader` | ◎ | ◎ `Km1ListSectionHeader` | |
| `ContextualActionBar` | ◎ | ◎ `Km1ContextualActionBar` | |
| `ExpansionEditor` | ◎ | ◎ `Km1ExpansionEditor`・`Km1ExpansionEditorGroup` | |
| `StepFlow` | ◎ | ◎ `Km1StepFlow` | `Stepper` は使わない |
| `ImageGrid` | ◎ | ◎ `Km1ImageGrid` | |

### 日付と時刻 / Date and time

| 部品 | Web | Flutter | 備考 |
|---|---|---|---|
| `Calendar` | ◎ | ◎ `Km1Calendar` | 期間の選択は未収録（P1） |
| `PeriodPager` | ◎ | ◎ `Km1PeriodPager` | 月・週・日を送る（D50） |
| `Timetable` | ◎ | ◎ `Km1Timetable` | |
| `TimeGrid` | ◎ | ◎ `Km1TimeGrid` | |

### 分類・アイコン・データ / Categories, icons and data

| 部品 | Web | Flutter | 備考 |
|---|---|---|---|
| `CategoryMark` | ◎ | ◎ `Km1CategoryMark` | |
| `CategoryLegend` | ◎ | ◎ `Km1CategoryLegend` | |
| `Icon` | ◎ | ◎（`Km1BIcon`・`Km1Icons`） | `Icons.*` は使わない |
| `ICONS` | データ | データ | アイコンの一覧 |
| `PATTERNS` | データ | データ | 分類の模様の一覧 |

## 4. 空欄と気づいた点 / Gaps

| # | 内容 | 状態 | 次の一手 |
|---|---|---|---|
| G1 | Flutter の `Alert` と `Link` の対応が `platforms.md` にない。`Alert` は「通信できないとき」「失敗・つながらない」の型で使う | 解消 | `Km1Alert`（D55）と `Km1Link`（D57）を足した（2026-12-04） |
| G2 | Flutter の `Input` は、Web の「下辺だけ強調」をテーマで再現できない。スケジュール確認アプリは専用の入力部品で補った | 解消 | テーマの縁を `Km1InputBorder`（下辺だけ強調）にした（2026-12-05） |
| G3 | Flutter の △ の部品は、細部が Material の作法のまま | 進行中 | 2026-12-05 に `Input`・`Select`・`Nav`・`Slider`・`Accordion`・`Toolbar` を ◎、`Menu`・`Popover`・`Tooltip`・`Spinner` を ◯ にした。残る △ は `Combobox`（候補の一覧を `Autocomplete` の `optionsViewBuilder` で KM1 の形にするか、製品で要るときに決める） |
| G4 | ネイティブ 3 つに部品がない（`Button` だけ） | 未判断 | 実際にネイティブで作る製品が決まってから、必要な部品から足す |
| G5 | Flutter・ネイティブは、実装はあっても検証が追いついていない（2 章） | 進行中 | `verification.md` の F1・N2・A1・I1 を実機で行う |

## 5. 進める順の案 / Suggested order (proposal)

持ち主が決める。部品の増強は急務という方針に沿って、効果の大きい順に並べた。

1. G1 は済んだ（`Km1Alert`・`Km1Link`）。
2. 製品（`kami2pos`・スケジュール確認アプリ）で目立つ △ を ◎ にする（G2 の `Input`、`Select`、`Menu`、`Nav` の順に検討）。
3. Flutter の解析とビルド（F1）で、◎ の実装が動くことを確かめる。
4. 新しい部品の仕様案（`proposals.md`: 日付範囲・ツリー・グラフ）。
5. ネイティブの部品。作る製品が決まってから。

## 6. 更新の決まり / Keeping it current

- 部品を足す・名前を変える・Flutter のウィジェットを足すときは、この表に行を足す。
- 印を ◯・△ から ◎ に上げるのは、実装がそろったとき。下げるのは、検証で問題が見つかったとき。理由を変更履歴に書く。
- `gen/sync_counts.py --check` が、部品と Flutter ウィジェットの名前がこの表に全部あるか、数の記述が合っているかを調べる。
