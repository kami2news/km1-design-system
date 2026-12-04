// Km1Alert（D55）: 4 つの種類で組み立て、種類の言葉が出ること、閉じるボタンの大きさと読み上げ、すぐ読み上げる種類を見る。
// Km1Alert: kind words, close button size and label, live region for warning and danger.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:km1_verify/km1_theme.dart';
import 'package:km1_verify/km1_widgets.dart';

Widget _app(ThemeData theme, Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Scaffold(body: Km1Page(title: 'お知らせ', children: [child])),
    );

void main() {
  setUpAll(() async {
    final loader = FontLoader('KM1Icons')..addFont(rootBundle.load('fonts/KM1Icons.ttf'));
    await loader.load();
  });

  for (final dark in [false, true]) {
    testWidgets('4 つの種類・${dark ? 'dark' : 'light'}', (t) async {
      t.view.physicalSize = const Size(320, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(_app(dark ? Km1Theme.dark() : Km1Theme.light(), Column(children: const [
        Km1Alert(status: Km1AlertStatus.info, title: '明日は休講です', body: '統計演習は 12/9 に振り替えです。'),
        SizedBox(height: Km1Space.md),
        Km1Alert(status: Km1AlertStatus.success, title: '提出しました'),
        SizedBox(height: Km1Space.md),
        Km1Alert(status: Km1AlertStatus.warning, title: '提出期限が近づいています', body: '明日 17:00 までに提出してください。'),
        SizedBox(height: Km1Space.md),
        Km1Alert(status: Km1AlertStatus.danger, title: '保存できませんでした', body: '通信できません。つながってからもう一度保存してください。'),
      ])));
      expect(t.takeException(), isNull);
      for (final k in ['情報：', '成功：', '注意：', 'エラー：']) {
        expect(find.textContaining(k, findRichText: true), findsOneWidget);
      }
    });
  }

  testWidgets('閉じるボタンは押す所が足り、「閉じる」と読み上げる', (t) async {
    var closed = false;
    await t.pumpWidget(_app(Km1Theme.light(),
        Km1Alert(status: Km1AlertStatus.info, title: '新しい時間割が届きました', onClose: () => closed = true)));
    final btn = find.byType(IconButton);
    expect(t.getSize(btn).height, greaterThanOrEqualTo(Km1Space.targetCompact));
    expect(find.byTooltip('閉じる'), findsOneWidget);
    await t.tap(btn);
    expect(closed, isTrue);
  });

  testWidgets('注意とエラーはすぐ読み上げる', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(_app(Km1Theme.light(), const Km1Alert(status: Km1AlertStatus.danger, title: '保存できませんでした')));
    expect(t.getSemantics(find.byType(Km1Alert)), matchesSemantics(isLiveRegion: true, label: 'エラー：保存できませんでした'));
    handle.dispose();
  });
}
