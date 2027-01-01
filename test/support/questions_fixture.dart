import 'package:comprei_no_topo_app/features/insights/domain/services/portfolio_questions.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';

/// Hoje, na carteira fictícia das perguntas.
final questionsNow = DateTime.utc(2026, 12, 28, 15);

PortfolioAssetEntity questionAsset(
  String ticker,
  AssetClass assetClass,
  double balance, {
  bool priced = true,
}) => PortfolioAssetEntity(
  id: ticker,
  ownerId: 'uid',
  ticker: ticker,
  name: ticker,
  assetClass: assetClass,
  sector: '',
  currency: CurrencyCode.brl,
  quantity: 10,
  avgPrice: 10,
  currentPrice: 10,
  fxRate: 1,
  balanceBrl: balance,
  investedBrl: balance,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  pricing: {'valueBrl': priced ? balance : null, 'costBrl': balance},
);

ConsolidatedDividendsByTickerEntity questionPayer(
  String ticker,
  AssetClass assetClass,
  double last12m, {
  double sharePct = 0,
}) => ConsolidatedDividendsByTickerEntity(
  ticker: ticker,
  assetClass: assetClass,
  totalAllTimeBrl: last12m * 3,
  total12mBrl: last12m,
  sharePct: sharePct,
  eventsCount: 1,
);

DividendsConsolidatedSummaryEntity questionIncome(
  List<ConsolidatedDividendsByTickerEntity> byTicker,
) => DividendsConsolidatedSummaryEntity(
  totalAllTimeBrl: 0,
  total12mBrl: 0,
  monthlyAverage12mBrl: 0,
  yoyGrowthPct: 0,
  projectedAnnualBrl: 0,
  monthlySeries: const [],
  byTicker: byTicker,
  entries: const [],
);

/// `AAAA-MM`, [back] meses antes de dezembro de 2026.
String questionMonth(int back) {
  final index = 2026 * 12 + 11 - back;
  return '${index ~/ 12}-${'${index % 12 + 1}'.padLeft(2, '0')}';
}

/// Um relatório até [through]. [movers] é o retorno de cada ativo em novembro.
/// [ipcaLag] diz quantos meses fechados ainda não têm IPCA.
ReturnReport questionReport({
  String through = '2026-12-28',
  int months = 24,
  double portfolioPct = 1,
  int ipcaLag = 0,
  bool cdi = true,
  Map<String, double?> movers = const {},
}) => ReturnReport(
  revision: '7',
  through: through,
  legacy: false,
  portfolio: ReturnSeries(
    scope: 'portfolio',
    points: [
      for (var back = months; back >= 0; back--)
        ReturnPoint(
          input: ReturnInput(
            month: questionMonth(back),
            cdiPct: cdi ? .9 : null,
          ),
        ),
    ],
  ),
  instruments: [
    for (final item in movers.entries)
      ReturnSeries(
        scope: 'instrument',
        key: item.key,
        points: [
          ReturnPoint(
            input: ReturnInput(month: questionMonth(1)),
            returnPct: item.value,
          ),
          // O mês corrente ainda não fechou.
          ReturnPoint(
            input: ReturnInput(month: questionMonth(0)),
            returnPct: 99,
          ),
        ],
      ),
  ],
  management: ManagementReport(
    ManagementWindow(
      revision: '7',
      through: through,
      daily: true,
      rdbSource: null,
      lastQuoteDate: null,
      lastCdiDate: null,
      lastPtaxDate: null,
      referencePaymentsThrough: null,
      fromOrigin: false,
      months: [
        for (var back = months; back >= 0; back--)
          ManagementMonth(
            month: questionMonth(back),
            quality: 'verified',
            provisional: back == 0,
            returnPct: back == 0 ? 50 : portfolioPct,
            ipcaPct: back > ipcaLag ? .4 : null,
          ),
      ],
    ),
    null,
    true,
  ),
);

BenchmarkHistory questionBovespa({double pct = .5, String currency = 'BRL'}) =>
    {
      '^BVSP': (
        currency: currency,
        returnsPct: {
          for (var back = 24; back >= 1; back--) questionMonth(back): pct,
        },
      ),
    };

const questionGoals = {
  AssetClass.acoesBr: 40.0,
  AssetClass.fiis: 20.0,
  AssetClass.rendaFixa: 40.0,
};

/// Dez mil reais: 6.000 em ações, 2.500 em fundos e 1.500 em renda fixa.
PortfolioSnapshot questionSnapshot({
  int? revision = 7,
  List<PortfolioAssetEntity>? assets,
  Map<AssetClass, double> goals = questionGoals,
  int targetRevision = 1,
  DividendsConsolidatedSummaryEntity? income,
  bool withIncome = true,
  ReturnReport? report,
}) => PortfolioSnapshot(
  revision: revision,
  targetRevision: targetRevision,
  classTargets: goals,
  assets:
      assets ??
      [
        questionAsset('PETR4', AssetClass.acoesBr, 3100),
        questionAsset('ITUB4', AssetClass.acoesBr, 1500),
        questionAsset('VALE3', AssetClass.acoesBr, 1400),
        questionAsset('HGLG11', AssetClass.fiis, 2420),
        questionAsset('KNRI11', AssetClass.fiis, 80),
        questionAsset('CDB', AssetClass.rendaFixa, 1500),
      ],
  dividendsSummary:
      income ??
      (withIncome
          ? questionIncome([
              questionPayer('HGLG11', AssetClass.fiis, 300, sharePct: 90),
              questionPayer('PETR4', AssetClass.acoesBr, 500, sharePct: 5),
              questionPayer('ITUB4', AssetClass.acoesBr, 150),
              questionPayer('TAEE11', AssetClass.acoesBr, 50),
              questionPayer('ANTIGO3', AssetClass.acoesBr, 0),
            ])
          : null),
  returnReport:
      report ??
      questionReport(
        movers: const {
          'PETR4': 5.25,
          'ITUB4': 8.4,
          'VALE3': -6.1,
          'HGLG11': -1.2,
          'KNRI11': 40,
        },
      ),
);

QuestionInput questionInput(
  PortfolioSnapshot snapshot, {
  DateTime? now,
  BenchmarkHistory benchmarks = const {},
  List<ExposureSlice> sectors = const [],
}) => QuestionInput(
  snapshot: snapshot,
  summary: const PortfolioValuationService().computeSummary(snapshot),
  now: now ?? questionsNow,
  benchmarks: benchmarks,
  sectors: sectors,
);
