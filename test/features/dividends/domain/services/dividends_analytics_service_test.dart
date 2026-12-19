import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = DividendsAnalyticsService();
  final now = DateTime.utc(2026, 12, 18);

  final txs = [
    PortfolioTransactionEntity(
      id: '1',
      ownerId: 'u',
      date: '2026-06-15',
      group: TransactionGroup.renda,
      type: TransactionType.dividendo,
      ticker: 'ITUB4',
      assetClass: AssetClass.acoesBr,
      totalBrl: 300.0,
      feesBrl: 0.0,
      status: 'Confirmado',
      notes: 'Dividendos Itaú',
      createdAt: now,
      updatedAt: now,
    ),
    PortfolioTransactionEntity(
      id: '2',
      ownerId: 'u',
      date: '2026-09-15',
      group: TransactionGroup.renda,
      type: TransactionType.rendimento,
      ticker: 'HGLG11',
      assetClass: AssetClass.fiis,
      totalBrl: 150.0,
      feesBrl: 0.0,
      status: 'Confirmado',
      notes: 'Rendimento FII',
      createdAt: now,
      updatedAt: now,
    ),
    PortfolioTransactionEntity(
      id: '3',
      ownerId: 'u',
      date: '2025-06-15',
      group: TransactionGroup.renda,
      type: TransactionType.dividendo,
      ticker: 'ITUB4',
      assetClass: AssetClass.acoesBr,
      totalBrl: 300.0,
      feesBrl: 0.0,
      status: 'Confirmado',
      notes: 'Ano anterior',
      createdAt: now,
      updatedAt: now,
    ),
    PortfolioTransactionEntity(
      id: '4',
      ownerId: 'u',
      date: '2026-10-01',
      group: TransactionGroup.negociacao,
      type: TransactionType.compra,
      ticker: 'WEGE3',
      assetClass: AssetClass.acoesBr,
      quantity: 10,
      unitPrice: 50.0,
      totalBrl: 500.0,
      feesBrl: 2.0,
      status: 'Confirmado',
      notes: 'Compra mensal',
      createdAt: now,
      updatedAt: now,
    ),
  ];

  group('DividendsAnalyticsService', () {
    test('computes 12m total, monthly average, YoY growth, and heatmap levels', () {
      final summary = service.computeSummary(
        assets: const [],
        transactions: txs,
        now: now,
      );

      expect(summary.total12mBrl, closeTo(450.0, 0.01));
      expect(summary.monthlyAverageBrl, closeTo(37.50, 0.01));
      // 2026 = 450 vs 2025 = 300 -> +50%
      expect(summary.yoyGrowthPct, closeTo(50.0, 0.01));
      expect(summary.topPayers.first.ticker, 'ITUB4');
      expect(summary.heatmapRows.length, 2);

      final itubRow =
          summary.heatmapRows.firstWhere((r) => r.ticker == 'ITUB4');
      expect(itubRow.monthlyLevels[5], 5); // June = max cell (300) -> level 5
      expect(itubRow.monthlyLevels[0], 0); // January = 0 -> level 0
    });

    test('filterLedger filters synchronously by group and text query', () {
      final incomeOnly = service.filterLedger(
        transactions: txs,
        group: TransactionGroup.renda,
      );
      expect(incomeOnly.length, 3);

      final wegeSearch = service.filterLedger(
        transactions: txs,
        query: 'wege',
      );
      expect(wegeSearch.length, 1);
      expect(wegeSearch.first.ticker, 'WEGE3');
    });
  });
}
