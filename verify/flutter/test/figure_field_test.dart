// Km1Figure・Km1Field（D56）: 組み立て、読み上げ、エラーの出方、値の段。
// Km1Figure and Km1Field: build, semantics, error display, type sizes.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:km1_verify/km1_theme.dart';
import 'package:km1_verify/km1_widgets.dart';

import 'km1_shots.dart';

class _Sample extends StatelessWidget {
  const _Sample({this.error});
  final String? error;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Km1Page(title: '精算', subtitle: '12/4（金）現在', children: [
          const Km1Figure(label: '12 月の立て替え', value: '9,567', unit: '円', caption: '4 件・未精算 3 人'),
          Km1Field(
            label: '金額',
            required: true,
            hint: '例：3200',
            error: error,
            child: TextField(decoration: InputDecoration(error: error == null ? null : const SizedBox.shrink())),
          ),
        ]),
      );
}

void main() {
  km1SetUpFonts();
  km1ScreenTests('figure_field', () => const _Sample());
  km1ScreenTests('figure_field_error', () => const _Sample(error: '金額を入力してください。例：3200'));

  testWidgets('Km1Figure は数を 40・単位を 20 で出し、まとめて読み上げる', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(MaterialApp(theme: Km1Theme.light(), home: const Scaffold(body: Km1Figure(label: '今週の合計', value: '19.5', unit: '時間'))));
    expect(t.widget<Text>(find.text('19.5')).style!.fontSize, 40);
    expect(t.widget<Text>(find.text('時間')).style!.fontSize, 20);
    expect(find.bySemanticsLabel('今週の合計 19.5 時間'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Km1Field はエラーがあるときだけ文を出し、すぐ読み上げる', (t) async {
    await t.pumpWidget(MaterialApp(theme: Km1Theme.light(), home: const _Sample()));
    expect(find.text('金額を入力してください。例：3200'), findsNothing);
    expect(find.textContaining('※必須', findRichText: true), findsOneWidget);
    await t.pumpWidget(MaterialApp(theme: Km1Theme.light(), home: const _Sample(error: '金額を入力してください。例：3200')));
    expect(find.text('金額を入力してください。例：3200'), findsOneWidget);
  });
}
