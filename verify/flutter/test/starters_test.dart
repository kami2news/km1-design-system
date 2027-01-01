// Flutter の見本「予定を追加」（フォーム）・「設定」・「今月の支出」（計器）と Km1Link（D57）の検査。
// 4 つの幅とダークで組み立て、フォームの確かめ方（欄ごと・保存で一覧）、設定がその場で効くこと、削除の確認、リンクの読み上げを見る。
// Checks the form and settings starters and Km1Link.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:km1_verify/add_event_screen.dart';
import 'package:km1_verify/budget_screen.dart';
import 'package:km1_verify/km1_theme.dart';
import 'package:km1_verify/km1_widgets.dart';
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

  km1ScreenTests('add_event', () => const AddEventScreen(), check: (t, size, dark) async {
    expect(find.byType(FilledButton), findsOneWidget); // primary は「保存」だけ
  });
  km1ScreenTests('settings', () => const SettingsScreen(), check: (t, size, dark) async {
    expect(find.byType(FilledButton), findsNothing); // その場で効くので確定のボタンはない
  });
  km1ScreenTests('budget', () => const BudgetScreen(), check: (t, size, dark) async {
    expect(find.byType(Km1Readout), findsOneWidget); // 計器は 1 つ
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('今月の支出: 予算を超えた分類は文言でも書く', (t) async {
    await _pump(t, const BudgetScreen());
    expect(find.text('予算超え 2,800\u00a0円'), findsOneWidget);
    expect(find.text('交際'), findsWidgets);
  });

  testWidgets('家計簿: 分類の予算・支出・記録の残りの計が合う', (t) async {
    final spent = BudgetScreen.expenses.fold<int>(0, (s, e) => s + e.amount);
    final names = BudgetScreen.budgets.map((b) => b.$1).toSet();
    expect(BudgetScreen.expenses.every((e) => names.contains(e.kind)), isTrue); // 分類のない記録がない
    expect(BudgetScreen.budgets.fold<int>(0, (s, b) => s + b.$2) - spent, 47600);
    await _pump(t, const BudgetScreen(), size: const Size(1280, 1400));
    expect(find.text('残り\u00a047,600'), findsOneWidget); // いちばん新しい記録の残り = 計器の残り
    expect(find.text('47,600\u00a0円'), findsOneWidget);
  });

  for (final w in [320.0, 1280.0]) {
    testWidgets('右の列の中身は、狭い画面では下に 1 回だけ出る（幅 $w）', (t) async {
      await _pump(t, const SettingsScreen(), size: Size(w, 2400));
      expect(find.text('次に届く通知'), findsOneWidget);
      await _pump(t, const BudgetScreen(), size: Size(w, 2400));
      expect(find.text('小型ヒーター'), findsOneWidget);
    });
  }

  group('予定を追加', () {
    testWidgets('重なる予定は止めずに知らせ、端が接するだけなら出さない', (t) async {
      NewEvent? saved;
      await _pump(t, AddEventScreen(onSave: (e) => saved = e), size: const Size(1280, 1400));
      final f = find.byType(TextField);
      expect(find.textContaining('重なっています'), findsNothing);
      await t.enterText(f.at(2), '14:50');
      await t.enterText(f.at(3), '17:30');
      await t.pump();
      expect(find.textContaining('重なっています'), findsNothing);
      await t.enterText(f.at(2), '14:00');
      await t.enterText(f.at(3), '18:00');
      await t.pump();
      expect(find.text('統計演習（13:00〜14:50）、アルバイト（17:30〜21:30）と重なっています。このまま保存もできます。'), findsOneWidget);
      await t.enterText(f.at(0), '面談');
      await t.tap(find.text('その他'));
      await t.tap(find.text('保存'));
      await t.pumpAndSettle();
      expect(saved?.title, '面談');
    });

    testWidgets('空いている所を押すと時刻が入り、日付を変えるとその日の予定に替わる', (t) async {
      await _pump(t, const AddEventScreen(), size: const Size(1280, 1400));
      final label = t.getTopLeft(find.text('11:00'));
      await t.tapAt(label + const Offset(200, 30)); // 11:30 過ぎ
      await t.pump();
      expect(t.widget<TextField>(find.byType(TextField).at(2)).controller!.text, '11:30');
      expect(t.widget<TextField>(find.byType(TextField).at(3)).controller!.text, '12:30');
      await t.enterText(find.byType(TextField).at(1), '2026/12/03');
      await t.pump();
      expect(find.text('12/3（木）の予定'), findsOneWidget);
      expect(find.text('地球化学実験'), findsOneWidget);
      await t.enterText(find.byType(TextField).at(1), '12月');
      await t.pump();
      expect(find.text('日付を書くと、その日の予定が出ます'), findsOneWidget);
    });

    testWidgets('長い題名・真夜中までの予定・短い予定でもはみ出さない', (t) async {
      for (final w in [320.0, 1024.0, 1280.0, 1920.0]) {
        await _pump(t, AddEventScreen(key: ValueKey(w), start: '0:00', end: '23:59', plans: [
          DayPlan('2026/12/2', '9:00', '9:10', '打ち合わせ' * 12, '部室棟' * 12, 'サークル'),
          const DayPlan('2026/12/2', '20:00', '23:50', '夜の予定', '', 'その他'),
        ]), size: Size(w, 1400));
        await t.enterText(find.byType(TextField).first, '長い題名' * 30);
        await t.pump();
        expect(t.takeException(), isNull);
      }
    });
  });

  group('予定を追加（確かめ方）', () {
    testWidgets('空で保存すると、上にエラーの一覧が出て、各欄の下にも文が出る', (t) async {
      NewEvent? saved;
      await _pump(t, AddEventScreen(onSave: (e) => saved = e));
      await t.tap(find.text('保存'));
      await t.pumpAndSettle();
      expect(saved, isNull);
      expect(find.byType(Km1ErrorSummary), findsOneWidget);
      expect(find.text('タイトルを入力してください。'), findsWidgets);
      expect(find.text('種類を選んでください。'), findsWidgets);
    });

    testWidgets('欄を離れたときは、その欄だけ確かめる', (t) async {
      await _pump(t, const AddEventScreen());
      await t.tap(find.byType(TextField).first);
      await t.pump();
      await t.tap(find.byType(TextField).at(1)); // タイトルから日付へ
      await t.pump();
      expect(find.text('タイトルを入力してください。'), findsOneWidget);
      expect(find.text('種類を選んでください。'), findsNothing);
      expect(find.byType(Km1ErrorSummary), findsNothing);
    });

    testWidgets('終了が開始より前なら、開始の時刻を入れて知らせる', (t) async {
      await _pump(t, const AddEventScreen());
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
      await t.tap(find.text('授業の開始前の通知'));
      await t.pump();
      expect(last?.classReminder, isTrue);
    });

    testWidgets('次に届く通知は、スイッチに合わせて変わる', (t) async {
      await _pump(t, const SettingsScreen(), size: const Size(1280, 1400));
      expect(find.text('統計演習'), findsNothing); // 授業の通知はオフ
      await t.tap(find.text('授業の開始前の通知'));
      await t.pump();
      expect(find.text('統計演習'), findsOneWidget);
      await t.tap(find.text('授業の開始前の通知'));
      await t.tap(find.text('締め切りの通知'));
      await t.pump();
      expect(find.textContaining('通知は届きません'), findsOneWidget);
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
