// KM1 の検証用ギャラリー / KM1 verification gallery
import 'package:material_ui/material_ui.dart';
import 'km1_theme.dart';
import 'km1_icons.dart';
import 'km1_icons_b.dart';
import 'km1_widgets.dart';

class Km1Gallery extends StatefulWidget {
  const Km1Gallery({super.key});
  @override
  State<Km1Gallery> createState() => _Km1GalleryState();
}

class _Km1GalleryState extends State<Km1Gallery> {
  bool chip = true;
  int page = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KM1 検証')),
      body: ListView(padding: const EdgeInsets.all(Km1Space.lg), children: [
        const Km1Breadcrumb(items: [Km1BreadcrumbItem('ホーム'), Km1BreadcrumbItem('予定')]),
        const SizedBox(height: Km1Space.lg),
        Wrap(spacing: Km1Space.sm, runSpacing: Km1Space.sm, children: [
          FilledButton(onPressed: () {}, child: const Text('予定を追加')),
          OutlinedButton(onPressed: () {}, child: const Text('キャンセル')),
          Km1FilterChip(label: '授業', selected: chip, onSelected: (v) => setState(() => chip = v)),
          const Km1Avatar(name: '山田'),
        ]),
        const SizedBox(height: Km1Space.lg),
        const Km1Progress(label: '取り込み中', value: 0.4),
        const SizedBox(height: Km1Space.lg),
        const Km1Skeleton(),
        const SizedBox(height: Km1Space.lg),
        // D47: 主役の帯、見出しの太い罫、時刻の列、分類のしるし、状態の札
        const Km1Card(accent: true, title: '次の予定', child: Text('11:00 気象学')),
        const SizedBox(height: Km1Space.sm),
        Padding(
          padding: EdgeInsets.zero,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Km1ListSectionHeader(title: '締め切り', count: 2),
            Km1ListItem(time: '11/25', title: 'レポート', description: '授業・17:00 まで', category: Km1Category.teal,
                metaWidget: const Km1Badge('明日', appearance: Km1BadgeAppearance.danger), onTap: () {}),
            Km1ListItem(time: '11/27', title: '小テスト', description: '授業・終日', category: Km1Category.teal,
                metaWidget: const Km1Badge('あと 3 日', appearance: Km1BadgeAppearance.warning), onTap: () {}),
          ]),
        ),
        const SizedBox(height: Km1Space.sm),
        const Wrap(spacing: Km1Space.sm, children: [
          Km1Badge('新着'),
          Km1Badge('完了', appearance: Km1BadgeAppearance.success),
          Km1Badge('まもなく期限', appearance: Km1BadgeAppearance.warning),
          Km1Badge('下書き', appearance: Km1BadgeAppearance.neutral),
        ]),
        const SizedBox(height: Km1Space.lg),
        const Km1CategoryLegend(entries: [
          Km1LegendEntry('授業', color: Km1Category.blue, pattern: Km1Pattern.solid),
          Km1LegendEntry('バイト', color: Km1Category.cyan, pattern: Km1Pattern.horizontal),
        ]),
        const SizedBox(height: Km1Space.lg),
        Km1Pagination(page: page, count: 5, onChanged: (p) => setState(() => page = p)),
        const SizedBox(height: Km1Space.lg),
        const Km1EmptyState(title: '今日の予定はありません', body: '明日は 9:00 から気象学（W5-201）です。'),
        const SizedBox(height: Km1Space.lg),
        const Km1D50Sheet(),
        const SizedBox(height: Km1Space.lg),
        const Km1D52Sheet(),
        const SizedBox(height: Km1Space.lg),
        const Km1D53Sheet(),
        const SizedBox(height: Km1Space.lg),
        const Km1IconSheet(),
      ]),
    );
  }
}

/// 全アイコン（B 案の通常と塗り、フォントの字形）/ every icon: B regular, B filled, font glyph
class Km1IconSheet extends StatelessWidget {
  const Km1IconSheet({super.key, this.size = 20});
  final double size;
  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 6, runSpacing: 6, children: [
      for (final n in Km1BIconName.values)
        SizedBox(
          width: size * 3 + 12,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Km1BIcon(n, size: size),
            const SizedBox(width: 2),
            Km1BIcon(n, size: size, filled: true),
          ]),
        ),
      const Icon(Km1Icons.calendar, size: 20),
    ]);
  }
}

/// D50 の部品（実在の画面を置き換えて足りなかったもの）/ D50 components
class Km1D50Sheet extends StatefulWidget {
  const Km1D50Sheet({super.key});
  @override
  State<Km1D50Sheet> createState() => _Km1D50SheetState();
}

class _Km1D50SheetState extends State<Km1D50Sheet> {
  String sort = 'fast';
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Km1Segmented<String>(label: '並べ方', value: sort, onChanged: (v) => setState(() => sort = v), options: const [
          Km1SegmentOption('fast', '早い'),
          Km1SegmentOption('cheap', '安い'),
          Km1SegmentOption('few', '乗換が少ない'),
        ]),
      ),
      const SizedBox(height: Km1Space.md),
      Km1PeriodPager(label: '2026 年 11 月', onPrev: () {}, onNext: () {}),
      const SizedBox(height: Km1Space.md),
      Km1Meter(label: '食費', value: 38400, max: 45000, valueText: '${km1FormatYen(38400, unit: false)} / ${km1FormatYen(45000)}'),
      const SizedBox(height: Km1Space.md),
      Km1Meter(label: '趣味', value: 16800, max: 12000, valueText: '${km1FormatYen(16800, unit: false)} / ${km1FormatYen(12000)}（予算超え）'),
      const SizedBox(height: Km1Space.md),
      const Km1Meter(label: '気温', min: 0, max: 20, range: (6, 14), compact: true),
      const SizedBox(height: Km1Space.lg),
      const Km1Timeline(label: '経路', items: [
        Km1TimelineItem.stop('みなと駅', time: '10:12', description: '2 番線', current: true),
        Km1TimelineItem.leg('みなと線 快速', description: '6 駅・22 分', color: Km1Category.blue, icon: Km1Icons.train16),
        Km1TimelineItem.stop('中央公園駅', time: '10:34'),
        Km1TimelineItem.leg('歩く', description: '5 分・350 m', icon: Km1Icons.walk16),
        Km1TimelineItem.stop('さくら台', time: '10:51'),
      ]),
      const SizedBox(height: Km1Space.lg),
      const Km1ScrollStrip(label: '1 時間ごとの天気', cells: [
        Km1StripCell(top: '今', main: '14°', sub: '10%', icon: Km1Icons.weatherSunny, current: true),
        Km1StripCell(top: '12 時', main: '15°', sub: '10%', icon: Km1Icons.weatherSunny),
        Km1StripCell(top: '13 時', main: '16°', sub: '60%', icon: Km1Icons.weatherRain),
      ]),
      const SizedBox(height: Km1Space.lg),
      const Km1Conversation(children: [
        Km1DayDivider('11/24（火）'),
        Km1Message(text: '図を送ります。', sender: '佐藤', time: '10:02'),
        Km1Message(text: 'ありがとうございます。', me: true, time: '10:05', status: '既読'),
      ]),
    ]);
  }
}

/// D52 の部品（計器と動く数）/ D52: instrument reading and rolling numbers
class Km1D52Sheet extends StatefulWidget {
  const Km1D52Sheet({super.key, this.initial = 115800});
  final double initial;
  @override
  State<Km1D52Sheet> createState() => Km1D52SheetState();
}

class Km1D52SheetState extends State<Km1D52Sheet> {
  late double spent = widget.initial;
  void add(double v) => setState(() => spent += v);
  @override
  Widget build(BuildContext context) {
    final left = 119000 - spent;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Km1Readout(
        label: '今月の支出',
        value: spent,
        unit: '円',
        max: 119000,
        limitText: '予算 119,000',
        items: [
          Km1ReadoutItem('使った割合', '${(spent / 119000 * 100).round()}%'),
          Km1ReadoutItem(left < 0 ? '超過' : '残り', km1FormatYen(left.abs()), danger: left < 0),
        ],
      ),
      const SizedBox(height: Km1Space.lg),
      const Km1Meter(label: '食費', value: 38400, max: 45000, valueText: '38,400 / 45,000\u00A0円'),
      const SizedBox(height: Km1Space.md),
      const Km1Meter(label: '趣味', value: 16800, max: 12000, valueText: '16,800 / 12,000\u00A0円（予算超え）'),
      const SizedBox(height: Km1Space.md),
      const Km1NewHighlight(child: Padding(padding: EdgeInsets.symmetric(vertical: Km1Space.sm), child: Text('11/24 スーパー −2,380\u00A0円（いま追加）'))),
    ]);
  }
}

/// D53 の部品（絞り込みと比較）/ D53: filtering and comparison
class Km1D53Sheet extends StatefulWidget {
  const Km1D53Sheet({super.key});
  @override
  State<Km1D53Sheet> createState() => Km1D53SheetState();
}

class Km1D53SheetState extends State<Km1D53Sheet> {
  bool price = true;
  final makers = <String>{'A 社'};
  final tray = <String>['Aero 14', 'Light 13', 'Pro 15'];
  int get count => price ? (makers.isEmpty ? 61 : 24) : (makers.isEmpty ? 132 : 38);

  @override
  Widget build(BuildContext context) {
    final items = const [Km1CompareItem(name: 'Aero 14', sub: '148,000\u00A0円'), Km1CompareItem(name: 'Light 13', sub: '129,800\u00A0円'), Km1CompareItem(name: 'Pro 15', sub: '198,000\u00A0円')];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Km1FilterBar(
        count: count,
        onOpenAll: () {},
        filters: [
          Km1FilterButtonData(label: '価格', valueText: '〜15\u00A0万円', active: price, onPressed: () => setState(() => price = !price)),
          Km1FilterButtonData(label: 'メーカー', valueText: '${makers.length}\u00A0社', active: makers.isNotEmpty, onPressed: () {}),
          const Km1FilterButtonData(label: '重さ'),
        ],
        applied: [
          if (price) Km1AppliedFilter('〜15\u00A0万円', () => setState(() => price = false)),
          for (final m in makers) Km1AppliedFilter(m, () => setState(() => makers.remove(m))),
        ],
        onClearAll: () => setState(() {
          price = false;
          makers.clear();
        }),
      ),
      const SizedBox(height: Km1Space.lg),
      SizedBox(
        height: 360,
        child: Km1FilterPanel(
          resultCount: count,
          onApply: () {},
          onReset: () => setState(makers.clear),
          groups: [
            Km1FilterGroup(title: 'メーカー', options: [
              for (final (m, n) in [('A 社', 24), ('B 社', 18), ('D 社', 0)])
                Km1FilterOption(label: m, count: n, selected: makers.contains(m), onChanged: (v) => setState(() => v ? makers.add(m) : makers.remove(m))),
            ]),
          ],
        ),
      ),
      const SizedBox(height: Km1Space.lg),
      Km1CompareTray(items: tray, onRemove: (i) => setState(() => tray.removeAt(i)), onCompare: () {}, onClear: () => setState(tray.clear)),
      const SizedBox(height: Km1Space.lg),
      Km1CompareTable(items: items, onRemove: (_) {}, sections: const [
        Km1CompareSection(title: '持ち運び', rows: [
          Km1CompareRow(label: '重さ', unit: 'g', values: [1150, 980, 1690], best: Km1Best.min, bestLabel: '最も軽い', bars: true),
          Km1CompareRow(label: '画面', values: ['14 型', '13.3 型', '15.6 型']),
        ]),
        Km1CompareSection(title: '性能', rows: [
          Km1CompareRow(label: 'メモリ', unit: 'GB', values: [16, 16, 32], best: Km1Best.max),
          Km1CompareRow(label: 'OS', values: ['Windows 11', 'Windows 11', 'Windows 11']),
        ]),
      ]),
    ]);
  }
}
