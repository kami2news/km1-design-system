フォームの中の 1 つのまとまりに見出しを付ける。間隔は「欄の間 < グループの間」になるよう決めてあり、枠や背景は付けない。全体の決まりは「画面の組み立て › フォーム」。

利用側が渡すもの: `title`、子の欄。必要なら `description`、`as="fieldset"`、`headingLevel`。

- 目的: 長いフォームを意味のある塊に分け、見出しで飛べるようにする。
- 構造: 通常は `<section aria-labelledby>` + `<h2>`。1 つの問いに答える組（ラジオの組、生年月日の 3 欄）は `as="fieldset"` にして `<legend>` で問いを読ませる（WCAG 1.3.1、W3C H71）。fieldset を入れ子にしない。
- 状態: 持たない。中の欄がそれぞれ通常・エラー・無効を持つ。
- キーボード: フォーカスを受けない。Tab は中の欄を DOM の順にたどる。
- 幅: 親の `.km1-form`（最大 720px）に従う。スマホでも見た目は同じ。
- ライト・ダーク: 見出しは `ink`、説明は `ink-secondary`。どちらのテーマでも 4.5:1 以上。

```jsx
<form className="km1-form" noValidate onSubmit={submit}>
  <ErrorSummary errors={f.errors} focusKey={tries} />
  <FormGroup title="予定の内容" description="時間割に表示されます。">
    <Input label="タイトル" required {...f.field('title')} />
  </FormGroup>
  <FormActions align="start">
    <Button appearance="primary" type="submit">登録する</Button>
    <Button>キャンセル</Button>
  </FormActions>
</form>
```

`FormActions`: 画面のフォームは `align="start"`（D65）。主ボタンを先に渡し、左寄せで並べ、幅 479px 以下もその順に縦に積む。ダイアログ・ドロワー・その場の編集では `align` を省き、子を PC の並び（左から: キャンセル … 主ボタン）で渡す。右寄せで、幅 479px 以下は DOM の順ごと逆にして主ボタンを上にする（Tab の順と見た目が一致する）。画面のフォームは、欄の名前を左の見出しセルに置く `.km1-form--cells`（中の入れ物は `.km1-fcells`、Flutter は `Km1FormCells`）を先に使う（D68）。

`.km1-form--contained` を付けると、ダイアログやドロワー向けの詰めた間隔（欄 16px・グループ 32px）になる。

してはいけないこと

- グループごとにカードや枠で囲む。 *Box each group in a card or border.*
- 見出しだけ大きくして `<h2>` を使わない（見出しで飛べなくなる）。 *Fake a heading with large text instead of a real heading element.*
- 1 項目しかないのにグループにする。 *Make a group for a single field.*

**理由:** 長いフォームを区切る。枠ではなく見出しと余白で区切る（欄の間 < グループの間）。
