import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_correlation_matrix.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_heat_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_treemap.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_waterfall.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

CntCorrelationMatrix _matrix({
  CntCorrelationLayout layout = CntCorrelationLayout.grid,
  bool loading = false,
  int classes = 3,
}) => CntCorrelationMatrix(
  labels: const ['Ações BR', 'FIIs', 'Cripto'].take(classes).toList(),
  matrix: const [
    [1, .72, -.4],
    [.72, 1, null],
    [-.4, null, 1],
  ],
  layout: layout,
  loading: loading,
);

CntHeatGrid _grid({
  bool masked = false,
  bool loading = false,
  bool perRow = false,
  int rows = 2,
  int? current,
  void Function(int, int)? onOpen,
}) => CntHeatGrid(
  title: 'Proventos por ativo',
  columns: const [
    'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', //
    'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez',
  ],
  rows: [
    CntHeatRow(
      label: 'HGLG11',
      values: [
        const CntHeatValue(1234),
        const CntHeatValue(10, expected: 5),
        const CntHeatValue.expected(777),
        for (var i = 3; i < 12; i++) null,
      ],
    ),
    const CntHeatRow(label: 'ITSA4', values: [CntHeatValue(0)]),
  ].take(rows).toList(),
  masked: masked,
  loading: loading,
  perRow: perRow,
  currentColumn: current,
  onOpen: onOpen,
);

CntWaterfall _steps({
  bool masked = false,
  bool loading = false,
  bool empty = false,
}) => CntWaterfall(
  title: 'Composição do patrimônio',
  masked: masked,
  loading: loading,
  steps: [
    if (!empty) ...const [
      CntWaterfallStep('Investido', 1000),
      CntWaterfallStep('Valorização', 250),
      CntWaterfallStep('Resgates', -50),
      CntWaterfallStep.total('Patrimônio'),
    ],
  ],
);

CntTreemap _map({
  bool masked = false,
  bool loading = false,
  double petr = 6000,
  ValueChanged<CntTreemapItem>? onOpen,
}) => CntTreemap(
  masked: masked,
  loading: loading,
  onOpen: onOpen,
  items: [
    CntTreemapItem(
      label: 'PETR4',
      assetClass: 'Ações BR',
      value: petr,
      change: 1.4,
    ),
    const CntTreemapItem(
      label: 'ITSA4',
      assetClass: 'Ações BR',
      value: 3000,
      change: -2,
    ),
    const CntTreemapItem(label: 'OIBR3', assetClass: 'Ações BR', value: 1),
    const CntTreemapItem(label: 'MGLU3', assetClass: 'Ações BR', value: 1),
    const CntTreemapItem(label: 'HGLG11', assetClass: 'FIIs', value: 1000),
  ],
);

void main() {
  final cells = find.byKey(const ValueKey('chart-cells'));
  final tooltip = find.byKey(const ValueKey('cnt-chart-tooltip'));

  Future<void> show(
    WidgetTester tester,
    Widget chart, {
    double width = 720,
    double scale = 1,
    Size screen = const Size(1200, 800),
    bool readings = false,
  }) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      cntApp(
        chart,
        privacy: await testPrivacy(),
        width: width,
        scale: scale,
        still: true,
        readings: readings,
        screen: screen,
      ),
    );
  }

  SemanticsNode node(WidgetTester tester) => tester.getSemantics(
    find.byWidgetPredicate(
      (w) =>
          w is Semantics &&
          w.properties.hint == 'Use as setas para consultar cada valor',
    ),
  );

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
  }

  test('texto sobre todas as células com 4,5:1 nos quatro temas', () {
    for (final theme in [
      CntTheme.dark(),
      CntTheme.light(),
      CntTheme.dark(highContrast: true),
      CntTheme.light(highContrast: true),
    ]) {
      final c = theme.extension<CntColors>()!;
      final chart = theme.extension<CntChartTheme>()!;
      for (final fill in [
        ...c.sequential,
        ...c.diverging,
        ...c.gainLoss,
        for (final color in c.assetClass.values)
          CntTreemap.classFill(chart, color).fill,
      ]) {
        final a = chart.inkOn(fill).computeLuminance() + .05;
        final b = fill.computeLuminance() + .05;
        expect(
          a > b ? a / b : b / a,
          greaterThanOrEqualTo(4.5),
          reason: '$fill',
        );
      }
    }
  });

  testWidgets('carregando e vazio nos quatro', (tester) async {
    for (final chart in [
      _matrix(loading: true),
      _grid(loading: true),
      _steps(loading: true),
      _map(loading: true),
    ]) {
      await show(tester, chart);
      expect(find.byType(CntShapedSkeleton), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
    }
    for (final chart in [
      _matrix(classes: 1),
      _grid(rows: 0),
      _steps(empty: true),
      const CntTreemap(items: []),
    ]) {
      await show(tester, chart);
      expect(find.byType(CntEmptyState), findsOneWidget);
    }
  });

  testWidgets('a tabela troca o desenho e volta', (tester) async {
    for (final (chart, text) in [
      (_matrix(), 'FIIs e Ações BR'),
      (_grid(), 'HGLG11'),
      (_steps(), 'Valorização'),
      (_map(), 'OIBR3'),
    ]) {
      await show(tester, chart);
      expect(cells, findsOneWidget);
      await tester.tap(find.byTooltip('Ver dados do gráfico'));
      await tester.pump();
      expect(cells, findsNothing);
      expect(find.text(text, findRichText: true), findsWidgets);
      await tester.tap(find.byTooltip('Voltar ao gráfico'));
      await tester.pump();
      expect(cells, findsOneWidget);
    }
  });

  group('correlação', () {
    testWidgets('em repouso lê o par mais próximo e segue as setas', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(tester, _matrix(), readings: true);
      const top = 'FIIs e Ações BR andam juntos na maior parte do tempo (0,72)';
      expect(find.text(top), findsWidgets);
      expect(node(tester).label, contains('3 pares. Maior correlação: $top'));

      // Cripto e Ações BR fica embaixo de FIIs e Ações BR.
      await tester.tapAt(tester.getTopLeft(cells) + const Offset(20, 20));
      await key(tester, LogicalKeyboardKey.arrowDown);
      const below = 'Cripto e Ações BR andam em sentidos opostos (−0,40)';
      expect(find.text(below), findsOneWidget);
      expect(node(tester).value, below);

      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(find.textContaining('meses em comum'), findsWidgets);
      await key(tester, LogicalKeyboardKey.escape);
      expect(find.text(below), findsNothing);
      handle.dispose();
    });

    testWidgets('sem a leitura ligada, a frase só aparece no foco', (
      tester,
    ) async {
      const near =
          'FIIs e Ações BR andam juntos na maior parte do tempo (0,72)';
      const far = 'Cripto e Ações BR andam em sentidos opostos (−0,40)';
      for (final layout in CntCorrelationLayout.values) {
        await show(tester, _matrix(layout: layout));
        expect(find.textContaining('andam'), findsNothing);
        final still = tester.getRect(cells);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(still.topLeft + const Offset(20, 10));
        await tester.pump();
        expect(find.text(near), findsOneWidget);
        // O desenho não foge do ponteiro.
        expect(tester.getRect(cells), still);
        await mouse.removePointer();
        await tester.pump();
        expect(find.text(near), findsNothing);

        await tester.tapAt(still.topLeft + const Offset(20, 10));
        await key(tester, LogicalKeyboardKey.arrowDown);
        expect(find.text(far), findsOneWidget);
        expect(tester.getRect(cells), still);
        await key(tester, LogicalKeyboardKey.escape);
        expect(find.textContaining('andam'), findsNothing);
      }
    });

    testWidgets('a lista vai da maior para a menor, sem dado no fim', (
      tester,
    ) async {
      await show(tester, _matrix(layout: CntCorrelationLayout.list));
      final box = tester.getRect(cells);
      await tester.tapAt(box.topLeft + const Offset(20, 10));
      await tester.pump();
      expect(find.textContaining('(0,72)'), findsWidgets);
      await tester.tapAt(box.bottomLeft + const Offset(20, -10));
      await tester.pump();
      expect(
        find.text('Ainda não há meses em comum para comparar Cripto e FIIs'),
        findsWidgets,
      );
    });
  });

  group('mapa de calor', () {
    testWidgets('leitura, previsto e total só do realizado', (tester) async {
      final handle = tester.ensureSemantics();
      (int, int)? opened;
      await show(tester, _grid(onOpen: (r, c) => opened = (r, c)));
      expect(node(tester).label, contains('HGLG11 em Jan, R\$\u00A01.234,00'));
      expect(node(tester).label, contains('Total de R\$\u00A01.244,00'));
      expect(find.text('* Ainda há a receber'), findsOneWidget);

      await tester.tapAt(tester.getTopLeft(cells) + const Offset(20, 50));
      await tester.pump();
      expect(opened, (0, 0));
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('A receber R\$\u00A05,00'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('HGLG11 · Mar'), findsOneWidget);
      expect(node(tester).value, 'HGLG11, Mar, a receber R\$\u00A0777,00');
      await key(tester, LogicalKeyboardKey.enter);
      expect(opened, (0, 2));
      handle.dispose();
    });

    testWidgets('no celular abre no mês atual e o teclado rola', (
      tester,
    ) async {
      await show(
        tester,
        _grid(current: 9),
        width: 358,
        screen: const Size(390, 844),
      );
      final scroll = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(CntHeatGrid),
          matching: find.byType(Scrollable),
        ),
      );
      expect(scroll.position.pixels, greaterThan(0));
      final box = tester.getRect(find.byType(CntHeatGrid));
      await tester.tapAt(
        Offset(box.right - 60, tester.getTopLeft(cells).dy + 60),
      );
      await key(tester, LogicalKeyboardKey.home);
      expect(scroll.position.pixels, 0);
    });

    testWidgets('com valores ocultos, nenhum valor na tela nem na leitura', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(tester, _grid(masked: true));
      expect(node(tester).label, endsWith('Valores ocultos.'));
      expect(node(tester).value, 'HGLG11, Jan, valor oculto');
      expect(find.textContaining('Menor'), findsNothing);
      await tester.tap(find.byTooltip('Ver dados do gráfico'));
      await tester.pump();
      expect(find.textContaining('1.234', findRichText: true), findsNothing);
      expect(find.text('•••••', findRichText: true), findsWidgets);
      handle.dispose();
    });
  });

  group('cascata', () {
    testWidgets('o total fecha com as parcelas e a leitura traz o acumulado', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(tester, _steps());
      expect(node(tester).label, contains('Resgates subtrai R\$\u00A050,00.'));
      expect(node(tester).label, contains('Patrimônio: R\$\u00A01.200,00.'));
      final box = tester.getRect(cells);
      await tester.tapAt(box.centerLeft + const Offset(20, 0));
      await key(tester, LogicalKeyboardKey.arrowRight);
      expect(find.textContaining('Valorização · acumulado'), findsOneWidget);
      expect(
        node(tester).value,
        'Valorização, soma R\$\u00A0250,00, acumulado R\$\u00A01.250,00',
      );
      handle.dispose();
    });

    testWidgets('abaixo de 420 px as setas andam na vertical', (tester) async {
      await show(tester, _steps(), width: 358);
      await tester.tapAt(tester.getTopLeft(cells) + const Offset(20, 10));
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(find.textContaining('Valorização · acumulado'), findsOneWidget);
    });

    testWidgets('com valores ocultos, só os nomes', (tester) async {
      final handle = tester.ensureSemantics();
      await show(tester, _steps(masked: true));
      expect(node(tester).label, 'Composição do patrimônio. Valores ocultos.');
      expect(node(tester).value, 'Investido, valor oculto');
      expect(find.textContaining('acumulado'), findsNothing);
      handle.dispose();
    });
  });

  group('mapa de posições', () {
    testWidgets('ponteiro mostra o tooltip e o clique abre', (tester) async {
      CntTreemapItem? opened;
      await show(tester, _map(onOpen: (item) => opened = item));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      final at = tester.getTopLeft(cells) + const Offset(40, 60);
      await mouse.moveTo(at);
      await tester.pump();
      expect(tooltip, findsOneWidget);
      expect(
        find.descendant(of: tooltip, matching: find.text('R\$\u00A06.000,00')),
        findsOneWidget,
      );
      await tester.tapAt(at, kind: PointerDeviceKind.mouse);
      expect(opened?.label, 'PETR4');
    });

    testWidgets('no celular o toque abre a folha antes', (tester) async {
      CntTreemapItem? opened;
      await show(
        tester,
        _map(onOpen: (item) => opened = item),
        width: 358,
        screen: const Size(390, 844),
      );
      await tester.tapAt(tester.getTopLeft(cells) + const Offset(40, 60));
      await tester.pumpAndSettle();
      expect(opened, isNull);
      await tester.tap(find.text('Abrir Raio-X'));
      await tester.pumpAndSettle();
      expect(opened?.label, 'PETR4');
    });

    testWidgets('"Outros" abre a lista das pequenas', (tester) async {
      final handle = tester.ensureSemantics();
      await show(tester, _map());
      await tester.tapAt(tester.getTopLeft(cells) + const Offset(40, 60));
      for (var i = 0; i < 6; i++) {
        if (node(tester).value.startsWith('Outros')) break;
        tester.semantics.increase(
          find.semantics.byHint('Use as setas para consultar cada valor'),
        );
        await tester.pump();
      }
      expect(node(tester).value, contains('2 posições'));
      await key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Outros em Ações BR'), findsOneWidget);
      expect(find.text('OIBR3'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a escolha segue a posição quando os saldos mudam', (
      tester,
    ) async {
      await show(tester, _map());
      await tester.tapAt(tester.getTopLeft(cells) + const Offset(40, 60));
      await tester.pump();
      expect(find.text('PETR4 · Ações BR'), findsOneWidget);
      await show(tester, _map(petr: 2000));
      expect(find.text('PETR4 · Ações BR'), findsOneWidget);
    });

    testWidgets('com valores ocultos, fica o peso e some o saldo', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(tester, _map(masked: true));
      expect(find.text('60,0% da carteira'), findsOneWidget);
      expect(node(tester).value, contains('valor oculto'));
      expect(find.textContaining('6.000', findRichText: true), findsNothing);
      await tester.tap(find.text('Classe'));
      await tester.pump();
      expect(find.text('Ações BR'), findsOneWidget);
      handle.dispose();
    });
  });
}
