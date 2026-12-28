import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';

/// Carteira fictícia com tudo o que as duas lentes da Visão geral mostram: 24
/// meses até 28/12/2026, risco por classe e proventos com previsto.
PortfolioSnapshot overviewLensSnapshot({String? blocked}) {
  final now = DateTime.utc(2026, 12, 28);
  final keys = [
    for (var i = 0; i < 24; i++)
      DateTime.utc(2025, 1 + i).toIso8601String().substring(0, 7),
  ];
  double wallet(int i) => 1 + math.sin(i * 1.7) * 2.4;

  PortfolioAssetEntity asset(
    String ticker,
    String name,
    AssetClass kind,
    double invested,
    double balance, {
    double dy = 0,
    double day = 0,
  }) => PortfolioAssetEntity(
    id: ticker,
    ownerId: 'uid',
    ticker: ticker,
    name: name,
    assetClass: kind,
    sector: '',
    currency: CurrencyCode.brl,
    quantity: 100,
    avgPrice: invested / 100,
    currentPrice: balance / 100,
    fxRate: 1,
    balanceBrl: balance,
    investedBrl: invested,
    dy12m: dy,
    dailyChangePct: day,
    createdAt: now,
    updatedAt: now,
  );

  ReturnSeries series(
    String scope,
    String? key,
    double Function(int i) returns, {
    int from = 0,
  }) => ReturnSeries(
    scope: scope,
    key: key,
    points: [
      for (var i = from; i < keys.length; i++)
        ReturnPoint(
          input: ReturnInput(month: keys[i], cdiPct: .9),
          returnPct: returns(i),
        ),
    ],
  );

  RiskRow row(String scope, String key, double value, int n) => RiskRow(
    scope: scope,
    key: key,
    volatility: RiskMetric(value: n < 12 ? null : value, n: n),
  );

  ConsolidatedDividendEntryEntity income(int month, double value, bool paid) =>
      ConsolidatedDividendEntryEntity(
        id: 'p$month$paid',
        date: '2026-${'$month'.padLeft(2, '0')}-${paid ? '10' : '30'}',
        exDate: '',
        ticker: 'HGLG11',
        assetClass: AssetClass.fiis,
        type: 'Rendimento',
        quantity: 100,
        unitAmountNative: value / 100,
        currency: 'BRL',
        fxRate: 1,
        netTotalBrl: value,
        source: 'market',
        label: '',
        status: paid ? 'Pago' : 'A receber',
      );

  return PortfolioSnapshot(
    assets: [
      asset(
        'ITUB4',
        'Itaú Unibanco',
        AssetClass.acoesBr,
        52000,
        68400,
        dy: 6,
        day: 1.2,
      ),
      asset(
        'HGLG11',
        'CSHG Logística',
        AssetClass.fiis,
        40000,
        41200,
        dy: 9,
        day: -.4,
      ),
      asset('AAPL', 'Apple', AssetClass.stocksEua, 30000, 38900, day: .7),
      asset(
        'TESOURO-IPCA',
        'Tesouro IPCA+ 2035',
        AssetClass.tesouro,
        25000,
        27100,
      ),
      asset('BTC', 'Bitcoin', AssetClass.cripto, 12000, 8600, day: -2.1),
    ],
    consolidatedHistory: [
      for (final (i, key) in keys.indexed)
        MonthlyWealthPointEntity(
          month: key,
          label: key,
          wealthBrl: 90000 + i * 4100 + math.sin(i * .9) * 6000,
          investedBrl: 88000 + i * 3080,
        ),
    ],
    returnReport: ReturnReport(
      revision: '1',
      through: '2026-12-28',
      legacy: false,
      portfolio: series('portfolio', null, wallet),
      classes: [
        series('class', AssetClass.acoesBr.label, (_) => 1),
        series('class', AssetClass.fiis.label, (_) => .6),
        series('class', AssetClass.stocksEua.label, (_) => 1.4),
        series('class', AssetClass.tesouro.label, (_) => .8),
        series('class', AssetClass.cripto.label, (_) => -4, from: 18),
      ],
      management: ManagementReport(
        ManagementWindow(
          revision: '1',
          through: '2026-12-28',
          daily: true,
          rdbSource: null,
          lastQuoteDate: null,
          lastCdiDate: null,
          lastPtaxDate: null,
          referencePaymentsThrough: null,
          fromOrigin: false,
          months: [
            for (final (i, key) in keys.indexed)
              key == blocked
                  ? ManagementMonth.gap(key)
                  : ManagementMonth(
                      month: key,
                      quality: 'verified',
                      provisional: i == keys.length - 1,
                      returnPct: wallet(i),
                    ),
          ],
        ),
        null,
        true,
      ),
      risk: RiskReport(
        revision: '1',
        from: '2025-01',
        through: '2026-11',
        minimum: 12,
        portfolio: row('portfolio', 'portfolio', 11, 23),
        rows: [
          row('class', AssetClass.acoesBr.label, 18, 23),
          row('class', AssetClass.fiis.label, 7, 23),
          row('class', AssetClass.stocksEua.label, 21, 23),
          row('class', AssetClass.tesouro.label, 4, 23),
          row('class', AssetClass.cripto.label, 0, 5),
        ],
      ),
    ),
    dividendsSummary: DividendsConsolidatedSummaryEntity(
      totalAllTimeBrl: 6200,
      total12mBrl: 6200,
      monthlyAverage12mBrl: 516.67,
      yoyGrowthPct: 0,
      projectedAnnualBrl: 7812,
      upcomingTotalBrl: 640,
      monthlySeries: const [],
      byTicker: const [],
      incomeBook: IncomeBook(complete: true),
      entries: [
        for (var m = 1; m <= 12; m++) income(m, 400.0 + m * 18, true),
        income(12, 640, false),
      ],
    ),
  );
}
