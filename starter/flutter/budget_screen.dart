// KM1 の Flutter の見本「家計簿」— 上限と比べて読む量の型。AI はこの組み方を写して始める（AGENTS.md 5.3）。
// The Flutter ledger starter: running balance on the left, what is left of the budget on the right.
//
// 設計メモ（AGENTS.md 2.3 節）:
//   用事     = 使った記録を付ける。月末まであといくら使えるか見る
//   手本     = 預金通帳（日付・内容・使った額・残り）
//   主役     = 残りの額（Km1Figure）。通帳のいちばん下の行と同じ数になる
//   次の一歩 = 記録を追加
//   面       = 2 つ（記録・残り）
//   使う部品 = Km1Shell・Km1Panes・Km1Figure・Km1Meter・Table（見出しの行は context.km1Cell）
//
// 金額の列は右寄せ・等幅の数字。単位は列の見出しに 1 回だけ書く。予算を超えた分は「超過」と文字でも書く。
import 'package:material_ui/material_ui.dart';

import 'km1_icons_b.dart';
import 'km1_theme.dart';
import 'km1_widgets.dart';

/// 3 桁ごとの区切り / thousands separators
String yen(num v) => v.round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

class Expense {
  const Expense(this.date, this.week, this.title, this.kind, this.amount);
  final String date;
  final String week;
  final String title;
  final String kind;
  final int amount;
}

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key, this.onAdd, this.onNavigate});

  final VoidCallback? onAdd;
  final ValueChanged<int>? onNavigate;

  // 計・残り・1 日あたりは下の記録から計算し、手で書かない / totals are computed, never typed
  static const budgets = {'食費': 30000, '交通': 8000, '日用品': 5000, '交際': 10000};
  static const daysLeft = 13; // 12/18 から月末まで
  static const records = [
    Expense('12/1', '火', 'スーパー', '食費', 2380),
    Expense('12/1', '火', '学食 昼', '食費', 480),
    Expense('12/2', '水', 'ドラッグストア', '日用品', 2140),
    Expense('12/3', '木', 'IC カードのチャージ', '交通', 3000),
    Expense('12/3', '木', 'サークルの打ち上げ', '交際', 4800),
    Expense('12/4', '金', '学食 昼', '食費', 520),
    Expense('12/6', '日', 'スーパー', '食費', 3126),
    Expense('12/8', '火', '学食 昼', '食費', 480),
    Expense('12/9', '水', '洗剤と電球', '日用品', 1254),
    Expense('12/11', '金', '定食屋', '食費', 890),
    Expense('12/12', '土', '映画と夕食', '交際', 5200),
    Expense('12/13', '日', 'スーパー', '食費', 2871),
    Expense('12/15', '火', '学食 昼', '食費', 520),
    Expense('12/16', '水', 'IC カードのチャージ', '交通', 3000),
    Expense('12/18', '金', '友人の誕生日', '交際', 2800),
  ];

  @override
  Widget build(BuildContext context) {
    final total = budgets.values.fold<int>(0, (a, b) => a + b);
    final spent = records.fold<int>(0, (a, r) => a + r.amount);
    final left = total - spent;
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
      body: Km1Panes(children: [
        Km1Pane(
          title: '12\u00a0月の記録',
          actions: [FilledButton(onPressed: onAdd ?? () {}, child: const Text('記録を追加'))],
          flex: 13,
          flush: true,
          child: _Book(total: total),
        ),
        Km1Pane(
          title: '予算',
          flex: 7,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Km1Figure(label: '月末までに使える額', value: yen(left), unit: '円'),
            const SizedBox(height: Km1Space.md),
            Km1Meter(label: '予算のうち使った額', value: spent.toDouble(), max: total.toDouble(), valueText: '${yen(spent)}\u00a0円 / ${yen(total)}\u00a0円', tone: Km1MeterTone.brand, showRow: false, ticks: false),
            const SizedBox(height: Km1Space.md),
            Text('あと $daysLeft\u00a0日。1\u00a0日 ${yen(left ~/ daysLeft)}\u00a0円まで', style: Km1Text.body1.copyWith(color: context.km1.ink)),
            const SizedBox(height: Km1Space.xl),
            _Kinds(total: total, spent: spent),
          ]),
        ),
      ]),
    );
  }
}

/// 罫の引き方と、見出しの行・数の列の書き方をそろえた表 / a ruled table with a quiet header row
class _Ledger extends StatelessWidget {
  const _Ledger({required this.head, required this.rows, required this.numeric, this.widths = const {}, this.foot = false, this.framed = false});
  final List<String> head;
  final List<List<Widget>> rows;

  /// ここから右の列は数 / columns from this index are numeric
  final int numeric;
  final Map<int, TableColumnWidth> widths;

  /// 最後の行は計 / the last row is a total
  final bool foot;
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    final h = context.km1Target;
    final cell = BoxDecoration(color: context.km1Cell);
    Widget box(int i, Widget w, {bool strong = false}) => Container(
          constraints: BoxConstraints(minHeight: h),
          alignment: i >= numeric ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
          padding: const EdgeInsets.symmetric(horizontal: Km1Space.sm, vertical: Km1Space.xs),
          child: DefaultTextStyle.merge(
            style: (strong ? Km1Text.body1Strong : Km1Text.body1).copyWith(color: c.ink, fontFeatures: const [FontFeature.tabularFigures()]),
            child: w,
          ),
        );
    return Table(
      columnWidths: widths,
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: framed
          ? TableBorder.all(color: c.stroke)
          : TableBorder(horizontalInside: BorderSide(color: c.strokeSubtle), verticalInside: BorderSide(color: c.strokeSubtle), bottom: BorderSide(color: c.stroke)),
      children: [
        TableRow(decoration: cell, children: [for (var i = 0; i < head.length; i++) box(i, Text(head[i], textAlign: i >= numeric ? TextAlign.end : null), strong: true)]),
        for (var r = 0; r < rows.length; r++)
          TableRow(
            decoration: foot && r == rows.length - 1 ? cell : null,
            children: [for (var i = 0; i < head.length; i++) box(i, rows[r][i], strong: foot && r == rows.length - 1)],
          ),
      ],
    );
  }
}

/// 通帳: 上から順に引いて、残りを書く / a running balance
class _Book extends StatelessWidget {
  const _Book({required this.total});
  final int total;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      // 狭い画面では曜日と分類を出さない（分類ごとの計は次の面で見られる）/ drop weekday and category when narrow
      final wide = box.maxWidth >= Km1Breakpoint.md;
      var left = total;
      final rows = <List<Widget>>[
        [Text(wide ? '12/1（火）' : '12/1'), const Text('予算'), if (wide) const SizedBox.shrink(), const SizedBox.shrink(), Text(yen(total))],
      ];
      var last = '12/1';
      for (final r in BudgetScreen.records) {
        left -= r.amount;
        rows.add([
          Text(r.date == last ? '' : (wide ? '${r.date}（${r.week}）' : r.date)),
          Text(r.title),
          if (wide) Text(r.kind),
          Text(yen(r.amount)),
          Text(yen(left)),
        ]);
        last = r.date;
      }
      return _Ledger(
        head: ['日付', '内容', if (wide) '分類', wide ? '使った（円）' : '使った\n（円）', wide ? '残り（円）' : '残り\n（円）'],
        numeric: wide ? 3 : 2,
        widths: wide
            ? const {0: FlexColumnWidth(3), 1: FlexColumnWidth(5), 2: FlexColumnWidth(2), 3: FlexColumnWidth(3), 4: FlexColumnWidth(3)}
            : const {0: FixedColumnWidth(56), 1: FlexColumnWidth(), 2: FixedColumnWidth(68), 3: FixedColumnWidth(76)},
        rows: rows,
      );
    });
  }
}

/// 分類ごとの使った額・予算・残り / per category
class _Kinds extends StatelessWidget {
  const _Kinds({required this.total, required this.spent});
  final int total;
  final int spent;

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    Widget rest(int v) => v >= 0
        ? Text(yen(v))
        : Text('${yen(-v)}\u00a0超過', style: TextStyle(color: c.dangerInk, fontWeight: FontWeight.w600));
    return _Ledger(
      head: const ['分類', '使った', '予算', '残り'],
      numeric: 1,
      framed: true,
      foot: true,
      widths: const {0: FlexColumnWidth(4), 1: FlexColumnWidth(4), 2: FlexColumnWidth(4), 3: FlexColumnWidth(5)},
      rows: [
        for (final b in BudgetScreen.budgets.entries)
          () {
            final u = BudgetScreen.records.where((r) => r.kind == b.key).fold<int>(0, (a, r) => a + r.amount);
            return [Text(b.key, style: const TextStyle(fontWeight: FontWeight.w600)), Text(yen(u)), Text(yen(b.value)), rest(b.value - u)];
          }(),
        [const Text('計'), Text(yen(spent)), Text(yen(total)), rest(total - spent)],
      ],
    );
  }
}
