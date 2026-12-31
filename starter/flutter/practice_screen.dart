// KM1 の Flutter の見本「問題を解く」— 読む・答える型。AI はこの組み方を写して始める（AGENTS.md 5.3）。
// The Flutter reading/answering starter: the question itself is the largest thing on screen, never a table.
//
// 設計メモ（AGENTS.md 2.3 節）:
//   用事     = 1 問ずつ読んで答える
//   手本     = 問題集の 1 ページ（問題文がいちばん大きい）
//   主役     = 問題文（Km1Text.title）。読む・答える画面は見出しセルの表にしない（D68 の例外）
//   次の一歩 = 答え合わせ（答えたあとは「次の問題」）
//   面       = 2 つ（目次・問題）。狭い画面では問題が先
//   使う部品 = Km1Shell・Km1Panes・Km1ListItem・RadioGroup
import 'package:material_ui/material_ui.dart';

import 'km1_icons_b.dart';
import 'km1_theme.dart';
import 'km1_widgets.dart';

class Question {
  const Question(this.name, this.text, this.options, this.answer, this.why);
  final String name;
  final String text;
  final List<String> options;
  final int answer;
  final String why;
}

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, this.onNavigate});
  final ValueChanged<int>? onNavigate;

  static const questions = [
    Question('気圧と海面', '気圧が 10\u00a0hPa 下がると、海面はおよそどれだけ上がりますか。', ['1\u00a0cm', '10\u00a0cm', '50\u00a0cm', '1\u00a0m'], 1,
        '気圧が 1\u00a0hPa 下がると、海面は約 1\u00a0cm 上がります。これを吸い上げといい、台風の高潮の原因の 1 つです。'),
    Question('空気の冷え方', '飽和していない空気のかたまりが 1\u00a0km 上がると、気温はおよそどれだけ下がりますか。', ['約 3\u00a0℃', '約 5\u00a0℃', '約 10\u00a0℃', '約 20\u00a0℃'], 2,
        '飽和していない空気は、周りと熱をやり取りせずに 100\u00a0m 上がるごとに約 1\u00a0℃ 下がります。飽和した空気は、水蒸気が水になるときの熱で下がり方が小さくなります。'),
    Question('雨の雲', '前線の近くで弱い雨が長く続くとき、空を広くおおっている雲はどれですか。', ['巻雲', '高積雲', '乱層雲', '積乱雲'], 2,
        '乱層雲は空の広い範囲をおおい、しとしとと続く雨や雪を降らせます。短い時間に強く降るのは積乱雲です。'),
  ];

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  int _i = 0;
  bool _missing = false;

  /// 選んだ答えと、答え合わせが済んだか / picks and whether they were checked
  final _pick = <int, int>{};
  final _done = <int>{};

  void _go() => setState(() {
        if (_done.contains(_i)) {
          _i = (_i + 1) % PracticeScreen.questions.length;
        } else if (_pick[_i] == null) {
          _missing = true;
        } else {
          _missing = false;
          _done.add(_i);
        }
      });

  String _result(int i) => !_done.contains(i) ? '' : (_pick[i] == PracticeScreen.questions[i].answer ? '正解' : '不正解');

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    const qs = PracticeScreen.questions;
    final q = qs[_i];
    final done = _done.contains(_i);
    return Km1Shell(
      appName: '天気の問題集',
      destinations: const [
        Km1ShellDestination(icon: Km1BIconName.edit, label: '解く'),
        Km1ShellDestination(icon: Km1BIconName.list, label: 'まちがえた問題'),
        Km1ShellDestination(icon: Km1BIconName.settings, label: '設定', atEnd: true),
      ],
      selectedIndex: 0,
      onSelect: widget.onNavigate ?? (_) {},
      body: Km1Panes(narrowOrder: const [1, 0], children: [
        Km1Pane(
          title: '大気のしくみ',
          width: 240,
          flush: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < qs.length; i++) ...[
              Km1ListItem(
                title: '${i + 1}　${qs[i].name}',
                meta: _result(i).isEmpty ? null : _result(i),
                selected: i == _i,
                onTap: () => setState(() {
                  _i = i;
                  _missing = false;
                }),
              ),
              Divider(height: 1, thickness: 1, color: c.strokeSubtle),
            ],
          ]),
        ),
        Km1Pane(
          title: '${_i + 1}\u00a0問目',
          note: '全 ${qs.length}\u00a0問',
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Km1Page.contentWidth),
              child: Padding(
                padding: const EdgeInsets.all(Km1Space.sm),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(q.text, style: Km1Text.title.copyWith(color: c.ink)),
                  const SizedBox(height: Km1Space.xl),
                  // 答えたあとは選び直せない。選んだ答えは薄くしない / answers lock but stay readable
                  RadioGroup<int>(
                    groupValue: _pick[_i],
                    onChanged: (v) {
                      if (!done && v != null) setState(() => _pick[_i] = v);
                    },
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      for (var k = 0; k < q.options.length; k++)
                        MergeSemantics(
                          child: InkWell(
                            onTap: done ? null : () => setState(() => _pick[_i] = k),
                            child: SizedBox(
                              height: Km1Space.target,
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                Radio<int>(value: k, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap, visualDensity: VisualDensity.compact),
                                const SizedBox(width: Km1Space.sm),
                                Text(q.options[k], style: Km1Text.body2.copyWith(color: c.ink)),
                              ]),
                            ),
                          ),
                        ),
                    ]),
                  ),
                  const SizedBox(height: Km1Space.xl),
                  FilledButton(onPressed: _go, child: Text(!done ? '答え合わせ' : (_i + 1 < qs.length ? '次の問題' : '1 問目に戻る'))),
                  if (_missing) ...[
                    const SizedBox(height: Km1Space.sm),
                    Semantics(liveRegion: true, child: Text('答えを 1 つ選んでください。', style: Km1Text.body1.copyWith(color: c.dangerInk))),
                  ],
                  if (done) ...[
                    const SizedBox(height: Km1Space.xl),
                    Divider(height: 1, thickness: 1, color: c.stroke),
                    const SizedBox(height: Km1Space.lg),
                    Semantics(
                      liveRegion: true,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${_result(_i)}。答えは「${q.options[q.answer]}」', style: Km1Text.body2.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
                        Text(q.why, style: Km1Text.body2.copyWith(color: c.ink)),
                      ]),
                    ),
                  ],
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
