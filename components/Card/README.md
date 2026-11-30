1 つで完結する内容（押して開くもの、ほかと並べて比べるもの）をまとめる面。`surface` に `stroke` の 1px の縁、`radius-md`、内側は `container-card-padding-regular`（= `space-lg`）。影は付けない。

**理由:** 画面の中のまとまりは、カードを並べず、見出しの太い罫と行の細い罫で区切る（D47「案内表示」）。箱を並べると、どこにでもある管理画面の見た目になり、何が主役かも埋もれる。カードは押して開くものや、並べて比べるものだけに使う。画面でいちばん見てほしいもの 1 つは `appearance="accent"`（主役の帯: `brand-band` の紺の塗りに `on-brand` の白い文字）にし、大きな数字を載せる。押せるカードは、ホバーで面の色と縁を濃くして知らせる。

- 密度: `density="compact"`（内側 12px）・`"regular"`（16px、既定）・`"spacious"`（24px）。入れ物の `data-density` にも従う。中の文字の大きさとボタンの高さは変わらない。Flutter は `Padding(padding: EdgeInsets.all(Km1Density.compact.containerPadding))`（「トークン › 密度」）。

利用側が渡すもの: `children`、任意で `title` と `headingLevel`（既定 3。ページの見出し順を飛ばさないよう設定する）。`onClick` を渡すとカード全体が操作対象になり、Enter / Space とフォーカスリングに対応する。

- やること: カード内に操作が複数ある場合は `onClick` を使わず、内部に `Button` を置く。
- やらないこと: カードの入れ子、色付きの左罫線によるアクセント、主役の帯を 1 画面に 2 つ以上置くこと、一覧の 1 行ずつをカードにすること。
