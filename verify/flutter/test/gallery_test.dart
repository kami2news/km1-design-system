// 部品のギャラリーを、スマホと PC の幅、ライトとダークで組み立てて、例外や はみ出しがないかを見る。
// アイコンの一覧は、承認済みの画像（test/goldens/）と比べる。違えば失敗する（回帰の検査）。
// 画像を作り直すのは、GitHub の「goldens」ワークフローを手で動かしたときだけ（verification.md 6 章）。
// Builds the gallery at phone and desktop widths in light and dark; icon sheets are compared against approved goldens.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:km1_verify/km1_theme.dart';
import 'package:km1_verify/gallery.dart';

Future<void> run(WidgetTester t, Size size, ThemeData theme) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(theme: theme, home: const Km1Gallery()));
  await t.pump();
  await t.pump(const Duration(milliseconds: 600)); // 読み込み中の動きは止まらないので、時間を決めて進める / animations loop, so advance a fixed time
  expect(t.takeException(), isNull);
}

void main() {
  // テストでは pubspec の書体が自動では読み込まれず、字形のアイコン（塗りと Km1Icons）が四角（豆腐）になる。
  // ここで KM1Icons を読み込む / Widget tests don't load pubspec fonts; load KM1Icons so glyph icons aren't tofu
  setUpAll(() async {
    final loader = FontLoader('KM1Icons')..addFont(rootBundle.load('fonts/KM1Icons.ttf'));
    await loader.load();
  });
  for (final dark in [false, true]) {
    final theme = dark ? Km1Theme.dark() : Km1Theme.light();
    final tag = dark ? 'dark' : 'light';
    testWidgets('スマホ幅 390・$tag', (t) => run(t, const Size(390, 844), theme));
    testWidgets('PC 幅 1280・$tag', (t) => run(t, const Size(1280, 800), theme));
    // 部品の見た目の回帰: ギャラリー（ボタン・チップ・進み具合・一覧・凡例・ページ送り・空の状態）を画像で比べる。
    // テストの書体は文字を四角で描くので、文字の形ではなく位置・大きさ・色を比べることになる
    // Visual regression for components; the test font draws glyphs as boxes, so this compares layout, size and colour
    for (final (name, size) in [('phone', const Size(390, 844)), ('desktop', const Size(1280, 800))]) {
      testWidgets('ギャラリーの画像 $name・$tag', tags: ['golden'], (t) async {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, theme: theme,
            home: const RepaintBoundary(key: ValueKey('gallery'), child: Km1Gallery())));
        await t.pump();
        await t.pump(const Duration(milliseconds: 600));
        await expectLater(find.byKey(const ValueKey('gallery')), matchesGoldenFile('goldens/gallery_${name}_$tag.png'));
      });
    }
    for (final s in [16.0, 20.0, 24.0]) {
      testWidgets('アイコンの一覧の画像 ${s.toInt()}px・$tag', tags: ['golden'], (t) async {
        t.view.physicalSize = const Size(1100, 760);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          // 画像に画面の背景（surface）も入れる。透明のままだと白い画面で見たときにダークの見え方を見誤る
          // paint the theme surface into the image; a transparent golden misleads when viewed on white
          home: Scaffold(body: Padding(padding: const EdgeInsets.all(12), child: RepaintBoundary(key: const ValueKey('sheet'),
              child: ColoredBox(color: theme.colorScheme.surface, child: Padding(padding: const EdgeInsets.all(8), child: Km1IconSheet(size: s)))))),
        ));
        await expectLater(find.byKey(const ValueKey('sheet')), matchesGoldenFile('goldens/icons_${s.toInt()}_$tag.png'));
      });
    }
  }
}
