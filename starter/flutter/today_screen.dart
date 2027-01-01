// KM1 の Flutter の見本「今日」。HTML の starter/today.html と同じ画面を Flutter で組んだもの。
// AI はこの作り方を写して始める（AGENTS.md 5.3）。形は用事で変わるので、ほかの画面にそのまま写さない。
// The Flutter version of starter/today.html. Copy how it is built, not its shape.
//
// 設計メモ（AGENTS.md 2.3 節）:
//   用事     = 次にどこへ行くか、今日と近い日のどこがあいているか
//   手本     = 手帳の見開き（左に 1 日の時間、右に日付ごとの欄）
//   主役     = 次の予定。目盛りの中のその 1 件だけを紺で塗る
//   次の一歩 = 予定を追加
//   外枠     = 行き来する画面（Km1Shell）。面は 2 つ（今日・このあと 10 日）
//   この画面だけの形 = 日付の欄（_Day）。何もない日も空けたまま残すので、あいている日が見て分かる
import 'package:material_ui/material_ui.dart';

import 'km1_icons_b.dart';
import 'km1_theme.dart';
import 'km1_widgets.dart';

/// 予定 1 件。[end] のないものは締め切り、[start] のないものは時刻が決まっていない
/// One plan. No end = a deadline; no start = no fixed time
class Plan {
  const Plan(this.date, this.title, {this.place = '', this.start, this.end, this.lesson = false});
  final DateTime date;
  final String title;
  final String place;

  /// 0:00 からの分。[end] が [start] より前なら、翌日まで続く / minutes from 0:00; an end before the start means the next day
  final int? start;
  final int? end;
  final bool lesson;

  bool get due => end == null;
  int get till => end! <= start! ? end! + 1440 : end!;
}

const week = '月火水木金土日';
bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
String dayTitle(DateTime d) => '${d.month}\u00a0月\u00a0${d.day}\u00a0日 ${week[d.weekday - 1]}曜日';
String hm(int m) => '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}';

/// その日の目盛りに出す予定。前の日から続く分は 0:00 から出す / entries for a day, with yesterday's spill from 0:00
List<({Plan plan, int s, int e, int till})> timedOn(DateTime d, List<Plan> plans) {
  final before = DateTime(d.year, d.month, d.day - 1);
  final timed = plans.where((p) => p.start != null && !p.due);
  return [
    for (final p in timed)
      if (sameDay(p.date, before) && p.till > 1440) (plan: p, s: 0, e: p.till - 1440, till: p.till - 1440),
    for (final p in timed)
      if (sameDay(p.date, d)) (plan: p, s: p.start!, e: p.till.clamp(0, 1440), till: p.till),
  ]..sort((a, b) => a.s != b.s ? a.s - b.s : b.e - a.e);
}

/// 目盛りの始まりと終わり（時）。予定に合わせて広がる / hours shown, widened to fit the entries
(int, int) hoursFor(Iterable<(int, int)> spans) => (
      spans.fold(9, (h, x) => x.$1 ~/ 60 < h ? x.$1 ~/ 60 : h),
      spans.fold(21, (h, x) => (x.$2 + 59) ~/ 60 > h ? (x.$2 + 59) ~/ 60 : h),
    );

/// 見本の中身。アプリのデータに差し替える所 / sample data
final samplePlans = [
  Plan(DateTime(2026, 12, 2), '環境分析化学', place: 'W3-205', start: 10 * 60, end: 10 * 60 + 50, lesson: true),
  Plan(DateTime(2026, 12, 2), '統計演習', place: 'W2-101', start: 13 * 60, end: 14 * 60 + 50, lesson: true),
  Plan(DateTime(2026, 12, 2), 'アルバイト', place: 'レジ', start: 17 * 60 + 30, end: 20 * 60 + 30),
  Plan(DateTime(2026, 12, 3), '気象学', place: 'W5-201', start: 9 * 60, end: 10 * 60 + 50, lesson: true),
  Plan(DateTime(2026, 12, 3), '地球化学実験', place: '実験棟\u00a02F', start: 13 * 60, end: 16 * 60 + 20, lesson: true),
  Plan(DateTime(2026, 12, 3), '統計演習 レポート\u00a03', place: 'Moodle に提出', start: 17 * 60),
  Plan(DateTime(2026, 12, 4), '英語 IV', place: 'W4-302', start: 11 * 60, end: 12 * 60 + 50, lesson: true),
  Plan(DateTime(2026, 12, 4), 'アルバイト', place: 'レジ', start: 17 * 60 + 30, end: 20 * 60 + 30),
  Plan(DateTime(2026, 12, 5), 'アルバイト', place: '売り場', start: 11 * 60, end: 20 * 60 + 30),
  Plan(DateTime(2026, 12, 7), '地球化学 小テスト', place: 'W3-104', start: 10 * 60, end: 10 * 60 + 50, lesson: true),
  Plan(DateTime(2026, 12, 7), 'データ解析', place: 'PC 教室\u00a02', start: 13 * 60, end: 14 * 60 + 50, lesson: true),
  Plan(DateTime(2026, 12, 8), 'リモートセンシング', place: 'W5-201', start: 9 * 60, end: 10 * 60 + 50, lesson: true),
  Plan(DateTime(2026, 12, 8), '研究室見学', place: '3 号館\u00a04F', start: 14 * 60, end: 15 * 60 + 30),
  Plan(DateTime(2026, 12, 12), 'サークル 会計報告', place: '領収書がそろってから'),
];

const scheduleDestinations = [
  Km1ShellDestination(icon: Km1BIconName.home, label: '今日'),
  Km1ShellDestination(icon: Km1BIconName.calendar, label: '予定表'),
  Km1ShellDestination(icon: Km1BIconName.timetable, label: '時間割'),
  Km1ShellDestination(icon: Km1BIconName.deadline, label: '締め切り'),
  Km1ShellDestination(icon: Km1BIconName.settings, label: '設定', atEnd: true),
];

class TodayScreen extends StatelessWidget {
  TodayScreen({super.key, DateTime? now, List<Plan>? plans, this.onAdd, this.onNavigate})
      : now = now ?? DateTime(2026, 12, 2, 12, 5),
        plans = plans ?? samplePlans;

  final DateTime now;
  final List<Plan> plans;
  final VoidCallback? onAdd;

  /// 外枠の移動先を押したとき / When a shell destination is tapped
  final ValueChanged<int>? onNavigate;

  static int _order(Plan a, Plan b) => (a.start ?? 1440) - (b.start ?? 1440);

  @override
  Widget build(BuildContext context) {
    final t = now.hour * 60 + now.minute;
    final list = timedOn(now, plans);
    final (from, to) = hoursFor(list.map((x) => (x.s, x.e)));
    // 主役は、いまの予定か、なければ次の予定 / the figure: what is on now, otherwise what is next
    final main = [...list.where((x) => x.s <= t && t < x.e), ...list.where((x) => x.s > t)].firstOrNull;
    final due = plans.where((p) => p.due && sameDay(p.date, now)).toList()..sort(_order);
    return Km1Shell(
      appName: 'スケジュール',
      destinations: scheduleDestinations,
      selectedIndex: 0,
      onSelect: onNavigate ?? (_) {},
      body: Km1Panes(children: [
        Km1Pane(
          title: dayTitle(now),
          actions: [FilledButton(onPressed: onAdd ?? () {}, child: const Text('予定を追加'))],
          flush: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (due.isNotEmpty)
              Semantics(
                container: true,
                label: '今日中',
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Km1Space.md, 0, Km1Space.lg, 0),
                  child: Column(children: [for (final p in due) _Line(p)]),
                ),
              ),
            Km1TimeGrid(
              label: '今日の時間',
              days: [dayTitle(now)],
              startHour: from,
              endHour: to,
              now: (day: 0, minute: t),
              flush: true,
              showFree: true,
              events: [
                for (final x in list)
                  Km1TimeGridEvent(
                    day: 0,
                    title: x.plan.title,
                    sub: x.plan.place,
                    start: x.s,
                    end: x.e,
                    till: x.till,
                    state: x == main ? Km1EventState.next : (x.e <= t ? Km1EventState.past : Km1EventState.normal),
                    until: x != main ? null : (x.s <= t ? (before: '終わりまで', minutes: x.till - t) : (before: 'あと', minutes: x.s - t)),
                  ),
              ],
            ),
          ]),
        ),
        Km1Pane(
          semanticLabel: 'このあと 10 日',
          flush: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 1; i <= 10; i++)
              () {
                final d = DateTime(now.year, now.month, now.day + i);
                return _Day(d, plans.where((p) => sameDay(p.date, d)).toList()..sort(_order));
              }(),
          ]),
        ),
      ]),
    );
  }
}

/// 手帳の日付の欄。土は青、日は赤（曜日の字もあるので色だけにならない）/ a planner day row
class _Day extends StatelessWidget {
  const _Day(this.date, this.plans);
  final DateTime date;
  final List<Plan> plans;

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    final ink = switch (date.weekday) { DateTime.saturday => c.infoInk, DateTime.sunday => c.dangerInk, _ => c.ink };
    return LayoutBuilder(builder: (context, box) {
      final inset = Km1PaneHead.insetFor(box.maxWidth);
      return Container(
        constraints: const BoxConstraints(minHeight: 60),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.formRule))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            constraints: BoxConstraints(minWidth: MediaQuery.textScalerOf(context).scale(inset == Km1Space.lg ? 64 : 88)),
            padding: EdgeInsets.fromLTRB(inset, Km1Space.sm, Km1Space.xs, 0),
            child: Semantics(
              header: true,
              label: '${date.month}月${date.day}日 ${week[date.weekday - 1]}曜日',
              excludeSemantics: true,
              child: Text.rich(TextSpan(children: [
                TextSpan(
                  text: '${date.day == 1 ? '${date.month}/' : ''}${date.day}',
                  style: Km1Text.subtitle1.copyWith(fontWeight: FontWeight.w400, fontFeatures: const [FontFeature.tabularFigures()]),
                ),
                TextSpan(text: '\u00a0${week[date.weekday - 1]}', style: Km1Text.body1),
              ]), style: TextStyle(color: ink)),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(0, Km1Space.md, inset, Km1Space.sm),
              child: plans.isEmpty ? Semantics(label: '予定なし', child: const SizedBox(height: 0)) : Column(children: [for (final p in plans) _Line(p)]),
            ),
          ),
        ]),
      );
    });
  }
}

/// 書き込んだ 1 行 / one written line
class _Line extends StatelessWidget {
  const _Line(this.p);
  final Plan p;

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    final body = Km1Text.body1Para.copyWith(color: c.ink);
    final name = Text(p.title, style: body), place = Text(p.place, style: body.copyWith(color: c.inkSecondary));
    return LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth >= 360;
      return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ConstrainedBox(
          constraints: BoxConstraints(minWidth: MediaQuery.textScalerOf(context).scale(44)),
          child: Text(p.start == null ? '' : hm(p.start!), textAlign: TextAlign.end, style: body.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
        ),
        const SizedBox(width: Km1Space.md),
        Expanded(
          child: wide
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 3, child: name),
                  const SizedBox(width: Km1Space.md),
                  Expanded(flex: 2, child: place),
                ])
              : Wrap(spacing: Km1Space.md, children: [name, if (p.place.isNotEmpty) place]),
        ),
        if (wide || p.due) ...[
          const SizedBox(width: Km1Space.sm),
          ConstrainedBox(
            constraints: BoxConstraints(minWidth: wide ? MediaQuery.textScalerOf(context).scale(60) : 0),
            child: Text(p.due ? '締め切り' : '', textAlign: TextAlign.end, style: body.copyWith(color: c.dangerInk, fontWeight: FontWeight.w600)),
          ),
        ],
      ]);
    });
  }
}
