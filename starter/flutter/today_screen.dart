// KM1 の Flutter の見本「今日」。HTML の starter/today.html と同じ画面を Flutter で組んだもの。
// AI はこの組み方を写して始める（AGENTS.md 5.3）。形は用事で変わるので、ほかの画面にそのまま写さない。
// The Flutter version of starter/today.html. Copy how it is built, not its shape.
//
// 設計メモ（AGENTS.md 2.3 節）:
//   用事     = 次にどこへ行くか、今日あいている時間はどこか
//   手本     = 手帳の 1 日のページと、壁の予定表
//   主役     = 今日の目盛り。次の予定だけを紺で塗り、残り時間をその中に大きく出す（別の帯は作らない）
//   次の一歩 = 予定を追加
//   面       = 2 つ（今日・この先）。狭い画面では上下に並ぶ
//   使う部品 = Km1Shell・Km1Panes・Km1Pane・Km1TimeGrid(flush)・Km1ListGroup・Km1ListItem・Km1Badge
import 'package:material_ui/material_ui.dart';

import 'km1_icons_b.dart';
import 'km1_theme.dart';
import 'km1_widgets.dart';

/// 一覧の 1 件 / One row
class Plan {
  const Plan(this.time, this.title, [this.place = '', this.mark, this.urgent = false]);

  /// 時刻。決まっていなければ空 / empty when there is no time
  final String time;
  final String title;
  final String place;

  /// 札。締め切りや試験のように、ほかと扱いが違うものだけ（D71）/ only for exceptions
  final String? mark;

  /// 今日・明日の締め切り / due today or tomorrow
  final bool urgent;
}

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, this.onAdd, this.onNavigate});

  final VoidCallback? onAdd;

  /// 外枠の移動先を押したとき / When a shell destination is tapped
  final ValueChanged<int>? onNavigate;

  // 中身は本物の内容で書き、日付・時刻・残りのつじつまを合わせる / real, consistent content
  static const now = 12 * 60 + 5;
  static const events = [
    Km1TimeGridEvent(day: 0, title: '環境分析化学', sub: 'W3-205', start: 600, end: 650, color: Km1Category.teal, state: Km1EventState.past),
    Km1TimeGridEvent(day: 0, title: '統計演習', sub: 'W2-101', start: 780, end: 890, state: Km1EventState.next, until: (before: 'あと', value: '${780 - now}', after: '分')),
    Km1TimeGridEvent(day: 0, title: 'アルバイト', sub: 'レジ', start: 1050, end: 1230, color: Km1Category.darkOrange),
  ];
  static const next = {
    '12/3（木）': [Plan('9:00', '気象学', 'W5-201'), Plan('13:00', '地球化学実験', '実験棟 2F'), Plan('17:00', '統計演習 レポート\u00a03', 'Moodle に提出', '締め切り', true)],
    '12/4（金）': [Plan('11:00', '英語 IV', 'W4-302'), Plan('17:30', 'アルバイト', 'レジ')],
    '12/5（土）': [Plan('11:00', 'アルバイト', '売り場')],
    '12/6（日）': [Plan('', '予定なし')],
    '12/7（月）': [Plan('10:00', '地球化学 小テスト', 'W3-104　第 5〜7\u00a0回', '試験'), Plan('13:00', 'データ解析', 'PC 教室 2')],
    '12/8（火）': [Plan('9:00', 'リモートセンシング', 'W5-201'), Plan('14:00', '研究室見学', '3 号館 4F')],
    '12/12（土）': [Plan('', 'サークル 会計報告', '領収書がそろってから', '締め切り')],
  };

  @override
  Widget build(BuildContext context) {
    return Km1Shell(
      appName: 'スケジュール',
      destinations: const [
        Km1ShellDestination(icon: Km1BIconName.home, label: '今日'),
        Km1ShellDestination(icon: Km1BIconName.calendar, label: '予定表'),
        Km1ShellDestination(icon: Km1BIconName.timetable, label: '時間割'),
        Km1ShellDestination(icon: Km1BIconName.deadline, label: '締め切り'),
        Km1ShellDestination(icon: Km1BIconName.settings, label: '設定', atEnd: true),
      ],
      selectedIndex: 0,
      onSelect: onNavigate ?? (_) {},
      body: Km1Panes(children: [
        Km1Pane(
          title: '12\u00a0月\u00a02\u00a0日（水）',
          note: '12:05\u00a0現在',
          actions: [FilledButton(onPressed: onAdd ?? () {}, child: const Text('予定を追加'))],
          flush: true,
          child: const Km1TimeGrid(
            label: '今日の予定',
            days: ['12/2（水）'],
            events: events,
            startHour: 9,
            endHour: 21,
            now: (day: 0, minute: now),
            flush: true,
          ),
        ),
        Km1Pane(
          title: 'この先',
          flush: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final d in next.entries)
              Km1ListGroup(title: d.key, children: [
                for (final p in d.value)
                  Km1ListItem(
                    time: p.time,
                    title: p.title,
                    description: p.place.isEmpty ? null : p.place,
                    metaWidget: p.mark == null
                        ? null
                        : Km1Badge(p.mark!, appearance: p.urgent ? Km1BadgeAppearance.danger : Km1BadgeAppearance.neutral),
                  ),
              ]),
          ]),
        ),
      ]),
    );
  }
}
