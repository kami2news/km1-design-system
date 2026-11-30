送信して誤りがあったとき、フォームの上に件数と誤りの一覧を出す。各行は該当の欄へのリンク。

利用側が渡すもの: `errors`（`{id, label, message}` の配列。`useForm` の `errors` をそのまま渡せる）、`focusKey`（送信のたびに増える数）。

- 出し方: `errors` が空なら何も描かない。`focusKey` が変わるたびに一覧そのものへフォーカスを移す（`tabindex="-1"`）。見出しは「入力内容を確認してください（N 件）」（GOV.UK Error summary）。
- リンク: 押すと該当の欄までスクロールしてフォーカスする。ラジオの組（`fieldset`）なら最初の選択肢へ。
- 文言: 欄の横のエラーと同じ文を使う。「何がだめか」と「どう直すか」。
- 見た目: `danger-tint` の背景、`danger-ink` の枠（左 4px）。色だけでなく見出しとアイコンでも伝える。強制カラーでは枠を `CanvasText` に。スマホではリンクの高さを 44px にする。
- キーボード: 一覧にフォーカスが来たら、Tab でリンクを順にたどれる。

```jsx
const [tries, setTries] = useState(0);
<form onSubmit={e => { setTries(t => t + 1); f.handleSubmit(save)(e); }}>
  <ErrorSummary errors={f.errors} focusKey={tries} />
  ...
</form>
```

`useForm(config)`: フォームの状態をまとめる。
- `initial`・`labels`・`validate`（名前ごとに `(値, 全体) => エラー文 | null`）・`when`（名前ごとに表示条件）・`resetOnHide`。
- 確かめる時: 欄を離れたとき・送信時。一度触った欄は入力のたびに確かめ直す。ラジオとチェックボックスは選んだ時点で触ったことにする。
- `field(name, {kind})` が `id`・`name`・`value`・`onChange`・`onBlur`・`error` を返す。`kind` は `text`（既定）・`checkbox`・`radio`・`value`。
- `handleSubmit(onValid)`: 誤りがなければ、表示中の欄だけを入れた値で `onValid` を呼ぶ。`payload()` でも同じものが取れる。

してはいけないこと

- 一覧だけ出して、欄の横にエラーを出さない。 *Show the summary without the inline errors.*
- 打っている途中に一覧を出す。 *Show the summary while the user is typing.*
- エラーのあとで入力を消す。 *Clear the user's input after an error.*

**理由:** 送信で誤りがどこにあるか分からない。上に件数と一覧、各行から欄へ飛べる。読み上げでも順に回れる。
