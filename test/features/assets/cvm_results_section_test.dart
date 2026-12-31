import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_payout_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_small_multiples.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_resultados.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<void> show(
    WidgetTester tester, {
    ResultsAnswer answer = ResultsAnswer.company,
    StatementPeriod period = StatementPeriod.annual,
    double width = 1440,
    double scale = 1,
    bool dark = true,
  }) async {
    tester.view
      ..physicalSize = Size(width, 3200)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: dark ? CntTheme.dark() : CntTheme.light(),
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: app!,
        ),
        home: Scaffold(
          body: ResultsPreview(
            key: UniqueKey(),
            answer: answer,
            period: period,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  }

  final chart = find.byWidgetPredicate(
    (w) =>
        w is CntChartFrame && w.title == 'Receita e lucro líquido por período',
  );
  List<String> labels(WidgetTester tester) =>
      tester.widget<CntChartFrame>(chart).labels;

  testWidgets('anual: gráfico, quadros, tabela, data e payout', (tester) async {
    await show(tester);
    expect(find.text('Resultados'), findsOneWidget);
    expect(find.textContaining('demonstrativos anuais · BRAPI'), findsOne);
    expect(labels(tester), [for (var y = 2016; y <= 2025; y++) '$y']);
    // O valor em destaque é arredondado, sem centavos que a fonte não garante.
    expect(find.text('R\$ 76 bilhões'), findsOneWidget);
    expect(find.byType(CntSmallMultiples), findsOneWidget);
    expect(find.text('Referência: dez/2025'), findsOneWidget);
    expect(find.text('Margem EBITDA'), findsWidgets);
    expect(find.text('27,3%'), findsOneWidget);
    // R$ 1,30 de provento sobre R$ 2,90 de lucro.
    final payout = tester.widget<CntPayoutBar>(find.byType(CntPayoutBar));
    expect(payout.dividendsPerShare, closeTo(1.3, 1e-9));
    expect(payout.earningsPerShare, closeTo(2.9, 1e-9));
    // Sem documentos na resposta, sem a seção.
    expect(find.text('Documentos'), findsNothing);
  });

  testWidgets('trimestral troca o gráfico e as três tabelas', (tester) async {
    await show(tester);
    await tester.tap(find.text('Trimestral'));
    await tester.pumpAndSettle();
    expect(labels(tester), hasLength(12));
    expect((labels(tester).first, labels(tester).last), ('4T23', '3T26'));
    expect(find.textContaining('demonstrativos trimestrais'), findsOneWidget);
    expect(find.text('Referência: set/2026 · 12 meses'), findsOneWidget);
    expect(find.byType(CntSmallMultiples), findsNothing);
    expect(find.byType(CntPayoutBar), findsNothing);
    for (final (tab, line) in [
      ('DRE', 'Receita'),
      ('Balanço', 'Ativo total'),
      ('Caixa', 'Operacional'),
    ]) {
      await tester.tap(find.text(tab).first);
      await tester.pumpAndSettle();
      for (final quarter in ['3T26', '2T26', '4T23']) {
        expect(
          find.bySemanticsLabel(RegExp('^$line, $quarter: ')),
          findsOneWidget,
          reason: '$tab $quarter',
        );
      }
    }
    await tester.tap(find.text('Anual'));
    await tester.pumpAndSettle();
    expect(labels(tester).last, '2025');
  });

  testWidgets('a ajuda da coluna diz quando o período foi entregue', (
    tester,
  ) async {
    for (final width in [375.0, 1440.0]) {
      await show(tester, width: width);
      final heading = find.descendant(
        of: find.byWidgetPredicate(
          (w) => '${w.runtimeType}' == '_PeriodHeading',
        ),
        matching: find.text('2025'),
      );
      await tester.ensureVisible(heading);
      await tester.tap(heading);
      await tester.pumpAndSettle();
      expect(find.text('Entregue em'), findsOneWidget, reason: '$width');
      expect(find.text('14/02/2026'), findsOneWidget);
      expect(find.text('31/12/2025'), findsOneWidget);
    }
  });

  testWidgets('banco: travessão, com o motivo na ajuda', (tester) async {
    await show(tester, answer: ResultsAnswer.bank);
    expect(find.text('ROIC'), findsOneWidget);
    expect(find.text('14,2%'), findsNothing);
    expect(find.text('0,00x'), findsNothing);
    await tester.ensureVisible(find.text('ROIC'));
    await tester.tap(find.text('ROIC'));
    await tester.pumpAndSettle();
    expect(find.text('Não se aplica a bancos e seguradoras'), findsOneWidget);
    expect(find.textContaining('financial_institution'), findsNothing);
  });

  testWidgets('lucro por ação retido: payout em travessão', (tester) async {
    await show(tester, answer: ResultsAnswer.withheld);
    final bar = find.byType(CntPayoutBar);
    expect(find.descendant(of: bar, matching: find.text('—')), findsOneWidget);
    expect(
      tester.widget<CntPayoutBar>(bar).origin?.reason,
      'Indicador em revisão',
    );
  });

  testWidgets('sem moeda: nenhuma tabela, e os percentuais ficam', (
    tester,
  ) async {
    await show(tester, answer: ResultsAnswer.foreign);
    expect(find.text('Sem valores em reais'), findsOneWidget);
    expect(chart, findsNothing);
    expect(find.text('DRE'), findsNothing);
    expect(find.text('19,4%'), findsOneWidget);
  });

  testWidgets('vazio não desenha tabela, e o outro período fica a um toque', (
    tester,
  ) async {
    await show(tester, answer: ResultsAnswer.empty);
    expect(find.text('Sem histórico de resultados de CNTA3'), findsOneWidget);
    expect(find.text('DRE'), findsNothing);
    expect(find.text('Qualidade'), findsNothing);
    await tester.tap(find.text('Trimestral'));
    await tester.pumpAndSettle();
    expect(find.text('Sem resultados trimestrais de CNTA3'), findsOneWidget);
  });

  testWidgets('falha oferece nova tentativa e não se passa por vazio', (
    tester,
  ) async {
    await show(tester, answer: ResultsAnswer.failed);
    expect(find.textContaining('os demonstrativos'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsOneWidget);
    expect(find.textContaining('Sem histórico'), findsNothing);
  });

  testWidgets('carregando guarda o lugar do gráfico e da tabela', (
    tester,
  ) async {
    await show(tester, answer: ResultsAnswer.loading);
    expect(find.byType(CntAreaSkeleton), findsWidgets);
    expect(find.text('DRE'), findsOneWidget);
    expect(find.text('—'), findsNothing);
  });

  testWidgets('o gráfico não anima e fala a receita e o lucro', (tester) async {
    await show(tester);
    expect(MediaQuery.disableAnimationsOf(tester.element(chart)), isTrue);
    expect(
      find.ancestor(of: chart, matching: find.byType(RepaintBoundary)),
      findsWidgets,
    );
    expect(
      find.bySemanticsLabel(
        RegExp('Em 2025, receita de .*bilhões e lucro líquido de .*bilhões'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('cabe nas três larguras, nos dois temas e com texto a 200%', (
    tester,
  ) async {
    for (final width in [375.0, 1024.0, 1440.0]) {
      for (final dark in [true, false]) {
        for (final period in StatementPeriod.values) {
          await show(tester, width: width, dark: dark, period: period);
        }
      }
      await show(tester, width: width, scale: 2);
      await show(tester, width: width, scale: 2, answer: ResultsAnswer.bank);
    }
  });
}
