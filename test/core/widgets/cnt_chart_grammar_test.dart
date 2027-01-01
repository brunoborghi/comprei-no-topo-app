import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

const _values = [10.0, 14.0, 8.0, 20.0, 26.0, 40.0];
const _labels = ['Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun'];

CntChartFrame _frame({
  int points = 6,
  CntPlotKind kind = CntPlotKind.line,
  bool masked = false,
  bool loading = false,
  double? height,
  int? partialFrom,
  ValueChanged<int>? onBarTap,
  String Function(int)? barTapLabel,
  CntReadingChange change = CntReadingChange.none,
  bool twoSeries = true,
}) => CntChartFrame(
  title: 'Evolução do patrimônio',
  labels: _labels.take(points).toList(),
  height: height,
  kind: kind,
  masked: masked,
  loading: loading,
  partialFrom: partialFrom,
  onBarTap: onBarTap,
  barTapLabel: barTapLabel,
  change: change,
  axisPrefix: 'R\$ ',
  format: CntFormat.brl,
  series: [
    CntSeries('Patrimônio', Colors.teal, (i) => _values[i] * 1000),
    if (twoSeries)
      CntSeries(
        'Investido',
        Colors.grey,
        (i) => 9000 + i * 1000,
        dash: CntChartTheme.investedDash,
      ),
  ],
);

void main() {
  final plot = find.byKey(const ValueKey('cnt-plot'));
  final tooltip = find.byKey(const ValueKey('cnt-chart-tooltip'));

  Future<void> show(
    WidgetTester tester,
    Widget chart, {
    double width = 600,
    double scale = 1,
    bool still = true,
    ThemeData? theme,
  }) async => tester.pumpWidget(
    cntApp(
      chart,
      privacy: await testPrivacy(),
      width: width,
      scale: scale,
      still: still,
      theme: theme,
    ),
  );

  Offset at(WidgetTester tester, int i, {int count = 6, bool bars = false}) {
    final area = tester.getRect(find.byType(bars ? BarChart : LineChart));
    return Offset(
      area.left +
          area.width * (bars ? (i + .5) / count : (i / (count - 1))) +
          (i == 0 ? 1 : -1),
      area.center.dy,
    );
  }

  group('tema', () {
    test('o rótulo na cor da série alcança 4,5:1 em todos os temas', () {
      for (final colors in [
        CntColors.dark,
        CntColors.light,
        CntColors.dark.copyWith(highContrast: true),
      ]) {
        final theme = CntChartTheme.fromColors(colors);
        for (final color in [
          colors.primary,
          ...colors.assetClass.values,
          ...colors.benchmark.values,
        ]) {
          final a = theme.labelInk(color).computeLuminance() + .05;
          final b = theme.surface.computeLuminance() + .05;
          expect(a > b ? a / b : b / a, greaterThanOrEqualTo(4.5));
        }
      }
    });

    test('brilho só no escuro', () {
      expect(CntChartTheme.fromColors(CntColors.dark).glow, CntOpacity.glow);
      expect(CntChartTheme.fromColors(CntColors.light).glow, 0);
    });

    test('cada classe tem um traço e cada índice, um tracejado próprio', () {
      expect(
        CntChartTheme.classPattern.keys.toSet(),
        CntColors.dark.assetClass.keys.toSet(),
      );
      final dashes = CntChartTheme.benchmarkDash.values.map((d) => '$d');
      expect(dashes.toSet(), hasLength(BenchmarkSeriesKey.values.length));
    });

    test('a altura segue a largura e cresce até 20% com o texto', () {
      expect(CntChartTheme.heightFor(360, 1), 210);
      expect(CntChartTheme.heightFor(420, 1), 260);
      expect(CntChartTheme.heightFor(720, 1), 320);
      expect(CntChartTheme.heightFor(720, 2), 384);
      expect(CntChartTheme.heightFor(720, 3), 384);
    });
  });

  group('marcas', () {
    test('rótulos próximos se afastam sem trocar de ordem nem sair', () {
      final placed = spreadLabels([100, 98, 20, 99], gap: 14, min: 0, max: 100);
      final sorted = [...placed]..sort();
      for (var i = 1; i < sorted.length; i++) {
        expect(sorted[i] - sorted[i - 1], greaterThanOrEqualTo(14));
      }
      expect(placed[2], 20);
      expect(sorted.last, lessThanOrEqualTo(100));
      expect(placed[1] < placed[3] && placed[3] < placed[0], isTrue);
      expect(spreadLabels([10, 80], gap: 14, min: 0, max: 100), [10, 80]);
      expect(spreadLabels([], gap: 14, min: 0, max: 100), isEmpty);
    });

    test('o tracejado cobre o comprimento e para nele', () {
      expect(dashSpans(14, null), [(0.0, 14.0)]);
      expect(dashSpans(14, [6, 3]), [(0.0, 6.0), (9.0, 14.0)]);
    });

    testWidgets('a hachura pinta a cor e deixa o fundo aparecer', (
      tester,
    ) async {
      const box = Rect.fromLTWH(10, 10, 40, 60);
      await tester.pumpWidget(
        Center(
          child: RepaintBoundary(
            child: CustomPaint(size: const Size(80, 80), painter: _Hatch(box)),
          ),
        ),
      );
      expect(
        find.byType(CustomPaint).first,
        paints
          ..rrect(
            rrect: RRect.fromRectAndRadius(box, const Radius.circular(4)),
            color: Colors.teal.withValues(alpha: CntChartTheme.hatchFill),
          )
          ..clipRRect()
          ..line(strokeWidth: 1),
      );
    });
  });

  group('leitura e eixos', () {
    testWidgets('o valor usa CntAmount e a variação, CntDelta', (tester) async {
      await show(tester, _frame(change: CntReadingChange.neutral));
      expect(find.byType(CntAmount), findsOneWidget);
      expect(find.text('R\$\u200940.000,00'), findsOneWidget);
      expect(find.byType(CntDelta), findsOneWidget);
      expect(find.textContaining('desde Jan'), findsOneWidget);
    });

    testWidgets('marcas em texto corrente, sem vírgula à toa', (tester) async {
      await show(tester, _frame());
      expect(find.text('R\$\u200920 mil'), findsOneWidget);
      expect(find.text('Jan'), findsOneWidget);
      expect(
        find.descendant(of: plot, matching: find.text('Jun')),
        findsOneWidget,
      );
    });

    testWidgets('nome no fim da linha no largo, só o valor no médio', (
      tester,
    ) async {
      await show(tester, _frame(), width: 760);
      expect(find.textContaining('Investido R\$'), findsOneWidget);
      await show(tester, _frame());
      expect(find.textContaining('Investido R\$'), findsNothing);
      expect(find.text('Investido'), findsOneWidget);
      await show(tester, _frame(), width: 360);
      expect(find.text('Investido'), findsOneWidget);
      expect(tester.getSize(plot).height, 210);
    });

    testWidgets('oculto não mostra número no eixo nem dinheiro', (
      tester,
    ) async {
      for (final width in [360.0, 600.0, 760.0]) {
        await show(
          tester,
          _frame(masked: true, change: CntReadingChange.neutral),
          width: width,
        );
        expect(find.textContaining(RegExp(r'\d+ mil')), findsNothing);
        expect(find.textContaining('000,00'), findsNothing);
        expect(find.textContaining('•••••'), findsWidgets);
      }
    });

    testWidgets('oculto não troca a variação em dinheiro por percentual', (
      tester,
    ) async {
      // Com aportes no meio, o percentual do saldo pareceria rentabilidade.
      await show(tester, _frame(change: CntReadingChange.neutral));
      expect(find.textContaining('desde Jan'), findsOneWidget);
      await show(
        tester,
        _frame(masked: true, change: CntReadingChange.neutral),
      );
      expect(find.byType(CntDelta), findsNothing);
      expect(find.textContaining('desde Jan'), findsNothing);
      expect(find.textContaining('%'), findsNothing);
    });

    testWidgets('texto a 200% em 320 px não estoura', (tester) async {
      for (final kind in CntPlotKind.values) {
        await show(
          tester,
          _frame(kind: kind, change: CntReadingChange.gain, partialFrom: 4),
          width: 320,
          scale: 2,
        );
        expect(tester.takeException(), isNull);
        await tester.tap(find.byTooltip('Ver dados do gráfico'));
        await tester.pumpAndSettle();
        expect(find.text('Período'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  group('interação', () {
    testWidgets('Shift e arrastar mede o trecho e Escape solta', (
      tester,
    ) async {
      await show(tester, _frame(twoSeries: false));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      final drag = await tester.startGesture(at(tester, 1));
      await drag.moveBy(const Offset(12, 0));
      await drag.moveTo(at(tester, 3));
      await drag.up();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(find.text('Fev – Abr'), findsOneWidget);
      expect(find.byType(CntDelta), findsOneWidget);
      expect(find.textContaining('+R\$\u20096.000,00'), findsOneWidget);

      await tester.tapAt(at(tester, 2));
      await tester.pump();
      expect(find.text('Fev – Abr'), findsNothing);
      expect(find.text('R\$\u20098.000,00'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.text('R\$\u200940.000,00'), findsOneWidget);
    });

    testWidgets('dois dedos medem o trecho entre eles', (tester) async {
      await show(tester, _frame(twoSeries: false));
      final a = await tester.startGesture(at(tester, 0), pointer: 7);
      final b = await tester.startGesture(at(tester, 5), pointer: 8);
      await b.moveTo(at(tester, 4));
      await tester.pump();
      expect(find.text('Jan – Mai'), findsOneWidget);
      await a.up();
      await b.up();
      await tester.pump();
      expect(find.text('Jan – Mai'), findsOneWidget);
    });

    testWidgets('tocar fora solta o ponto fixado', (tester) async {
      await show(tester, _frame(twoSeries: false));
      await tester.tapAt(at(tester, 1));
      await tester.pump();
      expect(find.text('R\$\u200914.000,00'), findsOneWidget);
      await tester.tapAt(const Offset(700, 560));
      await tester.pump();
      expect(find.text('R\$\u200940.000,00'), findsOneWidget);
    });

    testWidgets('tooltip em ordem de valor, com a diferença no fim', (
      tester,
    ) async {
      await show(tester, _frame());
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      addTearDown(mouse.removePointer);
      await mouse.moveTo(at(tester, 2));
      await tester.pump();
      double top(String text) => tester
          .getTopLeft(find.descendant(of: tooltip, matching: find.text(text)))
          .dy;
      expect(top('Investido'), lessThan(top('Patrimônio')));
      expect(top('Diferença'), greaterThan(top('Patrimônio')));
      final x = at(tester, 2).dx;
      final box = tester.getRect(tooltip);
      expect(x < box.left || x > box.right, isTrue);
    });

    testWidgets('a faixa inteira da barra é o alvo e o tooltip diz a ação', (
      tester,
    ) async {
      int? tapped;
      await show(
        tester,
        _frame(
          kind: CntPlotKind.stacked,
          onBarTap: (i) => tapped = i,
          barTapLabel: (i) => 'Abrir extrato de ${_labels[i]}',
        ),
      );
      final area = tester.getRect(find.byType(BarChart));
      await tester.tapAt(area.topLeft + Offset(area.width / 6 * 2 + 2, 2));
      expect(tapped, 2);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      addTearDown(mouse.removePointer);
      await mouse.moveTo(at(tester, 3, bars: true));
      await tester.pump();
      expect(find.text('Abrir extrato de Abr'), findsOneWidget);
      expect(
        find.descendant(of: tooltip, matching: find.text('Total')),
        findsOneWidget,
      );
    });
  });

  group('estados', () {
    testWidgets('carregando desenha a forma e não inventa dado', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await show(tester, _frame(loading: true));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(LineChart), findsNothing);
      expect(find.textContaining('R\$'), findsNothing);
      expect(
        find.bySemanticsLabel(RegExp('Carregando Evolução do patrimônio')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('vazio ocupa a mesma altura', (tester) async {
      await show(tester, _frame(points: 0));
      expect(find.byType(CntEmptyState), findsOneWidget);
      expect(
        tester.getSize(find.byType(CntChartFrame)).height,
        CntChartTheme.heightMedium,
      );
    });

    testWidgets('um ponto explica quando a linha aparece', (tester) async {
      await show(tester, _frame(points: 1));
      expect(
        find.text('O gráfico aparece a partir do segundo mês'),
        findsOneWidget,
      );
      await show(tester, _frame(points: 1, kind: CntPlotKind.columns));
      expect(
        find.text('O gráfico aparece a partir do segundo mês'),
        findsNothing,
      );
    });

    testWidgets('o trecho parcial é tracejado e a leitura avisa', (
      tester,
    ) async {
      await show(tester, _frame(partialFrom: 4));
      expect(find.widgetWithText(CntBadge, 'Parcial'), findsOneWidget);
      final bars = tester
          .widget<LineChart>(find.byType(LineChart))
          .data
          .lineBarsData;
      expect(bars.first.dashArray, isNull);
      expect(bars.first.spots.last.x, 3);
      expect(bars.last.dashArray, isNotNull);
      expect((bars.last.spots.first.x, bars.last.spots.last.x), (3, 5));
      await tester.tapAt(at(tester, 1));
      await tester.pump();
      expect(find.widgetWithText(CntBadge, 'Parcial'), findsNothing);
    });
  });

  group('movimento', () {
    Path clip(WidgetTester tester) => tester
        .widgetList<ClipPath>(
          find.descendant(of: plot, matching: find.byType(ClipPath)),
        )
        .first
        .clipper!
        .getClip(tester.getSize(plot));

    testWidgets('a linha se revela uma vez da esquerda para a direita', (
      tester,
    ) async {
      await show(tester, _frame(), still: false);
      await tester.pump();
      final start = clip(tester).getBounds().right;
      await tester.pump(const Duration(milliseconds: 120));
      final middle = clip(tester).getBounds().right;
      await tester.pumpAndSettle();
      final end = clip(tester).getBounds().right;
      expect(start < middle && middle < end, isTrue);
      await show(tester, _frame(height: 240), still: false);
      expect(clip(tester).getBounds().right, end);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('as barras crescem em sequência', (tester) async {
      await show(tester, _frame(kind: CntPlotKind.columns), still: false);
      await tester.pump(const Duration(milliseconds: 100));
      final area = tester.getRect(find.byType(BarChart));
      final origin = tester.getTopLeft(plot);
      bool shows(int i, double up) => clip(tester).contains(
        Offset(
          area.left - origin.dx + area.width * (i + .5) / 6,
          area.bottom - origin.dy - area.height * up,
        ),
      );
      var up = 0.0;
      while (up < 1 && shows(5, up)) {
        up += .01;
      }
      expect(up, lessThan(1));
      expect(shows(0, up), isTrue);
      await tester.pumpAndSettle();
      expect(shows(5, .99), isTrue);
    });

    testWidgets('com movimento reduzido, o desenho já nasce pronto', (
      tester,
    ) async {
      await show(tester, _frame());
      expect(tester.hasRunningAnimations, isFalse);
      expect(
        clip(tester).getBounds().right,
        greaterThan(tester.getSize(plot).width),
      );
    });
  });

  testWidgets('mil pontos são reduzidos à largura e a leitura não muda', (
    tester,
  ) async {
    await show(
      tester,
      CntChartFrame(
        labels: [for (var i = 0; i < 1000; i++) 'Dia $i'],
        format: (v) => v.toStringAsFixed(0),
        series: [CntSeries('Preço', Colors.teal, (i) => i % 97 + .0)],
      ),
    );
    final data = tester.widget<LineChart>(find.byType(LineChart)).data;
    expect(data.lineBarsData.single.spots.length, lessThanOrEqualTo(600));
    expect(data.maxX, 999);
    await tester.tap(find.byTooltip('Ponto anterior'));
    await tester.pump();
    expect(find.text('Dia 998'), findsOneWidget);
    expect(find.text('${998 % 97}'), findsOneWidget);
  });

  testWidgets('o leitor de tela recebe o resumo e o ponto atual', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(tester, _frame());
    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp('^Evolução do patrimônio de janeiro')),
    );
    expect(node.label, contains('maior valor do período'));
    expect(node.value, startsWith('Jun, Patrimônio'));
    await show(tester, _frame(masked: true));
    final hidden = tester.getSemantics(
      find.bySemanticsLabel(RegExp('^Evolução do patrimônio de janeiro')),
    );
    expect(hidden.label, endsWith('Valores ocultos.'));
    expect(hidden.value, isNot(contains('000')));
    semantics.dispose();
  });
}

class _Hatch extends CustomPainter {
  const _Hatch(this.box);
  final Rect box;
  @override
  void paint(Canvas canvas, Size size) => paintHatch(
    canvas,
    RRect.fromRectAndRadius(box, const Radius.circular(4)),
    Colors.teal,
  );
  @override
  bool shouldRepaint(_Hatch old) => false;
}
