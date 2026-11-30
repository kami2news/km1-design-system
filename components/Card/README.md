関連する情報をまとめる面。`surface` 上に `stroke` の 1px の縁、`radius-lg`、内側は `container-card-padding-regular`（= `space-lg`）。影は付けない。

**理由:** 縁だけのカードは下書きの枠に見え、地との区別も弱い。画面の地（`canvas`）の上に、薄い縁と小さな影（`shadow-2`）で置き、面の重なりでまとまりを示す（D44）。画面の主役 1 つだけ `appearance="accent"`（`brand-tint` の面）にする。押せるカードは、ホバーで面の色と縁を濃くして知らせる。

- 密度: `density="compact"`（内側 12px）・`"regular"`（16px、既定）・`"spacious"`（24px）。入れ物の `data-density` にも従う。中の文字の大きさとボタンの高さは変わらない。Flutter は `Padding(padding: EdgeInsets.all(Km1Density.compact.containerPadding))`（「トークン › 密度」）。

利用側が渡すもの: `children`、任意で `title` と `headingLevel`（既定 3。ページの見出し順を飛ばさないよう設定する）。`onClick` を渡すとカード全体が操作対象になり、Enter / Space とフォーカスリングに対応する。

- やること: カード内に操作が複数ある場合は `onClick` を使わず、内部に `Button` を置く。
- やらないこと: カードの入れ子、色付きの左罫線によるアクセント。
