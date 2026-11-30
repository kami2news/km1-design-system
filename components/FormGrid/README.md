関係の強い短い欄を、広い画面でだけ 2 列に並べる。基本は 1 列。

利用側が渡すもの: 子の欄、`columns={2}`（2 列を許すとき）。全幅にしたい子には `span="full"`。

- 2 列になる条件: 画面幅 1024px 以上（メディアクエリ）かつ、フォームの幅 560px 以上（コンテナクエリ、`.km1-form` が入れ物）。どちらかを満たさなければ 1 列。だからダイアログの中では PC でも 1 列のまま。
- 向いている組: 姓・名、開始・終了、郵便番号・都道府県。向いていない: メール、住所、メモ（`span="full"` にする）。
- 並び: 子の順に左→右、上→下。DOM の順＝見た目の順＝Tab の順。CSS で並べ替えない。
- 間隔: 縦 `space-xxl` 24px・横 `space-lg` 16px。`.km1-form--contained` の中では縦横 16px。
- 状態・キーボード・テーマ: 自分では持たない。中の欄に従う。

```jsx
<FormGrid columns={2}>
  <Input label="姓" required autoComplete="family-name" />
  <Input label="名" required autoComplete="given-name" />
  <Input label="メールアドレス" type="email" span="full" />
</FormGrid>
```

してはいけないこと

- 関係のない欄を幅を埋めるために並べる。 *Pair unrelated fields just to fill the width.*
- 3 列以上にする。 *Use three or more columns.*
- 左列を下まで読んでから右列、という縦の流れにする（読む順が崩れる）。 *Flow down the left column then the right; it breaks reading order.*

**理由:** 短い欄の多いフォームが縦に長くなりすぎる。関係の強い欄だけ広い画面で 2 列。基本は 1 列で読む順を崩さない。
