// KM1 の Flutter の見本「今月の支出」— 計器の型。AI はこの組み方を写して始める（AGENTS.md 5.3）。
// The Flutter gauge starter: an amount read against its limit (Km1Readout), with per-category meters.
//
// 設計メモ（AGENTS.md 2.3）:
//   主役        = 今月の支出が予算のどこまで来たか（上限を言える量なので計器）
//   主役の見せ方 = 計器（Km1Readout）。主役の帯は置かない（1 画面にどちらか 1 つ）
//   次の一歩    = 記録を追加（primary は 1 つ）
//   画面の型    = 一覧（計器の下に、分類ごとの予算と最近の記録）
//   まとまり    = 分類ごとの予算・最近の記録
//   使う部品    = Km1Page・Km1Readout・Km1Meter（compact）・Km1ListSectionHeader・Km1ListItem
//
// 計器が合うのは上限か目標を言える量だけ（patterns.md「計器が合う所・合わない所」）。件数・残高・時刻には使わない。
// 予算を超えたら、色だけでなく文言でも書く（「予算超え 2,800 円」）。
import 'package:material_ui/material_ui.dart';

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
  const BudgetScreen({super.key, this.onAdd});

  final VoidCallback? onAdd;

  // 中身は本物の内容で（AGENTS.md 4.3）/ real content
  static const budget = 119000;
  static const daysLeft = 27; // 12/4 から月末まで
  static const lines = [
    BudgetLine('食費', 28400, 40000, Km1Category.marigold),
    BudgetLine('交通', 9600, 15000, Km1Category.blue),
    BudgetLine('日用品', 20600, 30000, Km1Category.teal),
    BudgetLine('交際', 12800, 10000, Km1Category.grape),
  ];
  static const recent = [
    Expense('12/4', '学食 昼', '食費', 520, Km1Category.marigold),
    Expense('12/3', 'サークルの打ち上げ', '交際', 4800, Km1Category.grape),
    Expense('12/3', 'IC カードのチャージ', '交通', 3000, Km1Category.blue),
    Expense('12/2', 'ドラッグストア', '日用品', 2140, Km1Category.teal),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    final spent = lines.fold<int>(0, (s, l) => s + l.spent);
    final left = budget - spent;
    return Scaffold(
      body: SafeArea(
        child: Km1Page(
          title: '今月の支出',
          subtitle: '12/1〜12/4（金）',
          actions: [FilledButton(onPressed: onAdd ?? () {}, child: const Text('記録を追加'))],
          children: [
            // 主役: 計器。上限（予算）に対する位置で読む / the gauge, read against the budget
            Km1Readout(
              label: '今月の支出',
              value: spent.toDouble(),
              unit: '円',
              max: budget.toDouble(),
              limitText: '予算 ${yen(budget)}',
              format: yen,
              items: [
                Km1ReadoutItem(left >= 0 ? '残り' : '超過', '${yen(left.abs())} 円', danger: left < 0),
                Km1ReadoutItem('1 日の目安', left > 0 ? '${yen(left / daysLeft)} 円' : '予算超え', danger: left <= 0),
              ],
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Km1ListSectionHeader(title: '分類ごとの予算', count: lines.length),
              for (var i = 0; i < lines.length; i++) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: c.strokeSubtle),
                _LineRow(line: lines[i]),
              ],
            ]),
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Km1ListSectionHeader(title: '最近の記録', count: recent.length),
              for (var i = 0; i < recent.length; i++) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: c.strokeSubtle),
                Km1ListItem(
                  time: recent[i].date,
                  title: recent[i].title,
                  description: recent[i].kind,
                  category: recent[i].color,
                  // 金額は本文の大きさで、桁をそろえる / amounts at body size with tabular figures
                  metaWidget: Text('${yen(recent[i].amount)} 円', style: Km1Text.body1.copyWith(color: c.ink, fontFeatures: const [FontFeature.tabularFigures()])),
                ),
              ],
            ]),
          ],
        ),
      ),
    );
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
