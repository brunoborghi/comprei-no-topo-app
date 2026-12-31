// Capturas do PR 8.6 de `ds-cume`. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/onda8_planejamento_capture.dart
//   --dart-define=CAPTURE_DIR=<pasta absoluta>
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/compare_securities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/load_explore_profiles.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_explore_catalog.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/explore_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/technical_indicators_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/screener_stub.dart';

const _folder = String.fromEnvironment(
  'CAPTURE_DIR',
  defaultValue:
      '../../openspec/changes/archive/2026-12-28-ds-cume/evidencias/onda8/8.6',
);

class _Portfolio extends Mock implements PortfolioBloc {}

class _Quotes extends Mock implements MarketQuotesRepository {}

class _Financials extends Mock implements MarketIntelligenceRepository {}

class _Alerts extends Mock implements PriceAlertsBloc {}

void _swap<T extends Object>(T Function() create) {
  if (getIt.isRegistered<T>()) getIt.unregister<T>();
  getIt.registerFactory<T>(create);
}

final _now = DateTime.now().toUtc();

PortfolioBloc _portfolio() {
  PortfolioAssetEntity asset(
    String ticker,
    String name,
    AssetClass kind,
    double quantity,
    double price,
    double? yield,
  ) => PortfolioAssetEntity(
    id: ticker,
    ownerId: 'uid',
    ticker: ticker,
    name: name,
    assetClass: kind,
    sector: 'Teste',
    currency: CurrencyCode.brl,
    quantity: quantity,
    avgPrice: price,
    currentPrice: price,
    fxRate: 1,
    balanceBrl: quantity * price,
    investedBrl: quantity * price,
    dy12m: yield,
    createdAt: _now,
    updatedAt: _now,
  );
  final bloc = _Portfolio();
  when(() => bloc.state).thenReturn(
    PortfolioState(
      status: PortfolioLoadStatus.ready,
      snapshot: PortfolioSnapshot(
        fire: decodeFireReference(const {
          'goal': {'monthlyIncomeBrl': 5000, 'swrPct': 5, 'revision': 7},
          'income': {
            'receivedBrl': 9840.5,
            'announcedBrl': 712.3,
            'complete': true,
            'fromExclusive': '2025-12-28',
            'through': '2026-12-28',
            'origins': ['B3'],
            'fxReferences': <Object?>[],
            'estimatedTaxCount': 2,
          },
        }),
        assets: [
          asset('VALE3', 'Vale', AssetClass.acoesBr, 900, 62, 9.4),
          asset('HGLG11', 'CSHG Logística', AssetClass.fiis, 97, 158, 8.9),
          asset('ITUB4', 'Itaú Unibanco', AssetClass.acoesBr, 2400, 38, 7.1),
        ],
      ),
    ),
  );
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(() => bloc.close()).thenAnswer((_) async {});
  when(() => bloc.add(any())).thenReturn(null);
  return bloc;
}

const _securities = [
  (
    'PETR4',
    'Petrobras',
    'Ações BR',
    'Petróleo',
    36.42,
    -1.2,
    4.9,
    1.1,
    14.2,
    28.4,
  ),
  ('VALE3', 'Vale', 'Ações BR', 'Mineração', 62.18, .84, 6.8, 1.4, 9.4, 19.6),
  (
    'WEGE3',
    'WEG',
    'Ações BR',
    'Bens industriais',
    51.3,
    2.14,
    31.2,
    9.8,
    1.6,
    29.1,
  ),
  (
    'ITUB4',
    'Itaú Unibanco',
    'Ações BR',
    'Bancos',
    38.05,
    .31,
    9.1,
    1.9,
    7.1,
    21.3,
  ),
  (
    'NUBR3',
    'Nu Holdings',
    'Ações BR',
    'Bancos',
    12.6,
    -.42,
    null,
    null,
    null,
    24.0,
  ),
  (
    'AAPL',
    'Apple',
    'Ações EUA',
    'Tecnologia',
    231.5,
    .12,
    34.1,
    52.0,
    .4,
    null,
  ),
  (
    'HGLG11',
    'CSHG Logística',
    'FIIs',
    'Logística',
    158.2,
    .2,
    null,
    .98,
    8.9,
    null,
  ),
  (
    'KNCR11',
    'Kinea Rendimentos',
    'FIIs',
    'Papel',
    104.1,
    .05,
    null,
    1.02,
    12.3,
    null,
  ),
  (
    'KNRI11',
    'Kinea Renda Imobiliária',
    'FIIs',
    'Híbrido',
    141.7,
    -.6,
    null,
    .91,
    8.4,
    null,
  ),
  ('XPML11', 'XP Malls', 'FIIs', 'Shoppings', 108.9, .9, null, 1.0, 9.6, null),
];

MarketQuotesRepository _quotes({bool empty = false}) {
  final repo = _Quotes();
  when(
    () => repo.fetchCatalog(
      read: any(named: 'read'),
      market: any(named: 'market'),
      search: any(named: 'search'),
      sector: any(named: 'sector'),
      limit: any(named: 'limit'),
      page: any(named: 'page'),
      cursor: any(named: 'cursor'),
    ),
  ).thenAnswer((call) async {
    final funds = call.namedArguments[#market] == 'fiis';
    final items = [
      for (final s in _securities)
        if (!empty && (!funds || s.$3 == 'FIIs'))
          MarketSearchItemEntity(
            symbol: s.$1,
            displayTicker: s.$1,
            name: s.$2,
            exchange: 'B3',
            quoteType: 'EQUITY',
            assetClass: s.$3,
            currency: s.$3 == 'Ações EUA' ? 'USD' : 'BRL',
            sector: s.$4,
            price: s.$5,
            changePct: s.$6,
          ),
    ];
    return Success(
      MarketCatalogPageEntity(
        items: items,
        totalCount: items.length,
        sectors: const [],
        brapiTokenConfigured: true,
        fetchedAt: _now,
      ),
    );
  });
  when(() => repo.fetchAssetProfile(any(), read: any(named: 'read')))
      .thenAnswer((call) async {
        final s = _securities.firstWhere(
          (s) => s.$1 == call.positionalArguments.first,
        );
        return Success(
          DynamicAssetProfileEntity(
            ticker: s.$1,
            name: s.$2,
            assetClass: s.$3,
            sector: s.$4,
            exchange: 'B3',
            currency: 'BRL',
            price: s.$5,
            sparkline: const [],
            changePct: s.$6,
            fiftyTwoWeekLow: s.$5 * .78,
            fiftyTwoWeekHigh: s.$5 * 1.16,
            annualDps5y: const [],
            dy12m: s.$9,
            fundamentals: AssetFundamentalsEntity(
              pl: s.$7,
              pvp: s.$8,
              roePct: s.$10,
              lpa: s.$7 == null ? null : s.$5 / s.$7!,
              vpa: s.$8 == null ? null : s.$5 / s.$8!,
              liquidezMediaM: s.$5 / 4,
            ),
            events: const [],
            source: 'test',
            brapiEnhanced: false,
            fetchedAt: _now,
          ),
        );
      });
  return repo;
}

void _explore({bool empty = false}) {
  final repo = _quotes(empty: empty);
  final financials = _Financials();
  when(() => financials.getCvmFinancials(any(), read: any(named: 'read')))
      .thenAnswer((_) async => const Success(null));
  _swap(
    () => ExploreCatalogBloc(
      QueryExploreCatalog(repo),
      SearchScreener(screenerOver(repo)),
      LoadExploreProfiles(repo),
    ),
  );
  _swap(
    () => ExploreComparisonBloc(
      CompareSecurities(LoadExploreProfiles(repo), financials),
    ),
  );
}

PriceAlertsBloc _alerts() {
  final alerts = [
    for (final (ticker, rule, target) in [
      ('PETR4', AlertRuleType.belowPrice, 37.0),
      ('WEGE3', AlertRuleType.abovePrice, 56.0),
      ('TAEE11', AlertRuleType.belowPrice, 32.5),
    ])
      PriceAlertEntity(
        id: ticker,
        ownerId: 'uid',
        ticker: ticker,
        ruleType: rule,
        targetValue: target,
        note: '',
        active: true,
        createdAt: _now,
        updatedAt: _now,
      ),
  ];
  final bloc = _Alerts();
  when(() => bloc.state).thenReturn(
    PriceAlertsState(
      ownerId: 'uid',
      isAuthenticated: true,
      alerts: alerts,
      evaluated: const PriceAlertEvaluatorService().evaluate(
        alerts: alerts,
        livePrices: const {'PETR4': 36.42, 'WEGE3': 51.3},
      ),
    ),
  );
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(() => bloc.close()).thenAnswer((_) async {});
  return bloc;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    registerFallbackValue(const PortfolioLiveQuotesRequested());
  });

  Future<void> shoot(
    WidgetTester tester,
    Widget page, {
    required Size size,
    required bool dark,
    required String name,
    Future<void> Function(WidgetTester tester)? prepare,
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
            BlocProvider<PriceAlertsBloc>(create: (_) => _alerts()),
            BlocProvider<PrivacyCubit>(
              create: (_) => PrivacyCubit(SharedDevicePreferences(prefs)),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: dark ? CntTheme.dark() : CntTheme.light(),
            home: Scaffold(body: page),
          ),
        ),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    if (prepare != null) {
      await prepare(tester);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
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
    testWidgets('independência $tone', (tester) async {
      SharedPreferences.setMockInitialValues({});
      const service = FireProjectionService();
      _swap<FireProjectionService>(() => service);
      _swap(() => FireSimulatorCubit(service));
      await shoot(
        tester,
        const FireSimulatorPage(),
        size: Size(width, width < 700 ? 4000 : 2500),
        dark: dark,
        name: 'independencia-$tone',
      );
    });
    Future<void> compare(WidgetTester tester, List<String> tickers) async {
      tester
          .element(find.byType(CntPageScaffold))
          .read<ExploreComparisonBloc>()
          .add(ComparisonSelectionChanged(tickers));
      await tester.pump();
    }

    final short = Size(width, width < 700 ? 1500 : 1000);
    for (final (name, tab, empty, size, prepare)
        in <
          (
            String,
            String,
            bool,
            Size,
            Future<void> Function(WidgetTester tester)?,
          )
        >[
          (
            'explorar',
            'buscador',
            false,
            short,
            (tester) => compare(tester, ['PETR4', 'WEGE3']),
          ),
          (
            'explorar-filtros',
            'buscador',
            false,
            short,
            (tester) async {
              await tester.tap(find.text('Filtros'));
              await tester.pump();
            },
          ),
          ('explorar-vazio', 'buscador', true, short, null),
          ('explorar-fiis', 'fiis', false, short, null),
          (
            'explorar-comparador',
            'comparador',
            false,
            Size(width, 2150),
            (tester) => compare(tester, ['PETR4', 'WEGE3', 'NUBR3']),
          ),
          ('explorar-comparador-vazio', 'comparador', false, short, null),
          ('explorar-alertas', 'alertas', false, short, null),
        ]) {
      testWidgets('$name $tone', (tester) async {
        SharedPreferences.setMockInitialValues({});
        _explore(empty: empty);
        await shoot(
          tester,
          ExplorePage(initialTab: tab),
          size: size,
          dark: dark,
          name: '$name-$tone',
          prepare: prepare,
        );
      });
    }
  }
}
