# 変更の進め方 / Contributing

KM1 は個人が管理するデザイン標準です。変更の決め方（提案・保留・期限）は `governance.md`、変更の記録は `changelog.md`。

## 1. 変更するとき / Making a change

1. `main` から枝（branch）を作り、pull request で `main` に入れる。`main` に直接 push しない。
2. トークンを変えるときは `tokens.json`（正本）だけを直し、生成物は道具で作り直す: `python3 gen/tokens_css.py`、`gen/km1_dart.py`、`gen/native.py`、`gen/tokens_dtcg.py`。生成物を手で直さない。
3. 部品を変えたら、その部品の `README.md` と `changelog.md` を同じ pull request で直す。部品や画面を足す・変えるときは、`governance.md` 7 章の「理由の確認」を通し、`README.md` に「**理由:**」の行を書く。
4. `bash gen/check_all.sh` が通ること。CI（`.github/workflows/check.yml`）も同じものと Flutter の解析・テストを流す。
5. Flutter の画像が変わる変更は、`verification.md` 6 章の手順で承認済みの画像を作り直して同じ pull request に入れる。
   Flutter の版は `.github/workflows/check.yml` と `goldens.yml` で固定している。上げるときは 2 つを一緒に変え、画像を作り直す。「Flutter 最新の stable（参考）」のジョブが落ちたら、版を上げる前に直す。
6. 公開リポジトリなので、個人の氏名・勤め先・メールアドレスを書かない。見本の名前は架空にする。

## 2. 公開（リリース）/ Releasing

**版はまとめて出す。** 関係する直し（同じ部品・同じ判断・同じ試しから出た直し）は 1 つの pull request にまとめ、版を 1 回だけ上げる。1 つ直すたびに版とタグを作らない。版を上げるたびに、使う側の固定の書き換え・タグ作り・AI の読み直しが起きるため。急ぎの不具合の直し（画面が壊れる・検査が落ちる）だけは単独で出してよい。版の番号は `flutter/version.json` だけに書き、`AGENTS.md`・`README.md`・`platforms.md` には `km1-flutter-v<版>` と書く（`check_all.sh` の「版の番号の書き場所」が止める）。

1. `changelog.md` に `## YYYY-MM-DD — 題名` の節を書く。
2. `KM1_DATE=YYYY-MM-DD python3 gen/build_pdf.py dist` で KM1 の冊子の PDF を作り直す（PDF の組みは DS1 の道具を使う。DS1 を隣に clone するか `DS1_DIR` で場所を指定する）。Office のひな形は DS1 のリポジトリで作る。
3. Flutter の正本（`km1_theme.dart`・`km1_widgets.dart`・`icons/` のアイコン）を変えたときは、`flutter/version.json` の版を上げ（壊れる変更は 1 つ目の数、部品や値を足したら 2 つ目、直しだけなら 3 つ目）、`python3 gen/flutter_pkg.py` でパッケージを作り直す。
4. `bash gen/check_all.sh` が通ることを確かめて `main` に入れる。
5. タグを付ける: `git tag -a km1-YYYY-MM-DD -m "KM1 YYYY-MM-DD" && git push origin km1-YYYY-MM-DD`。付けたタグは動かさない。同じ日の 2 回目は `km1-YYYY-MM-DD.2`。Flutter のパッケージの版を上げたときは、`km1-flutter-v<版>`（例: `km1-flutter-v0.2.0`）のタグも付ける。アプリはこのタグを `ref` に書いて版を固定する。
6. GitHub の Release をそのタグで作る: 本文は変更履歴のその日の節、添付は `dist/` の PDF 2 冊・`KM1_icons.zip`・`dist/tokens/*.json`。
   `gh release create km1-YYYY-MM-DD dist/*.pdf dist/*.zip dist/tokens/*.json --title "KM1 YYYY-MM-DD" --notes-file <その日の節>`

## 3. 対応の段階 / Support levels

各プラットフォームの状態（安定〔パイロット〕・パイロット・実験的）は `platforms.md` の表。実験的なもの（WinUI・Compose・SwiftUI）は、実機での確認（`verification.md`）が済むまで製品に使わない。
