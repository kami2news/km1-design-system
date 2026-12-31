// KM1 の Flutter の見本「設定」— その場で効く設定の型。AI はこの組み方を写して始める（AGENTS.md 5.3）。
// The Flutter settings starter: settings that apply at once, plus an irreversible delete with a confirmation.
//
// 設計メモ（AGENTS.md 2.3 節）:
//   用事     = 通知と見え方を変える。予定を手元に残す
//   手本     = 端末の設定の画面
//   主役     = なし。よく変える通知を上に置く
//   次の一歩 = なし。変えたらその場で効くので、確定のボタンを置かない
//   面       = 1 つ。まとまりの名前は左の見出しセル（Km1SettingGroup）
//   使う部品 = Km1Shell・Km1Page・Km1SettingGroup・Km1SettingRow・Km1Segmented・Km1Alert・AlertDialog
//
// 部品の選び方（AGENTS.md 3.4）: その場で効くオン・オフは Switch、見せ方を 2〜4 個から選ぶのは Km1Segmented、
// 取り消せない削除は確認ダイアログ（見出しに対象の名前、実行は danger、フォーカスはキャンセルから）。
import 'package:material_ui/material_ui.dart';

import 'km1_icons_b.dart';
import 'km1_widgets.dart';

enum WeekStart { sunday, monday }

enum Appearance { system, light, dark }

/// 設定の値。保存は呼ぶ側で（shared_preferences など）/ Values; persistence is up to the caller
class Settings {
  const Settings({this.dueReminder = true, this.classReminder = false, this.weekStart = WeekStart.monday, this.appearance = Appearance.system});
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
  const SettingsScreen({super.key, this.initial = const Settings(), this.onChanged, this.onExport, this.onDeleteAll, this.onNavigate});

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

  @override
  Widget build(BuildContext context) {
    // 外枠（D63）。補助の列はなし / app shell, no aside
    return Km1Shell(
      appName: 'スケジュール',
      destinations: const [
        Km1ShellDestination(icon: Km1BIconName.home, label: '今日'),
        Km1ShellDestination(icon: Km1BIconName.calendar, label: '予定表'),
        Km1ShellDestination(icon: Km1BIconName.timetable, label: '時間割'),
        Km1ShellDestination(icon: Km1BIconName.deadline, label: '締め切り'),
        Km1ShellDestination(icon: Km1BIconName.settings, label: '設定', atEnd: true),
      ],
      selectedIndex: 4,
      onSelect: widget.onNavigate ?? (_) {},
      body: Km1Page(
        title: '設定',
        children: [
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
        ],
      ),
    );
  }
}
