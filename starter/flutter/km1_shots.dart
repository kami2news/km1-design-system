// KM1 の目の確認（AGENTS.md 7 章）を Flutter のテストで行う道具。自分のアプリの test/ に写して使う。
// Visual-check helper for Flutter apps: copy into your app's test/ folder.
//
// 使い方 / Usage（test/screens_test.dart）:
//   import 'km1_shots.dart';
//   void main() {
//     km1SetUpFonts();                                    // KM1Icons と、あれば本物の書体を読み込む
//     km1ScreenTests('today', () => const TodayScreen()); // 320・375・768・1280 × ライト・ダーク
//   }
//
// いつも: 例外・はみ出しがないかを見る（CI でも動く）。
// 撮る:   KM1_SHOTS=1 KM1_FONT_JP=<Noto Sans JP の ttf・otf・ttc か、そのフォルダ> flutter test --update-goldens
//         → test/shots/<名前>_<幅>_<light|dark>.png。撮った画像は全部開いて見る。test/shots/ は .gitignore に入れる。
// 書体を渡さないと、テストの書体で文字が四角に描かれる（配置と大きさは見られるが、文字の形は見られない）。
//
// 前提: pubspec の fonts に KM1Icons（fonts/KM1Icons.ttf）、lib/ に km1_theme.dart。
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:km1_verify/km1_theme.dart'; // 自分のアプリでは package:<アプリ名>/km1_theme.dart に直す

/// 目の確認の幅 / Widths for the visual check
const km1ShotSizes = [Size(320, 900), Size(375, 900), Size(768, 900), Size(1280, 900)];

/// 撮るかどうか / Whether screenshots are written
bool get km1Shots => Platform.environment['KM1_SHOTS'] == '1';

/// KM1Icons と、KM1_FONT_JP があれば本物の日本語の書体を読み込む。main() の最初に 1 回呼ぶ。
/// Loads KM1Icons, plus the real Japanese font when KM1_FONT_JP is set.
void km1SetUpFonts({String iconFont = 'fonts/KM1Icons.ttf'}) {
  setUpAll(() async {
    await (FontLoader('KM1Icons')..addFont(rootBundle.load(iconFont))).load();
    final jp = Platform.environment['KM1_FONT_JP'];
    if (jp == null) return;
    final files = FileSystemEntity.isDirectorySync(jp)
        ? Directory(jp).listSync().whereType<File>().where((f) => RegExp(r'\.(ttf|otf|ttc)$').hasMatch(f.path)).toList()
        : [File(jp)];
    final loader = FontLoader(Km1Text.fontFamily);
    for (final f in files) {
      loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
    }
    await loader.load();
  });
}

/// 画面を 4 つの幅とライト・ダークで組み立てる。例外・はみ出しがあれば失敗する。KM1_SHOTS=1 なら画像も書く。
/// [check] で、その幅ごとの確かめ（左端のそろい、primary の数など）を足せる。
/// Builds a screen at each width in light and dark; fails on exceptions or overflow; writes images with KM1_SHOTS=1.
void km1ScreenTests(String name, Widget Function() build,
    {List<Size> sizes = km1ShotSizes, Future<void> Function(WidgetTester t, Size size, bool dark)? check}) {
  for (final dark in [false, true]) {
    for (final size in sizes) {
      final tag = dark ? 'dark' : 'light';
      testWidgets('$name ${size.width.toInt()}・$tag', (t) async {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: dark ? Km1Theme.dark() : Km1Theme.light(),
          home: RepaintBoundary(key: const ValueKey('km1-shot'), child: build()),
        ));
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
        expect(t.takeException(), isNull, reason: '例外かはみ出し / exception or overflow');
        if (check != null) await check(t, size, dark);
        if (km1Shots) {
          await expectLater(find.byKey(const ValueKey('km1-shot')), matchesGoldenFile('shots/${name}_${size.width.toInt()}_$tag.png'));
        }
      });
    }
  }
}
