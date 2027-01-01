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

// 外枠（Km1Shell）の移動の列にも同じ言葉が出るので、Km1Page の中だけを探す / look inside Km1Page only
Finder inPage(Finder f) => find.descendant(of: find.byType(Km1Page), matching: f);

void main() {
  km1SetUpFonts();

  km1ScreenTests('today', () => const TodayScreen(), check: (t, size, dark) async {
    // 題名・一覧の見出し・行の題名が、同じ左端にそろう（Km1Page の中は一覧の左右の余白が 0）
    // title, section heading and row titles share one left edge
    final left = t.getTopLeft(inPage(find.text('今日'))).dx;
    expect(t.getTopLeft(inPage(find.text('このあと'))).dx, left);
    expect(t.getTopLeft(inPage(find.text('12/3'))).dx, left);

    // 中身は 720 より広がらない / content never wider than 720
    final right = t.getTopRight(inPage(find.text('締め切り')).first).dx;
    expect(right - left, lessThanOrEqualTo(720));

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

  testWidgets('狭い幅では操作が題名の下の右に回る', (t) async {
    await pump(t, const Size(320, 900));
    final title = t.getRect(inPage(find.text('今日')));
    final add = t.getRect(find.byType(FilledButton));
    expect(add.top, greaterThan(title.bottom));
    expect(add.right, closeTo(320 - Km1Space.lg, 0.5));
  });

  testWidgets('広い幅では操作が題名の行の右にある', (t) async {
    await pump(t, const Size(1280, 900));
    final title = t.getRect(inPage(find.text('今日')));
    final add = t.getRect(find.byType(FilledButton));
    expect(add.top, lessThan(title.bottom));
    expect(add.left, greaterThan(title.right));
  });

  testWidgets('主役の帯に出した予定を、一覧に繰り返さない（D67）', (t) async {
    await pump(t, const Size(1280, 900));
    expect(find.text('統計演習'), findsOneWidget);
    expect(find.text('アルバイト'), findsNWidgets(2)); // 今日と明日
  });

  testWidgets('外枠: 1024 以上は移動の列と補助の列、狭いと下のタブ（D63）', (t) async {
    await pump(t, const Size(1280, 900));
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('明日 12/3（木）'), findsOneWidget);
    expect(t.getTopLeft(inPage(find.text('今日'))).dx, greaterThanOrEqualTo(Km1Shell.sidebarWidth));
    await pump(t, const Size(375, 900));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('明日 12/3（木）'), findsNothing);
  });
}
