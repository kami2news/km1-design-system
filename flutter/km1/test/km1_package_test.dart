// パッケージとして入れたときに使えるかを確かめる（gen/flutter_pkg.py の写しではない。手で書いたテスト）
// Checks that the package works when used as a dependency (hand-written, not generated).
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:km1/km1.dart';
import 'package:km1/testing.dart';

class _Screen extends StatelessWidget {
  const _Screen();
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Km1Page(
            title: '今日',
            subtitle: '12/4（金）15:30 現在',
            actions: [FilledButton(onPressed: () {}, child: const Text('予定を追加'))],
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: const [
                Km1ListSectionHeader(title: '締め切り', count: 1),
                Km1ListItem(time: '12/5', title: '統計演習 レポート 3', description: '授業　17:00 まで', category: Km1Category.teal),
              ]),
              const Icon(Km1Icons.timetable, key: Key('font-icon')),
              const Km1BIcon(Km1BIconName.add),
            ],
          ),
        ),
      );
}

void main() {
  km1SetUpFonts();

  test('アイコンのフォントはパッケージの中を指す / icon font resolves inside the package', () {
    expect(Km1Icons.timetable.fontPackage, 'km1');
    expect(Km1Icons.timetable.fontFamily, 'KM1Icons');
  });

  testWidgets('テーマが KM1 になる / theme is KM1', (t) async {
    await t.pumpWidget(MaterialApp(theme: Km1Theme.light(), home: const _Screen()));
    final ctx = t.element(find.byType(Km1Page));
    expect(Theme.of(ctx).extension<Km1Colors>(), isNotNull);
    expect(find.text('今日'), findsOneWidget);
    expect(find.byKey(const Key('font-icon')), findsOneWidget);
  });

  km1ScreenTests('package', () => const _Screen());
}
