// KM1 の Flutter の見本「今日」。HTML の starter/today.html と同じ画面を Flutter で組んだもの。
// AI はこの組み方を写して始める（AGENTS.md 5.3）。一覧の画面の見本なので、フォーム・設定・計器の画面は形を写さず、
// AGENTS.md 3.3・3.4 節で組む。
// The Flutter version of starter/today.html. Copy how it is built, not its shape, for other kinds of screens.
//
// 設計メモ（AGENTS.md 2.3）:
//   主役        = 次の予定まであと何分か（見たら動く数なので主役の帯）
//   主役の見せ方 = 主役の帯（Km1Card(accent: true)）
//   次の一歩    = 予定を追加（primary は 1 つ）
//   画面の型    = 一覧（このあと・締め切りの 2 つのまとまりを罫で区切る。カードを並べない）
//   まとまり    = このあと・締め切り
//   使う部品    = Km1Page・Km1Card・Km1ListSectionHeader・Km1ListItem・Km1Badge・Km1BIcon
//
// 使い方: アプリに km1_theme.dart・km1_widgets.dart・km1_icons.dart・km1_icons_b.dart と KM1Icons.ttf を入れ、
//   MaterialApp(theme: Km1Theme.light(), darkTheme: Km1Theme.dark(), home: const TodayScreen())。
import 'package:material_ui/material_ui.dart';

import 'km1_icons_b.dart';
import 'km1_theme.dart';
import 'km1_widgets.dart';

/// 一覧の 1 件 / One row
class TodayItem {
  const TodayItem({required this.time, required this.title, required this.kind, required this.detail, required this.category, this.badge});
  final String time;
  final String title;

  /// 分類名。色だけで分類を伝えないので、文字でも出す / Category name, always shown as text too
  final String kind;
  final String detail;
  final Color category;
  final Km1Badge? badge;
}

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, this.onAdd, this.onTimetable});

  final VoidCallback? onAdd;
  final VoidCallback? onTimetable;

  // 中身は本物の内容で書く（AGENTS.md 4.3）。数と単位の間は改行しない空白（ ）/ real content; NBSP between number and unit
  static const later = [
    TodayItem(time: '13:00', title: '統計演習', kind: '授業', detail: 'W2-101', category: Km1Category.teal),
    TodayItem(time: '17:30', title: 'アルバイト', kind: 'バイト', detail: '〜21:30', category: Km1Category.darkOrange),
  ];
  static const due = [
    TodayItem(time: '12/3', title: '統計演習 レポート 3', kind: '授業', detail: '17:00 まで', category: Km1Category.teal,
        badge: Km1Badge('明日', appearance: Km1BadgeAppearance.danger)),
    TodayItem(time: '12/5', title: '地球化学 小テスト', kind: '授業', detail: '終日', category: Km1Category.teal,
        badge: Km1Badge('あと 3 日', appearance: Km1BadgeAppearance.warning)),
    TodayItem(time: '12/12', title: 'サークル 会計報告', kind: 'サークル', detail: '23:59 まで', category: Km1Category.berry,
        badge: Km1Badge('あと 10 日', appearance: Km1BadgeAppearance.neutral)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Km1Page(
          title: '今日',
          subtitle: '12/2（水）12:05 現在',
          actions: [
            // subtle のボタンにはアイコンを付ける（D32）/ subtle buttons carry an icon
            TextButton.icon(onPressed: onTimetable ?? () {}, icon: const Km1BIcon(Km1BIconName.timetable, inherit: true), label: const Text('時間割')),
            FilledButton(onPressed: onAdd ?? () {}, child: const Text('予定を追加')),
          ],
          children: [
            const _NextCard(),
            _Section(title: 'このあと', items: later),
            _Section(title: '締め切り', items: due),
          ],
        ),
      ),
    );
  }
}

/// 主役の帯。帯の中だけ、この画面で組む。値は Km1Text・Km1Space だけ / The accent band; values only from tokens
class _NextCard extends StatelessWidget {
  const _NextCard();

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    const tab = [FontFeature.tabularFigures()];
    return LayoutBuilder(builder: (context, box) {
      final narrow = box.maxWidth < Km1Breakpoint.lg;
      final time = Text('13:00', style: (narrow ? Km1Text.largeTitle : Km1Text.display).copyWith(color: c.onBrand, fontFeatures: tab));
      final what = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('統計演習', style: Km1Text.subtitle1.copyWith(color: c.onBrand)),
        Text('授業　W2-101', style: Km1Text.body1.copyWith(color: c.onBrand)),
      ]);
      final until = Container(
        padding: const EdgeInsetsDirectional.only(start: Km1Space.xl),
        decoration: BoxDecoration(border: BorderDirectional(start: BorderSide(color: c.onBrandSubtle))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
          Text('55', style: Km1Text.title.copyWith(color: c.onBrand, fontFeatures: tab)),
          Text('分後', style: Km1Text.caption1.copyWith(color: c.onBrand)),
        ]),
      );
      return Semantics(
        label: '次の予定。13:00 統計演習、授業、W2-101。55 分後',
        excludeSemantics: true,
        child: Km1Card(
          accent: true,
          title: '次の予定',
          child: narrow
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.center, children: [Expanded(child: time), until]),
                  const SizedBox(height: Km1Space.xs),
                  what,
                ])
              : IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                    time,
                    const SizedBox(width: Km1Space.xxl),
                    Expanded(child: what),
                    until,
                  ]),
                ),
        ),
      );
    });
  }
}

/// 一覧のまとまり: 見出しの下に太い罫、行の間に細い罫 / A list group: thick rule under the heading, hairlines between rows
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.items});
  final String title;
  final List<TodayItem> items;

  @override
  Widget build(BuildContext context) {
    final c = context.km1;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Km1ListSectionHeader(title: title, count: items.length),
      for (var i = 0; i < items.length; i++) ...[
        if (i > 0) Divider(height: 1, thickness: 1, color: c.strokeSubtle),
        Km1ListItem(
          time: items[i].time,
          title: items[i].title,
          description: '${items[i].kind}　${items[i].detail}',
          category: items[i].category,
          metaWidget: items[i].badge,
        ),
      ],
    ]);
  }
}
