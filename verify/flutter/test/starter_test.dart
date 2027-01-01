// Flutter の見本「今日」（starter/flutter/today_screen.dart）と Km1Page（D54）の検査。
// 目の確認の幅（320・375・768・1280）とダークで組み立て、はみ出し・例外がないか、一覧が題名と縦にそろうか、
// 押す所の高さが足りるかを見る。組み立てと撮る仕組みは starter/flutter/km1_shots.dart（CI が test/ に写す）。
//
// 撮る（目の確認、AGENTS.md 7 章）: 本物の書体で画像を出す。CI では撮らない。
//   KM1_SHOTS=1 KM1_FONT_JP=<Noto Sans JP の ttf か、太さ違いを入れたフォルダ> flutter test --update-goldens test/starter_test.dart
//   → test/shots/today_<幅>_<light|dark>.png（.gitignore 済み）
// Checks the Flutter starter and Km1Page; with KM1_SHOTS=1 it also writes screenshots for the visual check.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:km1_verify/km1_theme.dart';
import 'package:km1_verify/km1_widgets.dart';
import 'package:km1_verify/today_screen.dart';

import 'km1_shots.dart';

void main() {
  km1SetUpFonts();

  km1ScreenTests('today', () => TodayScreen(), check: (t, size, dark) async {
    // 補足の列は、札のある行とない行で同じ左端にそろう（D69）/ notes line up with or without a mark
    if (size.width >= 1280) expect(t.getTopLeft(find.text('Moodle に提出')).dx, t.getTopLeft(find.text('実験棟\u00a02F')).dx);
    // primary は 1 つ。押す所の高さは端末の決まり / one primary; its height follows the platform target
    expect(find.byType(FilledButton), findsOneWidget);
    expect(t.getSize(find.byType(FilledButton)).height, greaterThanOrEqualTo(Km1Space.targetCompact));
  });

  Future<void> pump(WidgetTester t, Size size) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: Km1Theme.light(), home: TodayScreen()));
    await t.pump();
  }

  testWidgets('面の頭: 入る幅では題名の行の右、入らない幅では題名の下に操作が回る', (t) async {
    Future<(Rect, Rect)> at(double w) async {
      await t.pumpWidget(MaterialApp(
        theme: Km1Theme.light(),
        home: Scaffold(body: Align(alignment: Alignment.topLeft, child: SizedBox(width: w, child: Km1PaneHead(title: '12 月の記録', note: '12:05 現在', actions: [FilledButton(onPressed: () {}, child: const Text('記録を追加'))])))),
      ));
      return (t.getRect(find.text('12 月の記録')), t.getRect(find.byType(FilledButton)));
    }

    final (title, add) = await at(600);
    expect(add.top, lessThan(title.bottom));
    expect(add.right, closeTo(600 - Km1Space.xxl, 0.5));
    final (title2, add2) = await at(240);
    expect(add2.top, greaterThan(title2.bottom));
    expect(add2.left, closeTo(Km1Space.lg, 0.5));
  });

  testWidgets('外枠: 1024 以上は上の 1 行と横に並ぶ面、狭いと下のタブと上下に重なる面（D67）', (t) async {
    await pump(t, const Size(1280, 900));
    expect(find.byType(NavigationBar), findsNothing);
    expect(t.getRect(find.text('今日')).bottom, lessThanOrEqualTo(Km1Shell.barHeight));
    expect(t.getTopLeft(find.text('気象学')).dx, greaterThan(640));
    await pump(t, const Size(375, 900));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(t.getTopLeft(find.text('気象学')).dx, lessThan(200));
  });

  testWidgets('次の予定の読み上げに残り時間が入り、空いている時間が書いてある（D70）', (t) async {
    final h = t.ensureSemantics();
    await pump(t, const Size(1280, 900));
    expect(find.bySemanticsLabel(RegExp('統計演習.*あと 55\u00a0分')), findsOneWidget);
    expect(find.text('2\u00a0時間\u00a040\u00a0分あき'), findsOneWidget);
    h.dispose();
  });

  Future<void> show(WidgetTester t, Widget w, [Size size = const Size(1280, 900)]) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: Km1Theme.light(), home: w));
    await t.pump();
  }

  // いじわるな中身: 日またぎ・重なり・15 分・長い名前・0 件・年またぎ / hostile content
  const long = '地球環境学特別演習および実験（前期・後期合同、担当教員 3 名によるオムニバス形式）';
  testWidgets('日をまたぐ予定は、翌日の終わりまでの残りを出し、次の日は 0:00 から出る', (t) async {
    final h = t.ensureSemantics();
    final night = [Plan(DateTime(2026, 12, 31), '夜勤', start: 22 * 60, end: 2 * 60)];
    await show(t, TodayScreen(now: DateTime(2026, 12, 31, 23, 50), plans: night));
    expect(find.bySemanticsLabel(RegExp('夜勤.*翌\u00a02:00.*終わりまで 2\u00a0時間\u00a010\u00a0分')), findsOneWidget);
    await show(t, TodayScreen(now: DateTime(2027, 1, 1, 0, 40), plans: night));
    expect(find.bySemanticsLabel(RegExp('夜勤 0:00〜2:00.*終わりまで 1\u00a0時間\u00a020\u00a0分')), findsOneWidget);
    h.dispose();
  });
  for (final w in [320.0, 375.0, 768.0, 1280.0, 1920.0]) {
    testWidgets('いじわるな中身でもはみ出さない ${w.toInt()}', (t) async {
      final d = DateTime(2026, 12, 2);
      await show(t, TodayScreen(plans: const []), Size(w, 800));
      expect(t.takeException(), isNull);
      await show(
        t,
        TodayScreen(plans: [
          for (var i = 0; i < 6; i++) Plan(d, '重なる予定 $i', place: long, start: 780, end: 850 + i * 8),
          Plan(d, '朝礼', start: 540, end: 555),
          Plan(d, long, place: long, start: 600, end: 615),
          Plan(d, long, place: long),
          for (var i = 0; i < 20; i++) Plan(DateTime(2026, 12, 3), i.isEven ? long : '予定', place: i % 3 == 0 ? long : '', start: 480 + i * 20, end: 500 + i * 20),
        ]),
        Size(w, 800),
      );
      expect(t.takeException(), isNull);
    });
  }
}
