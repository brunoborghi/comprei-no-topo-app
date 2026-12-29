import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_smooth_path.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_mini_bars.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_month_dots.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_entrance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_timeline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_story_stage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    bool still = true,
    bool masked = false,
  }) async {
    final privacy = await testPrivacy();
    await privacy.setMasked(masked);
    addTearDown(privacy.close);
    await tester.pumpWidget(cntApp(child, privacy: privacy, still: still));
  }

  test('cada grupo tem cor e glifo próprios', () {
    for (final c in [CntColors.dark, CntColors.light]) {
      expect(CntJourneyGroup.values.map((g) => g.color(c)).toSet(), {
        c.primary,
        c.textPrimary,
        c.positive,
      });
    }
    // Perto do canto de cima, só o triângulo e o losango têm vértice no meio.
    bool at(CntJourneyGroup g, double x, double y) =>
        g.glyph(12).contains(Offset(x, y));
    expect(CntJourneyGroup.values.map((g) => at(g, 10, 10)), [
      true,
      false,
      false,
    ]);
    expect(CntJourneyGroup.values.map((g) => at(g, 10.5, 6)), [
      false,
      false,
      true,
    ]);
  });

  test('a curva passa por todos os pontos', () {
    const points = [Offset(0, 10), Offset(10, 0), Offset(20, 5)];
    final bounds = smoothPath(points).getBounds();
    expect(bounds.left, 0);
    expect(bounds.right, 20);
    expect(smoothPath(const []).computeMetrics(), isEmpty);
    expect(smoothPath(const [Offset.zero]).getBounds(), Rect.zero);
  });

  testWidgets('o apoio do alfinete fica no meio da borda de baixo', (
    tester,
  ) async {
    await show(
      tester,
      const CntJourneyPin(CntJourneyGroup.tops, stem: CntJourneyPin.stemLong),
    );
    expect(
      tester.getSize(find.byType(CntJourneyPin)),
      const Size(
        CntSize.avatarSm,
        CntSize.avatarSm + CntJourneyPin.stemLong + CntSize.dot / 2,
      ),
    );
  });

  testWidgets('mais de um marco mostra a contagem', (tester) async {
    await show(tester, const CntJourneyPin(CntJourneyGroup.marks, count: 3));
    expect(find.text('3'), findsOneWidget);
    await show(tester, const CntJourneyPin(CntJourneyGroup.marks));
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('pontos e barras leem o rótulo dado', (tester) async {
    await show(
      tester,
      const Column(
        children: [
          CntMonthDots(months: {1, 2}, label: 'Aporte em janeiro e fevereiro'),
          CntMiniBars(values: [1, null, 0, 4], label: 'Abril foi o maior'),
        ],
      ),
    );
    expect(
      find.bySemanticsLabel('Aporte em janeiro e fevereiro'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Abril foi o maior'), findsOneWidget);
    // As iniciais não são lidas à parte.
    expect(find.bySemanticsLabel('J'), findsNothing);
  });

  testWidgets('doze meses até novembro: o último é o destaque', (tester) async {
    await show(
      tester,
      Column(
        children: [
          CntMiniBars(
            values: [for (var i = 12; i > 0; i--) i.toDouble()],
            endsAt: 11,
            label: 'Barras',
          ),
          const CntMonthDots(months: {1}, endsAt: 11, label: 'Pontos'),
        ],
      ),
    );
    for (final chart in [CntMiniBars, CntMonthDots]) {
      final months = tester.widgetList<MonthInitial>(
        find.descendant(
          of: find.byType(chart),
          matching: find.byType(MonthInitial),
        ),
      );
      expect(
        [for (final it in months) it.month],
        [
          12, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, //
        ],
      );
      expect(
        [
          for (final it in months)
            if (it.strong) it.month,
        ],
        [11],
      );
    }
  });

  group('entrada', () {
    late List<double> seen;
    Widget probe() => CntEntrance(
      builder: (_, progress) => AnimatedBuilder(
        animation: progress,
        builder: (_, _) {
          seen.add(progress.value);
          return const SizedBox(height: 10);
        },
      ),
    );

    testWidgets('anima uma vez e não repete ao reconstruir', (tester) async {
      seen = [];
      await show(tester, probe(), still: false);
      expect(seen, [0]);
      await tester.pumpAndSettle();
      expect(seen.last, 1);
      seen.clear();
      await show(tester, probe(), still: false);
      await tester.pumpAndSettle();
      expect(seen, everyElement(1));
    });

    testWidgets('com movimento reduzido já começa no fim', (tester) async {
      seen = [];
      await show(tester, probe());
      expect(seen, [1]);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('fora de vista, espera', (tester) async {
      seen = [];
      await show(
        tester,
        TickerMode(enabled: false, child: probe()),
        still: false,
      );
      await tester.pump(CntMotion.regular.story);
      expect(seen, everyElement(0));
      await show(
        tester,
        TickerMode(enabled: true, child: probe()),
        still: false,
      );
      await tester.pumpAndSettle();
      expect(seen.last, 1);
    });

    testWidgets('rolar para longe e voltar não repete', (tester) async {
      seen = [];
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: ListView.builder(
            controller: scroll,
            itemCount: 50,
            itemBuilder: (_, i) =>
                i == 0 ? probe() : const SizedBox(height: 400),
          ),
        ),
      );
      await tester.pumpAndSettle();
      seen.clear();
      scroll.jumpTo(9000);
      await tester.pumpAndSettle();
      scroll.jumpTo(0);
      await tester.pumpAndSettle();
      expect(seen, everyElement(1));
    });
  });

  testWidgets('a linha do tempo só monta o que está perto da tela', (
    tester,
  ) async {
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    await tester.pumpWidget(
      cntApp(
        SizedBox(
          height: 600,
          child: CustomScrollView(
            slivers: [
              CntJourneyTimeline([
                (
                  year: 2026,
                  title: null,
                  entries: [
                    for (var i = 0; i < 300; i++)
                      CntJourneyEntry(
                        group: CntJourneyGroup.marks,
                        title: 'Marco $i',
                        date: '01 jan',
                      ),
                  ],
                ),
              ]),
            ],
          ),
        ),
        privacy: privacy,
        still: true,
      ),
    );
    expect(find.text('2026'), findsOneWidget);
    expect(find.text('Marco 0'), findsOneWidget);
    expect(
      find.byType(CntJourneyHead, skipOffstage: false).evaluate().length,
      lessThan(30),
    );
  });

  testWidgets('o ano de um só marco não encosta no divisor seguinte', (
    tester,
  ) async {
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    CntJourneyEntry entry(String title) => CntJourneyEntry(
      group: CntJourneyGroup.marks,
      title: title,
      date: '01 jan',
    );
    await tester.pumpWidget(
      cntApp(
        SizedBox(
          height: 700,
          child: CustomScrollView(
            slivers: [
              CntJourneyTimeline([
                (year: 2026, title: null, entries: [entry('A'), entry('B')]),
                (year: 2025, title: null, entries: [entry('C')]),
                (year: 2023, title: null, entries: [entry('D')]),
              ]),
            ],
          ),
        ),
        privacy: privacy,
        still: true,
      ),
    );
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(
      tester.getTopLeft(find.byType(CntDivider).last).dy -
          tester.getBottomLeft(find.text('2025')).dy,
      greaterThanOrEqualTo(CntSpace.x8),
    );
    // Com mais marcos, o ano não afasta o primeiro do segundo.
    expect(top('B') - top('A'), lessThan(top('D') - top('C')));
  });

  testWidgets('o palco dá a volta e lê a frase inteira', (tester) async {
    final semantics = tester.ensureSemantics();
    var index = 0;
    late StateSetter update;
    CntStorySlide slide(String value) => CntStorySlide(
      label: 'Rótulo',
      value: value,
      note: 'Nota',
      spoken: 'Frase de $value',
    );
    await show(
      tester,
      StatefulBuilder(
        builder: (_, set) {
          update = set;
          return CntStoryStage(
            slides: [slide('a'), slide('b'), slide('c')],
            index: index,
            watermark: '2026',
            onChanged: (next) => update(() => index = next),
          );
        },
      ),
    );
    final height = tester.getSize(find.byType(CntStoryStage)).height;
    expect(find.bySemanticsLabel('Frase de a'), findsOneWidget);
    expect(find.bySemanticsLabel('Frase de b'), findsNothing);
    await tester.tap(find.byTooltip('Anterior'));
    await tester.pump();
    expect(index, 2);
    expect(find.text('3 de 3'), findsOneWidget);
    await tester.tap(find.byTooltip('Próximo'));
    await tester.pump();
    expect(index, 0);
    expect(tester.getSize(find.byType(CntStoryStage)).height, height);
    expect(tester.hasRunningAnimations, isFalse);
    semantics.dispose();
  });
}
