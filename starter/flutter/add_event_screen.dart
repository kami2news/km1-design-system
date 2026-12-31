// KM1 の Flutter の見本「予定を追加」— フォームの型。AI はこの組み方を写して始める（AGENTS.md 5.3）。
// The Flutter form starter. Copy how it is built (fields, validation, error summary, actions).
//
// 設計メモ（AGENTS.md 2.3 節）:
//   用事     = 空いている時間に予定を入れる
//   手本     = 申込書（左に欄の名前、右に書く所）。横にその日の予定を出し、重なりを見て決められるようにする
//   主役     = 記入欄。欄の名前は左の見出しセル（Km1FormCells）
//   次の一歩 = 保存（primary は 1 つ。引き返すのはキャンセル）
//   面       = 2 つ（記入欄・その日の予定）
//   必須     = メモ以外の全部。多いほうに印を付けず、書かなくてよい欄に「なくてもよい」と書く
//   使う部品 = Km1Shell・Km1Panes・Km1FormCells・Km1Field・Km1RadioRow・Km1FieldRow・Km1ErrorSummary・Km1FormActions・Km1TimeGrid
//
// 確かめ方（patterns.md「入力の確認とエラー」）:
//   欄を離れたとき、その欄だけを確かめる。一度エラーが出た欄は、直している最中に毎回確かめる。
//   保存を押したら全部を確かめ、誤りがあれば上に Km1ErrorSummary を出してそこへフォーカスを移す。保存ボタンは押せないようにしない。
//
// 必要: Flutter 3.35 以降（RadioGroup）。
import 'package:material_ui/material_ui.dart';

import 'km1_icons_b.dart';
import 'km1_theme.dart';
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
  static const labels = {_F.title: '題名', _F.kind: '種類', _F.date: '日付', _F.start: '開始', _F.end: '終了', _F.memo: 'メモ'};

  final _text = {
    for (final f in [_F.title, _F.memo]) f: TextEditingController(),
    _F.date: TextEditingController(text: '2026/12/2'),
    _F.start: TextEditingController(text: '15:00'),
    _F.end: TextEditingController(text: '16:00'),
  };
  final _node = {for (final f in _F.values) f: FocusNode()};
  final _errors = <_F, String>{};
  final _touched = <_F>{};
  String? _kind = kinds.first;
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
        if (v.isEmpty) return '題名を入力してください。';
        if (v.length > 40) return '題名は 40 字以内にしてください（いま ${v.length} 字）。';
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

  String? _error(_F f) => _touched.contains(f) ? _errors[f] : null;

  /// 入力欄。赤い縁だけ出して、文は Km1Field が出す / red outline only; Km1Field shows the sentence
  Widget _input(_F f, {int maxLines = 1, TextInputType? type}) {
    final err = _error(f);
    return Semantics(
      label: labels[f],
      child: TextField(
        controller: _text[f],
        focusNode: _node[f],
        maxLines: maxLines,
        keyboardType: type,
        decoration: InputDecoration(error: err == null ? null : const SizedBox.shrink()),
        // 一度エラーが出た欄は、直している最中に毎回確かめる / re-check while fixing
        onChanged: (_) {
          // 右の 1 日にもすぐ出す / the day on the right follows
          setState(() {
            if (_errors.containsKey(f)) _check(f);
          });
        },
      ),
    );
  }

  /// いま書いている予定を、その日の目盛りに出す / the event being written, drawn into the day
  List<Km1TimeGridEvent> get _day {
    if (_text[_F.date]!.text.trim() != '2026/12/2') return const [];
    final s = _minutes(_text[_F.start]!.text), e = _minutes(_text[_F.end]!.text);
    final t = _text[_F.title]!.text.trim();
    return [
      ...booked,
      if (s != null && e != null && e > s && s >= 540 && e <= 1260)
        Km1TimeGridEvent(day: 0, title: t.isEmpty ? '新しい予定' : t, start: s, end: e, tentative: true),
    ];
  }

  // その日の予定（見本の中身）/ sample bookings for the day
  static const booked = [
    Km1TimeGridEvent(day: 0, title: '環境分析化学', sub: 'W3-205', start: 600, end: 650, color: Km1Category.teal),
    Km1TimeGridEvent(day: 0, title: '統計演習', sub: 'W2-101', start: 780, end: 890, color: Km1Category.teal),
    Km1TimeGridEvent(day: 0, title: 'アルバイト', sub: 'レジ', start: 1050, end: 1230, color: Km1Category.darkOrange),
  ];

  @override
  Widget build(BuildContext context) {
    final date = _date.firstMatch(_text[_F.date]!.text.trim());
    return Km1Shell(
      appName: 'スケジュール',
      destinations: const [
        Km1ShellDestination(icon: Km1BIconName.home, label: '今日'),
        Km1ShellDestination(icon: Km1BIconName.calendar, label: '予定表'),
        Km1ShellDestination(icon: Km1BIconName.timetable, label: '時間割'),
        Km1ShellDestination(icon: Km1BIconName.deadline, label: '締め切り'),
        Km1ShellDestination(icon: Km1BIconName.settings, label: '設定', atEnd: true),
      ],
      selectedIndex: 1,
      onSelect: widget.onNavigate ?? (_) {},
      body: Km1Panes(children: [
        Km1Pane(
          title: '予定を追加',
          flex: 13,
          child: Km1Form(children: [
            if (_showSummary && _errors.isNotEmpty)
              Km1ErrorSummary(
                focusKey: _summaryKey,
                errors: [
                  for (final f in _F.values)
                    if (_errors[f] != null) Km1FormError(label: labels[f]!, message: _errors[f]!, focusNode: _node[f]!),
                ],
              ),
            Km1FormCells(children: [
              Km1Field(label: '題名', error: _error(_F.title), child: _input(_F.title)),
              Km1Field(
                label: '日時',
                error: _error(_F.date) ?? _error(_F.start) ?? _error(_F.end),
                // 日付・開始〜終了を 1 行に（狭い幅は日付が 1 行目）/ date and times on one line
                child: Km1FieldRow(children: [
                  Km1FieldRowItem(width: Km1FieldRowItem.date, fullWhenNarrow: true, child: _input(_F.date, type: TextInputType.datetime)),
                  Km1FieldRowItem(width: 96, child: _input(_F.start, type: TextInputType.datetime)),
                  Km1FieldRowItem.separator('〜'),
                  Km1FieldRowItem(width: 96, child: _input(_F.end, type: TextInputType.datetime)),
                ]),
              ),
              Km1Field(
                label: labels[_F.kind]!,
                error: _error(_F.kind),
                // 5 件以下から 1 つは、全部見せるラジオ（AGENTS.md 3.4）/ ≤5 options: radios
                child: RadioGroup<String>(
                  groupValue: _kind,
                  onChanged: (v) => setState(() {
                    _kind = v;
                    _touched.add(_F.kind);
                    _check(_F.kind);
                  }),
                  child: Focus(focusNode: _node[_F.kind], child: Km1RadioRow<String>(options: {for (final k in kinds) k: k})),
                ),
              ),
              Km1Field(label: 'メモ', hint: 'なくてもよい。200\u00a0字まで', error: _error(_F.memo), child: _input(_F.memo, maxLines: 3)),
            ]),
            // 画面のフォームは左寄せで主ボタンを先に（D65）/ page form: primary first, left-aligned
            Km1FormActions(
              align: Km1ActionsAlign.start,
              children: [
                FilledButton(onPressed: _save, child: const Text('保存')),
                OutlinedButton(onPressed: widget.onCancel ?? () {}, child: const Text('キャンセル')),
              ],
            ),
          ]),
        ),
        Km1Pane(
          title: date == null ? 'その日の予定' : '${date[2]}/${date[3]} の予定',
          flex: 7,
          flush: true,
          child: Km1TimeGrid(label: 'その日の予定', days: const ['12/2（水）'], events: _day, startHour: 9, endHour: 21, flush: true),
        ),
      ]),
    );
  }
}
