// Km1Accordion・Km1Toolbar・スライダーと回る印のテーマ（G3）の確かめ
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:km1_verify/km1_theme.dart';
import 'package:km1_verify/km1_widgets.dart';

Widget _app(Widget child) => MaterialApp(theme: Km1Theme.light(), home: Scaffold(body: child));

void main() {
  testWidgets('Km1Accordion: 見出しを押すと開き、読み上げに開閉の状態が付く', (t) async {
    await t.pumpWidget(_app(const Km1Accordion(children: [
      Km1AccordionItem(title: '提出の決まり', child: Text('PDF で提出します。')),
    ])));
    expect(find.text('PDF で提出します。'), findsNothing);
    final h = t.ensureSemantics();
    expect(t.getSemantics(find.text('提出の決まり')), isSemantics(isButton: true, hasExpandedState: true, isExpanded: false));
    await t.tap(find.text('提出の決まり'));
    await t.pumpAndSettle();
    expect(find.text('PDF で提出します。'), findsOneWidget);
    h.dispose();
  });

  testWidgets('Km1Toolbar: 読み上げの名前が付き、右の矢印キーで次のボタンへ', (t) async {
    final a = FocusNode(), b = FocusNode();
    await t.pumpWidget(_app(Km1Toolbar(label: '文字の書式', children: [
      TextButton(focusNode: a, onPressed: () {}, child: const Text('太字')),
      TextButton(focusNode: b, onPressed: () {}, child: const Text('斜体')),
    ])));
    final h = t.ensureSemantics();
    expect(find.bySemanticsLabel('文字の書式'), findsOneWidget);
    a.requestFocus();
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    expect(b.hasFocus, isTrue);
    h.dispose();
  });

  test('スライダーと回る印のテーマ', () {
    final th = Km1Theme.light();
    final c = th.extension<Km1Colors>()!;
    expect(th.sliderTheme.trackHeight, 4);
    expect(th.sliderTheme.activeTrackColor, c.brandStroke);
    expect(th.sliderTheme.thumbShape, isA<Km1SliderThumb>());
    expect(th.progressIndicatorTheme.color, c.brandStroke);
  });
}
