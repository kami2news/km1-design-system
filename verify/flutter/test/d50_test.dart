// D50 の部品を、スマホと PC の幅、ライトとダークで組み立てて、例外や はみ出しがないかを見る。画像でも比べる。
// Builds the D50 components at phone and desktop widths in light and dark; also compared against goldens.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:km1_verify/km1_theme.dart';
import 'package:km1_verify/km1_widgets.dart';
import 'package:km1_verify/gallery.dart';

void main() {
  setUpAll(() async {
    final loader = FontLoader('KM1Icons')..addFont(rootBundle.load('fonts/KM1Icons.ttf'));
    await loader.load();
  });
  test('km1FormatYen', () {
    expect(km1FormatYen(38400), '38,400\u00A0円');
    expect(km1FormatYen(-1200), '\u22121,200\u00A0円');
    expect(km1FormatYen(500, sign: true), '+500\u00A0円');
    expect(km1FormatYen(1234567, unit: false), '1,234,567');
  });
  for (final dark in [false, true]) {
    final theme = dark ? Km1Theme.dark() : Km1Theme.light();
    final tag = dark ? 'dark' : 'light';
    for (final (name, size) in [('phone', const Size(390, 900)), ('desktop', const Size(1280, 900))]) {
      testWidgets('D50 の部品 $name・$tag', tags: ['golden'], (t) async {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, theme: theme,
            home: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(Km1Space.lg),
                child: RepaintBoundary(key: const ValueKey('d50'), child: ColoredBox(color: theme.colorScheme.surface, child: const Km1D50Sheet()))))));
        await t.pump();
        expect(t.takeException(), isNull);
        await expectLater(find.byKey(const ValueKey('d50')), matchesGoldenFile('goldens/d50_${name}_$tag.png'));
      });
    }
  }
}
