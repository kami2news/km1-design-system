// Flutter の見本「予定を追加」（フォーム）・「設定」・「今月の支出」（計器）と Km1Link（D57）の検査。
// 4 つの幅とダークで組み立て、フォームの確かめ方（欄ごと・保存で一覧）、設定がその場で効くこと、削除の確認、リンクの読み上げを見る。
// Checks the form and settings starters and Km1Link.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:km1_verify/add_event_screen.dart';
import 'package:km1_verify/budget_screen.dart';
import 'package:km1_verify/km1_theme.dart';
import 'package:km1_verify/km1_widgets.dart';
import 'package:km1_verify/practice_screen.dart';
import 'package:km1_verify/settings_screen.dart';

import 'km1_shots.dart';

Future<void> _pump(WidgetTester t, Widget w, {Size size = const Size(375, 1400)}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(theme: Km1Theme.light(), home: w));
  await t.pump();
}

void main() {
  km1SetUpFonts();

  km1ScreenTests('add_event', () => AddEventScreen(), check: (t, size, dark) async {
    expect(find.byType(FilledButton), findsOneWidget); // primary は「保存」だけ
  });
  km1ScreenTests('settings', () => SettingsScreen(), check: (t, size, dark) async {
    expect(find.byType(FilledButton), findsNothing); // その場で効くので確定のボタンはない
  });
  km1ScreenTests('budget', () => BudgetScreen(), check: (t, size, dark) async {
    expect(find.byType(FilledButton), findsOneWidget);
  });
  km1ScreenTests('practice', () => const PracticeScreen(), check: (t, size, dark) async {
    expect(find.byType(FilledButton), findsNothing); // 答えるまでは、段を押すことが次の一歩
  });

  testWidgets('家計簿: 通帳のいちばん下の残りと主役の数が同じで、超過は文言でも書く', (t) async {
    await _pump(t, BudgetScreen());
    expect(find.text('19,539'), findsOneWidget);
    expect(find.textContaining('19,539', findRichText: true), findsNWidgets(2));
    expect(find.text('2,800\u00a0円超過'), findsOneWidget);
  });

  const long = '地球環境学特別演習および実験（前期・後期合同、担当教員 3 名によるオムニバス形式）';
  for (final w in [320.0, 375.0, 768.0, 1280.0, 1920.0]) {
    testWidgets('いじわるな中身でもはみ出さない（家計簿・問題） ${w.toInt()}', (t) async {
      final size = Size(w, 800);
      await _pump(t, BudgetScreen(records: const [], today: DateTime(2026, 12, 1)), size: size); // 0 件
      expect(t.takeException(), isNull);
      expect(find.textContaining('まだ記録がありません'), findsOneWidget);
      // 300 件・大きな超過 / 300 rows, far over budget
      await _pump(t, BudgetScreen(today: DateTime(2026, 12, 28), records: [for (var i = 0; i < 300; i++) Expense(DateTime(2026, 12, 1 + i ~/ 11), i % 9 == 0 ? long : '買い物', '食費', i % 17 == 0 ? 98765 : 137)]), size: size);
      expect(t.takeException(), isNull);
      expect(find.text('使いすぎた額'), findsOneWidget);
      // 億の桁・予算 0・月末 / nine digits, zero budget, last day
      await _pump(t, BudgetScreen(today: DateTime(2026, 12, 31), budgets: const {'仕入れ': 912345678, long: 9876543, '空': 0}, records: [Expense(DateTime(2026, 12, 2), 'のし', '空', 300)]), size: size);
      expect(t.takeException(), isNull);
      expect(find.text('今月の残り'), findsOneWidget);
      // 長い問題・9 択 / long text, nine options
      await _pump(t, PracticeScreen(questions: [Question('$long$long', [long + long, for (var i = 0; i < 8; i++) '答え $i', ], 0, long * 4)]), size: size);
      expect(t.takeException(), isNull);
      await t.tap(find.text(long + long).last);
      await t.pump();
      expect(t.takeException(), isNull);
      expect(find.text('正解'), findsOneWidget);
    });
  }

  testWidgets('問題を解く: 押すとすぐ正解が出て選び直せず、終わると点数とやり直し', (t) async {
    await _pump(t, const PracticeScreen(), size: const Size(1280, 800));
    await t.tap(find.text('10\u00a0cm'));
    await t.pump();
    expect(find.text('正解'), findsOneWidget);
    await t.tap(find.text('1\u00a0m'), warnIfMissed: false);
    await t.pump();
    expect(find.text('選んだ答え'), findsNothing);
    await t.tap(find.text('次の問題'));
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.digit1); // 数字のキー。わざとまちがえる
    await t.pump();
    expect(find.text('選んだ答え'), findsOneWidget);
    await t.tap(find.text('次の問題'));
    await t.pump();
    await t.tap(find.text('乱層雲'));
    await t.pump();
    await t.tap(find.text('結果を見る'));
    await t.pump();
    expect(find.text('3\u00a0問のうち 2\u00a0問 正解'), findsOneWidget);
    await t.tap(find.text('まちがえた 1\u00a0問をもう一度'));
    await t.pump();
    expect(find.textContaining('飽和していない空気のかたまり'), findsOneWidget);
    expect(find.textContaining(' / 1\u00a0問', findRichText: true), findsOneWidget);
  });

  group('予定を追加', () {
    testWidgets('空で保存すると、上にエラーの一覧が出て、各欄の下にも文が出る', (t) async {
      NewEvent? saved;
      await _pump(t, AddEventScreen(onSave: (e) => saved = e));
      await t.tap(find.text('保存'));
      await t.pumpAndSettle();
      expect(saved, isNull);
      expect(find.byType(Km1ErrorSummary), findsOneWidget);
      expect(find.text('題名を入力してください。'), findsWidgets);
      expect(find.text('種類を選んでください。'), findsNothing); // 種類は初期値がある
    });

    testWidgets('欄を離れたときは、その欄だけ確かめる', (t) async {
      await _pump(t, AddEventScreen());
      await t.tap(find.byType(TextField).first);
      await t.pump();
      await t.tap(find.byType(TextField).at(1)); // 題名から日付へ
      await t.pump();
      expect(find.text('題名を入力してください。'), findsOneWidget);
      expect(find.text('種類を選んでください。'), findsNothing);
      expect(find.byType(Km1ErrorSummary), findsNothing);
    });

    testWidgets('終了が開始より前なら、開始の時刻を入れて知らせる', (t) async {
      await _pump(t, AddEventScreen());
      final f = find.byType(TextField);
      await t.enterText(f.at(0), '統計演習');
      await t.tap(find.text('授業'));
      await t.enterText(f.at(1), '2026/12/9');
      await t.enterText(f.at(2), '10:00');
      await t.enterText(f.at(3), '9:30');
      await t.tap(find.text('保存'));
      await t.pumpAndSettle();
      expect(find.text('終了は開始（10:00）より後にしてください。'), findsWidgets);
    });

    testWidgets('重なったら知らせ、空いている所を押すと時刻が決まる', (t) async {
      await _pump(t, AddEventScreen(), size: const Size(1280, 800));
      final f = find.byType(TextField);
      await t.enterText(f.at(2), '13:30');
      await t.enterText(f.at(3), '18:00');
      await t.pump();
      expect(find.text('統計演習（13:00〜14:50）など 2\u00a0件と重なっています'), findsOneWidget);
      await t.tapAt(t.getTopLeft(find.byType(Km1TimeGrid)) + const Offset(200, 8 + 64 * 2.7)); // 目盛りは 1 時間 64（タッチ）。11:42 を押すと 11:30 に寄る
      await t.pump();
      expect(find.text('11:30'), findsOneWidget);
      expect(find.text('12:30'), findsOneWidget);
      expect(find.textContaining('重なっています'), findsNothing);
      await t.enterText(f.at(1), '2026/2/30');
      await t.pump();
      expect(find.text('日付が決まると、その日が出ます'), findsOneWidget);
    });

    testWidgets('全部正しければ保存する', (t) async {
      NewEvent? saved;
      await _pump(t, AddEventScreen(onSave: (e) => saved = e));
      final f = find.byType(TextField);
      await t.enterText(f.at(0), '統計演習');
      await t.tap(find.text('授業'));
      await t.enterText(f.at(1), '2026/12/9');
      await t.enterText(f.at(2), '9:00');
      await t.enterText(f.at(3), '10:30');
      await t.tap(find.text('保存'));
      await t.pumpAndSettle();
      expect(saved?.title, '統計演習');
      expect(saved?.kind, '授業');
      expect(find.byType(Km1ErrorSummary), findsNothing);
    });
  });

  group('設定', () {
    testWidgets('スイッチはその場で効く（行を押しても切り替わる）', (t) async {
      Settings? last;
      await _pump(t, SettingsScreen(onChanged: (s) => last = s));
      await t.tap(find.text('授業の 10\u00a0分前'));
      await t.pump();
      expect(last?.classReminder, isFalse);
      expect(find.text('13:00 から W2-101'), findsNothing); // 届く通知もすぐ変わる
      await t.tap(find.text('前の日の 20:00 と、当日の 9:00'));
      await t.pump();
      expect(find.text('届く通知はありません'), findsOneWidget);
    });

    testWidgets('すべて削除は確認を出し、キャンセルなら消さない', (t) async {
      var deleted = false;
      await _pump(t, SettingsScreen(onDeleteAll: () => deleted = true));
      await t.tap(find.widgetWithText(OutlinedButton, 'すべて削除'));
      await t.pumpAndSettle();
      expect(find.text('「予定と締め切り」をすべて削除しますか？'), findsOneWidget);
      await t.tap(find.text('キャンセル'));
      await t.pumpAndSettle();
      expect(deleted, isFalse);
      await t.tap(find.widgetWithText(OutlinedButton, 'すべて削除'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'すべて削除'));
      await t.pumpAndSettle();
      expect(deleted, isTrue);
      expect(find.textContaining('成功：', findRichText: true), findsOneWidget);
    });
  });

  group('Km1Link', () {
    testWidgets('押すと動き、リンクとして読み上げ、別の画面で開くときは注記が付く', (t) async {
      final handle = t.ensureSemantics();
      var n = 0;
      await _pump(t, Scaffold(body: Column(children: [
        Km1Link('提出の決まりを見る', onTap: () => n++),
        Km1Link('大学の時間割を開く', onTap: () {}, external: true),
      ])));
      await t.tap(find.text('提出の決まりを見る'));
      expect(n, 1);
      expect(t.getSemantics(find.byType(Km1Link).first), matchesSemantics(isLink: true, label: '提出の決まりを見る', hasTapAction: true));
      expect(find.bySemanticsLabel('大学の時間割を開く（別の画面で開く）'), findsOneWidget);
      expect(t.getSize(find.byType(Km1Link).first).height, greaterThanOrEqualTo(Km1Space.targetCompact));
      handle.dispose();
    });
  });
}
