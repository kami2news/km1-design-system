# km1（Flutter）

KM1 デザインシステムの Flutter パッケージ（版 1.0.0）。テーマ `Km1Theme`、部品 `Km1Page`・`Km1ListItem` など、KM1 アイコン（`Km1Icons`・`Km1BIcon`）と、目の確認の道具 `package:km1/testing.dart` が入っている。

このフォルダは `gen/flutter_pkg.py` が作る写しで、手で直さない。決まり・見本・検査はリポジトリの `AGENTS.md` 5.3 節。

## 入れ方 / Install

```yaml
dependencies:
  km1:
    git:
      url: https://github.com/kami2news/km1-design-system
      path: flutter/km1
      ref: km1-flutter-v1.0.0   # 版を固定する。上げるときはここを変える
```

```dart
import 'package:km1/km1.dart';

MaterialApp(theme: Km1Theme.light(), darkTheme: Km1Theme.dark(), themeMode: ThemeMode.system, home: ...);
```

日本語の書体 Noto Sans JP（400・600）は、アプリの pubspec の `fonts` に `family: Noto Sans JP` で入れる（パッケージには入っていない）。

v1 は Flutter 3.47 以上。アプリの Material の部品も `package:material_ui/material_ui.dart` で読む（`package:flutter/material.dart` とは型が別で混ぜられない）。まだ `material.dart` のアプリは `ref: km1-flutter-v0.1.0` を使う。

## ライセンス / License

KM1 は MIT（`LICENSE`）。アイコンのもとにした絵のライセンスは `LICENSE-Fluent.txt`。
