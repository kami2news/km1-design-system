// D52（計器と動く数）: 組み立て・数が変わったときの回り方・動きを減らす設定・画像での比較。
// D52: builds, rolls on change, stays still with reduced motion, and is compared against goldens.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:km1_verify/km1_theme.dart';
import 'package:km1_verify/km1_widgets.dart';
import 'package:km1_verify/gallery.dart';

Widget _app(ThemeData theme, Widget child, {bool still = false}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: MediaQuery(
        data: MediaQueryData(size: const Size(390, 900), disableAnimations: still),
        child: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(Km1Space.lg), child: child)),
      ),
    );

void main() {
  setUpAll(() async {
    final loader = FontLoader('KM1Icons')..addFont(rootBundle.load('fonts/KM1Icons.ttf'));
    await loader.load();
  });

  testWidgets('数が変わると回り、止まると新しい値になる', (t) async {
    final key = GlobalKey<Km1D52SheetState>();
    await t.pumpWidget(_app(Km1Theme.light(), Km1D52Sheet(key: key)));
    expect(find.bySemanticsLabel('115,800'), findsOneWidget);
    key.currentState!.add(1380);
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(t.hasRunningAnimations, isTrue);
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('117,180'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('動きを減らす設定では回らない', (t) async {
    final key = GlobalKey<Km1D52SheetState>();
    await t.pumpWidget(_app(Km1Theme.light(), Km1D52Sheet(key: key), still: true));
    await t.pump();
    key.currentState!.add(1380);
    await t.pump();
    expect(t.hasRunningAnimations, isFalse);
  });

  testWidgets('予算を超えると超過を文字で出す', (t) async {
    await t.pumpWidget(_app(Km1Theme.light(), const Km1D52Sheet(initial: 123800)));
    await t.pumpAndSettle();
    expect(find.text('超過'), findsOneWidget);
    expect(find.text('4,800 円'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    final theme = dark ? Km1Theme.dark() : Km1Theme.light();
    final tag = dark ? 'dark' : 'light';
    testWidgets('D52 の部品・$tag', tags: ['golden'], (t) async {
      t.view.physicalSize = const Size(390, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(_app(theme, RepaintBoundary(key: const ValueKey('d52'), child: ColoredBox(color: theme.colorScheme.surface, child: const Km1D52Sheet()))));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await expectLater(find.byKey(const ValueKey('d52')), matchesGoldenFile('goldens/d52_$tag.png'));
    });
  }
}
