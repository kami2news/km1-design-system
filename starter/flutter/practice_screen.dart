// KM1 の Flutter の見本「問題を解く」— 読む・答える型。AI はこの作り方を写して始める（AGENTS.md 5.3）。
// The Flutter reading/answering starter: the question and its figure on one page, tall answer rows on the other.
//
// 設計メモ（AGENTS.md 2.3 節）:
//   用事     = 1 問ずつ読んで答える
//   手本     = 問題集の見開き（左に問題と図、右に選ぶ答え）
//   主役     = 問題文。答えたあとは、正しい答えの段を紺で塗る
//   次の一歩 = 答えを押す（押したら、すぐ正解と理由が出る）。答えたあとは「次の問題」
//   外枠     = 1 つの作業だけの画面（Km1Task）。戻る先と「1 / 3 問」だけを置く
//   この画面だけの形 = 面の高さいっぱいに分けた答えの段（_Option）と、「？」に答えが入る図（_Figure）
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'km1_theme.dart';
import 'km1_widgets.dart';

class Question {
  const Question(this.text, this.options, this.answer, this.why, {this.figure, this.figureLabel = '', this.blank});
  final String text;
  final List<String> options;

  /// 正しい答えの番号（0 から）/ index of the right option
  final int answer;
  final String why;

  /// 図の番号と、読み上げの説明、「？」に入る言葉 / figure index, its description, and the word that fills the blank
  final int? figure;
  final String figureLabel;
  final String? blank;
}

/// 見本の中身。アプリのデータに差し替える所 / sample data
const sampleQuestions = [
  Question(
    '気圧が 10\u00a0hPa 下がると、海面はおよそどれだけ上がりますか。',
    ['1\u00a0cm', '10\u00a0cm', '50\u00a0cm', '1\u00a0m'],
    1,
    '気圧が 1\u00a0hPa 下がると、海面は約 1\u00a0cm 上がります。これを吸い上げといい、台風の高潮の原因の 1 つです。',
    figure: 0,
    figureLabel: '左の水そうは 1013\u00a0hPa、右は 1003\u00a0hPa。右の水面のほうが高い',
    blank: '10\u00a0cm',
  ),
  Question(
    '飽和していない空気のかたまりが 1\u00a0km 上がると、気温はおよそ何\u00a0℃ になりますか。',
    ['17\u00a0℃', '15\u00a0℃', '10\u00a0℃', '0\u00a0℃'],
    2,
    '飽和していない空気は、周りと熱をやり取りせずに 100\u00a0m 上がるごとに約 1\u00a0℃ 下がります。1\u00a0km なら約 10\u00a0℃ です。飽和した空気は、水蒸気が水になるときの熱で下がり方が小さくなります。',
    figure: 1,
    figureLabel: '地面で 20\u00a0℃ の空気のかたまりが、1\u00a0km の高さまで上がる',
    blank: '10\u00a0℃',
  ),
  Question(
    '温暖前線の前で、弱い雨を長く降らせるこの雲はどれですか。',
    ['巻雲', '高積雲', '乱層雲', '積乱雲'],
    2,
    '乱層雲は空の広い範囲をおおい、しとしとと続く雨や雪を降らせます。短い時間に強く降るのは積乱雲です。',
    figure: 2,
    figureLabel: '暖かい空気が冷たい空気の上にはい上がり、その境目の雲から雨が降っている',
    blank: '乱層雲',
  ),
];

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, this.title = '大気のしくみ', this.questions = sampleQuestions, this.onBack});
  final String title;
  final List<Question> questions;
  final VoidCallback? onBack;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late var _list = [for (var i = 0; i < widget.questions.length; i++) i];
  final _picks = <int, int>{};
  int _i = 0;

  bool _right(int k) => _picks[k] == widget.questions[k].answer;

  void _answer(int k) {
    if (_i >= _list.length || _picks.containsKey(_list[_i]) || k >= widget.questions[_list[_i]].options.length) return;
    setState(() => _picks[_list[_i]] = k);
  }

  void _next() => setState(() {
        if (_i < _list.length) {
          _i++;
          return;
        }
        // 終わりから: まちがえた問題だけ、なければはじめから / from the end: the wrong ones, or all again
        final wrong = _list.where((k) => !_right(k)).toList();
        _list = wrong.isEmpty ? [for (var i = 0; i < widget.questions.length; i++) i] : wrong;
        _list.forEach(_picks.remove);
        _i = 0;
      });

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    final end = _i >= _list.length;
    final n = end ? null : _list[_i];
    final q = n == null ? null : widget.questions[n];
    final done = n != null && _picks.containsKey(n);
    final wrong = _list.where((k) => !_right(k)).length;
    final note = Km1Text.body1.copyWith(color: c.inkSecondary);
    return CallbackShortcuts(
      // 数字のキーでも答えられる / number keys answer too
      bindings: {
        for (final (i, key) in [LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3, LogicalKeyboardKey.digit4, LogicalKeyboardKey.digit5, LogicalKeyboardKey.digit6].indexed)
          SingleActivator(key): () => _answer(i),
      },
      child: Focus(
        autofocus: true,
        child: Km1Task(
          title: widget.title,
          backLabel: '問題集',
          onBack: widget.onBack ?? () {},
          end: end
              ? Text('終わり', style: note)
              : Text.rich(TextSpan(children: [
                  TextSpan(text: '${_i + 1}', style: Km1Text.subtitle1.copyWith(color: c.ink, fontWeight: FontWeight.w400)),
                  TextSpan(text: ' / ${_list.length}\u00a0問'),
                ]), style: note),
          body: Km1Panes(children: [
            Km1Pane(
              semanticLabel: '問題',
              child: LayoutBuilder(builder: (context, box) {
                final wide = MediaQuery.sizeOf(context).width >= Km1Panes.sideBySide;
                return Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Km1Space.xl, children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 448),
                    child: Semantics(
                      header: true,
                      child: Text(end ? '${_list.length}\u00a0問のうち ${_list.length - wrong}\u00a0問 正解' : q!.text, style: (wide ? Km1Text.title : Km1Text.subtitle1).copyWith(color: c.ink)),
                    ),
                  ),
                  if (q?.figure != null) _Figure(q!.figure!, label: q.figureLabel, word: done ? q.blank ?? q.options[q.answer] : '？'),
                  if (done)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 512),
                      child: Semantics(
                        liveRegion: true,
                        label: _right(n) ? '正解です。' : '不正解です。答えは${q!.options[q.answer]}。',
                        child: Text(q!.why, style: Km1Text.body2.copyWith(color: c.ink)),
                      ),
                    ),
                  if (done || end)
                    FilledButton(
                      onPressed: _next,
                      child: Text(end ? (wrong > 0 ? 'まちがえた $wrong\u00a0問をもう一度' : 'はじめから解く') : (_i + 1 < _list.length ? '次の問題' : '結果を見る')),
                    ),
                ]);
              }),
            ),
            Km1Pane(
              semanticLabel: '答え',
              flush: true,
              fill: true,
              child: end
                  ? _Rows([for (final k in _list) _Option(number: k + 1, text: widget.questions[k].text, result: _right(k) ? '正解' : '不正解')])
                  : _Rows([
                      for (final (k, o) in q!.options.indexed)
                        _Option(
                          number: k + 1,
                          text: o,
                          filled: done && k == q.answer,
                          result: !done ? null : (k == q.answer ? '正解' : (k == _picks[n] ? '選んだ答え' : null)),
                          onTap: done ? null : () => _answer(k),
                        ),
                    ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// 段を面の高さいっぱいに等しく分ける。入らないときは中身の高さで縦に流れる
/// Splits the pane height evenly; falls back to natural height when the text needs more
class _Rows extends StatelessWidget {
  const _Rows(this.rows);
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final c = context.km1;
        final h = box.minHeight / rows.length;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (i, r) in rows.indexed)
            Container(
              constraints: BoxConstraints(minHeight: h > 64 ? h : 64),
              decoration: BoxDecoration(border: i == 0 ? null : Border(top: BorderSide(color: c.formRule))),
              child: r,
            ),
        ]);
      });
}

/// 答えの段 / one tall answer row
class _Option extends StatelessWidget {
  const _Option({required this.number, required this.text, this.result, this.filled = false, this.onTap});
  final int number;
  final String text;
  final String? result;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    final wide = MediaQuery.sizeOf(context).width >= Km1Panes.sideBySide;
    final ink = filled ? c.onBrand : c.ink;
    final style = (wide ? Km1Text.subtitle1 : Km1Text.body2).copyWith(color: ink, fontWeight: filled ? FontWeight.w600 : FontWeight.w400);
    final row = Container(
      color: filled ? c.brandBand : null,
      padding: EdgeInsets.symmetric(horizontal: wide ? Km1Space.xxxl : Km1Space.lg, vertical: Km1Space.md),
      child: Row(children: [
        SizedBox(width: MediaQuery.textScalerOf(context).scale(wide ? 48 : 36), child: Text('$number', style: style.copyWith(color: filled ? c.onBrand : c.brandInk, fontWeight: FontWeight.w400))),
        Expanded(child: Text(text, style: style)),
        if (result != null) ...[const SizedBox(width: Km1Space.md), Text(result!, style: Km1Text.body1.copyWith(color: ink))],
      ]),
    );
    return MergeSemantics(child: Semantics(button: onTap != null, child: InkWell(onTap: onTap, child: row)));
  }
}

// ---------------------------------------------------------------------------
// 図。種類・見た目・座標の順（HTML の見本と同じ値）/ figures as primitives, shared with the HTML starter

enum _Look { rule, dash, ink, fill }

typedef _Draw = void Function(_Pen);

abstract final class _Fig {
  static _Draw line(_Look k, double x1, double y1, double x2, double y2) => (p) => p.line(k, Offset(x1, y1), Offset(x2, y2));
  static _Draw rect(_Look k, double x, double y, double w, double h) => (p) => p.canvas.drawRect(Rect.fromLTWH(x, y, w, h), p.paint(k));
  static _Draw circle(_Look k, double x, double y, double r) => (p) => p.canvas.drawCircle(Offset(x, y), r, p.paint(k));
  static _Draw poly(_Look k, List<Offset> v) => (p) => p.canvas.drawPath(Path()..addPolygon(v, true), p.paint(k));
  static _Draw text(double align, double x, double y, String s) => (p) => p.text(s, align, Offset(x, y), Km1Text.body2.copyWith(fontSize: p.wide ? 16 : 20, color: p.c.ink));
  static _Draw blank(double align, double x, double y) => (p) => p.text(p.word, align, Offset(x, y), Km1Text.subtitle1.copyWith(fontSize: p.wide ? 20 : 28, color: p.c.brandInk));
}

final _figures = <(double, List<_Draw>)>[
  (520, [
    _Fig.rect(_Look.fill, 40, 150, 160, 70),
    _Fig.rect(_Look.fill, 260, 110, 160, 110),
    _Fig.line(_Look.rule, 40, 60, 40, 220),
    _Fig.line(_Look.rule, 200, 60, 200, 220),
    _Fig.line(_Look.rule, 40, 220, 200, 220),
    _Fig.line(_Look.rule, 260, 60, 260, 220),
    _Fig.line(_Look.rule, 420, 60, 420, 220),
    _Fig.line(_Look.rule, 260, 220, 420, 220),
    _Fig.line(_Look.dash, 40, 150, 440, 150),
    _Fig.line(_Look.dash, 420, 110, 440, 110),
    _Fig.text(.5, 120, 40, '1013\u00a0hPa'),
    _Fig.text(.5, 340, 40, '1003\u00a0hPa'),
    _Fig.line(_Look.ink, 120, 64, 120, 140),
    _Fig.line(_Look.ink, 115, 134, 120, 140),
    _Fig.line(_Look.ink, 125, 134, 120, 140),
    _Fig.line(_Look.ink, 340, 64, 340, 98),
    _Fig.line(_Look.ink, 335, 92, 340, 98),
    _Fig.line(_Look.ink, 345, 92, 340, 98),
    _Fig.line(_Look.ink, 436, 112, 436, 148),
    _Fig.blank(0, 446, 137),
  ]),
  (480, [
    _Fig.line(_Look.rule, 60, 30, 60, 220),
    _Fig.line(_Look.rule, 60, 220, 440, 220),
    _Fig.line(_Look.rule, 54, 60, 66, 60),
    _Fig.line(_Look.dash, 66, 60, 440, 60),
    _Fig.text(1, 48, 65, '1\u00a0km'),
    _Fig.text(1, 48, 225, '0\u00a0m'),
    _Fig.circle(_Look.fill, 240, 190, 20),
    _Fig.circle(_Look.rule, 240, 190, 20),
    _Fig.circle(_Look.fill, 240, 60, 28),
    _Fig.circle(_Look.rule, 240, 60, 28),
    _Fig.line(_Look.ink, 240, 160, 240, 98),
    _Fig.line(_Look.ink, 235, 104, 240, 98),
    _Fig.line(_Look.ink, 245, 104, 240, 98),
    _Fig.text(0, 280, 195, '20\u00a0℃'),
    _Fig.blank(0, 284, 50),
  ]),
  (480, [
    _Fig.poly(_Look.fill, [Offset(120, 200), Offset(340, 100), Offset(340, 50), Offset(120, 140)]),
    _Fig.line(_Look.rule, 40, 220, 440, 220),
    _Fig.line(_Look.rule, 76, 220, 440, 55),
    _Fig.text(0, 40, 60, '暖かい空気'),
    _Fig.text(1, 440, 200, '冷たい空気'),
    _Fig.line(_Look.dash, 180, 180.857, 166, 214),
    _Fig.line(_Look.dash, 210, 167.258, 196, 214),
    _Fig.line(_Look.dash, 240, 153.659, 226, 214),
    _Fig.line(_Look.dash, 270, 140.06, 256, 214),
    _Fig.line(_Look.dash, 300, 126.462, 286, 214),
    _Fig.line(_Look.dash, 330, 112.863, 316, 214),
    _Fig.blank(.5, 250, 110),
  ]),
];

class _Figure extends StatelessWidget {
  const _Figure(this.index, {required this.label, required this.word});
  final int index;
  final String label;
  final String word;

  @override
  Widget build(BuildContext context) {
    final (w, draw) = _figures[index];
    final wide = MediaQuery.sizeOf(context).width >= Km1Panes.sideBySide;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: wide ? 640 : 480),
      child: AspectRatio(
        aspectRatio: w / 208,
        child: CustomPaint(painter: _Painter(draw, w, context.km1, word, wide, label)),
      ),
    );
  }
}

class _Pen {
  _Pen(this.canvas, this.c, this.word, this.wide);
  final Canvas canvas;
  final Km1Colors c;
  final String word;
  final bool wide;

  Paint paint(_Look k) => Paint()
    ..color = switch (k) { _Look.rule => c.formRuleStrong, _Look.dash => c.brandStroke, _Look.ink => c.ink, _Look.fill => c.formRule }
    ..style = k == _Look.fill ? PaintingStyle.fill : PaintingStyle.stroke;

  void line(_Look k, Offset a, Offset b) {
    if (k != _Look.dash) return canvas.drawLine(a, b, paint(k));
    final n = ((b - a).distance / 8).ceil();
    for (var i = 0; i < n; i++) {
      canvas.drawLine(Offset.lerp(a, b, i / n)!, Offset.lerp(a, b, (i + .5) / n)!, paint(k));
    }
  }

  void text(String s, double align, Offset at, TextStyle style) {
    final t = TextPainter(text: TextSpan(text: s, style: style), textDirection: TextDirection.ltr)..layout();
    t.paint(canvas, Offset(at.dx - t.width * align, at.dy - t.computeDistanceToActualBaseline(TextBaseline.alphabetic)));
  }
}

class _Painter extends CustomPainter {
  _Painter(this.draw, this.width, this.c, this.word, this.wide, this.label);
  final List<_Draw> draw;
  final double width;
  final Km1Colors c;
  final String word;
  final bool wide;
  final String label;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / width)
      ..translate(0, -24);
    final pen = _Pen(canvas, c, word, wide);
    for (final d in draw) {
      d(pen);
    }
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) => [
        CustomPainterSemantics(rect: Offset.zero & size, properties: SemanticsProperties(image: true, label: '$label。$word', textDirection: TextDirection.ltr)),
      ];

  @override
  bool shouldRepaint(_Painter old) => old.word != word || old.draw != draw || old.c != c || old.wide != wide;
}
