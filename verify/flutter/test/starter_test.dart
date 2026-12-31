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

  km1ScreenTests('today', () => const TodayScreen(), check: (t, size, dark) async {
    // 見出しセルの文字の左端が、どのまとまりでもそろう / group headings share one left edge
    final left = t.getTopLeft(find.text('12/3（木）')).dx;
    expect(t.getTopLeft(find.text('12/12（土）')).dx, left);

    // 補足の列は、札のある行とない行で同じ左端にそろう（D69）/ notes line up with or without a badge
    expect(t.getTopLeft(find.text('Moodle に提出')).dx, t.getTopLeft(find.text('実験棟 2F')).dx);

    // primary は 1 つ。押す所の高さは端末の決まり / one primary; its height follows the platform target
    expect(find.byType(FilledButton), findsOneWidget);
    expect(t.getSize(find.byType(FilledButton)).height, greaterThanOrEqualTo(Km1Space.targetCompact));
  });

  Future<void> pump(WidgetTester t, Size size) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: Km1Theme.light(), home: const TodayScreen()));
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
    expect(add.right, closeTo(600 - Km1Space.lg, 0.5));
    final (title2, add2) = await at(240);
    expect(add2.top, greaterThan(title2.bottom));
    expect(add2.left, closeTo(Km1Space.lg, 0.5));
  });

  testWidgets('外枠: 1024 以上は上の帯と横に並ぶ面、狭いと下のタブと上下に重なる面（D67）', (t) async {
    await pump(t, const Size(1280, 900));
    expect(find.byType(NavigationBar), findsNothing);
    expect(t.getRect(find.text('今日')).bottom, lessThanOrEqualTo(Km1Shell.barHeight + 4));
    expect(t.getTopLeft(find.text('この先')).dx, greaterThan(600));
    // 移動先は狭い画面でも押せる高さ / touch-height destinations below 1024
    await pump(t, const Size(375, 900));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(t.getTopLeft(find.text('この先')).dx, lessThan(40));
  });

  testWidgets('次の予定は 1 つだけで、読み上げに残り時間が入る（D70）', (t) async {
    final h = t.ensureSemantics();
    await pump(t, const Size(1280, 900));
    expect(TodayScreen.events.where((e) => e.state == Km1EventState.next).length, 1);
    expect(find.bySemanticsLabel(RegExp('統計演習.*あと 55 分')), findsOneWidget);
    h.dispose();
  });
}
