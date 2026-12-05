// Km1SettingRow の switchBuilder（アプリのスイッチの絵に替える）の確かめ
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:km1_verify/km1_theme.dart';
import 'package:km1_verify/km1_widgets.dart';

void main() {
  testWidgets('switchBuilder: 行を押すと切り替わり、状態の言葉と読み上げの状態が付く', (t) async {
    var v = false;
    await t.pumpWidget(StatefulBuilder(builder: (context, set) {
      return MaterialApp(
        theme: Km1Theme.light(),
        home: Scaffold(
          body: Km1SettingRow(
            title: '土日を色分けする',
            switchValue: v,
            onSwitch: (x) => set(() => v = x),
            switchBuilder: (value, onChanged) => SizedBox(key: const ValueKey('app-switch'), width: 40, height: 20),
          ),
        ),
      );
    }));
    expect(find.byType(Switch), findsNothing);
    expect(find.byKey(const ValueKey('app-switch')), findsOneWidget);
    expect(find.text('オフ'), findsOneWidget);
    await t.tap(find.text('土日を色分けする'));
    await t.pump();
    expect(v, isTrue);
    expect(find.text('オン'), findsOneWidget);
    final h = t.ensureSemantics();
    expect(t.getSemantics(find.byKey(const ValueKey('app-switch'))), isSemantics(isToggled: true, hasToggledState: true));
    h.dispose();
  });
}
