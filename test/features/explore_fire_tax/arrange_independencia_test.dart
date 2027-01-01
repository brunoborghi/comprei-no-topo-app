import 'package:comprei_no_topo_app/core/navigation/cnt_journey_signals.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/explore_fire_tax_surfaces.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/independencia.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/arrange_page.dart';
import '../../support/cume_widths.dart';

/// Com o que a Travessia informa, para os caminhos aparecerem como no app.
Widget _story([String state = 'Pronto']) => CntPathOpener(
  onOpen: (_) {},
  child: CntJourneySignals(
    missingToNextStepPct: 12,
    child: Builder(
      builder: independenciaScreens.single.states
          .firstWhere((s) => s.name == state)
          .builder,
    ),
  ),
);

const _moved = ['magic-number', 'outcome', 'paths', 'simulation'];

void main() {
  testWidgets('no padrão, as distâncias são as de antes dos blocos', (
    tester,
  ) async {
    final page = ArrangedPage(tester);
    for (final width in [390.0, 1440.0]) {
      await page.show(_story(), width: width);
      Rect of(Type type) => tester.getRect(find.byType(type).first);
      final paths = of(CntPathList);
      expect(paths.top - of(CntStatStrip).bottom, CntSpace.x6);
      expect(
        tester.getRect(find.text('Parâmetros')).top - paths.bottom,
        greaterThanOrEqualTo(CntSpace.x8),
      );
      expect(
        page.tops([for (final spec in fireSurface.specs) spec.id]),
        hasLength(4),
      );
    }
  });

  testWidgets('dois blocos na primeira linha começam na mesma altura', (
    tester,
  ) async {
    final page = ArrangedPage(
      tester,
      mine: {
        fireSurface.id: arrangement(
          fireSurface,
          order: const ['outcome', 'magic-number', 'paths', 'simulation'],
          spans: const {'outcome': CntSpan.half, 'magic-number': CntSpan.half},
        ),
      },
    );
    await page.show(_story(), width: 1920);
    final lines = [
      for (final id in ['outcome', 'magic-number'])
        tester
            .getTopLeft(
              find
                  .descendant(
                    of: find.byKey(ValueKey(id)),
                    matching: find.byType(CntDivider),
                  )
                  .first,
            )
            .dy,
    ];
    expect(lines.first, lines.last);
    expect(page.top('outcome'), page.top('magic-number'));
  });

  testWidgets('a ordem guardada vale, e os indicadores ficam no alto', (
    tester,
  ) async {
    final page = ArrangedPage(
      tester,
      mine: {fireSurface.id: arrangement(fireSurface, order: _moved)},
    );
    for (final width in [390.0, 1440.0]) {
      await page.show(_story(), width: width);
      final tops = page.tops(_moved);
      expect(tops, [...tops]..sort(), reason: '$width');
      expect(
        tester.getBottomLeft(find.byType(CntMetric).first).dy,
        lessThan(tops.first),
        reason: '$width',
      );
      expect(tester.takeException(), isNull, reason: '$width');
    }
  });

  testWidgets('mover a projeção mantém o prazo escolhido e o gráfico', (
    tester,
  ) async {
    final page = ArrangedPage(tester);
    await page.show(_story());
    await page.tap(find.text('20 anos'));
    final chart = tester.state(find.byType(CntChartFrame));
    await page.start();
    await page.menu('Parâmetros e projeção', 'Mover para baixo');
    await page.conclude();
    expect(
      page.top(FireBlock.outcome),
      lessThan(page.top(FireBlock.simulation)),
    );
    expect(
      tester
          .widget<CntSegmentedTabs<int>>(find.byType(CntSegmentedTabs<int>))
          .selected,
      20,
    );
    expect(tester.state(find.byType(CntChartFrame)), same(chart));
    expect(page.saved(fireSurface)!.order.take(2), ['paths', 'outcome']);
  });

  testWidgets('os indicadores mudam de ordem e não se ocultam', (tester) async {
    List<String> labels() => [
      for (final metric in tester.widgetList<CntMetric>(find.byType(CntMetric)))
        metric.label,
    ];
    final page = ArrangedPage(tester);
    await page.show(_story());
    final before = labels().take(3).toList();
    await page.start();
    await page.tap(find.byTooltip('Opções de Renda passiva estimada'));
    expect(find.text('Ocultar'), findsNothing);
    await page.tap(find.text('Mover para o início'));
    await page.conclude();
    expect(labels().take(3), [before[2], before[0], before[1]]);
    expect(page.saved(fireKpis)!.order.first, FireKpi.income);
    expect(page.saved(fireSurface), isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('todos ocultos mantém a resposta e oferece restaurar', (
    tester,
  ) async {
    final page = ArrangedPage(
      tester,
      mine: {
        fireSurface.id: arrangement(fireSurface, hidden: {..._moved}),
      },
    );
    await page.show(_story());
    expect(find.text('Todos os blocos estão ocultos'), findsOneWidget);
    expect(find.byType(CntMetric), findsNWidgets(3));
    await page.tap(find.text('Restaurar padrão'));
    expect(find.byKey(const ValueKey(FireBlock.simulation)), findsOneWidget);
  });

  testWidgets('dois blocos em meia largura dividem a linha', (tester) async {
    final page = ArrangedPage(
      tester,
      mine: {
        fireSurface.id: arrangement(
          fireSurface,
          order: const ['outcome', 'magic-number', 'paths', 'simulation'],
          spans: const {'outcome': CntSpan.half, 'magic-number': CntSpan.half},
        ),
      },
    );
    await page.show(_story(), width: 1920);
    final a = tester.getRect(find.byKey(const ValueKey(FireBlock.outcome)));
    final b = tester.getRect(find.byKey(const ValueKey(FireBlock.magicNumber)));
    expect(a.top, b.top);
    expect(a.right, lessThan(b.left));
    expect(tester.takeException(), isNull);
  });

  testWidgets('na falha da carteira, não há o que organizar nem estouro', (
    tester,
  ) async {
    final page = ArrangedPage(
      tester,
      mine: {
        fireSurface.id: arrangement(fireSurface, hidden: const {'outcome'}),
      },
    );
    await page.show(_story('Falha'), height: 1000);
    expect(find.text('Não foi possível carregar a carteira'), findsOneWidget);
    expect(find.textContaining('bloco oculto'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final (label, order, spans) in const [
    (
      'meia',
      ['simulation', 'outcome', 'paths', 'magic-number'],
      {
        'simulation': CntSpan.half,
        'outcome': CntSpan.half,
        'paths': CntSpan.half,
        'magic-number': CntSpan.half,
      },
    ),
    (
      'um e dois terços',
      ['paths', 'simulation', 'outcome', 'magic-number'],
      {
        'paths': CntSpan.third,
        'simulation': CntSpan.twoThirds,
        'outcome': CntSpan.twoThirds,
        'magic-number': CntSpan.third,
      },
    ),
  ]) {
    testWidgets('$label cabe nas seis larguras', (tester) async {
      final page = ArrangedPage(
        tester,
        mine: {
          fireSurface.id: arrangement(fireSurface, order: order, spans: spans),
        },
      );
      for (final (width, scale) in [
        for (final width in cumeWidths) (width, 1.0),
        (1440.0, 1.5),
        (1920.0, 1.5),
        (2560.0, 2.0),
      ]) {
        for (final (dark, masked) in [(true, false), (false, true)]) {
          await page.show(
            _story(),
            width: width,
            scale: scale,
            dark: dark,
            masked: masked,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: '$width, texto $scale',
          );
        }
      }
    });
  }

  testWidgets('o modo Organizar cabe nas seis larguras', (tester) async {
    final page = ArrangedPage(tester);
    for (final width in cumeWidths) {
      await page.show(_story(), width: width, height: 1000);
      await page.start();
      expect(find.byType(CntArrangeBar), findsOneWidget, reason: '$width');
      expect(tester.takeException(), isNull, reason: '$width');
      page.hub.state.host!.cancel();
      await page.settle();
    }
  });
}
