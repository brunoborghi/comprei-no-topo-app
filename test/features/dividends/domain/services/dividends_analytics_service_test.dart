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
    test('mantém soma zero, estorno e previsão separados por mês', () {
      PortfolioTransactionEntity event(String id, String date, double amount) =>
          PortfolioTransactionEntity(
            id: id,
            ownerId: 'u',
            date: date,
            group: TransactionGroup.renda,
            type: TransactionType.dividendo,
            ticker: 'ITUB4',
            assetClass: AssetClass.acoesBr,
            totalBrl: amount,
            feesBrl: 0,
            status: 'Confirmado',
            notes: '',
            createdAt: now,
            updatedAt: now,
          );
      final summary = service.computeSummary(
        assets: const [],
        transactions: [
          event('a', '2026-06-01', 15),
          event('b', '2026-06-02', -15),
          event('c', '2026-12-10', -2),
          event('d', '2026-12-25', 30),
        ],
        now: now,
      );
      expect(summary.incomeMonths[('ITUB4', 5)], isNull);
      expect(summary.incomeMonths[('ITUB4', 6)]!.received, hasLength(2));
      expect(summary.mapRows.single.monthlyValues[5], 0);
      expect(summary.mapRows.single.monthlyValues[11], -2);
      expect(summary.incomeMonths[('ITUB4', 12)]!.expectedBrl, 30);
      expect(summary.mapRows.single.annualTotalBrl, -2);
    });

    test('computes 12m total, monthly average, YoY growth, and heatmap levels', () {
      final summary = service.computeSummary(
        assets: const [],
        transactions: txs,
        now: now,
        recordsFrom: DateTime(2024, 5),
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

    test('excludes PETR4 and BTLG11 A Receber from received totals and heatmap', () {
      final asOf = DateTime.utc(2026, 12, 21);
      final paid = PortfolioTransactionEntity(
        id: 'paid',
        ownerId: 'u',
        date: '2026-11-14',
        group: TransactionGroup.renda,
        type: TransactionType.rendimento,
        ticker: 'HGRU11',
        assetClass: AssetClass.fiis,
        totalBrl: 361.0,
        feesBrl: 0.0,
        status: 'Pago',
        notes: 'Rendimento',
        createdAt: asOf,
        updatedAt: asOf,
      );
      final petr4 = PortfolioTransactionEntity(
        id: 'petr4',
        ownerId: 'u',
        date: '2026-12-23',
        group: TransactionGroup.renda,
        type: TransactionType.dividendo,
        ticker: 'PETR4',
        assetClass: AssetClass.acoesBr,
        totalBrl: 1210.0,
        feesBrl: 0.0,
        status: 'A Receber',
        notes: 'Dividendo',
        createdAt: asOf,
        updatedAt: asOf,
      );
      final btlg11 = PortfolioTransactionEntity(
        id: 'btlg11',
        ownerId: 'u',
        date: '2026-12-15',
        group: TransactionGroup.renda,
        type: TransactionType.rendimento,
        ticker: 'BTLG11',
        assetClass: AssetClass.fiis,
        totalBrl: 280.0,
        feesBrl: 0.0,
        status: 'A Receber',
        notes: 'Rendimento',
        createdAt: asOf,
        updatedAt: asOf,
      );

      final summary = service.computeSummary(
        assets: const [],
        transactions: [paid, petr4, btlg11],
        now: asOf,
      );

      expect(summary.total12mBrl, closeTo(361.0, 0.01));
      expect(summary.monthlyComparison[10].currentYearBrl, closeTo(361.0, 0.01));
      expect(summary.monthlyComparison[11].currentYearBrl, closeTo(0.0, 0.01));
      expect(summary.announcedYearBrl, closeTo(1490.0, 0.01));
      expect(
        summary.mapRows.map((row) => row.ticker),
        containsAll(['PETR4', 'BTLG11', 'HGRU11']),
      );
      expect(summary.incomeMonths[('PETR4', 12)]!.expectedBrl, 1210);
      expect(summary.incomeMonths[('BTLG11', 12)]!.received, isEmpty);
      expect(summary.incomeMonths[('HGRU11', 11)]!.received.single, paid);
      expect(summary.incomeMonths[('HGRU11', 12)], isNull);
      expect(summary.announcedByMonth[11], closeTo(1490.0, 0.01));
      expect(summary.heatmapRows.any((r) => r.ticker == 'PETR4'), isFalse);
      expect(summary.heatmapRows.any((r) => r.ticker == 'BTLG11'), isFalse);
      expect(
        summary.heatmapRows.firstWhere((r) => r.ticker == 'HGRU11').annualTotalBrl,
        closeTo(361.0, 0.01),
      );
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

    test('selecting 2023 recalculates received totals and exposes the year', () {
      final with2023 = [
        ...txs,
        PortfolioTransactionEntity(
          id: 'y2023',
          ownerId: 'u',
          date: '2023-04-10',
          group: TransactionGroup.renda,
          type: TransactionType.dividendo,
          ticker: 'ITUB4',
          assetClass: AssetClass.acoesBr,
          totalBrl: 80,
          feesBrl: 0,
          status: 'Confirmado',
          notes: '2023',
          createdAt: now,
          updatedAt: now,
        ),
      ];
      final summary = service.computeSummary(
        assets: const [],
        transactions: with2023,
        now: now,
        year: 2023,
        compareYear: 2022,
      );
      expect(summary.availableYears, contains(2023));
      expect(summary.referenceYear, 2023);
      expect(summary.distributionByClass[AssetClass.acoesBr], closeTo(80, 0.01));
      expect(summary.heatmapRows.single.annualTotalBrl, closeTo(80, 0.01));
    });

    test('compares 2022 against 2025 with real monthly series', () {
      final series = [
        PortfolioTransactionEntity(
          id: 'y2022',
          ownerId: 'u',
          date: '2022-03-10',
          group: TransactionGroup.renda,
          type: TransactionType.dividendo,
          ticker: 'ITUB4',
          assetClass: AssetClass.acoesBr,
          totalBrl: 40,
          feesBrl: 0,
          status: 'Confirmado',
          notes: '2022',
          createdAt: now,
          updatedAt: now,
        ),
        PortfolioTransactionEntity(
          id: 'y2025b',
          ownerId: 'u',
          date: '2025-03-10',
          group: TransactionGroup.renda,
          type: TransactionType.dividendo,
          ticker: 'ITUB4',
          assetClass: AssetClass.acoesBr,
          totalBrl: 90,
          feesBrl: 0,
          status: 'Confirmado',
          notes: '2025',
          createdAt: now,
          updatedAt: now,
        ),
      ];
      final summary = service.computeSummary(
        assets: const [],
        transactions: series,
        now: now,
        year: 2025,
        compareYear: 2022,
      );
      expect(summary.monthlyComparison[2].currentYearBrl, closeTo(90, 0.01));
      expect(summary.monthlyComparison[2].previousYearBrl, closeTo(40, 0.01));
    });
  });
}
