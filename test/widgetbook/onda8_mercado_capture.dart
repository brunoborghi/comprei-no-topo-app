// Capturas do PR 8.5 de `ds-cume`. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/onda8_mercado_capture.dart
//   --dart-define=CAPTURE_DIR=<pasta absoluta>
import 'dart:math' as math;

import 'package:comprei_no_topo_app/app/market_actions.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/macro_strip_store.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_reference_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_series_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/live_market_page.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _folder = String.fromEnvironment(
  'CAPTURE_DIR',
  defaultValue:
      '../../openspec/changes/archive/2026-12-28-ds-cume/evidencias/onda8/8.5',
);

class _Portfolio extends Mock implements PortfolioBloc {}

class _Live extends Mock implements LiveMarketRepository {}

class _Quotes extends Mock implements MarketQuotesRepository {}

class _News extends Mock implements NewsFocusBloc {}

class _Series extends Mock implements MarketSeriesBloc {}

class _Ai extends Mock implements AiAnalystBloc {}

void _swap<T extends Object>(T Function() create) {
  if (getIt.isRegistered<T>()) getIt.unregister<T>();
  getIt.registerFactory<T>(create);
}

final _now = DateTime.now().toUtc();
final _clock = {
  'session': 'REGULAR',
  'operational': true,
  'source': 'brapi',
  'tradedAt': _now.toIso8601String(),
  'collectedAt': _now.toIso8601String(),
};

List<CandleBarEntity> _bars(int seed) => [
  for (var i = 0; i < 90; i++)
    CandleBarEntity(
      time: _now.millisecondsSinceEpoch ~/ 1000 - (90 - i) * 86400,
      open: 60 + seed + math.sin((i + seed) / 7) * 3,
      high: 62 + seed + math.sin((i + seed) / 7) * 3,
      low: 59 + seed + math.sin((i + seed) / 7) * 3,
      close: 60.5 + seed + math.sin((i + 1 + seed) / 7) * 3,
      volume: 18400000,
    ),
];

PortfolioBloc _portfolio() {
  PortfolioAssetEntity asset(String ticker, AssetClass kind, double weight) =>
      PortfolioAssetEntity(
        id: ticker,
        ownerId: 'uid',
        ticker: ticker,
        name: ticker,
        assetClass: kind,
        sector: 'Teste',
        currency: CurrencyCode.brl,
        quantity: 10,
        avgPrice: 10,
        currentPrice: 12,
        fxRate: 1,
        balanceBrl: 120,
        investedBrl: 100,
        weightPct: weight,
        createdAt: _now,
        updatedAt: _now,
      );
  final bloc = _Portfolio();
  when(() => bloc.state).thenReturn(
    PortfolioState(
      status: PortfolioLoadStatus.ready,
      snapshot: PortfolioSnapshot(
        assets: [
          asset('VALE3', AssetClass.acoesBr, 30),
          asset('ITUB4', AssetClass.acoesBr, 20),
          asset('WEGE3', AssetClass.acoesBr, 15),
          asset('HGLG11', AssetClass.fiis, 15),
          asset('KNCR11', AssetClass.fiis, 10),
          asset('IVVB11', AssetClass.etfs, 10),
        ],
      ),
    ),
  );
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(() => bloc.close()).thenAnswer((_) async {});
  when(() => bloc.add(any())).thenReturn(null);
  return bloc;
}

final _focus = [
  for (final (name, unit, value) in [
    ('IPCA', '%', 4.2),
    ('Selic', '% a.a.', 12.0),
    ('PIB', '%', 2.1),
    ('Câmbio', r'R$', 5.4),
  ])
    FocusIndicatorEntity(
      name: name,
      unit: unit,
      value2026: value,
      value2027: value * .92,
      value2028: value * .88,
      value2029: value * .86,
      trend4Weeks: const [],
      weekly: {
        for (final (i, year) in ['2026', '2027', '2028', '2029'].indexed)
          year: [
            for (var w = 0; w < 8; w++)
              (
                date: DateTime.utc(
                  2026,
                  11,
                  2 + w * 7,
                ).toIso8601String().substring(0, 10),
                median: value * (1 - i * .05) + math.sin(w / 2) * .1,
              ),
          ],
      },
    ),
];

NewsFocusState _news() {
  NewsItemEntity item(int i, String title, List<String> tickers) =>
      NewsItemEntity(
        id: '$i',
        title: title,
        publisher: i.isEven ? 'Valor Econômico' : 'InfoMoney',
        link: 'https://example.com/$i',
        publishedAt: DateTime.utc(2026, 12, 28, 13 - i),
        category: i == 1 ? 'Macro' : 'Empresas',
        relatedTickers: tickers,
        source: 'rss',
      );
  final news = [
    item(
      0,
      'Vale anuncia recompra de ações e mantém previsão de produção para 2027',
      ['VALE3', 'BRAP4'],
    ),
    item(1, 'Copom sinaliza cautela com inflação de serviços', const []),
    item(2, 'WEG amplia fábrica de transformadores em Santa Catarina', [
      'WEGE3',
    ]),
    item(
      3,
      'Fundos imobiliários de logística têm vacância mínima em dez anos',
      ['HGLG11'],
    ),
  ];
  const events = [
    MarketEventEntity(
      id: 'a',
      date: '2027-01-08',
      title: 'Provento ITUB4',
      category: 'Datas-Com',
      ticker: 'ITUB4',
      confirmation: 'scheduled',
    ),
    MarketEventEntity(
      id: 'b',
      date: '2027-01-27',
      title: 'Reunião do Copom',
      category: 'Copom',
    ),
    MarketEventEntity(
      id: 'c',
      date: '2027-02-24',
      title: 'Balanço WEGE3',
      category: 'Balanços',
      ticker: 'WEGE3',
      confirmation: 'estimated',
    ),
  ];
  return NewsFocusState(
    status: NewsFocusStatus.ready,
    portfolioTickers: const ['VALE3', 'WEGE3', 'HGLG11'],
    allNews: news,
    visibleNews: news,
    allEvents: events,
    visibleEvents: events,
    focusIndicators: _focus,
    focusSource: 'bcb_public',
    focusUpdatedAt: '2026-12-28T12:00:00Z',
  );
}

MarketSeriesState _series() => MarketSeriesState(
  macro: MacroSnapshotEntity(
    source: 'bcb_public',
    updatedAt: '2026-12-28T12:00:00Z',
    referenceDate: '2026-12-28',
    currentRates: const MacroCurrentRatesEntity(
      selicPct: 12,
      cdiPct: 11.9,
      ipca12mPct: 4.32,
      usdBrl: 5.41,
    ),
    rateSources: const {
      'selicPct': {
        'state': 'observed',
        'source': 'BCB',
        'referenceDate': '2026-12-28',
      },
      'cdiPct': {
        'state': 'observed',
        'source': 'BCB',
        'referenceDate': '2026-12-28',
      },
      'ipca12mPct': {
        'state': 'stale',
        'source': 'BCB',
        'referenceDate': '2026-11-30',
      },
      'usdBrl': {'state': 'reference', 'source': 'Local'},
    },
    focus: const [],
    yieldCurves: [
      for (final (i, label) in ['6M', '1A', '2A', '3A', '5A', '10A'].indexed)
        YieldCurvePointEntity(
          maturityMonths: 6 * (i + 1),
          label: label,
          preRatePct: 12 + math.sin(i / 2),
          ipcaRealRatePct: 7 - i * .1,
          impliedInflationPct: 4.6 + i * .1,
          provenance: const {'referenceDate': '2026-12-26'},
        ),
    ],
    history8w: const [],
  ),
  treasury: TreasurySnapshotEntity(
    source: 'tesouro_transparente',
    updatedAt: '2026-12-28T12:00:00Z',
    bonds: [
      for (final (name, kind, date, rate, price) in [
        (
          'Tesouro Selic 2029',
          'Selic',
          '2029-03-01',
          'Selic + 0,05%',
          17420.55,
        ),
        ('Tesouro IPCA+ 2035', 'IPCA+', '2035-05-15', 'IPCA + 7,12%', 2310.4),
        (
          'Tesouro Prefixado 2032',
          'Prefixado',
          '2032-01-01',
          '12,85% a.a.',
          545.1,
        ),
        ('Tesouro Renda+ 2045', 'Renda+', '2064-12-15', 'IPCA + 6,98%', 980.2),
      ])
        TreasuryBondEntity(
          id: name,
          name: name,
          category: kind,
          maturityDate: date,
          annualRateLabel: rate,
          annualRatePct: 12,
          unitPriceBrl: price,
          minInvestmentBrl: price / 100,
          liquidity: 'Diária',
          indexer: kind,
          priceKind: 'buy',
        ),
    ],
  ),
  investorFlow: InvestorFlowEntity(
    source: 'b3_bdi',
    range: '30d',
    updatedAt: '2026-12-28T12:00:00Z',
    complete: true,
    frequency: 'session',
    referenceDate: '2026-12-24',
    sessionCount: 21,
    totalsMn: const InvestorFlowTotalsEntity(
      foreignMn: 2140.5,
      institutionalMn: -1880.2,
      individualMn: -310.4,
      othersMn: 50,
    ),
    series: [
      for (var i = 1; i < 22; i++)
        InvestorFlowPointEntity(
          date: '2026-12-${'$i'.padLeft(2, '0')}',
          foreignMn: math.sin(i / 2) * 420,
          institutionalMn: -math.sin(i / 3) * 300,
          individualMn: math.cos(i / 2) * 120,
          othersMn: 0,
        ),
    ],
  ),
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    registerFallbackValue(const PortfolioLiveQuotesRequested());
    registerFallbackValue(const NewsFocusLoaded(portfolioTickers: []));
    registerFallbackValue(const MarketSeriesRequested.all());
  });

  Future<void> shoot(
    WidgetTester tester,
    Widget page, {
    required Size size,
    required bool dark,
    required String name,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final prefs = await SharedPreferences.getInstance();
    const capture = Key('capture');
    await tester.pumpWidget(
      RepaintBoundary(
        key: capture,
        child: MultiBlocProvider(
          providers: [
            AppPortfolioScope.value(value: _portfolio()),
            BlocProvider<PrivacyCubit>(
              create: (_) => PrivacyCubit(SharedDevicePreferences(prefs)),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: dark ? CntTheme.dark() : CntTheme.light(),
            home: Scaffold(body: AppMarketActions(child: page)),
          ),
        ),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(capture),
      matchesGoldenFile('$_folder/$name.png'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final (width, dark) in [
    (1440.0, true),
    (1440.0, false),
    (800.0, true),
    (800.0, false),
    (390.0, true),
    (390.0, false),
  ]) {
    final tone = '${width.toInt()}-${dark ? 'escuro' : 'claro'}';

    testWidgets('mercado $tone', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final live = _Live();
      final quotes = _Quotes();
      when(
        () => live.fetchCandles(
          read: any(named: 'read'),
          symbol: any(named: 'symbol'),
          range: any(named: 'range'),
          interval: any(named: 'interval'),
        ),
      ).thenAnswer((call) async {
        final symbol = call.namedArguments[#symbol] as String;
        final seed = symbol.hashCode % 9;
        return Success(
          CandleSeriesEntity(
            symbol: symbol,
            resolvedSymbol: symbol,
            name: 'Vale S.A.',
            exchange: 'B3',
            clock: _clock,
            regularMarketPrice: 61.42,
            changePct: 1.84,
            currency: 'BRL',
            range: call.namedArguments[#range] as String,
            interval: call.namedArguments[#interval] as String,
            isIntraday: false,
            fetchedAt: _now,
            bars: _bars(seed),
          ),
        );
      });
      when(() => quotes.fetchQuotes(any(), read: any(named: 'read')))
          .thenAnswer(
            (call) async => Success(
              MarketQuotesBatchEntity(
                quotes: {
                  for (final (i, symbol)
                      in (call.positionalArguments.first as Iterable<String>)
                          .indexed)
                    symbol: LiveQuoteEntity(
                      ticker: symbol,
                      price: symbol == 'USDBRL=X' ? 5.41 : 131000.0 + i * 900,
                      currency: 'BRL',
                      source: 'brapi',
                      updatedAt: _now,
                      changePct: i.isEven ? 1.12 : -.38,
                      sparkline: [for (final b in _bars(i)) b.close],
                      clock: _clock,
                    ),
                },
                liveCount: 5,
                requestedCount: 5,
                fetchedAt: _now,
              ),
            ),
          );
      _swap(() => LiveMarketBloc(LoadMarketCandles(live)));
      _swap(() => MarketReferenceBloc(LoadMarketCandles(live)));
      _swap(() => MarketIndicesBloc(quotes, MacroStripStore(prefs)));
      _swap(() => MarketSearchBloc(quotes));
      await shoot(
        tester,
        const LiveMarketPage(),
        size: Size(width, width < 700 ? 1700 : 1250),
        dark: dark,
        name: 'mercado-$tone',
      );
    });

    for (final section in PanoramaSection.values) {
      testWidgets('${section.name} $tone', (tester) async {
        SharedPreferences.setMockInitialValues({});
        final news = _News();
        when(() => news.state).thenReturn(_news());
        when(() => news.stream).thenAnswer((_) => const Stream.empty());
        when(() => news.close()).thenAnswer((_) async {});
        when(() => news.add(any())).thenReturn(null);
        final series = _Series();
        when(() => series.state).thenReturn(_series());
        when(() => series.stream).thenAnswer((_) => const Stream.empty());
        when(() => series.close()).thenAnswer((_) async {});
        when(() => series.add(any())).thenReturn(null);
        final ai = _Ai();
        when(() => ai.state).thenReturn(
          AiAnalystState(
            briefingStatus: AiLoadStatus.ready,
            briefing: AiMarketBriefingEntity(
              headline: 'Bolsa abre em alta com minério e à espera do Copom',
              sentiment: 'Cautelosamente otimista',
              summary: 'O minério sobe e puxa a Vale. O dólar fica estável e os juros longos cedem.',
              portfolioImpact:
                  'VALE3 pesa 30% da carteira e concentra o efeito do dia.',
              watchToday: const ['Ata do Copom', 'Produção industrial'],
              macroHighlights: const ['IPCA-15 dentro do esperado'],
              model: 'gemini',
              usedFallback: false,
              cached: false,
              generatedAt: _now,
            ),
          ),
        );
        when(() => ai.stream).thenAnswer((_) => const Stream.empty());
        when(() => ai.close()).thenAnswer((_) async {});
        _swap<NewsFocusBloc>(() => news);
        _swap<MarketSeriesBloc>(() => series);
        _swap<AiAnalystBloc>(() => ai);
        await shoot(
          tester,
          NewsFocusPage(initialSection: section),
          size: Size(width, width < 700 ? 1500 : 1000),
          dark: dark,
          name: '${section.name}-$tone',
        );
      });
    }
  }
}
