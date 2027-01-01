// KM1 の Flutter の見本「予定を追加」— フォームの型。AI はこの組み方を写して始める（AGENTS.md 5.3）。
// The Flutter form starter. Copy how it is built (fields, validation, error summary, actions).
//
// 設計メモ（AGENTS.md 2.3 節）:
//   用事     = 空いている時間に予定を入れる
//   手本     = 申込書（左に欄の名前、右に書く所）。横にその日の時間を出し、重なりを見て決められるようにする
//   主役     = 記入欄。書いている予定は、横の目盛りに太い枠で出る
//   次の一歩 = 保存（primary は 1 つ。引き返すのはキャンセル）
//   外枠     = 1 つの作業だけの画面（Km1Task）。行き先は出さず、戻る先だけを置く
//   必須     = 題名・日時・種類。書かなくてよい欄に「なくてもよい」と書く
//
// 確かめ方（patterns.md「入力の確認とエラー」）:
//   欄を離れたとき、その欄だけを確かめる。一度エラーが出た欄は、直している最中に毎回確かめる。
//   保存を押したら全部を確かめ、誤りがあれば上に Km1ErrorSummary を出してそこへフォーカスを移す。保存ボタンは押せないようにしない。
//
// 必要: Flutter 3.35 以降（RadioGroup）。
import 'package:material_ui/material_ui.dart';

import 'km1_theme.dart';
import 'km1_widgets.dart';
import 'today_screen.dart' show Plan, dayTitle, hm, hoursFor, samplePlans, timedOn;

/// 保存する予定 / The event to save
class NewEvent {
  const NewEvent({required this.title, required this.kind, required this.date, required this.start, required this.end, this.place = '', this.repeat = '', this.memo = ''});
  final String title;
  final String kind;
  final String date;
  final String start;
  final String end;
  final String place;

  /// ''・'毎週'・'毎月'
  final String repeat;
  final String memo;
}

class AddEventScreen extends StatefulWidget {
  AddEventScreen({super.key, this.onSave, this.onCancel, List<Plan>? plans}) : plans = plans ?? samplePlans;

  final ValueChanged<NewEvent>? onSave;
  final VoidCallback? onCancel;

  /// もう入っている予定 / existing plans
  final List<Plan> plans;

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

enum _F { title, kind, date, start, end, place, memo }

class _AddEventScreenState extends State<AddEventScreen> {
  static const kinds = ['授業', 'バイト', 'サークル', 'その他'];
  static const labels = {_F.title: '題名', _F.kind: '種類', _F.date: '日付', _F.start: '開始', _F.end: '終了', _F.place: '場所', _F.memo: 'メモ'};

  final _text = {
    for (final f in [_F.title, _F.place, _F.memo]) f: TextEditingController(),
    _F.date: TextEditingController(text: '2026/12/2'),
    _F.start: TextEditingController(text: '15:00'),
    _F.end: TextEditingController(text: '16:00'),
  };
  final _node = {for (final f in _F.values) f: FocusNode()};
  final _errors = <_F, String>{};
  final _touched = <_F>{};
  String? _kind = kinds.first;
  String _repeat = '';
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
      case _F.place:
        break;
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
          place: _text[_F.place]!.text.trim(),
          repeat: _repeat,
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

  DateTime? get _when {
    final m = _date.firstMatch(_text[_F.date]!.text.trim());
    if (m == null) return null;
    final d = DateTime(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    return d.month == int.parse(m[2]!) ? d : null; // 2/30 のような日は通さない / reject impossible dates
  }

  void _pick(int m) => setState(() {
        _text[_F.start]!.text = hm(m);
        _text[_F.end]!.text = hm((m + 60).clamp(0, 1439));
        for (final f in [_F.start, _F.end]) {
          if (_errors.containsKey(f)) _check(f);
        }
      });

  /// 名前と欄を並べたラジオの組 / a radio row inside a cell
  Widget _radios(Map<String, String> options, String? value, ValueChanged<String?> onChanged, {FocusNode? node}) => RadioGroup<String>(
        groupValue: value,
        onChanged: onChanged,
        child: Focus(focusNode: node, child: Km1RadioRow<String>(options: options)),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    final day = _when, s = _minutes(_text[_F.start]!.text), e = _minutes(_text[_F.end]!.text);
    final list = day == null ? const <({Plan plan, int s, int e, int till})>[] : timedOn(day, widget.plans);
    final fresh = day != null && s != null && e != null && e > s;
    // 重なりは止めずに知らせる / clashes are told, not blocked
    final hit = [if (fresh) ...list.where((x) => x.s < e && s < x.e)];
    final (from, to) = hoursFor([...list.map((x) => (x.s, x.e)), if (fresh) (s, e)]);
    final title = _text[_F.title]!.text.trim();
    return Km1Task(
      title: '予定を追加',
      backLabel: '予定表',
      onBack: widget.onCancel ?? () {},
      body: Km1Panes(children: [
        Km1Pane(
          semanticLabel: '記入欄',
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
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  // 日付・開始〜終了を 1 行に（狭い幅は日付が 1 行目）/ date and times on one line
                  Km1FieldRow(children: [
                    Km1FieldRowItem(width: 128, fullWhenNarrow: true, child: _input(_F.date, type: TextInputType.datetime)),
                    Km1FieldRowItem(width: 72, child: _input(_F.start, type: TextInputType.datetime)),
                    Km1FieldRowItem.separator('〜'),
                    Km1FieldRowItem(width: 72, child: _input(_F.end, type: TextInputType.datetime)),
                  ]),
                  if (hit.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: Km1Space.xs),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          '${hit.first.plan.title}（${hm(hit.first.s)}〜${hm(hit.first.e)}）${hit.length > 1 ? 'など ${hit.length}\u00a0件' : ''}と重なっています',
                          style: Km1Text.caption1.copyWith(color: c.warningInk),
                        ),
                      ),
                    ),
                ]),
              ),
              Km1Field(label: '場所', child: _input(_F.place)),
              Km1Field(
                label: labels[_F.kind]!,
                error: _error(_F.kind),
                // 5 件以下から 1 つは、全部見せるラジオ（AGENTS.md 3.4）/ ≤5 options: radios
                child: _radios({for (final k in kinds) k: k}, _kind, (v) => setState(() => _kind = v), node: _node[_F.kind]),
              ),
              Km1Field(label: 'くり返し', child: _radios(const {'': 'しない', '毎週': '毎週', '毎月': '毎月'}, _repeat, (v) => setState(() => _repeat = v ?? ''))),
              Km1Field(label: 'メモ', hint: 'なくてもよい。200\u00a0字まで', error: _error(_F.memo), child: _input(_F.memo, maxLines: 4)),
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
          title: day == null ? '日付が決まると、その日が出ます' : dayTitle(day),
          note: day == null ? null : '空いている所を押すと、時刻が決まります',
          flush: true,
          child: Km1TimeGrid(
            label: 'その日の時間',
            days: [day == null ? '日付なし' : dayTitle(day)],
            startHour: from,
            endHour: to,
            flush: true,
            onPick: _pick,
            events: [
              for (final x in list) Km1TimeGridEvent(day: 0, title: x.plan.title, sub: x.plan.place, start: x.s, end: x.e, till: x.till),
              if (fresh) Km1TimeGridEvent(day: 0, title: title.isEmpty ? '新しい予定' : title, sub: _text[_F.place]!.text.trim(), start: s, end: e, tentative: true),
            ],
          ),
        ),
      ]),
    );
  }
}
