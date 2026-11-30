ボタンを押すと開く操作の一覧。場所を取らずに、頻度の低い操作をまとめる。

## 使い方 / Usage
- 項目は動詞で書く（「編集」「複製」「削除」）。7 個以内にする。取り消せない操作は `danger` にして最後に置き、押したあと `Dialog` で確認する。
- 主な操作はメニューに隠さず、ボタンとして外に出す。
- アイコンだけのボタン（「⋯」）にするときは `iconOnly` と `label` を渡す。`label` が読み上げ名になる。
- キーボード: ↓・Enter・Space で開く、↑↓ で移動、Home・End、Esc で閉じてボタンに戻る（W3C APG の Menu Button）。
- 値を選ぶ用途（都道府県など）には使わない。`Select` を使う。

## 利用側が渡すもの / You provide
`label`、`items`（`{label, onSelect, icon?, danger?, disabled?}` の配列）、必要なら `icon`・`iconOnly`・`align`（`start`・`end`）・`appearance`。

**理由:** 頻度の低い操作で画面を埋めたくない。ボタンの近くに開き、選んだら閉じる。場所を取らない。
