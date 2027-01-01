// KM1 の Flutter の見本「今月の支出」— 計器の型。AI はこの組み方を写して始める（AGENTS.md 5.3）。
// The Flutter gauge starter: an amount read against its limit (Km1Readout), with per-category meters.
//
// 設計メモ（AGENTS.md 2.3）:
//   主役        = 今月の支出が予算のどこまで来たか（上限を言える量なので計器）
//   主役の見せ方 = 計器（Km1Readout）。主役の帯は置かない（1 画面にどちらか 1 つ）
//   次の一歩    = 記録を追加（primary は 1 つ）
//   画面の型    = 一覧（計器の下に分類ごとの予算、右の列に記録と残り。狭い画面では下に続ける。D67）
//   まとまり    = 分類ごとの予算・記録。分類の予算と支出の合計は、計器の数と同じになる
//   使う部品    = Km1Shell・Km1Page・Km1Readout・Km1Meter（compact）・Km1ListSectionHeader・Km1ListItem
//
// 計器が合うのは上限か目標を言える量だけ（patterns.md「計器が合う所・合わない所」）。件数・残高・時刻には使わない。
// 予算を超えたら、色だけでなく文言でも書く（「予算超え 2,800 円」）。
import 'package:material_ui/material_ui.dart';

import 'km1_icons_b.dart';
import 'km1_theme.dart';
import 'km1_widgets.dart';

/// 3 桁ごとの区切り / thousands separators
String yen(num v) => v.round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

class BudgetLine {
  const BudgetLine(this.name, this.spent, this.budget, this.color);
  final String name;
  final int spent;
  final int budget;
  final Color color;
}

class Expense {
  const Expense(this.date, this.title, this.kind, this.amount, this.color);
  final String date;
  final String title;
  final String kind;
  final int amount;
  final Color color;
}

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key, this.onAdd, this.onNavigate});

  final VoidCallback? onAdd;

  /// 外枠の移動先を押したとき / When a shell destination is tapped
  final ValueChanged<int>? onNavigate;

  // 中身は本物の内容で（AGENTS.md 4.3）。合計は記録と分類から計算するので、食い違わない / totals are computed, so they always agree
  static const daysLeft = 13; // 12/19 から月末まで
  static const budgets = [
    ('食費', 40000, Km1Category.marigold),
    ('交通', 15000, Km1Category.blue),
    ('日用品', 30000, Km1Category.teal),
    ('交際', 10000, Km1Category.grape),
    ('教材', 24000, Km1Category.darkOrange),
  ];

  /// 新しい順 / newest first
  static const expenses = [
    Expense('12/18', 'スーパー', '食費', 7980, Km1Category.marigold),
    Expense('12/17', '友人の誕生日', '交際', 2800, Km1Category.grape),
    Expense('12/16', '学食 昼', '食費', 520, Km1Category.marigold),
    Expense('12/15', '小型ヒーター', '日用品', 14500, Km1Category.teal),
    Expense('12/13', 'スーパー', '食費', 7300, Km1Category.marigold),
    Expense('12/12', '映画と夕食', '交際', 5200, Km1Category.grape),
    Expense('12/10', '定食屋', '食費', 980, Km1Category.marigold),
    Expense('12/8', '洗剤と電球', '日用品', 3960, Km1Category.teal),
    Expense('12/6', 'スーパー', '食費', 6240, Km1Category.marigold),
    Expense('12/4', '学食 昼', '食費', 520, Km1Category.marigold),
    Expense('12/3', 'サークルの打ち上げ', '交際', 4800, Km1Category.grape),
    Expense('12/3', 'IC カードのチャージ', '交通', 3000, Km1Category.blue),
    Expense('12/2', 'ドラッグストア', '日用品', 2140, Km1Category.teal),
    Expense('12/1', 'スーパー', '食費', 4860, Km1Category.marigold),
    Expense('12/1', '定期券の更新', '交通', 6600, Km1Category.blue),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    final lines = [
      for (final b in budgets) BudgetLine(b.$1, expenses.where((e) => e.kind == b.$1).fold(0, (s, e) => s + e.amount), b.$2, b.$3),
    ];
    final budget = lines.fold<int>(0, (s, l) => s + l.budget);
    final spent = expenses.fold<int>(0, (s, e) => s + e.amount);
    final left = budget - spent;
    final records = _Records(expenses: expenses, left: left);
    // 外枠（D63）。右の列に記録 / app shell with the records on the right
    return Km1Shell(
      appName: '家計簿',
      destinations: const [
        Km1ShellDestination(icon: Km1BIconName.home, label: '今月'),
        Km1ShellDestination(icon: Km1BIconName.history, label: '記録'),
        Km1ShellDestination(icon: Km1BIconName.edit, label: '予算'),
        Km1ShellDestination(icon: Km1BIconName.settings, label: '設定', atEnd: true),
      ],
      selectedIndex: 0,
      onSelect: onNavigate ?? (_) {},
      asideWide: true,
      aside: records,
      body: Km1Page(
        title: '12\u00a0月',
        subtitle: '12/18（金）まで',
        actions: [FilledButton(onPressed: onAdd ?? () {}, child: const Text('記録を追加'))],
        children: [
          // 主役: 計器。上限（予算）に対する位置で読む / the gauge, read against the budget
          Km1Readout(
            label: '今月の支出',
            value: spent.toDouble(),
            unit: '円',
            max: budget.toDouble(),
            limitText: '予算\u00a0${yen(budget)}',
            format: yen,
            items: [
              Km1ReadoutItem(left >= 0 ? '残り' : '超過', '${yen(left.abs())}\u00a0円', danger: left < 0),
              // 目安は切り捨てる。切り上げると予算を超える / rounded down, or it would overshoot
              Km1ReadoutItem('1\u00a0日の目安', left > 0 ? '${yen(left ~/ daysLeft)}\u00a0円' : '予算超え', danger: left <= 0),
            ],
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Km1ListSectionHeader(title: '分類ごとの予算'),
            for (var i = 0; i < lines.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: c.strokeSubtle),
              _LineRow(line: lines[i]),
            ],
          ]),
          // 右の列が出ない幅では、下に続ける / below the page when there is no side column
          if (!Km1Shell.showsAside(context)) records,
        ],
      ),
    );
  }
}

/// 記録と、そのときの残り。新しい 12 件 / records with the balance after each, newest 12
class _Records extends StatelessWidget {
  const _Records({required this.expenses, required this.left});
  final List<Expense> expenses;
  final int left;

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    const tab = [FontFeature.tabularFigures()];
    final rows = <Widget>[];
    var balance = left;
    for (final e in expenses.take(12)) {
      if (rows.isNotEmpty) rows.add(Divider(height: 1, thickness: 1, color: c.strokeSubtle));
      rows.add(Km1ListItem(
        time: e.date,
        title: e.title,
        description: e.kind,
        category: e.color,
        // 金額は本文の大きさで、桁をそろえる / amounts at body size with tabular figures
        metaWidget: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
          Text('${yen(e.amount)}\u00a0円', style: Km1Text.body1.copyWith(color: c.ink, fontFeatures: tab)),
          Text('残り\u00a0${yen(balance)}', style: Km1Text.caption1.copyWith(color: c.inkSecondary, fontFeatures: tab)),
        ]),
      ));
      balance += e.amount;
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Km1ListSectionHeader(title: '記録'),
      ...rows,
      Align(alignment: AlignmentDirectional.centerStart, child: Km1Link('12\u00a0月の記録をすべて見る', onTap: () {})),
    ]);
  }
}

/// 分類ごとの予算の 1 行: 名前と額、その下に細い計器。超えたら文言でも書く / one category: name, amount, compact meter
class _LineRow extends StatelessWidget {
  const _LineRow({required this.line});
  final BudgetLine line;

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    final over = line.spent > line.budget;
    final text = '${yen(line.spent)} 円 / ${yen(line.budget)} 円';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Km1Space.sm),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Container(width: Km1Size.strokeAccent, height: 16, color: line.color),
          const SizedBox(width: Km1Space.sm),
          Expanded(child: Text(line.name, style: Km1Text.body1Strong.copyWith(color: c.ink))),
          Text(text, style: Km1Text.body1.copyWith(color: c.ink, fontFeatures: const [FontFeature.tabularFigures()])),
        ]),
        const SizedBox(height: Km1Space.xs),
        Km1Meter(
          label: line.name,
          value: line.spent.toDouble(),
          max: line.budget.toDouble(),
          valueText: over ? '$text、予算超え' : text,
          compact: true,
          showRow: false,
        ),
        // 超えたことは色だけでなく文言でも。狭い幅でも折れないよう、計器の下に 1 行で / say it in words, on its own line
        if (over) ...[
          const SizedBox(height: Km1Space.xs),
          Text('予算超え ${yen(line.spent - line.budget)} 円', style: Km1Text.caption1.copyWith(color: c.dangerInk, fontWeight: FontWeight.w600)),
        ],
      ]),
    );
  }
}
