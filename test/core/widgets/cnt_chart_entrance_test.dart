import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_allocation_donut_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_drift_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_entrance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_treemap.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_waterfall.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

/// O gráfico com um dado [a], a largura e o quanto do desenho já se abriu.
typedef _Case = ({
  Widget Function(double a) chart,
  double width,
  double Function(WidgetTester tester) opened,
});

Widget _drift(double a) => CntDriftChart(
  items: [
    CntDriftItem(label: 'FIIs', current: 30 + a, target: 25),
    const CntDriftItem(label: 'Ações BR', current: 38, target: 45),
    const CntDriftItem(label: 'Cripto', current: 8, target: 5),
  ],
);

Widget _waterfall(double a) => CntWaterfall(
  title: 'Composição do patrimônio',
  steps: [
    CntWaterfallStep('Investido', 1000 + a),
    const CntWaterfallStep('Valorização', 250),
    const CntWaterfallStep('Resgates', -50),
    const CntWaterfallStep.total('Patrimônio'),
  ],
);

Widget _treemap(double a) => CntTreemap(
  items: [
    CntTreemapItem(label: 'PETR4', assetClass: 'Ações BR', value: 900 + a),
    const CntTreemapItem(label: 'HGLG11', assetClass: 'FIIs', value: 600),
    const CntTreemapItem(label: 'BTC', assetClass: 'Cripto', value: 300),
  ],
);

Widget _donut(double a) => CntAllocationDonutChart(
  totalBrl: 100,
  slices: [
    AllocationSlice(
      label: 'Ações BR',
      valueBrl: 60 + a,
      percentage: 60,
      color: Colors.teal,
    ),
    const AllocationSlice(
      label: 'FIIs',
      valueBrl: 40,
      percentage: 40,
      color: Colors.amber,
    ),
  ],
);

Widget _frame(double a) => CntChartFrame(
  labels: const ['Jan', 'Fev', 'Mar'],
  format: (v) => v.toStringAsFixed(0),
  series: [CntSeries('Preço', Colors.teal, (i) => a + i)],
);

/// Área aberta pelo recorte de cada desenho. Infinita sem recorte.
double _open(WidgetTester tester, Finder paints, Symbol method) {
  var sum = 0.0;
  for (final paint in tester.widgetList<CustomPaint>(paints)) {
    final canvas = TestRecordingCanvas();
    paint.painter!.paint(canvas, tester.getSize(find.byWidget(paint)));
    final clips = canvas.invocations
        .map((call) => call.invocation)
        .where((call) => call.memberName == method);
    if (clips.isEmpty) return double.infinity;
    final Rect box = switch (clips.first.positionalArguments.first) {
      final Path path => path.getBounds(),
      final shape => shape as Rect,
    };
    sum += box.width * box.height;
  }
  return sum;
}

/// Largura revelada do mapa. Infinita quando ele está inteiro ou sem recorte.
double _revealed(WidgetTester tester) {
  final clip = find.byWidgetPredicate(
    (w) => w is ClipRect && w.clipper is RevealClipper,
  );
  if (clip.evaluate().isEmpty) return double.infinity;
  final size = tester.getSize(clip);
  final width = tester.widget<ClipRect>(clip).clipper!.getClip(size).width;
  return width < size.width ? width : double.infinity;
}

Finder _painters(Type chart, String painter) => find.descendant(
  of: find.byType(chart),
  matching: find.byWidgetPredicate(
    (w) => w is CustomPaint && '${w.painter.runtimeType}' == painter,
  ),
);

final _cases = <String, _Case>{
  'CntDriftChart': (
    chart: _drift,
    width: 600,
    opened: (tester) =>
        _open(tester, _painters(CntDriftChart, '_DriftPainter'), #clipRect),
  ),
  'CntWaterfall': (
    chart: _waterfall,
    width: 600,
    opened: (tester) =>
        _open(tester, _painters(CntWaterfall, '_GrowingPainter'), #clipPath),
  ),
  'CntWaterfall em lista': (
    chart: _waterfall,
    width: 320,
    opened: (tester) =>
        _open(tester, _painters(CntWaterfall, '_GrowingPainter'), #clipPath),
  ),
  'CntTreemap': (chart: _treemap, width: 600, opened: _revealed),
};

/// Parte da rosca já aberta: o recorte, no círculo. Infinita quando está
/// inteira.
double _swept(WidgetTester tester) {
  final clip = find
      .descendant(
        of: find.byType(CntAllocationDonutChart),
        matching: find.byType(ClipPath),
      )
      .first;
  final size = tester.getSize(clip);
  final path = tester.widget<ClipPath>(clip).clipper!.getClip(size);
  const turns = 360;
  final center = size.center(Offset.zero);
  final inside = [
    for (var i = 0; i < turns; i++)
      if (path.contains(
        center + Offset.fromDirection((i + .5) * math.pi / 180, 10),
      ))
        i,
  ].length;
  return inside == turns ? double.infinity : inside / turns;
}

void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  Future<void> show(
    WidgetTester tester,
    Widget chart, {
    double width = 600,
    bool still = false,
  }) => tester.pumpWidget(
    cntApp(chart, privacy: privacy, width: width, still: still),
  );

  for (final MapEntry(key: name, value: (:chart, :width, :opened))
      in _cases.entries) {
    testWidgets('$name entra uma vez, em deliberate', (tester) async {
      final total = CntMotion.regular.deliberate;
      await show(tester, chart(0), width: width);
      await tester.pump();
      final start = opened(tester);
      await tester.pump(total * .25);
      final middle = opened(tester);
      await tester.pump(total * .5);
      final late = opened(tester);
      expect(start < middle && middle < late, isTrue);
      expect(late, isNot(double.infinity));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(total * .25);
      expect(opened(tester), double.infinity);
      await tester.pump(const Duration(milliseconds: 1));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('$name não refaz a entrada com dado novo nem com a tabela', (
      tester,
    ) async {
      await show(tester, chart(0), width: width);
      await tester.pumpAndSettle();
      await show(tester, chart(5), width: width);
      expect(opened(tester), double.infinity);
      expect(tester.hasRunningAnimations, isFalse);
      for (final tip in ['Ver dados do gráfico', 'Voltar ao gráfico']) {
        await tester.ensureVisible(find.byTooltip(tip));
        await tester.tap(find.byTooltip(tip));
        await tester.pump();
      }
      expect(opened(tester), double.infinity);
      await tester.pumpAndSettle();
    });

    testWidgets('$name nasce pronto com movimento reduzido', (tester) async {
      await show(tester, chart(0), width: width, still: true);
      expect(opened(tester), double.infinity);
      expect(tester.hasRunningAnimations, isFalse);
    });
  }

  testWidgets('a rosca abre uma vez, em deliberate, com a curva enter', (
    tester,
  ) async {
    final total = CntMotion.regular.deliberate;
    await show(tester, _donut(0));
    await tester.pump();
    expect(_swept(tester), 0);
    await tester.pump(total ~/ 2);
    expect(
      _swept(tester),
      moreOrLessEquals(CntMotion.enter.transform(.5), epsilon: .01),
    );
    await tester.pump(total ~/ 2);
    expect(_swept(tester), double.infinity);
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
    await show(tester, _donut(5));
    await tester.pump();
    expect(_swept(tester), double.infinity);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a rosca nasce pronta com movimento reduzido', (tester) async {
    await show(tester, _donut(0), still: true);
    expect(_swept(tester), double.infinity);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('os números do desvio estão na tela desde o primeiro quadro', (
    tester,
  ) async {
    await show(tester, _drift(0));
    expect(find.text('+5,0 p.p.'), findsOneWidget);
    final at = tester.getTopLeft(find.text('+5,0 p.p.'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('+5,0 p.p.')), at);
  });

  testWidgets('a leitura e a legenda do mapa não esperam a entrada', (
    tester,
  ) async {
    await show(tester, _treemap(0));
    final clip = find.byWidgetPredicate(
      (w) => w is ClipRect && w.clipper is RevealClipper,
    );
    expect(clip, findsOneWidget);
    for (final text in ['Maior posição · PETR4', 'Variação']) {
      expect(find.text(text), findsOneWidget);
      expect(
        find.descendant(of: clip, matching: find.text(text)),
        findsNothing,
      );
    }
    await tester.pumpAndSettle();
  });

  for (final (name, type, chart) in [
    ('CntChartFrame', CntChartFrame, _frame),
    ('CntDriftChart', CntDriftChart, _drift),
    ('CntWaterfall', CntWaterfall, _waterfall),
    ('CntTreemap', CntTreemap, _treemap),
    ('CntAllocationDonutChart', CntAllocationDonutChart, _donut),
  ]) {
    testWidgets('$name não refaz a entrada ao sair da lista e voltar', (
      tester,
    ) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await show(
        tester,
        SizedBox(
          height: 500,
          child: ListView.builder(
            controller: scroll,
            itemCount: 20,
            itemBuilder: (_, i) =>
                i == 0 ? chart(0) : const SizedBox(height: 500),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final entry = find.byType(type);
      expect(entry, findsOneWidget);
      scroll.jumpTo(5000);
      await tester.pumpAndSettle();
      expect(entry, findsNothing);
      scroll.jumpTo(0);
      await tester.pump();
      await tester.pump();
      expect(entry, findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  }
}
