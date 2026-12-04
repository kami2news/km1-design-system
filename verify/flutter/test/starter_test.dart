// Flutter の見本「今日」（starter/flutter/today_screen.dart）と Km1Page（D54）の検査。
// 目の確認の幅（320・375・768・1280）とダークで組み立て、はみ出し・例外がないか、一覧が題名と縦にそろうか、
// 押す所の高さが足りるかを見る。
//
// 撮る（目の確認、AGENTS.md 7 章）: 本物の書体で画像を出す。CI では動かない（KM1_SHOTS がないと飛ばす）。
//   KM1_SHOTS=1 KM1_FONT_JP=<Noto Sans JP の ttf か、太さ違いを入れたフォルダ> flutter test --update-goldens test/starter_test.dart
//   → test/shots/today_<幅>_<light|dark>.png（.gitignore 済み）。KM1_FONT_JP がなければ文字は四角で描かれる。
// Checks the Flutter starter and Km1Page; with KM1_SHOTS=1 it also writes screenshots for the visual check.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:km1_verify/km1_theme.dart';
import 'package:km1_verify/today_screen.dart';

const _sizes = [Size(320, 900), Size(375, 900), Size(768, 900), Size(1280, 900)];

Future<void> _pump(WidgetTester t, Size size, ThemeData theme) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, theme: theme,
      home: const RepaintBoundary(key: ValueKey('screen'), child: TodayScreen())));
  await t.pump();
}

void main() {
  final shots = Platform.environment['KM1_SHOTS'] == '1';
  setUpAll(() async {
    final icons = FontLoader('KM1Icons')..addFont(rootBundle.load('fonts/KM1Icons.ttf'));
    await icons.load();
    final jp = Platform.environment['KM1_FONT_JP'];
    if (shots && jp != null) {
      // ファイル 1 つか、太さ違いの ttf・otf を入れたフォルダ / one file, or a folder of weights
      final files = FileSystemEntity.isDirectorySync(jp)
          ? Directory(jp).listSync().whereType<File>().where((f) => RegExp(r'\.(ttf|otf)$').hasMatch(f.path)).toList()
          : [File(jp)];
      final loader = FontLoader(Km1Text.fontFamily);
      for (final f in files) {
        loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
      }
      await loader.load();
    }
  });

  for (final dark in [false, true]) {
    final theme = dark ? Km1Theme.dark() : Km1Theme.light();
    final tag = dark ? 'dark' : 'light';
    for (final size in _sizes) {
      testWidgets('見本「今日」${size.width.toInt()}・$tag', (t) async {
        await _pump(t, size, theme);
        expect(t.takeException(), isNull);

        // 題名・一覧の見出し・行の題名が、同じ左端にそろう（Km1Page の中は一覧の左右の余白が 0）
        // title, section heading and row titles share one left edge
        final left = t.getTopLeft(find.text('今日')).dx;
        expect(t.getTopLeft(find.text('このあと')).dx, left);
        expect(t.getTopLeft(find.text('12/3')).dx, left);

        // 中身は 720 より広がらない / content never wider than 720
        final right = t.getTopRight(find.text('締め切り').first).dx;
        expect(right - left, lessThanOrEqualTo(720));

        // primary は 1 つ。押す所の高さは端末の決まり（テストは Android 扱いで 44）
        // one primary; its height follows the platform target
        expect(find.byType(FilledButton), findsOneWidget);
        expect(t.getSize(find.byType(FilledButton)).height, greaterThanOrEqualTo(Km1Space.targetCompact));

        if (shots) {
          await expectLater(find.byKey(const ValueKey('screen')),
              matchesGoldenFile('shots/today_${size.width.toInt()}_$tag.png'));
        }
      });
    }
  }

  testWidgets('狭い幅では操作が題名の下の右に回る', (t) async {
    await _pump(t, const Size(320, 900), Km1Theme.light());
    final title = t.getRect(find.text('今日'));
    final add = t.getRect(find.byType(FilledButton));
    expect(add.top, greaterThan(title.bottom));
    expect(add.right, closeTo(320 - Km1Space.lg, 0.5));
  });

  testWidgets('広い幅では操作が題名の行の右にある', (t) async {
    await _pump(t, const Size(1280, 900), Km1Theme.light());
    final title = t.getRect(find.text('今日'));
    final add = t.getRect(find.byType(FilledButton));
    expect(add.top, lessThan(title.bottom));
    expect(add.left, greaterThan(title.right));
  });
}
