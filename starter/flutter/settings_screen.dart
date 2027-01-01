// KM1 の Flutter の見本「設定」— その場で効く設定の型。AI はこの組み方を写して始める（AGENTS.md 5.3）。
// The Flutter settings starter: settings that apply at once, plus an irreversible delete with a confirmation.
//
// 設計メモ（AGENTS.md 2.3 節）:
//   用事     = 通知を変えて、いつ何が届くようになったかを確かめる。見え方を変える。予定を手元に残す
//   手本     = 設定の表と、届くものの一覧。変えた結果を横で見て決められるようにする
//   主役     = なし。よく変える通知を上に置く
//   次の一歩 = なし。変えたらその場で効くので、確定のボタンを置かない
//   外枠     = 行き来する画面（Km1Shell）。面は 2 つ（設定・次に届く通知）
//
// 部品の選び方（AGENTS.md 3.4）: その場で効くオン・オフは Switch、見せ方を 2〜4 個から選ぶのは Km1Segmented、
// 取り消せない削除は確認ダイアログ（見出しに対象の名前、実行は danger、フォーカスはキャンセルから）。
import 'package:material_ui/material_ui.dart';

import 'km1_theme.dart';
import 'km1_widgets.dart';
import 'today_screen.dart' show Plan, hm, samplePlans, scheduleDestinations, week;

enum WeekStart { sunday, monday }

enum Appearance { system, light, dark }

/// 設定の値。保存は呼ぶ側で（shared_preferences など）/ Values; persistence is up to the caller
class Settings {
  const Settings({this.dueReminder = true, this.classReminder = true, this.weekStart = WeekStart.monday, this.appearance = Appearance.system});
  final bool dueReminder;
  final bool classReminder;
  final WeekStart weekStart;
  final Appearance appearance;

  Settings copyWith({bool? dueReminder, bool? classReminder, WeekStart? weekStart, Appearance? appearance}) => Settings(
        dueReminder: dueReminder ?? this.dueReminder,
        classReminder: classReminder ?? this.classReminder,
        weekStart: weekStart ?? this.weekStart,
        appearance: appearance ?? this.appearance,
      );
}

class SettingsScreen extends StatefulWidget {
  SettingsScreen({super.key, this.initial = const Settings(), this.onChanged, this.onExport, this.onDeleteAll, this.onNavigate, DateTime? now, List<Plan>? plans})
      : now = now ?? DateTime(2026, 12, 2, 12, 5),
        plans = plans ?? samplePlans;

  final DateTime now;
  final List<Plan> plans;

  final Settings initial;

  /// 変えるたびに呼ぶ。その場で保存する / Called on every change; save right away
  final ValueChanged<Settings>? onChanged;
  final VoidCallback? onExport;
  final VoidCallback? onDeleteAll;

  /// 外枠の移動先を押したとき / When a shell destination is tapped
  final ValueChanged<int>? onNavigate;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Settings _s = widget.initial;
  bool _deleted = false;

  void _set(Settings s) {
    setState(() => _s = s);
    widget.onChanged?.call(s);
  }

  Future<void> _confirmDelete() async {
    final c = context.km1;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        // 見出しに対象の名前（patterns.md「ダイアログ」）/ name the target in the title
        title: const Text('「予定と締め切り」をすべて削除しますか？'),
        content: const Text('この端末に保存した予定・締め切り・設定がすべて消えます。元に戻せません。'),
        actions: [
          // フォーカスはキャンセルから / focus starts on Cancel
          OutlinedButton(autofocus: true, onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: c.danger, foregroundColor: c.onBrand),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('すべて削除'),
          ),
        ],
      ),
    );
    if (ok == true) {
      widget.onDeleteAll?.call();
      setState(() => _deleted = true);
    }
  }

  /// 次に届く通知。スイッチを変えるとすぐ変わる / upcoming notices; they follow the switches at once
  List<(DateTime, String, String)> get _notices {
    if (_deleted) return const [];
    DateTime at(DateTime d, int m, [int day = 0]) => DateTime(d.year, d.month, d.day + day, 0, m);
    final all = [
      for (final p in widget.plans) ...[
        if (p.due && _s.dueReminder) ...[(at(p.date, 1200, -1), p.title, '明日が締め切り'), (at(p.date, 540), p.title, '今日が締め切り')],
        if (p.lesson && _s.classReminder) (at(p.date, p.start! - 10), p.title, '${hm(p.start!)} から ${p.place}'),
      ],
    ].where((n) => n.$1.isAfter(widget.now)).toList()
      ..sort((a, b) => a.$1.compareTo(b.$1));
    return all.take(8).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    final notices = _notices;
    return Km1Shell(
      appName: 'スケジュール',
      destinations: scheduleDestinations,
      selectedIndex: 4,
      onSelect: widget.onNavigate ?? (_) {},
      body: Km1Panes(children: [
        Km1Pane(
          title: '設定',
          flex: 13,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Km1Space.xl, children: [
          if (_deleted)
            Km1Alert(status: Km1AlertStatus.success, title: '予定と締め切りをすべて削除しました', onClose: () => setState(() => _deleted = false)),
          // まとまりの名前は左のセル、1 行ずつ「名前と補足」と右に操作 / settings list
          Km1SettingGroup(title: '通知', children: [
            Km1SettingRow(
              title: '締め切り',
              description: '前の日の 20:00 と、当日の 9:00',
              switchValue: _s.dueReminder,
              onSwitch: (v) => _set(_s.copyWith(dueReminder: v)),
            ),
            Km1SettingRow(
              title: '授業の 10\u00a0分前',
              switchValue: _s.classReminder,
              onSwitch: (v) => _set(_s.copyWith(classReminder: v)),
            ),
          ]),
          Km1SettingGroup(title: '表示', children: [
            Km1SettingRow(
              title: '週の始まり',
              control: Km1Segmented<WeekStart>(
                label: '週の始まり',
                value: _s.weekStart,
                onChanged: (v) => _set(_s.copyWith(weekStart: v)),
                options: const [Km1SegmentOption(WeekStart.sunday, '日曜'), Km1SegmentOption(WeekStart.monday, '月曜')],
              ),
            ),
            Km1SettingRow(
              title: '明るさ',
              control: Km1Segmented<Appearance>(
                label: '明るさ',
                value: _s.appearance,
                onChanged: (v) => _set(_s.copyWith(appearance: v)),
                options: const [
                  Km1SegmentOption(Appearance.system, '端末に合わせる'),
                  Km1SegmentOption(Appearance.light, 'ライト'),
                  Km1SegmentOption(Appearance.dark, 'ダーク'),
                ],
              ),
            ),
          ]),
          Km1SettingGroup(title: 'データ', children: [
            Km1SettingRow(
              title: '予定と締め切りを保存',
              description: 'JSON のファイル 1\u00a0つ',
              control: OutlinedButton(
                onPressed: widget.onExport ?? () {},
                child: const Text('書き出す'),
              ),
            ),
            Km1SettingRow(
              title: 'この端末の予定と設定',
              description: '消すと元に戻せません',
              control: OutlinedButton(
                onPressed: _confirmDelete,
                child: const Text('すべて削除'),
              ),
            ),
          ]),
          ]),
        ),
        Km1Pane(
          title: '次に届く通知',
          flex: 7,
          flush: true,
          child: LayoutBuilder(builder: (context, box) {
            final inset = Km1PaneHead.insetFor(box.maxWidth);
            final body = Km1Text.body1.copyWith(color: c.ink, fontFeatures: const [FontFeature.tabularFigures()]);
            if (notices.isEmpty) return Padding(padding: EdgeInsets.symmetric(horizontal: inset), child: Text('届く通知はありません', style: body));
            final scale = MediaQuery.textScalerOf(context);
            return DecoratedBox(
              decoration: BoxDecoration(border: Border(top: BorderSide(color: c.formRule))),
              child: Column(children: [
                for (final (at, title, why) in notices)
                  MergeSemantics(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: inset, vertical: Km1Space.md),
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.formRule))),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        ConstrainedBox(constraints: BoxConstraints(minWidth: scale.scale(56)), child: Text('${at.month}/${at.day} ${week[at.weekday - 1]}', style: body)),
                        const SizedBox(width: Km1Space.md),
                        ConstrainedBox(constraints: BoxConstraints(minWidth: scale.scale(44)), child: Text(hm(at.hour * 60 + at.minute), textAlign: TextAlign.end, style: body)),
                        const SizedBox(width: Km1Space.md),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(title, style: body),
                            Text(why, style: body.copyWith(color: c.inkSecondary)),
                          ]),
                        ),
                      ]),
                    ),
                  ),
              ]),
            );
          }),
        ),
      ]),
    );
  }
}
