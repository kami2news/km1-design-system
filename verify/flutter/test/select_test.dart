// Km1Select（G3）と入力欄の縁 Km1InputBorder（G2）の確かめ
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:km1_verify/km1_theme.dart';
import 'package:km1_verify/km1_widgets.dart';

void main() {
  testWidgets('Km1Select: 開いて選ぶと onChanged が呼ばれる', (t) async {
    String? got;
    await t.pumpWidget(MaterialApp(
      theme: Km1Theme.light(),
      home: Scaffold(
        body: Km1Select<String>(items: const ['日', '週', '月'], labelOf: (v) => v, value: '週', onChanged: (v) => got = v, width: 200),
      ),
    ));
    await t.tap(find.byType(Km1Select<String>));
    await t.pumpAndSettle();
    await t.tap(find.text('月').last);
    await t.pumpAndSettle();
    expect(got, '月');
  });

  testWidgets('入力欄の縁は Km1InputBorder（下辺だけ強調、フォーカスで 2px の紺）', (t) async {
    final theme = Km1Theme.light();
    final c = theme.extension<Km1Colors>()!;
    final enabled = theme.inputDecorationTheme.enabledBorder as Km1InputBorder;
    final focused = theme.inputDecorationTheme.focusedBorder as Km1InputBorder;
    expect(enabled.borderSide.color, c.stroke);
    expect(enabled.bottom.color, c.strokeStrong);
    expect(focused.bottom.color, c.brandStroke);
    expect(focused.bottom.width, 2);
  });
}
