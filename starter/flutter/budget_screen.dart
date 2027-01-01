// KM1 の Flutter の見本「家計簿」— 記録と、上限と比べて読む量の型。AI はこの作り方を写して始める（AGENTS.md 5.3）。
// The Flutter passbook starter: a running balance on the left, what is left of the budget on the right.
//
// 設計メモ（AGENTS.md 2.3 節）:
//   用事     = 使った記録を付ける。月末まであといくら使えるか見る
//   手本     = 預金通帳（日付・内容・使った額・残り。1 行ごとに残りが減る）
//   主役     = 月末までに使える額。通帳のいちばん下の行と同じ数になる
//   次の一歩 = 記録を追加
//   外枠     = 行き来する画面（Km1Shell）。面は 2 つ（通帳・使える額）。狭い画面では使える額が先
//   この画面だけの形 = 5 行ごとに濃い罫を引く通帳（_Book）
//
// 計・残り・1 日あたりは記録から計算し、手で書かない。予算を超えた分は「超過」と文字でも書く。
import 'package:material_ui/material_ui.dart';

import 'km1_icons_b.dart';
import 'km1_theme.dart';
import 'km1_widgets.dart';

/// 3 桁ごとの区切りと、U+2212 のマイナス / thousands separators and a true minus
String yen(int v) => '${v < 0 ? '−' : ''}${v.abs().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';

class Expense {
  const Expense(this.date, this.title, this.kind, this.amount);
  final DateTime date;
  final String title;
  final String kind;
  final int amount;
}

/// 見本の中身。アプリのデータに差し替える所 / sample data
final sampleExpenses = [
  Expense(DateTime(2026, 12, 1), 'スーパー', '食費', 2380),
  Expense(DateTime(2026, 12, 1), '学食 昼', '食費', 480),
  Expense(DateTime(2026, 12, 2), 'ドラッグストア', '日用品', 2140),
  Expense(DateTime(2026, 12, 3), 'IC カードのチャージ', '交通', 3000),
  Expense(DateTime(2026, 12, 3), 'サークルの打ち上げ', '交際', 4800),
  Expense(DateTime(2026, 12, 4), '学食 昼', '食費', 520),
  Expense(DateTime(2026, 12, 6), 'スーパー', '食費', 3126),
  Expense(DateTime(2026, 12, 8), '学食 昼', '食費', 480),
  Expense(DateTime(2026, 12, 9), '洗剤と電球', '日用品', 1254),
  Expense(DateTime(2026, 12, 11), '定食屋', '食費', 890),
  Expense(DateTime(2026, 12, 12), '映画と夕食', '交際', 5200),
  Expense(DateTime(2026, 12, 13), 'スーパー', '食費', 2871),
  Expense(DateTime(2026, 12, 15), '学食 昼', '食費', 520),
  Expense(DateTime(2026, 12, 16), 'IC カードのチャージ', '交通', 3000),
  Expense(DateTime(2026, 12, 18), '友人の誕生日', '交際', 2800),
];

class BudgetScreen extends StatelessWidget {
  BudgetScreen({super.key, DateTime? today, List<Expense>? records, this.budgets = const {'食費': 30000, '交通': 8000, '日用品': 5000, '交際': 10000}, this.onAdd, this.onNavigate})
      : today = today ?? DateTime(2026, 12, 18),
        records = records ?? sampleExpenses;

  final DateTime today;
  final List<Expense> records;
  final Map<String, int> budgets;
  final VoidCallback? onAdd;
  final ValueChanged<int>? onNavigate;

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    final total = budgets.values.fold<int>(0, (a, b) => a + b);
    final left = total - records.fold<int>(0, (a, r) => a + r.amount);
    final days = DateTime(today.year, today.month + 1, 0).day - today.day;
    final body = Km1Text.body1.copyWith(color: c.ink);
    return Km1Shell(
      appName: '家計簿',
      destinations: const [
        Km1ShellDestination(icon: Km1BIconName.list, label: '記録'),
        Km1ShellDestination(icon: Km1BIconName.calendar, label: '月ごと'),
        Km1ShellDestination(icon: Km1BIconName.edit, label: '予算'),
        Km1ShellDestination(icon: Km1BIconName.settings, label: '設定', atEnd: true),
      ],
      selectedIndex: 0,
      onSelect: onNavigate ?? (_) {},
      body: Km1Panes(narrowOrder: const [1, 0], children: [
        Km1Pane(
          title: '${today.month}\u00a0月の記録',
          actions: [FilledButton(onPressed: onAdd ?? () {}, child: const Text('記録を追加'))],
          flex: 13,
          flush: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Book(first: DateTime(today.year, today.month), total: total, records: records),
            if (records.isEmpty) Padding(padding: const EdgeInsets.all(Km1Space.xxl), child: Text('まだ記録がありません。使ったら「記録を追加」から付けます。', style: body)),
          ]),
        ),
        Km1Pane(
          semanticLabel: '使える額',
          flex: 7,
          child: LayoutBuilder(builder: (context, box) {
            final ink = left < 0 ? c.dangerInk : c.ink;
            // 7 字まで（999,999）は大きく。長い額や狭い面では 40 に落とす / drop to 40 for long amounts or narrow panes
            final big = box.maxWidth >= 360 && MediaQuery.sizeOf(context).width >= 1280 && yen(left.abs()).length <= 7;
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Semantics(header: true, child: Text(left < 0 ? '使いすぎた額' : (days > 0 ? '月末までに使える額' : '今月の残り'), style: Km1Text.body1Strong.copyWith(color: c.ink))),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: yen(left.abs()), style: (big ? Km1Text.display : Km1Text.largeTitle).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
                  TextSpan(text: '\u00a0円', style: Km1Text.body2),
                ]), style: TextStyle(color: ink)),
              ),
              if (left < 0)
                Text('予算は ${yen(total)}\u00a0円でした', style: body)
              else if (days > 0)
                Text('あと $days\u00a0日。1\u00a0日 ${yen(left ~/ days)}\u00a0円まで', style: body),
              const SizedBox(height: Km1Space.xxxl),
              for (final b in budgets.entries) ...[
                _Kind(name: b.key, used: records.where((r) => r.kind == b.key).fold<int>(0, (a, r) => a + r.amount), budget: b.value),
                const SizedBox(height: Km1Space.xl),
              ],
            ]);
          }),
        ),
      ]),
    );
  }
}

/// 分類ごとの使った額と残り。棒は飾りなので読み上げない / one category; the bar is decorative
class _Kind extends StatelessWidget {
  const _Kind({required this.name, required this.used, required this.budget});
  final String name;
  final int used;
  final int budget;

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    final over = used > budget;
    final body = Km1Text.body1.copyWith(color: c.ink, fontFeatures: const [FontFeature.tabularFigures()]);
    return MergeSemantics(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // 入らないときは「残り」が下の行の右に回る / the rest wraps to the next line when it doesn't fit
        Wrap(alignment: WrapAlignment.spaceBetween, spacing: Km1Space.sm, children: [
          Text.rich(TextSpan(children: [
            TextSpan(text: '$name  '),
            TextSpan(text: '${yen(used)} / ${yen(budget)}', style: TextStyle(color: c.inkSecondary)),
          ]), style: body),
          over
              ? Text('${yen(used - budget)}\u00a0円超過', style: body.copyWith(color: c.dangerInk, fontWeight: FontWeight.w600))
              : Text('残り ${yen(budget - used)}\u00a0円', style: body),
        ]),
        const SizedBox(height: Km1Space.xs),
        Container(
          height: 8,
          alignment: AlignmentDirectional.centerStart,
          decoration: BoxDecoration(border: Border.all(color: over ? c.dangerInk : c.formRuleStrong)),
          child: FractionallySizedBox(
            widthFactor: over ? 1 : (budget == 0 ? 0 : used / budget),
            heightFactor: 1,
            child: ColoredBox(color: over ? c.dangerInk : c.brandStroke),
          ),
        ),
      ]),
    );
  }
}

/// 通帳: 上から順に引いて、残りを書く。同じ日は日付を 1 回だけ / a passbook with a running balance
class _Book extends StatelessWidget {
  const _Book({required this.first, required this.total, required this.records});
  final DateTime first;
  final int total;
  final List<Expense> records;

  static String _day(DateTime d) => '${d.month}/${d.day} ${'月火水木金土日'[d.weekday - 1]}';

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    return LayoutBuilder(builder: (context, box) {
      // 狭い画面では分類を出さない（分類ごとの計は使える額の面で見られる）/ drop the category when narrow
      final wide = box.maxWidth >= Km1Breakpoint.md;
      final inset = Km1PaneHead.insetFor(box.maxWidth), pad = wide ? Km1Space.md : Km1Space.sm;
      final cols = wide ? 5 : 4;
      final body = Km1Text.body1.copyWith(color: c.ink, fontFeatures: const [FontFeature.tabularFigures()]);
      Widget cell(int i, Widget w) => Padding(
            padding: EdgeInsets.fromLTRB(i == 0 ? inset : pad, Km1Space.sm, i == cols - 1 && !wide ? inset : pad, Km1Space.sm),
            child: Align(alignment: i >= cols - 2 ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart, child: w),
          );
      TableRow row(int n, List<String> v, {bool last = false}) => TableRow(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: n % 5 == 0 ? c.formRuleStrong : c.formRule))),
            children: [for (var i = 0; i < cols; i++) cell(i, Text(v[i], style: last && i == cols - 1 ? body.copyWith(fontWeight: FontWeight.w600) : body))],
          );
      List<String> line(String date, String title, String kind, String used, String rest) => [date, title, if (wide) kind, used, rest];
      var left = total;
      var seen = first;
      final rows = [row(1, line(_day(first), '予算', '', '', yen(total)), last: records.isEmpty)];
      for (final (i, r) in records.indexed) {
        left -= r.amount;
        rows.add(row(i + 2, line(r.date == seen ? '' : _day(r.date), r.title, r.kind, yen(r.amount), yen(left)), last: i == records.length - 1));
        seen = r.date;
      }
      final head = Km1Text.caption1.copyWith(color: c.brandInk);
      final br = wide ? '' : '\n';
      return Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        border: TableBorder(verticalInside: BorderSide(color: c.formRule)),
        columnWidths: {
          0: const IntrinsicColumnWidth(),
          1: const FlexColumnWidth(2),
          if (wide) 2: const FlexColumnWidth(),
          cols - 2: const IntrinsicColumnWidth(),
          cols - 1: const IntrinsicColumnWidth(),
        },
        children: [
          TableRow(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.formRuleStrong))),
            children: [
              for (final (i, h) in line('日付', '内容', '分類', '使った額$br（円）', '残り$br（円）').indexed)
                cell(i, Text(h, style: head, textAlign: i >= cols - 2 ? TextAlign.end : null)),
            ],
          ),
          ...rows,
        ],
      );
    });
  }
}
