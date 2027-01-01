// KM1 の Flutter の見本「設定」— その場で効く設定の型。AI はこの組み方を写して始める（AGENTS.md 5.3）。
// The Flutter settings starter: settings that apply at once, plus an irreversible delete with a confirmation.
//
// 設計メモ（AGENTS.md 2.3）:
//   主役        = なし（数のない画面。帯も計器も置かない）
//   主役の見せ方 = 一覧の先頭（よく変える通知を上に）
//   次の一歩    = なし。変えたらその場で効くので、確定のボタンを置かない（AGENTS.md 3.4）
//   画面の型    = 設定（見出しで分けたまとまりに、1 行ずつ「名前と説明」＋「操作」）
//   まとまり    = 通知・表示・データ
//   外枠        = Km1Shell（D63）。右の列に「次に届く通知」を出し、変えた結果がその場で分かる。狭い画面では下に続ける（D67）
//   使う部品    = Km1Shell・Km1Page・Km1SettingGroup・Km1SettingRow（D64）・Km1Segmented・Km1Alert・AlertDialog
//
// 部品の選び方（AGENTS.md 3.4）: その場で効くオン・オフは Switch、見せ方を 2〜4 個から選ぶのは Km1Segmented、
// 取り消せない削除は確認ダイアログ（見出しに対象の名前、実行は danger、フォーカスはキャンセルから）。
import 'package:material_ui/material_ui.dart';

import 'km1_icons_b.dart';
import 'km1_theme.dart';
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
    final soon = _Soon(settings: _s);
    // 外枠（D63）/ app shell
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
      asideWide: true,
      aside: soon,
      body: Km1Page(
        title: '設定',
        children: [
          if (_deleted)
            Km1Alert(status: Km1AlertStatus.success, title: '予定と締め切りをすべて削除しました', onClose: () => setState(() => _deleted = false)),
          // 設定の一覧（D64）: 見出しの下に太い罫、1 行ずつ「名前と説明」と右に操作 / settings list
          Km1SettingGroup(title: '通知', children: [
            Km1SettingRow(
              title: '締め切りの通知',
              description: '締め切りの前日 20:00 と当日 9:00 に知らせます。',
              switchValue: _s.dueReminder,
              onSwitch: (v) => _set(_s.copyWith(dueReminder: v)),
            ),
            Km1SettingRow(
              title: '授業の開始前の通知',
              description: '授業の 10\u00a0分前に知らせます。',
              switchValue: _s.classReminder,
              onSwitch: (v) => _set(_s.copyWith(classReminder: v)),
            ),
          ]),
          Km1SettingGroup(title: '表示', children: [
            Km1SettingRow(
              title: '週の始まり',
              description: '予定表と時間割の左端の曜日です。',
              control: Km1Segmented<WeekStart>(
                label: '週の始まり',
                value: _s.weekStart,
                onChanged: (v) => _set(_s.copyWith(weekStart: v)),
                options: const [Km1SegmentOption(WeekStart.sunday, '日曜'), Km1SegmentOption(WeekStart.monday, '月曜')],
              ),
            ),
            Km1SettingRow(
              title: '画面の明るさ',
              description: '端末に合わせると、夜は自動でダークになります。',
              control: Km1Segmented<Appearance>(
                label: '画面の明るさ',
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
              title: 'データを書き出す',
              description: '予定と締め切りを 1\u00a0つのファイル（JSON）にします。',
              control: OutlinedButton.icon(
                onPressed: widget.onExport ?? () {},
                icon: const Km1BIcon(Km1BIconName.download, inherit: true),
                label: const Text('書き出す'),
              ),
            ),
            Km1SettingRow(
              title: 'すべて削除',
              description: 'この端末に保存した予定・締め切り・設定を消します。元に戻せません。',
              control: OutlinedButton.icon(
                onPressed: _confirmDelete,
                icon: const Km1BIcon(Km1BIconName.delete, inherit: true),
                label: const Text('すべて削除'),
              ),
            ),
          ]),
          // 右の列が出ない幅では、下に続ける / below the page when there is no side column
          if (!Km1Shell.showsAside(context)) soon,
        ],
      ),
    );
  }
}

/// 次に届く通知。スイッチから決まる物だけを出す / What will arrive, from the switches
class _Soon extends StatelessWidget {
  const _Soon({required this.settings});
  final Settings settings;

  // (日, 時刻, 題名, 中身, 締め切りの通知か)
  static const _notes = [
    ('12/2（水）', '12:50', '統計演習', '13:00 から W2-101', false),
    ('12/2（水）', '20:00', '統計演習 レポート\u00a03', '明日が締め切り', true),
    ('12/3（木）', '8:50', '気象学', '9:00 から W5-201', false),
    ('12/3（木）', '9:00', '統計演習 レポート\u00a03', '今日\u00a017:00 まで', true),
    ('12/3（木）', '12:50', '地球化学実験', '13:00 から 実験棟\u00a02F', false),
    ('12/4（金）', '20:00', '地球化学 小テスト', '明日、終日', true),
    ('12/5（土）', '9:00', '地球化学 小テスト', '今日、終日', true),
    ('12/11（金）', '20:00', 'サークル 会計報告', '明日が締め切り', true),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    final on = [for (final n in _notes) if (n.$5 ? settings.dueReminder : settings.classReminder) n];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Km1ListSectionHeader(title: '次に届く通知'),
      for (var i = 0; i < on.length; i++) ...[
        if (i == 0 || on[i].$1 != on[i - 1].$1)
          Padding(
            padding: const EdgeInsets.only(top: Km1Space.md, bottom: Km1Space.xs),
            child: Text(on[i].$1, style: Km1Text.caption1.copyWith(color: c.inkSecondary, fontWeight: FontWeight.w600)),
          ),
        Km1ListItem(time: on[i].$2, title: on[i].$3, description: on[i].$4),
        Divider(height: 1, thickness: 1, color: c.strokeSubtle),
      ],
      if (on.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: Km1Space.md),
          child: Text('通知は届きません。締め切りと授業の通知がどちらもオフです。', style: Km1Text.body1.copyWith(color: c.ink)),
        ),
    ]);
  }
}
