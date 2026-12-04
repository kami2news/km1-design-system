// KM1 の Flutter の見本「設定」— その場で効く設定の型。AI はこの組み方を写して始める（AGENTS.md 5.3）。
// The Flutter settings starter: settings that apply at once, plus an irreversible delete with a confirmation.
//
// 設計メモ（AGENTS.md 2.3）:
//   主役        = なし（数のない画面。帯も計器も置かない）
//   主役の見せ方 = 一覧の先頭（よく変える通知を上に）
//   次の一歩    = なし。変えたらその場で効くので、確定のボタンを置かない（AGENTS.md 3.4）
//   画面の型    = 設定（見出しで分けたまとまりに、1 行ずつ「名前と説明」＋「操作」）
//   まとまり    = 通知・表示・データ
//   使う部品    = Km1Page・Km1FormGroup・Switch・Km1Segmented・Km1Alert・AlertDialog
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
  const SettingsScreen({super.key, this.initial = const Settings(), this.onChanged, this.onExport, this.onDeleteAll});

  final Settings initial;

  /// 変えるたびに呼ぶ。その場で保存する / Called on every change; save right away
  final ValueChanged<Settings>? onChanged;
  final VoidCallback? onExport;
  final VoidCallback? onDeleteAll;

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
    return Scaffold(
      body: SafeArea(
        child: Km1Page(
          title: '設定',
          children: [
            if (_deleted)
              Km1Alert(status: Km1AlertStatus.success, title: '予定と締め切りをすべて削除しました', onClose: () => setState(() => _deleted = false)),
            Km1FormGroup(title: '通知', children: [
              _SwitchRow(
                title: '締め切りの通知',
                description: '締め切りの前日 20:00 と当日 9:00 に知らせます。',
                value: _s.dueReminder,
                onChanged: (v) => _set(_s.copyWith(dueReminder: v)),
              ),
              _SwitchRow(
                title: '授業の開始前の通知',
                description: '授業の 10 分前に知らせます。',
                value: _s.classReminder,
                onChanged: (v) => _set(_s.copyWith(classReminder: v)),
              ),
            ]),
            Km1FormGroup(title: '表示', children: [
              // 見える見出しは Km1Field で付ける。切り替えは中身の幅にして、左に寄せる / visible label via Km1Field; hug content
              Km1Field(
                label: '週の始まり',
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IntrinsicWidth(
                    child: Km1Segmented<WeekStart>(
                      label: '週の始まり',
                      value: _s.weekStart,
                      onChanged: (v) => _set(_s.copyWith(weekStart: v)),
                      options: const [Km1SegmentOption(WeekStart.sunday, '日曜'), Km1SegmentOption(WeekStart.monday, '月曜')],
                    ),
                  ),
                ),
              ),
              Km1Field(
                label: '画面の明るさ',
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IntrinsicWidth(
                    child: Km1Segmented<Appearance>(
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
                ),
              ),
            ]),
            Km1FormGroup(title: 'データ', children: [
              _ActionRow(
                title: 'データを書き出す',
                description: '予定と締め切りを 1 つのファイル（JSON）にします。',
                action: OutlinedButton.icon(
                  onPressed: widget.onExport ?? () {},
                  icon: const Km1BIcon(Km1BIconName.download, inherit: true),
                  label: const Text('書き出す'),
                ),
              ),
              _ActionRow(
                title: 'すべて削除',
                description: 'この端末に保存した予定・締め切り・設定を消します。',
                action: OutlinedButton.icon(
                  onPressed: _confirmDelete,
                  icon: const Km1BIcon(Km1BIconName.delete, inherit: true),
                  label: const Text('すべて削除'),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

/// 1 行の設定: 左に名前と説明、右にスイッチ。行全体を押しても切り替わる / name + description, switch on the right
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.title, required this.description, required this.value, required this.onChanged});
  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: context.km1Target),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: Km1Text.body1Strong.copyWith(color: c.ink)),
                Text(description, style: Km1Text.body1.copyWith(color: c.inkSecondary)),
              ]),
            ),
            const SizedBox(width: Km1Space.md),
            Switch(value: value, onChanged: onChanged),
          ]),
        ),
      ),
    );
  }
}

/// 1 行の操作: 左に名前と説明、右（狭い幅では下）にボタン / name + description, button at the end (below when narrow)
class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.title, required this.description, required this.action});
  final String title;
  final String description;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Km1Text.body1Strong.copyWith(color: c.ink)),
      Text(description, style: Km1Text.body1.copyWith(color: c.inkSecondary)),
    ]);
    return LayoutBuilder(builder: (context, box) {
      if (box.maxWidth < Km1Breakpoint.md) {
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [text, const SizedBox(height: Km1Space.sm), action]);
      }
      return Row(children: [Expanded(child: text), const SizedBox(width: Km1Space.md), action]);
    });
  }
}
