import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_journey_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart'
    show WealthPoint;
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_entrance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

/// P-24: o que aparece esmaece em `enter`, e o que some, em `exit`.
void main() {
  const motion = CntMotion.regular;
  late PrivacyCubit privacy;

  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  Future<void> show(WidgetTester tester, Widget child, {bool still = false}) =>
      tester.pumpWidget(cntApp(child, privacy: privacy, still: still));

  double fadeOver(WidgetTester tester, Finder child) => tester
      .widget<FadeTransition>(
        find.ancestor(of: child, matching: find.byType(FadeTransition)).first,
      )
      .opacity
      .value;

  Matcher at(double progress) =>
      closeTo(CntMotion.enter.transform(progress), .001);

  testWidgets('O conteúdo que sobe esmaece em enter', (tester) async {
    final progress = AnimationController(vsync: tester, value: .5);
    addTearDown(progress.dispose);
    await show(tester, enterRising(progress, const Text('Palco')));
    expect(fadeOver(tester, find.text('Palco')), at(.5));
  });

  testWidgets('O valor revelado esmaece em enter', (tester) async {
    MaskReveal reveal(bool masked) =>
        MaskReveal(masked: masked, child: const Text('valor'));
    await show(tester, reveal(true));
    await show(tester, reveal(false));
    await tester.pump(motion.fast ~/ 2);
    expect(fadeOver(tester, find.text('valor')), at(.5));

    await show(tester, reveal(true), still: true);
    await show(tester, reveal(false), still: true);
    expect(fadeOver(tester, find.text('valor')), 1);
  });

  testWidgets('A seta da linha aparece em enter e some em exit', (
    tester,
  ) async {
    await show(tester, CntDataRow(onTap: () {}, child: const Text('PETR4')));
    Curve curve() => tester
        .widget<AnimatedOpacity>(
          find.ancestor(
            of: find.byIcon(LucideIcons.chevronRight),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .curve;
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1100, 700));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('PETR4')));
    await tester.pump();
    expect(curve(), CntMotion.enter);
    await mouse.moveTo(const Offset(1100, 700));
    await tester.pump();
    expect(curve(), CntMotion.exit);
  });

  testWidgets('Os rótulos do fim da linha chegam em enter', (tester) async {
    await show(
      tester,
      CntChartFrame(
        labels: const ['Jan', 'Fev', 'Mar'],
        format: (v) => v.toStringAsFixed(0),
        series: [
          CntSeries('Carteira', Colors.teal, (i) => 10.0 + i),
          CntSeries('CDI', Colors.amber, (i) => 40.0 + i),
        ],
      ),
    );
    // Os rótulos ocupam os últimos 40% da entrada.
    await tester.pump(motion.deliberate * .8);
    final label = find.descendant(
      of: find.descendant(
        of: find.byType(CntChartFrame),
        matching: find.byType(FadeTransition),
      ),
      matching: find.text('42'),
    );
    expect(fadeOver(tester, label.first), at(.5));
  });

  testWidgets('O ponto de hoje da Linha aparece em enter', (tester) async {
    final reading = ValueNotifier<int?>(null);
    addTearDown(reading.dispose);
    await show(
      tester,
      CntJourneyChart(
        data: [
          for (final (i, value) in [10.0, 20.0, 30.0].indexed)
            WealthPoint(
              label: 'm$i',
              wealth: value,
              date: DateTime.utc(2025, 11 + i),
            ),
        ],
        pins: const [],
        selected: null,
        onSelected: (_) {},
        reading: reading,
        label: 'Patrimônio',
        describe: (i) => 'mês $i',
      ),
    );
    await tester.pump(motion.deliberate ~/ 2);
    final dot = find.byWidgetPredicate(
      (widget) => '${widget.runtimeType}' == '_TodayDot',
    );
    expect(fadeOver(tester, dot), at(.5));
  });
}
