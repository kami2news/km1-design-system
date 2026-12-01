// D53（絞り込みと比較）: 組み立て・条件を外すと件数が変わる・違いだけ表示・画像での比較。
// D53: builds, removing a condition updates the count, diff-only hides identical rows, goldens.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:km1_verify/km1_theme.dart';
import 'package:km1_verify/km1_widgets.dart';
import 'package:km1_verify/gallery.dart';

Widget _app(ThemeData theme, Widget child, {double width = 390}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: MediaQuery(
        data: MediaQueryData(size: Size(width, 1600)),
        child: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(Km1Space.lg), child: child)),
      ),
    );

void main() {
  setUpAll(() async {
    final loader = FontLoader('KM1Icons')..addFont(rootBundle.load('fonts/KM1Icons.ttf'));
    await loader.load();
  });

  testWidgets('条件を外すと件数が変わる', (t) async {
    t.view.physicalSize = const Size(390, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(Km1Theme.light(), const Km1D53Sheet()));
    expect(find.bySemanticsLabel('24 件'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('〜15 万円 を外す'));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('38 件'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('違いだけ表示で、同じ値の行が消える', (t) async {
    t.view.physicalSize = const Size(390, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(Km1Theme.light(), const Km1D53Sheet()));
    expect(find.text('OS'), findsOneWidget);
    await t.tap(find.byType(Switch));
    await t.pumpAndSettle();
    expect(find.text('OS'), findsNothing);
    expect(find.text('重さ'), findsWidgets);
  });

  for (final dark in [false, true]) {
    final theme = dark ? Km1Theme.dark() : Km1Theme.light();
    final tag = dark ? 'dark' : 'light';
    testWidgets('D53 の部品・$tag', tags: ['golden'], (t) async {
      t.view.physicalSize = const Size(390, 1600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(_app(theme, RepaintBoundary(key: const ValueKey('d53'), child: ColoredBox(color: theme.colorScheme.surface, child: const Km1D53Sheet()))));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await expectLater(find.byKey(const ValueKey('d53')), matchesGoldenFile('goldens/d53_$tag.png'));
    });
  }
}
