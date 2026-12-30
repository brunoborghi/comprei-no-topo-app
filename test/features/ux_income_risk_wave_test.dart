import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/statement_widgets.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _today = DateTime.utc(2026, 12, 27);

PortfolioTransactionEntity _tx(String date, TransactionType type, double v) =>
    PortfolioTransactionEntity(
      id: '$date$type',
      ownerId: 'u',
      date: date,
      group: type.isIncome
          ? TransactionGroup.renda
          : TransactionGroup.negociacao,
      type: type,
      ticker: 'ABC3',
      assetClass: AssetClass.acoesBr,
      totalBrl: v,
      feesBrl: 0,
      status: 'Confirmado',
      notes: '',
      createdAt: _today,
      updatedAt: _today,
    );

RiskMetricsSummary _risk({
  double beta = .69,
  double sharpe = .78,
  List<List<double?>> matrix = const [],
}) => RiskMetricsSummary(
  weightedVolatilityPct: 11.3,
  weightedBeta: beta,
  estimatedSharpe: sharpe,
  top3ConcentrationPct: 33.3,
  correlationClasses: const [
    AssetClass.acoesBr,
    AssetClass.fiis,
    AssetClass.etfs,
  ],
  correlationMatrix: matrix,
  cerradoAllocations: const [],
);

/// O valor da leitura do gráfico, que é um [CntAmount].
Finder _amount(double value) => find.byWidgetPredicate(
  (widget) => widget is CntAmount && widget.value == value,
);

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget body, {
    bool masked = false,
    double width = 390,
  }) async {
    tester.view.physicalSize = Size(width, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final privacy = PrivacyCubit(
      SharedDevicePreferences(await SharedPreferences.getInstance()),
    );
    addTearDown(privacy.close);
    if (masked != privacy.state) await privacy.toggle();
    await tester.pumpWidget(
      BlocProvider<PrivacyCubit>.value(
        value: privacy,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(body: SingleChildScrollView(child: body)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('O gráfico de proventos lidera com o total do ano', (
    tester,
  ) async {
    await pump(
      tester,
      CntStackedDividendsChart(
        isMasked: false,
        totalLabel: 'Total de 2026',
        data: [
          for (final v in [100.0, 250.0, 0.0])
            MonthlyDividendBarPoint(
              monthLabel: 'Mês $v',
              received: v,
              announced: 0,
              estimated: 0,
            ),
        ],
      ),
    );
    expect(find.text('Total de 2026'), findsOneWidget);
    expect(_amount(350), findsOneWidget);
    await tester.tap(find.byTooltip('Ponto anterior'));
    await tester.pumpAndSettle();
    expect(find.text('Total de 2026'), findsNothing);
    // Rótulo do eixo e título da leitura.
    expect(find.text('Mês 250.0'), findsNWidgets(2));
    expect(_amount(350), findsNothing);
    expect(_amount(250), findsOneWidget);
  });

  group('Extrato', () {
    final totals = StatementTotals.calculate([
      _tx('2027-02-10', TransactionType.dividendo, 30),
      _tx('2027-01-15', TransactionType.dividendo, 20),
      _tx('2026-12-10', TransactionType.dividendo, 7),
      _tx('2026-12-01', TransactionType.compra, 90),
    ], _today);

    test('separa previstos, do mais próximo ao mais distante', () {
      expect(totals.upcoming.map((t) => t.date), ['2027-01-15', '2027-02-10']);
      expect(totals.expected, 50);
      expect(totals.settled.map((t) => t.date), ['2026-12-10', '2026-12-01']);
      expect(totals.received, 7);
    });

    testWidgets('o resumo omite o que não teve movimento', (tester) async {
      await pump(
        tester,
        StatementSummary(summary: totals, payerOnly: false, loading: false),
      );
      expect(find.text('Aportes − retiradas'), findsNothing);
      expect(find.text('Vendas'), findsNothing);
      expect(find.text(AppFormatters.brl(0)), findsNothing);
      expect(find.text('Compras'), findsOneWidget);
      expect(find.text('Proventos recebidos'), findsOneWidget);
    });

    testWidgets('o que falta receber começa recolhido com contagem e soma', (
      tester,
    ) async {
      await pump(
        tester,
        StatementForecasts(summary: totals, filterKey: '', onOpen: (_) {}),
      );
      expect(find.text('2 pagamentos'), findsOneWidget);
      expect(_amount(50), findsOneWidget);
      expect(find.byType(StatementRecord), findsNothing);
      await tester.tap(find.text('A receber'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widgetList<StatementRecord>(find.byType(StatementRecord))
            .map((r) => r.tx.date),
        ['2027-01-15', '2027-02-10'],
      );
    });

    testWidgets('sem realizados, o que falta receber já aparece aberto', (
      tester,
    ) async {
      await pump(
        tester,
        StatementForecasts(
          summary: StatementTotals.calculate(totals.upcoming, _today),
          filterKey: '',
          onOpen: (_) {},
        ),
      );
      expect(find.byType(StatementRecord), findsNWidgets(2));
    });
  });

  group('Risco', () {
    test('compara com o Ibovespa e com o CDI, sem juízo', () {
      String? beta(double v) => PortfolioRiskMetrics.betaReading(v);
      expect(beta(.94), 'Oscila menos que o Ibovespa');
      expect(beta(.95), 'Oscila como o Ibovespa');
      expect(beta(1.05), 'Oscila como o Ibovespa');
      expect(beta(1.06), 'Oscila mais que o Ibovespa');
      String? sharpe(double v) => PortfolioRiskMetrics.sharpeReading(v);
      expect(sharpe(.78), 'Rendeu acima do CDI');
      expect(sharpe(.004), 'Rendeu igual ao CDI');
      expect(sharpe(-.2), 'Rendeu abaixo do CDI');
      expect(PortfolioRiskMetrics.betaReading(null), isNull);
    });

    test('encontra o par que mais andou junto', () {
      final pair = _risk(
        matrix: [
          [1, .2, null],
          [.2, 1, .58],
          [null, .58, 1],
        ],
      ).closestPair!;
      expect((pair.left, pair.right, pair.value), (1, 2, .58));
      expect(_risk().closestPair, isNull);
    });

    testWidgets('agrupa por título e deixa a leitura na ajuda', (tester) async {
      await pump(tester, RiskKpiStrip(summary: _risk()), width: 1200);
      for (final text in [
        'Concentração',
        'Volatilidade',
        'Retorno ajustado ao risco',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
      for (final (value, reading) in [
        ('Beta', 'Oscila menos que o Ibovespa'),
        ('Índice de Sharpe', 'Rendeu acima do CDI'),
      ]) {
        expect(find.textContaining(reading), findsNothing);
        await tester.tap(find.text(value));
        await tester.pumpAndSettle();
        expect(find.textContaining(reading), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      }
      final context = tester.element(find.text('0,78'));
      expect(DefaultTextStyle.of(context).style.color, context.cnt.textPrimary);
    });

    testWidgets('valores ocultos mantêm os índices, que não são dinheiro', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, RiskKpiStrip(summary: _risk()), masked: true);
      for (final text in ['0,69', '0,78', '33,3%']) {
        expect(find.textContaining(text), findsWidgets);
      }
      expect(find.bySemanticsLabel(RegExp('valor oculto')), findsNothing);
      semantics.dispose();
    });
  });
}
