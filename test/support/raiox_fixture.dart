import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/load_security_profile.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/asset_display_profile_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// Uma ação e um fundo fictícios com tudo o que o Raio-X lê. As datas seguem o
/// relógio: o perfil prova os anos dos proventos contra o ano corrente.
class _Live extends Mock implements LiveMarketRepository {}

class _Quotes extends Mock implements MarketQuotesRepository {}

class _Intelligence extends Mock implements MarketIntelligenceRepository {}

const raioxStock = 'ITUB4', raioxFund = 'HGLG11';
final raioxToday = DateTime.now().toUtc();

double _price(String ticker, DateTime at) {
  final day = at.difference(DateTime.utc(raioxToday.year - 3)).inDays;
  final wave = 1 + day / 3000 + math.sin(day / 70) * .16;
  return (ticker == raioxFund ? 142 : 26) * wave;
}

String _day(DateTime at) => at.toIso8601String().substring(0, 10);
DateTime _back(int months, [int day = 12]) =>
    DateTime.utc(raioxToday.year, raioxToday.month - months, day);

PortfolioTransactionEntity _tx(
  String ticker,
  DateTime at,
  TransactionType type,
  double units,
  double price,
) => PortfolioTransactionEntity(
  id: '$ticker $at $type',
  ownerId: 'uid',
  date: _day(at),
  group: type.defaultGroup,
  type: type,
  ticker: ticker,
  assetClass: ticker == raioxFund ? AssetClass.fiis : AssetClass.acoesBr,
  quantity: units,
  unitPrice: price,
  totalBrl: price * units,
  feesBrl: 0,
  status: 'Confirmado',
  notes: '',
  createdAt: at,
  updatedAt: at,
);

PortfolioAssetEntity raioxAsset(String ticker) {
  final fund = ticker == raioxFund;
  final kind = fund ? AssetClass.fiis : AssetClass.acoesBr;
  final price = _price(ticker, raioxToday), units = fund ? 67.0 : 650.0;
  final cost = (fund ? 139.0 : 27.0) * units;
  return PortfolioAssetEntity(
    id: ticker,
    ownerId: 'uid',
    ticker: ticker,
    name: fund ? 'Pátria Logística' : 'Itaú Unibanco',
    assetClass: kind,
    sector: fund ? 'Logística' : 'Bancos',
    currency: CurrencyCode.brl,
    quantity: units,
    avgPrice: cost / units,
    currentPrice: price,
    fxRate: 1,
    balanceBrl: price * units,
    investedBrl: cost,
    weightPct: fund ? 9.4 : 12.8,
    dailyChangePct: .84,
    variationPct: (price * units / cost - 1) * 100,
    totalDividendsBrl: fund ? 1480 : 1210,
    dy12m: fund ? 9.2 : 6.84,
    yoc12m: fund ? 10.4 : 9.12,
    displayProfile: AssetDisplayProfileEntity.fallbackForAssetClass(kind),
    createdAt: raioxToday,
    updatedAt: raioxToday,
  );
}

/// Quatro proventos por ano em cinco anos. O último é pago no futuro.
List<CorporateEventEntity> _events(String ticker) => [
  for (var year = raioxToday.year - 4; year <= raioxToday.year; year++)
    for (final (i, month) in const [1, 4, 7, 10].indexed)
      if (!DateTime.utc(year, month, 5).isAfter(raioxToday))
        CorporateEventEntity(
          id: '$ticker $year $month',
          ticker: ticker,
          kind: i.isEven ? CorporateEventKind.dividend : CorporateEventKind.jcp,
          exDate: _day(DateTime.utc(year, month, 5)),
          paymentDate: year == raioxToday.year && month == 1
              ? _day(raioxToday.add(const Duration(days: 20)))
              : _day(DateTime.utc(year, month, 25)),
          amountPerShare:
              (ticker == raioxFund ? 3.0 : .3) +
              .02 * (year - raioxToday.year + 4),
          currency: 'BRL',
          label: 'Provento',
          source: 'b3',
        ),
];

DynamicAssetProfileEntity raioxProfile(String ticker) {
  final fund = ticker == raioxFund, events = _events(ticker);
  final price = _price(ticker, raioxToday);
  return DynamicAssetProfileEntity(
    ticker: ticker,
    name: ticker,
    assetClass: fund ? 'FIIs' : 'Ações BR',
    sector: '',
    exchange: 'B3',
    currency: 'BRL',
    price: price,
    sparkline: [
      for (var i = 30; i >= 0; i--)
        _price(ticker, raioxToday.subtract(Duration(days: i))),
    ],
    annualDps5y: [
      for (var year = raioxToday.year - 4; year <= raioxToday.year; year++)
        double.parse(
          events
              .where((e) => e.exDate.startsWith('$year'))
              .fold(0.0, (sum, e) => sum + e.amountPerShare!)
              .toStringAsFixed(4),
        ),
    ],
    fundamentals: fund
        ? AssetFundamentalsEntity(
            pvp: .96,
            vpa: price / .96,
            sessionVolumeUnits: 41230,
          )
        : const AssetFundamentalsEntity(
            pl: 8.42,
            pvp: 1.31,
            lpa: 3.6,
            vpa: 22.4,
            valorMercadoBi: 284.6,
            sessionVolumeUnits: 18450300,
          ),
    events: events,
    source: 'brapi',
    brapiEnhanced: true,
    fetchedAt: raioxToday,
    fiftyTwoWeekLow: price * .78,
    fiftyTwoWeekHigh: price * 1.12,
    dy12m: fund ? 9.2 : 6.84,
  );
}

CandleSeriesEntity raioxCandles(String ticker) => CandleSeriesEntity(
  symbol: ticker,
  resolvedSymbol: ticker,
  name: ticker,
  exchange: 'B3',
  currency: 'BRL',
  range: '5y',
  interval: '1d',
  isIntraday: false,
  fetchedAt: raioxToday,
  regularMarketPrice: _price(ticker, raioxToday),
  bars: [
    for (
      var at = DateTime.utc(raioxToday.year - 3);
      at.isBefore(raioxToday);
      at = at.add(const Duration(days: 1))
    )
      CandleBarEntity(
        time: at.millisecondsSinceEpoch ~/ 1000,
        open: _price(ticker, at),
        high: _price(ticker, at) * 1.01,
        low: _price(ticker, at) * .99,
        close: _price(ticker, at),
        volume: 1000,
      ),
  ],
);

CvmFinancialsEntity raioxStatements(String ticker) => CvmFinancialsEntity(
  ticker: ticker,
  companyName: 'Companhia Fictícia S.A.',
  source: 'dadosdemercado_api',
  updatedAt: raioxToday.toIso8601String(),
  ratios: CvmRatiosEntity(
    fiscalYear: raioxToday.year - 1,
    roePct: 19.4,
    roicPct: 14.2,
    netMarginPct: 11.8,
    netDebtToEbitda: .8,
  ),
  incomes: [
    for (var i = 0; i < 10; i++)
      CvmIncomeRowEntity(
        year: raioxToday.year - 10 + i,
        period: 'Anual',
        revenueBn: 40.0 + i * 4,
        ebitdaBn: 9.0 + i * 1.3,
        netIncomeBn: i == 2 ? -1.1 : 3 + i * .6,
      ),
  ],
  balances: [
    for (var i = 0; i < 10; i++)
      CvmBalanceRowEntity(
        year: raioxToday.year - 10 + i,
        totalAssetsBn: 90.0 + i * 5,
        cashAndEquivalentsBn: 6,
        grossDebtBn: 18.0 - i,
        netDebtBn: 12.0 - i,
        equityBn: 28.0 + i * 2,
      ),
  ],
  cashFlows: [
    for (var i = 0; i < 10; i++)
      CvmCashFlowRowEntity(
        year: raioxToday.year - 10 + i,
        operatingCfBn: 5.0 + i,
        investingCfBn: -2,
        financingCfBn: -1,
        freeCashFlowBn: 3.0 + i,
      ),
  ],
  documents: [
    for (var i = 0; i < 7; i++)
      CvmDocumentItemEntity(
        id: '$i',
        date: _day(_back(i + 1)),
        category: i.isEven ? 'Fato Relevante' : 'Comunicado ao Mercado',
        title: 'Documento fictício ${i + 1}',
        url: 'https://example.com/$i',
      ),
  ],
);

/// Dezoito meses com a posição. O último é o mês em andamento. Os meses de
/// [estimated], contados para trás, só têm a taxa estimada. Os de [missing] não
/// têm nenhuma, por falta de preço.
PortfolioSnapshot raioxSnapshot({
  Set<int> estimated = const {},
  Set<int> missing = const {},
  RiskMetric metric = const RiskMetric(value: 22.4, n: 16),
  RiskMetric sharpe = const RiskMetric(value: null, n: 8),
}) {
  const tickers = [raioxStock, raioxFund];
  final buys = [
    for (final ticker in tickers)
      for (final months in const [17, 14, 11, 7, 3])
        _tx(
          ticker,
          _back(months),
          TransactionType.compra,
          ticker == raioxFund ? 13.4 : 130,
          _price(ticker, _back(months)),
        ),
  ];
  final income = [
    for (final ticker in tickers)
      for (final months in const [12, 9, 6, 2])
        _tx(
          ticker,
          _back(months, 20),
          TransactionType.dividendo,
          ticker == raioxFund ? 40 : 400,
          ticker == raioxFund ? 1.1 : .32,
        ),
  ];
  double returnOf(String ticker, int months) {
    final month = _back(months, 1);
    final end = DateTime.utc(month.year, month.month + 1, 0);
    final at = end.isAfter(raioxToday) ? raioxToday : end;
    return (_price(ticker, at) / _price(ticker, month) - 1) * 100 + .5;
  }

  ReturnSeries series(String ticker) => ReturnSeries(
    scope: 'instrument',
    key: ticker,
    points: [
      for (var months = 17; months >= 0; months--)
        () {
          final month = _back(months, 1);
          final end = DateTime.utc(month.year, month.month + 1, 0);
          final at = end.isAfter(raioxToday) ? raioxToday : end;
          final owned = buys.where(
            (tx) => tx.ticker == ticker && !tx.parsedDate!.isAfter(at),
          );
          return ReturnPoint(
            returnPct: estimated.contains(months) || missing.contains(months)
                ? null
                : returnOf(ticker, months),
            gap: missing.contains(months) ? 'missing_price' : null,
            input: ReturnInput(
              month: _day(month).substring(0, 7),
              balance:
                  owned.fold(0.0, (sum, tx) => sum + tx.quantity!) *
                  _price(ticker, at),
              capital: owned.fold<double>(0, (sum, tx) => sum + tx.totalBrl),
              cdiPct: 1.02,
            ),
          );
        }(),
    ],
  );
  return PortfolioSnapshot(
    assets: [for (final ticker in tickers) raioxAsset(ticker)],
    transactions: [...income, ...buys]
      ..sort((a, b) => b.date.compareTo(a.date)),
    returnReport: ReturnReport(
      through: _day(raioxToday),
      instruments: [for (final ticker in tickers) series(ticker)],
      instrumentReturns: [
        if (estimated.isNotEmpty)
          for (final ticker in tickers)
            InstrumentReturn(
              key: ticker,
              estimatedMonths: [
                for (final months in estimated)
                  EstimatedMonth(
                    month: _day(_back(months, 1)).substring(0, 7),
                    returnPct: returnOf(ticker, months),
                    reason: 'income_coverage',
                  ),
              ],
            ),
      ],
      management: const ManagementReport.empty(),
      legacy: false,
      risk: RiskReport(
        rows: [
          for (final ticker in tickers)
            RiskRow(
              scope: 'instrument',
              key: ticker,
              volatility: metric,
              beta: const RiskMetric(value: .82, n: 16),
              sharpe: sharpe,
            ),
        ],
      ),
    ),
  );
}

BenchmarkHistory raioxBenchmark() => {
  '^BVSP': (
    currency: 'BRL',
    returnsPct: {
      for (var months = 17; months >= 0; months--)
        _day(_back(months, 1)).substring(0, 7): .9 * math.sin(months),
    },
  ),
};

/// Quantas vezes cada consulta foi feita.
class RaioXCalls {
  int candles = 0, statements = 0, profiles = 0, benchmarks = 0;
}

/// Registra as consultas do Raio-X e as desfaz no fim do teste.
RaioXCalls registerRaioX({
  DynamicAssetProfileEntity Function(String ticker) profile = raioxProfile,
}) {
  final calls = RaioXCalls();
  final live = _Live(), quotes = _Quotes(), intelligence = _Intelligence();
  when(
    () => live.fetchCandles(
      read: any(named: 'read'),
      symbol: any(named: 'symbol'),
      range: any(named: 'range'),
      interval: any(named: 'interval'),
    ),
  ).thenAnswer((call) async {
    calls.candles++;
    return Success(raioxCandles(call.namedArguments[#symbol] as String));
  });
  when(() => quotes.fetchAssetProfile(any())).thenAnswer((call) async {
    calls.profiles++;
    return Success(profile(call.positionalArguments.first as String));
  });
  when(() => intelligence.watchCvmFinancials(any())).thenAnswer((call) {
    calls.statements++;
    return Stream.value(
      Success(raioxStatements(call.positionalArguments.first as String)),
    );
  });
  registerFallbackValue(StatementPeriod.annual);
  when(
    () => intelligence.getFinancials(
      any(),
      period: any(named: 'period'),
      read: any(named: 'read'),
    ),
  ).thenAnswer((call) async {
    calls.statements++;
    return Success(
      ReadingReady(raioxStatements(call.positionalArguments.first as String)),
    );
  });
  void put<T extends Object>(T Function() create) {
    if (getIt.isRegistered<T>()) getIt.unregister<T>();
    getIt.registerFactory<T>(create);
    addTearDown(() {
      if (getIt.isRegistered<T>()) getIt.unregister<T>();
    });
  }

  put<LoadMarketCandles>(() => LoadMarketCandles(live));
  put<LoadSecurityProfile>(() => LoadSecurityProfile(quotes));
  put<CvmFinancialsBloc>(() => CvmFinancialsBloc(intelligence));
  put<LoadBenchmarkHistory>(
    () => (owner) async {
      calls.benchmarks++;
      return raioxBenchmark();
    },
  );
  return calls;
}
