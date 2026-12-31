// Flutter の見本「予定を追加」（フォーム）・「設定」・「今月の支出」（計器）と Km1Link（D57）の検査。
// 4 つの幅とダークで組み立て、フォームの確かめ方（欄ごと・保存で一覧）、設定がその場で効くこと、削除の確認、リンクの読み上げを見る。
// Checks the form and settings starters and Km1Link.
import 'package:material_ui/material_ui.dart';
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

  km1ScreenTests('add_event', () => const AddEventScreen(), check: (t, size, dark) async {
    expect(find.byType(FilledButton), findsOneWidget); // primary は「保存」だけ
  });
  km1ScreenTests('settings', () => const SettingsScreen(), check: (t, size, dark) async {
    expect(find.byType(FilledButton), findsNothing); // その場で効くので確定のボタンはない
  });
  km1ScreenTests('budget', () => const BudgetScreen(), check: (t, size, dark) async {
    expect(find.byType(Km1Figure), findsOneWidget); // 主役の数は 1 つ
    expect(find.byType(FilledButton), findsOneWidget);
  });
  km1ScreenTests('practice', () => const PracticeScreen(), check: (t, size, dark) async {
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('家計簿: 通帳のいちばん下の残り・主役の数・計が同じで、超過は文言でも書く', (t) async {
    await _pump(t, const BudgetScreen());
    expect(find.text('19,539'), findsNWidgets(3));
    expect(find.text('2,800\u00a0超過'), findsOneWidget);
  });

  testWidgets('問題を解く: 選ばずに押すと知らせ、答え合わせのあとは選び直せず、次へ進む', (t) async {
    await _pump(t, const PracticeScreen());
    await t.tap(find.text('答え合わせ'));
    await t.pump();
    expect(find.text('答えを 1 つ選んでください。'), findsOneWidget);
    await t.tap(find.text('10\u00a0cm'));
    await t.tap(find.text('答え合わせ'));
    await t.pump();
    expect(find.textContaining('正解。答えは'), findsOneWidget);
    await t.tap(find.text('1\u00a0m'), warnIfMissed: false);
    await t.pump();
    expect(find.textContaining('不正解'), findsNothing);
    await t.tap(find.text('次の問題'));
    await t.pump();
    expect(find.textContaining('飽和していない空気のかたまり'), findsOneWidget);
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
      await _pump(t, const AddEventScreen());
      await t.tap(find.byType(TextField).first);
      await t.pump();
      await t.tap(find.byType(TextField).at(1)); // 題名から日付へ
      await t.pump();
      expect(find.text('題名を入力してください。'), findsOneWidget);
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
      await t.tap(find.text('授業の 10\u00a0分前'));
      await t.pump();
      expect(last?.classReminder, isTrue);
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
