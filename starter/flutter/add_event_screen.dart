// KM1 の Flutter の見本「予定を追加」— フォームの型。AI はこの組み方を写して始める（AGENTS.md 5.3）。
// The Flutter form starter. Copy how it is built (fields, validation, error summary, actions).
//
// 設計メモ（AGENTS.md 2.3）:
//   主役        = 入力欄（フォームの型なので、帯も計器も置かない）
//   主役の見せ方 = 一覧の先頭（最初の欄）
//   次の一歩    = 保存（primary は 1 つ。引き返すのはキャンセル）
//   画面の型    = フォーム（patterns.md「フォーム」「入力の確認とエラー」）
//   まとまり    = 予定・日時・メモ
//   外枠        = Km1Shell（D63。補助の列なし）
//   使う部品    = Km1Shell・Km1Page・Km1FormGroup・Km1Field・Km1RadioRow・Km1FieldRow・Km1ErrorSummary・Km1FormActions
//   組み方（D65）= 見出しの下に太い罫。種類は横に並べる。日付・開始〜終了は 1 行。保存は左に先に置く
//
// 確かめ方（patterns.md「入力の確認とエラー」）:
//   欄を離れたとき、その欄だけを確かめる。一度エラーが出た欄は、直している最中に毎回確かめる。
//   保存を押したら全部を確かめ、誤りがあれば上に Km1ErrorSummary を出してそこへフォーカスを移す。保存ボタンは押せないようにしない。
//
// 必要: Flutter 3.35 以降（RadioGroup）。
import 'package:material_ui/material_ui.dart';

import 'km1_icons_b.dart';
import 'km1_widgets.dart';

/// 保存する予定 / The event to save
class NewEvent {
  const NewEvent({required this.title, required this.kind, required this.date, required this.start, required this.end, this.memo = ''});
  final String title;
  final String kind;
  final String date;
  final String start;
  final String end;
  final String memo;
}

class AddEventScreen extends StatefulWidget {
  const AddEventScreen({super.key, this.onSave, this.onCancel, this.onNavigate});

  final ValueChanged<NewEvent>? onSave;
  final VoidCallback? onCancel;

  /// 外枠の移動先を選んだとき / when a shell destination is chosen
  final ValueChanged<int>? onNavigate;

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

enum _F { title, kind, date, start, end, memo }

class _AddEventScreenState extends State<AddEventScreen> {
  static const kinds = ['授業', 'バイト', 'サークル', 'その他'];
  static const labels = {_F.title: 'タイトル', _F.kind: '種類', _F.date: '日付', _F.start: '開始', _F.end: '終了', _F.memo: 'メモ'};

  final _text = {
    for (final f in [_F.title, _F.date, _F.start, _F.end, _F.memo]) f: TextEditingController(),
  };
  final _node = {for (final f in _F.values) f: FocusNode()};
  final _errors = <_F, String>{};
  final _touched = <_F>{};
  String? _kind;
  int _summaryKey = 0;
  bool _showSummary = false;

  @override
  void initState() {
    super.initState();
    // 欄を離れたとき、その欄だけ確かめる / validate a field when it loses focus
    for (final e in _node.entries) {
      e.value.addListener(() {
        if (!e.value.hasFocus)
          setState(() {
            _touched.add(e.key);
            _check(e.key);
          });
      });
    }
  }

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    for (final n in _node.values) {
      n.dispose();
    }
    super.dispose();
  }

  static final _time = RegExp(r'^([01]?\d|2[0-3]):([0-5]\d)$');
  static final _date = RegExp(r'^(\d{4})/(\d{1,2})/(\d{1,2})$');

  int? _minutes(String s) {
    final m = _time.firstMatch(s.trim());
    return m == null ? null : int.parse(m[1]!) * 60 + int.parse(m[2]!);
  }

  /// 何がだめか＋どうするかを 1 文で / one sentence: what is wrong and what to do
  String? _rule(_F f) {
    final v = _text[f]?.text.trim() ?? '';
    switch (f) {
      case _F.title:
        if (v.isEmpty) return 'タイトルを入力してください。';
        if (v.length > 40) return 'タイトルは 40 字以内にしてください（いま ${v.length} 字）。';
      case _F.kind:
        if (_kind == null) return '種類を選んでください。';
      case _F.date:
        if (v.isEmpty) return '日付を入力してください。例：2026/12/9';
        if (!_date.hasMatch(v)) return '日付は「2026/12/9」の形で入力してください。';
      case _F.start:
        if (v.isEmpty) return '開始の時刻を入力してください。例：9:00';
        if (_minutes(v) == null) return '開始は「9:00」の形で入力してください。';
      case _F.end:
        if (v.isEmpty) return '終了の時刻を入力してください。例：10:30';
        final e = _minutes(v), s = _minutes(_text[_F.start]!.text);
        if (e == null) return '終了は「10:30」の形で入力してください。';
        if (s != null && e <= s) return '終了は開始（${_text[_F.start]!.text.trim()}）より後にしてください。';
      case _F.memo:
        if (v.length > 200) return 'メモは 200 字以内にしてください（いま ${v.length} 字）。';
    }
    return null;
  }

  void _check(_F f) {
    final m = _rule(f);
    if (m == null) {
      _errors.remove(f);
    } else {
      _errors[f] = m;
    }
  }

  void _save() {
    setState(() {
      _touched.addAll(_F.values);
      for (final f in _F.values) {
        _check(f);
      }
      _showSummary = _errors.isNotEmpty;
      if (_showSummary) _summaryKey++;
    });
    if (_errors.isEmpty) {
      widget.onSave?.call(
        NewEvent(
          title: _text[_F.title]!.text.trim(),
          kind: _kind!,
          date: _text[_F.date]!.text.trim(),
          start: _text[_F.start]!.text.trim(),
          end: _text[_F.end]!.text.trim(),
          memo: _text[_F.memo]!.text.trim(),
        ),
      );
    }
  }

  /// 入力欄。赤い縁だけ出して、文は Km1Field が出す / red outline only; Km1Field shows the sentence
  Widget _input(_F f, {String? hint, bool required = true, int maxLines = 1, TextInputType? type}) {
    final err = _touched.contains(f) ? _errors[f] : null;
    return Km1Field(
      label: labels[f]!,
      required: required,
      hint: hint,
      error: err,
      child: TextField(
        controller: _text[f],
        focusNode: _node[f],
        maxLines: maxLines,
        keyboardType: type,
        decoration: InputDecoration(error: err == null ? null : const SizedBox.shrink()),
        // 一度エラーが出た欄は、直している最中に毎回確かめる / re-check while fixing
        onChanged: (_) {
          if (_errors.containsKey(f)) setState(() => _check(f));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kindErr = _touched.contains(_F.kind) ? _errors[_F.kind] : null;
    // 外枠（D63）。予定の追加は「今日」から開く / app shell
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
      onSelect: widget.onNavigate ?? (_) {},
      body: Km1Page(
        title: '予定を追加',
        children: [
          if (_showSummary && _errors.isNotEmpty)
            Km1ErrorSummary(
              focusKey: _summaryKey,
              errors: [
                for (final f in _F.values)
                  if (_errors[f] != null) Km1FormError(label: labels[f]!, message: _errors[f]!, focusNode: _node[f]!),
              ],
            ),
          Km1Form(
            children: [
              Km1FormGroup(
                title: '予定',
                children: [
                  _input(_F.title, hint: '40 字まで。例：統計演習'),
                  Km1Field(
                    label: labels[_F.kind]!,
                    required: true,
                    error: kindErr,
                    // 5 件以下から 1 つは、全部見せるラジオ（AGENTS.md 3.4）/ ≤5 options: radios
                    child: RadioGroup<String>(
                      groupValue: _kind,
                      onChanged: (v) => setState(() {
                        _kind = v;
                        _touched.add(_F.kind);
                        _check(_F.kind);
                      }),
                      // 横に並べる（D65。狭い幅は 2 列）/ in a row
                      child: Focus(
                        focusNode: _node[_F.kind],
                        child: Km1RadioRow<String>(options: {for (final k in kinds) k: k}),
                      ),
                    ),
                  ),
                ],
              ),
              Km1FormGroup(
                title: '日時',
                children: [
                  // 日付・開始〜終了を 1 行に（D65）/ date and times on one line
                  Km1FieldRow(
                    children: [
                      Km1FieldRowItem(
                        width: Km1FieldRowItem.date,
                        fullWhenNarrow: true,
                        child: _input(_F.date, hint: '例：2026/12/9', type: TextInputType.datetime),
                      ),
                      Km1FieldRowItem(
                        width: Km1FieldRowItem.time,
                        child: _input(_F.start, hint: '例：9:00', type: TextInputType.datetime),
                      ),
                      Km1FieldRowItem.separator('〜'),
                      Km1FieldRowItem(
                        width: Km1FieldRowItem.time,
                        child: _input(_F.end, hint: '例：10:30', type: TextInputType.datetime),
                      ),
                    ],
                  ),
                ],
              ),
              Km1FormGroup(
                title: 'メモ',
                children: [_input(_F.memo, hint: '200 字まで。持ち物や教室の変更など', required: false, maxLines: 3)],
              ),
              // 画面のフォームは左寄せで主ボタンを先に（D65）/ page form: primary first, left-aligned
              Km1FormActions(
                align: Km1ActionsAlign.start,
                children: [
                  FilledButton(onPressed: _save, child: const Text('保存')),
                  OutlinedButton(onPressed: widget.onCancel ?? () {}, child: const Text('キャンセル')),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
