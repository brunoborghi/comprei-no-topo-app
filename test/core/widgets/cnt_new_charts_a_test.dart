import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_allocation_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_items.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_drift_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_meter.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_month_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_range_bar.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

const _parts = [
  CntAllocationPart(label: 'FIIs', value: 300, target: 25),
  CntAllocationPart(label: 'Ações BR', value: 600, target: 70),
  CntAllocationPart(label: 'Cripto', value: 100, target: 5),
];
const _drift = [
  CntDriftItem(label: 'FIIs', current: 26, target: 25, suggestion: 0),
  CntDriftItem(label: 'Ações BR', current: 38, target: 45, suggestion: 1850),
  CntDriftItem(label: 'Cripto', current: 8, target: 5, suggestion: null),
];
const _bands = <CntMeterBand>[
  (label: 'Concentrada', end: 40),
  (label: 'Equilibrada', end: 70),
  (label: 'Diversificada', end: 100),
];
const _range = CntRangeBar(
  value: 88,
  min: 50,
  max: 100,
  maxName: 'máximo de 52 semanas',
  marks: [CntRangeMark('Preço médio', 60, private: true)],
);

void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    double width = 600,
    double scale = 1,
  }) => tester.pumpWidget(
    cntApp(child, privacy: privacy, width: width, scale: scale, still: true),
  );

  SemanticsData reading(WidgetTester tester) =>
      tester.getSemantics(_semantics).getSemanticsData();
  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
  }

  final charts = <String, Widget Function(bool loading)>{
    'CntAllocationBar': (v) =>
        CntAllocationBar.withTarget(parts: _parts, loading: v),
    'CntDriftChart': (v) =>
        CntDriftChart.withSuggestion(items: _drift, loading: v),
    'CntMeter': (v) => CntMeter(55, label: 'Nota', bands: _bands, loading: v),
    'CntMeter.linear': (v) =>
        CntMeter.linear(55, label: 'Nota', bands: _bands, loading: v),
    'CntRangeBar': (v) => CntRangeBar(value: 88, min: 50, max: 100, loading: v),
    'CntMonthStrip': (v) =>
        CntMonthStrip(paid: const {3}, expected: const {9}, loading: v),
  };

  for (final MapEntry(key: name, value: build) in charts.entries) {
    testWidgets('$name: teclado, leitor de tela, tabela e carga', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await show(tester, build(false));
      final first = reading(tester);
      expect(first.label, isNotEmpty);
      expect(first.value, isNotEmpty);

      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.home);
      final home = reading(tester).value;
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(reading(tester).value, isNot(home));
      await press(tester, LogicalKeyboardKey.end);
      final end = reading(tester);
      expect(end.value, isNot(home));
      expect(end.hasAction(SemanticsAction.increase), isFalse);
      expect(end.hasAction(SemanticsAction.decrease), isTrue);
      await press(tester, LogicalKeyboardKey.escape);
      expect(reading(tester).value, first.value);

      await tester.tap(find.byTooltip('Ver dados do gráfico'));
      await tester.pump();
      expect(find.byType(CntChartItems), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byTooltip('Voltar ao gráfico'));
      await tester.tap(find.byTooltip('Voltar ao gráfico'));
      await tester.pump();
      expect(find.byType(CntChartItems), findsOneWidget);

      await show(tester, build(true));
      expect(find.byType(CntAreaSkeleton), findsOneWidget);
      expect(find.byType(CntChartItems), findsNothing);
      await tester.pump(CntMotion.skeletonDelay + CntMotion.skeletonHold);
      semantics.dispose();
    });

    testWidgets('$name cabe em 280 px com texto a 200%', (tester) async {
      await show(tester, build(false), width: 280, scale: 2);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byTooltip('Ver dados do gráfico'));
      await tester.tap(find.byTooltip('Ver dados do gráfico'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Alocação segue a ordem das classes e mascara só o dinheiro', (
    tester,
  ) async {
    await show(tester, const CntAllocationBar(parts: _parts));
    double top(String label) => tester.getTopLeft(find.text(label)).dy;
    expect(top('Ações BR'), lessThan(top('FIIs')));
    expect(top('FIIs'), lessThan(top('Cripto')));
    expect(find.text('60,0%'), findsOneWidget);
    expect(find.textContaining('600,00'), findsOneWidget);
    await privacy.setMasked(true);
    await tester.pump();
    expect(find.text('60,0%'), findsOneWidget);
    expect(find.textContaining('600,00'), findsNothing);
    expect(find.textContaining('•••••'), findsNWidgets(3));
  });

  testWidgets('Alocação em linha: sem dinheiro, e sem peso quando oculto', (
    tester,
  ) async {
    await show(tester, const CntAllocationBar(parts: _parts, compact: true));
    expect(find.text('60,0%', findRichText: true), findsOneWidget);
    expect(find.textContaining('600,00'), findsNothing);
    await privacy.setMasked(true);
    await tester.pump();
    expect(find.textContaining('%', findRichText: true), findsNothing);
    expect(find.text('Ações BR'), findsOneWidget);
    expect(reading(tester).label, isNot(contains('60')));
    expect(reading(tester).value, isNot(contains('60')));
  });

  testWidgets('Alocação escolhe pela barra, pela lista e pelo Enter', (
    tester,
  ) async {
    String? chosen;
    await show(
      tester,
      StatefulBuilder(
        builder: (context, update) => CntAllocationBar(
          parts: _parts,
          selected: chosen,
          onSelected: (next) => update(() => chosen = next),
        ),
      ),
    );
    final bar = tester.getRect(find.byType(CntChartItems));
    await tester.tapAt(bar.centerLeft + const Offset(20, 0));
    await tester.pump();
    expect(chosen, 'Ações BR');
    // Com o cursor em cima, o item já está destacado e ainda pode ser escolhido.
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Cripto')));
    await tester.pump();
    await tester.tap(find.text('Cripto'));
    await tester.pump();
    expect(chosen, 'Cripto');
    await tester.tap(find.text('Cripto'));
    await tester.pump();
    expect(chosen, isNull);
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    Focus.of(
      tester.element(
        find
            .descendant(
              of: find.byType(CntChartItems),
              matching: find.byType(CntFocusRing),
            )
            .first,
      ),
    ).requestFocus();
    await tester.pump();
    await press(tester, LogicalKeyboardKey.end);
    await press(tester, LogicalKeyboardKey.enter);
    expect(chosen, 'Cripto');
  });

  testWidgets('Desvio: do maior para o menor, com margem e aporte oculto', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const CntDriftChart.withSuggestion(items: _drift),
      width: 700,
    );
    double top(String label) => tester.getTopLeft(find.text(label)).dy;
    expect(top('Ações BR'), lessThan(top('Cripto')));
    expect(top('Cripto'), lessThan(top('FIIs')));
    expect(find.text('Na meta'), findsOneWidget);
    expect(find.text('−7,0 p.p.'), findsOneWidget);
    expect(find.text('38% de 45%'), findsOneWidget);
    // Abaixo da meta fica à esquerda do eixo, e acima, à direita.
    expect(
      tester.getCenter(find.text('−7,0 p.p.')).dx,
      lessThan(tester.getCenter(find.text('+3,0 p.p.')).dx),
    );
    expect(
      reading(tester).label,
      'Distância da meta por classe. Ações BR é a mais distante, 7,0 p.p. '
      'abaixo. Mais 1 classe fora da margem.',
    );
    await privacy.setMasked(true);
    await tester.pump();
    expect(reading(tester).value, contains('valor oculto'));
    expect(find.text('38% de 45%'), findsOneWidget);
    expect(find.textContaining('1.850'), findsNothing);

    await show(tester, const CntDriftChart(items: _drift, limit: 1));
    expect(find.text('FIIs'), findsNothing);
    await show(tester, const CntDriftChart(items: []));
    expect(find.text('Sem metas para comparar'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Medidor: valor, faixa, sem dado e privado', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, const CntMeter(70, label: 'Nota', bands: _bands));
    expect(find.text('70'), findsOneWidget);
    expect(
      reading(tester).label,
      'Nota: 70, Diversificada. Escala de 0 a 100.',
    );
    await show(tester, const CntMeter(null, label: 'Nota', bands: _bands));
    expect(find.text('Sem dado'), findsOneWidget);
    await privacy.setMasked(true);
    await show(tester, const CntMeter(70, label: 'Nota', bands: _bands));
    expect(find.text('70'), findsOneWidget);
    await show(
      tester,
      const CntMeter(70, label: 'Nota', bands: _bands, private: true),
    );
    expect(find.text('70'), findsNothing);
    expect(find.text('•••••'), findsOneWidget);
    expect(reading(tester).label, startsWith('Nota: valor oculto.'));
    semantics.dispose();
  });

  testWidgets('Faixa: a frase, a marca e o preço médio oculto', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, _range);
    expect(
      reading(tester).label.replaceAll('\u00A0', ' '),
      'Preço atual: R\$ 88,00, a 12% do máximo de 52 semanas. '
      'Preço médio: R\$ 60,00.',
    );
    // O rótulo fica centrado sob a marca, em 20% da largura.
    Finder label() => find
        .ancestor(of: find.text('Preço médio'), matching: find.byType(Wrap))
        .first;
    expect(tester.getCenter(label()).dx, closeTo(120, 1));
    await privacy.setMasked(true);
    await tester.pump();
    final hidden = reading(tester).label;
    expect(hidden, contains('Preço médio: valor oculto'));
    expect(hidden, contains('88,00'));
    expect(tester.getTopLeft(label()).dx, 0);
    await tester.tap(find.byTooltip('Ver dados do gráfico'));
    await tester.pump();
    // Nem a diferença para o preço público, que diria o valor.
    expect(find.textContaining('31,8'), findsNothing);

    await show(
      tester,
      const CntRangeBar(
        value: 88,
        min: 50,
        max: 100,
        maxName: 'topo',
        private: true,
        inline: true,
      ),
    );
    expect(find.byType(CntChartItems), findsNothing);
    expect(
      find.bySemanticsLabel('Preço atual: valor oculto, a 12% do topo.'),
      findsOneWidget,
    );
    await show(tester, const CntRangeBar(value: 88, min: null, max: 100));
    expect(find.text('Sem dado'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Meses: a frase no leitor de tela e o mês sob o cursor', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(tester, const CntMonthStrip(paid: {3, 6}, inline: true));
    expect(find.bySemanticsLabel('Paga em março e junho'), findsOneWidget);
    expect(find.byType(CntChartItems), findsNothing);
    await show(tester, const CntMonthStrip(paid: {3}, expected: {12}));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    final box = tester.getRect(find.byType(CntChartItems));
    await mouse.moveTo(box.bottomRight - const Offset(8, 8));
    await tester.pump();
    expect(find.text('Dezembro: previsto'), findsOneWidget);
    expect(tester.getRect(find.byType(CntChartItems)), box);
    semantics.dispose();
  });
}

/// O nó que o leitor de tela lê no gráfico.
final _semantics = find
    .descendant(
      of: find.byType(CntChartItems),
      matching: find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.label != null,
      ),
    )
    .first;
