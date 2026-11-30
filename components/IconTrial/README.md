KM1 B 案（調整版）の導入前と導入後の比較（KM1-ICO-001 §8）。試験導入した 6 種（検索・予定・フォルダ・削除・警告・通知）で見比べる。いまは全アイコンの通常表示が B 案。通常の `Icon` の呼び出し（`h(Icon,{name:'calendar'})`）でそのまま出る。

**理由:** 部品ではなく判断の記録。アイコンの B 案を選んだときの導入前と導入後の比べで、見直すときの根拠になるので保管する。部品の数には数えない（D21）。

利用側が渡すもの: いつもの `Icon` と同じ（`name`・`size`・`filled`・`label`）。導入前の形と比べるときだけ `variant:'fluent'`。アプリ全体で元に戻すときは `setIconStyle('fluent')`。

## 使い方 / Usage

- 通常表示の線と記号は `icon-ink`（ライト #657283・ダーク #9AA7B8）、閉じた「もの」の形のうち面が形の理解を助けるもの（いま 63 個。一覧は「アイコン」4 章の「面」の列）の淡い面は `icon-tint-start` → `icon-tint-end` の縦のグラデーション。
- 押した・選んだ・今いる場所（`aria-pressed`・`aria-selected`・`aria-current`）は、B 案の塗りの形（`filled`、「アイコン」8.6）に切り替える。ホバー・押下・無効・強い背景（主ボタン）の上では、線は親の文字色に従い、強い背景の上では面を描かない。
- ハイコントラスト（forced colors）では面を描かず、線は文字色。輪郭だけで区別できる形にしてある。
- グラデーションの ID はアイコンごとに一意にする（`Icon` が自動で付ける）。同じ画面に何個並べても衝突しない。
- `Alert` の状態の記号（`status-info`・`status-success`・`status-warning`・`status-error`）も 4 種とも B 案。`Alert` の中では状態の色の塗りの形（Filled）を使う。ここでの「警告」は一般の警告アイコン `warning`。
- Flutter は `Km1BIcon(Km1BIconName.calendar)`（`icons/km1_icons_b.dart`、同じ原図から生成）。
