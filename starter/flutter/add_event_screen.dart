// KM1 の Flutter の見本「予定を追加」— フォームの型。AI はこの組み方を写して始める（AGENTS.md 5.3）。
// The Flutter form starter. Copy how it is built (fields, validation, error summary, actions).
//
// 設計メモ（AGENTS.md 2.3）:
//   主役        = 入力欄（フォームの型なので、帯も計器も置かない）
//   主役の見せ方 = 一覧の先頭（最初の欄）
//   次の一歩    = 保存（primary は 1 つ。引き返すのはキャンセル）
//   画面の型    = フォーム（patterns.md「フォーム」「入力の確認とエラー」）
//   まとまり    = 予定・日時・メモ
//   外枠        = Km1Shell（D63）。右の列にその日の予定を出し、書いた時刻がどこに入るかを見せる。重なりは止めずに知らせる（D67）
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

/// その日にもう入っている予定 / An event already on that day
class DayPlan {
  const DayPlan(this.date, this.start, this.end, this.title, this.place, this.kind);
  final String date;
  final String start;
  final String end;
  final String title;
  final String place;
  final String kind;
}

class AddEventScreen extends StatefulWidget {
  const AddEventScreen({super.key, this.onSave, this.onCancel, this.onNavigate, this.date = '2026/12/2', this.start = '15:00', this.end = '16:00', this.plans = samplePlans});

  /// 開いた日と、次の空いている時間を先に入れておく / prefilled with the day and the next free hour
  final String date;
  final String start;
  final String end;
  final List<DayPlan> plans;

  static const samplePlans = [
    DayPlan('2026/12/2', '10:00', '10:50', '環境分析化学', 'W3-205', '授業'),
    DayPlan('2026/12/2', '13:00', '14:50', '統計演習', 'W2-101', '授業'),
    DayPlan('2026/12/2', '17:30', '21:30', 'アルバイト', 'レジ', 'バイト'),
    DayPlan('2026/12/3', '9:00', '10:50', '気象学', 'W5-201', '授業'),
    DayPlan('2026/12/3', '13:00', '16:10', '地球化学実験', '実験棟\u00a02F', '授業'),
    DayPlan('2026/12/3', '18:00', '22:00', 'アルバイト', 'レジ', 'バイト'),
  ];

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

  late final _text = {
    _F.title: TextEditingController(),
    _F.date: TextEditingController(text: widget.date),
    _F.start: TextEditingController(text: widget.start),
    _F.end: TextEditingController(text: widget.end),
    _F.memo: TextEditingController(),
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
          // 右の予定と重なりの知らせも、書くたびに変わる / the day beside the form follows every keystroke
          setState(() {
            if (_errors.containsKey(f)) _check(f);
          });
        },
      ),
    );
  }

  /// その日の予定。日付の書き方（0 の有無）が違っても同じ日として見る / plans of the written day
  List<DayPlan> get _today {
    int? key(String s) {
      final m = _date.firstMatch(s.trim());
      return m == null ? null : int.parse(m[1]!) * 10000 + int.parse(m[2]!) * 100 + int.parse(m[3]!);
    }

    final d = key(_text[_F.date]!.text);
    return d == null ? const [] : [for (final p in widget.plans) if (key(p.date) == d) p];
  }

  (int, int)? get _range {
    final s = _minutes(_text[_F.start]!.text), e = _minutes(_text[_F.end]!.text);
    return s == null || e == null || e <= s ? null : (s, e);
  }

  /// 重なりは止めずに知らせる / warn, do not block
  String? get _clash {
    final r = _range;
    if (r == null) return null;
    final hit = [for (final p in _today) if (_minutes(p.start)! < r.$2 && _minutes(p.end)! > r.$1) '${p.title}（${p.start}〜${p.end}）'];
    return hit.isEmpty ? null : '${hit.join('、')}と重なっています。このまま保存もできます。';
  }

  void _pick(int minute) {
    String hm(int m) => '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}';
    setState(() {
      _text[_F.start]!.text = hm(minute);
      _text[_F.end]!.text = hm(minute + 60 > 1439 ? 1439 : minute + 60);
      for (final f in [_F.start, _F.end]) {
        if (_errors.containsKey(f)) _check(f);
      }
    });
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
      asideWide: true,
      aside: _DayScale(
        date: _date.hasMatch(_text[_F.date]!.text.trim()) ? _text[_F.date]!.text.trim() : null,
        plans: [for (final p in _today) (_minutes(p.start)!, _minutes(p.end)!, p.title, p.place, p.kind)],
        draft: _range,
        draftTitle: _text[_F.title]!.text.trim(),
        draftKind: _kind,
        onPick: _pick,
      ),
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
                  if (_clash != null) Semantics(liveRegion: true, child: Text(_clash!, style: Km1Text.body1.copyWith(color: context.km1.warningInk))),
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

/// その日の目盛り（8:00〜22:00）。分類は一覧と同じ、模様つきの帯で示す。空いている所を押すと、そこから 1 時間の枠になる。
/// 右の列だけに出す（狭い画面では重なりの知らせで足りる）/ the day beside the form; tap a free slot to set the time
class _DayScale extends StatelessWidget {
  const _DayScale({required this.date, required this.plans, required this.draft, required this.draftTitle, required this.draftKind, required this.onPick});
  final String? date;
  final List<(int, int, String, String, String?)> plans;
  final (int, int)? draft;
  final String draftTitle;
  final String? draftKind;
  final ValueChanged<int> onPick;

  static const _from = 8, _to = 22;
  static const _hour = Km1Space.xxl * 2 + Km1Space.xs; // 50 分の予定に 2 行入る高さ / two lines fit in 50 minutes
  static const _colors = {'授業': Km1Category.teal, 'バイト': Km1Category.darkOrange, 'サークル': Km1Category.berry};
  static String _hm(int m) => '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}';

  String get _title {
    if (date == null) return '日付を書くと、その日の予定が出ます';
    final v = date!.split('/').map(int.parse).toList();
    return '${v[1]}/${v[2]}（${'月火水木金土日'[DateTime(v[0], v[1], v[2]).weekday - 1]}）の予定';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    Widget? event((int, int, String, String, String?) e, {bool isDraft = false}) {
      final s = e.$1 < _from * 60 ? _from * 60 : e.$1, end = e.$2 > _to * 60 ? _to * 60 : e.$2;
      if (end <= s) return null;
      final color = _colors[e.$5];
      final sub = Text('${e.$4.isEmpty ? '' : '${e.$4}　'}${_hm(e.$2)}\u00a0まで', maxLines: 1, overflow: TextOverflow.ellipsis, style: Km1Text.caption1.copyWith(color: c.inkSecondary));
      final name = Text(e.$3, maxLines: 1, overflow: TextOverflow.ellipsis, style: Km1Text.body1Strong.copyWith(color: isDraft ? c.brandInk : c.ink));
      return Positioned(
        top: (s / 60 - _from) * _hour,
        left: Km1Space.xxl * 2,
        right: 0,
        height: (end - s) / 60 * _hour,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: isDraft ? c.brandTint : c.surface,
            border: Border.all(color: isDraft ? c.brandStroke : c.stroke, width: isDraft ? Km1Size.strokeThick : Km1Size.strokeThin),
            borderRadius: BorderRadius.circular(Km1Radius.md),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (color != null) SizedBox(width: Km1Space.sm, child: CustomPaint(painter: Km1PatternPainter(color: color, pattern: km1PatternFor(color), background: c.surface))),
            const SizedBox(width: Km1Space.sm),
            Expanded(
              // 入りきらない行は隠す / lines that do not fit are clipped
              child: end - s < 50
                  ? Row(children: [Flexible(child: name), const SizedBox(width: Km1Space.sm), Flexible(child: sub)])
                  : OverflowBox(
                      alignment: Alignment.topLeft,
                      maxHeight: double.infinity,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [name, sub]),
                    ),
            ),
          ]),
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Km1ListSectionHeader(title: _title),
      const SizedBox(height: Km1Space.md),
      // 時刻はフォームの欄でも書けるので、押す操作は読み上げに出さない / the fields do the same job for assistive tech
      GestureDetector(
        excludeFromSemantics: true,
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) => onPick(_from * 60 + (d.localPosition.dy / _hour * 2).floor().clamp(0, (_to - _from) * 2 - 1) * 30),
        child: SizedBox(
          height: (_to - _from) * _hour,
          child: Stack(children: [
            for (var h = _from; h < _to; h++) ...[
              Positioned(top: (h - _from) * _hour, left: Km1Space.xxl * 2, right: 0, child: Divider(height: 1, thickness: 1, color: c.strokeSubtle)),
              Positioned(top: (h - _from) * _hour, left: 0, child: Text('$h:00', style: Km1Text.caption1.copyWith(color: c.inkSecondary, fontFeatures: const [FontFeature.tabularFigures()]))),
            ],
            for (final p in plans) ?event(p),
            if (draft != null) ?event((draft!.$1, draft!.$2, draftTitle.isEmpty ? '新しい予定' : draftTitle, '', draftKind), isDraft: true),
          ]),
        ),
      ),
    ]);
  }
}
