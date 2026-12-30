import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/stock_income_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/stock_income.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';

void main() {
  final now = DateTime(2026, 5, 1);
  final trade = PortfolioTransactionEntity(
    id: 'a',
    ownerId: 'owner',
    date: '2025-01-01',
    group: TransactionGroup.negociacao,
    type: TransactionType.compra,
    assetClass: AssetClass.stocksEua,
    ticker: 'XYZ',
    totalBrl: 100,
    feesBrl: 0,
    status: 'Confirmado',
    notes: '',
    createdAt: now,
    updatedAt: now,
  );
  const day = '2026-01-09';
  const p = {'ticker': 'XYZ', 'date': day, 'netBrl': 7};
  const e = {
    'ticker': 'XYZ',
    'pay': day,
    'eligibilityDay': '2025-12-18',
    'currency': 'USD',
    'status': 'estimated',
    'estimatedGross': 2,
  };
  final raw = {
    'managementOnly': true,
    'stockPayments': [
      p,
      p,
      {...p, 'ticker': 'OTHER'},
      {...p, 'date': '2026-08-01'},
    ],
    'evidence': [
      e,
      e,
      {...e, 'status': 'position_review'},
    ],
  };
  final data = decodeIncomeEvidence(raw);
  test('reference stays unique and feeds the year of payment', () {
    final rows = withStockPayments([trade], data, null, now);
    expect(rows, hasLength(2));
    expect(withStockPayments(rows, data, null, now), rows);
    final result = DividendsAnalyticsService().computeSummary(
      assets: [],
      transactions: rows,
      now: now,
      year: 2026,
      compareYear: 2025,
    );
    expect(result.monthlyComparison.first.currentYearBrl, 7);
    expect(
      withStockPayments(
        [trade],
        data,
        decodeIncomeBook({
          'rights': [
            {'ticker': 'XYZ', 'paymentDate': day, 'status': 'ignored'},
          ],
        }),
        now,
      ),
      [trade],
    );
  });
  test('gross alone never becomes income and missing FX preserves USD', () {
    expect(stockGross(data, 2025, now), isEmpty);
    expect(stockGross(data, 2026, now).single.usd, 2);
    expect(stockGross(data, 2026, now).single.brl, isNull);
    final gross = {
      ...raw,
      'stockPayments': <Object?>[],
      'contributions': [
        {'ticker': 'XYZ', 'pay': day, 'fxRate': 5},
      ],
    };
    expect(stockGross(decodeIncomeEvidence(gross), 2026, now).single.brl, 10);
    expect(withStockPayments([trade], decodeIncomeEvidence(gross), null, now), [
      trade,
    ]);
  });

  testWidgets('annual card separates receipts and gross and honors privacy', (
    tester,
  ) async {
    final rows = withStockPayments([trade], data, null, now);
    Widget card(bool masked) => MaterialApp(
      theme: CntTheme.light(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(
            width: 320,
            child: StockIncomeCard(
              summary: StockIncomeSummary.calculate(rows, data, 2026, now),
              masked: masked,
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(card(false));
    await tester.tap(find.textContaining('Proventos de stocks'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Arquivo importado'), findsOneWidget);
    expect(find.textContaining('Sem PTAX'), findsOneWidget);
    // Ocultos, a estrutura fica e nenhum dinheiro aparece.
    await tester.pumpWidget(card(true));
    await tester.pumpAndSettle();
    expect(find.textContaining('XYZ'), findsWidgets);
    expect(find.textContaining('•••••', findRichText: true), findsWidgets);
    expect(
      find.textContaining(RegExp(r'\d,\d{2}'), findRichText: true),
      findsNothing,
    );
  });
}
