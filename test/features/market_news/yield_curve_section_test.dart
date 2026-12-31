import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama_curva.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';

const CumeCase _wide = (width: 1440, scale: 1, dark: true, masked: false);

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  for (final at in [
    ...cumeCases,
    for (final width in [375.0, 1024.0])
      for (final dark in [true, false])
        (width: width, scale: 1.0, dark: dark, masked: false),
  ]) {
    testWidgets('a curva cabe em $at', (tester) async {
      for (final kind in CurveKind.values) {
        await showCume(
          tester,
          CurvePreview(kind, key: ValueKey(kind)),
          at,
          height: 2000,
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull, reason: kind.name);
        expect(find.byType(CntYieldCurveChart), findsOneWidget);
        expect(
          cumeProblems(tester, at).where((p) => p.startsWith('prosa')),
          isEmpty,
        );
      }
    });
  }

  Future<CntChartFrame> show(WidgetTester tester, CurveKind kind) async {
    await showCume(tester, CurvePreview(kind), _wide, height: 1400);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    return tester.widget<CntChartFrame>(find.byType(CntChartFrame));
  }

  List<double?> values(CntChartFrame chart, int series) => [
    for (var i = 0; i < chart.labels.length; i++) chart.series[series].at(i),
  ];

  testWidgets('com juro real: três linhas, o prazo no eixo e a data', (
    tester,
  ) async {
    final chart = await show(tester, CurveKind.full);
    expect(chart.labels.first, '1M · DI1F27');
    expect(chart.labels[3], '13M · DI1F28');
    for (final series in [0, 1, 2]) {
      expect(values(chart, series), everyElement(isNotNull));
    }
    expect(find.text('B3 · Contratos de DI · Ref. 29/12/2026'), findsOneWidget);
    expect(find.textContaining('se interrompe'), findsNothing);
    expect(find.textContaining('valores de referência'), findsOneWidget);
    expect(find.text('Curva de juros indisponível'), findsNothing);
  });

  testWidgets('prazo sem juro real: a prefixada passa, e as outras não', (
    tester,
  ) async {
    final chart = await show(tester, CurveKind.partial);
    expect(values(chart, 0), everyElement(isNotNull));
    for (final series in [1, 2]) {
      expect(values(chart, series)[0], isNull);
      expect(values(chart, series)[6], isNull);
      expect(values(chart, series)[7], isNotNull);
      expect(values(chart, series), isNot(contains(0)));
    }
    expect(find.textContaining('em 5 prazos'), findsOneWidget);
  });

  testWidgets('só prefixada: o aviso explica o que falta', (tester) async {
    final chart = await show(tester, CurveKind.nominal);
    expect(values(chart, 0), everyElement(isNotNull));
    expect(values(chart, 1), everyElement(isNull));
    expect(
      find.text('Sem juro real e inflação implícita nesta referência.'),
      findsOneWidget,
    );
  });

  testWidgets('última curva lida: a data vem como desatualizada', (
    tester,
  ) async {
    await show(tester, CurveKind.retained);
    expect(find.text('Desatualizado desde 29/12/2026'), findsOneWidget);
    expect(find.text('B3 · Contratos de DI'), findsOneWidget);
  });

  testWidgets('a leitura chega ao leitor de tela', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, CurveKind.partial);
    final labels = <String>[];
    void visit(SemanticsNode node) {
      labels.add(node.label);
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(tester.getSemantics(find.byType(CntYieldCurveChart)));
    expect(labels.join(' '), contains('Curva de juros'));
    handle.dispose();
  });
}
