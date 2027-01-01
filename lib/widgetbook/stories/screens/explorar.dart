import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/compare_securities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/load_explore_profiles.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_explore_catalog.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/explore_page.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/widgetbook/explore_pilot.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Explorar, uma história por aba.
const explorarScreens = <ScreenStory>[
  ScreenStory('Explorar: Buscar ativos', [
    ScreenState('Pronto', _search),
    ScreenState('Carregando', _searchLoading),
    ScreenState('Vazio', _searchEmpty),
    ScreenState('Filtro sem resultado', _searchNone),
    ScreenState('Falha', _searchFailed),
    ScreenState('Dado antigo', _searchStale),
    ScreenState('FIIs', _searchFiis),
    ScreenState('Fundos Listados', _searchListed),
    ScreenState('Todas as classes', _searchAll),
    ScreenState('Todas, lista parcial', _searchPartial),
    ScreenState('Todas, lista vencida', _searchExpired),
    ScreenState('Sem conexão', _searchOffline),
    ScreenState('Valores ocultos', _search, masked: true),
  ]),
  ScreenStory('Explorar: Fundos imobiliários', [
    ScreenState('Pronto', _funds),
    ScreenState('Carregando', _fundsLoading),
    ScreenState('Vazio', _fundsEmpty),
    ScreenState('Falha', _fundsFailed),
    ScreenState('Dado antigo', _fundsStale),
    ScreenState('Sem conexão', _fundsOffline),
  ]),
  ScreenStory('Explorar: Comparador', [
    ScreenState('Pronto', _comparison),
    ScreenState('Quatro ativos', _comparisonFull),
    ScreenState('Todos com DY', _comparisonYields),
    ScreenState('Carregando', _comparisonLoading),
    ScreenState('Vazio', _comparisonEmpty),
    ScreenState('Falha', _comparisonFailed),
    ScreenState('Dado antigo', _comparisonStale),
    ScreenState('Sem conexão', _comparisonOffline),
  ]),
  ScreenStory('Explorar: Alertas de preço', [
    ScreenState('Pronto', _alerts),
    ScreenState('Disparado', _alertsFired),
    ScreenState('Limite', _alertsFull),
    ScreenState('Carregando', _alertsLoading),
    ScreenState('Vazio', _alertsEmpty),
    ScreenState('Falha', _alertsFailed),
    ScreenState('Dado antigo', _alertsStale),
    ScreenState('Sem conexão', _alertsOffline),
  ]),
];

/// O que a fonte fictícia responde.
enum _Feed {
  ready,
  loading,
  empty,
  failed,
  stale,
  expired,
  partial,
  offline,
  fired,
  full,
}

const _everything = ExploreCriteria(assetClass: null);
const _pair = ['PETR4', 'WEGE3', 'NUBR3'];

Widget _search(BuildContext _) => _story('buscador', _Feed.ready);
Widget _searchLoading(BuildContext _) => _story('buscador', _Feed.loading);
Widget _searchEmpty(BuildContext _) => _story('buscador', _Feed.empty);
Widget _searchNone(BuildContext _) => _story(
  'buscador',
  _Feed.ready,
  search: const ExploreCriteria(query: 'XYZW9'),
);
Widget _searchFiis(BuildContext _) => _story(
  'buscador',
  _Feed.ready,
  search: const ExploreCriteria(assetClass: AssetClass.fiis),
);
Widget _searchListed(BuildContext _) => _story(
  'buscador',
  _Feed.ready,
  search: const ExploreCriteria(assetClass: AssetClass.fundosListados),
);
Widget _searchAll(BuildContext _) =>
    _story('buscador', _Feed.ready, search: _everything);
Widget _searchFailed(BuildContext _) => _story('buscador', _Feed.failed);
Widget _searchStale(BuildContext _) => _story('buscador', _Feed.stale);
Widget _searchPartial(BuildContext _) =>
    _story('buscador', _Feed.partial, search: _everything);
Widget _searchExpired(BuildContext _) =>
    _story('buscador', _Feed.expired, search: _everything);
Widget _searchOffline(BuildContext _) => _story('buscador', _Feed.offline);

Widget _funds(BuildContext _) => _story('fiis', _Feed.ready);
Widget _fundsLoading(BuildContext _) => _story('fiis', _Feed.loading);
Widget _fundsEmpty(BuildContext _) => _story('fiis', _Feed.empty);
Widget _fundsFailed(BuildContext _) => _story('fiis', _Feed.failed);
Widget _fundsStale(BuildContext _) => _story('fiis', _Feed.stale);
Widget _fundsOffline(BuildContext _) => _story('fiis', _Feed.offline);

Widget _comparison(BuildContext _) =>
    _story('comparador', _Feed.ready, compared: _pair);
Widget _comparisonFull(BuildContext _) =>
    _story('comparador', _Feed.ready, compared: const [..._pair, 'ITUB4']);
Widget _comparisonYields(BuildContext _) => _story(
  'comparador',
  _Feed.ready,
  compared: const ['PETR4', 'WEGE3', 'ITUB4'],
);
Widget _comparisonLoading(BuildContext _) =>
    _story('comparador', _Feed.loading, compared: _pair);
Widget _comparisonEmpty(BuildContext _) => _story('comparador', _Feed.ready);
Widget _comparisonFailed(BuildContext _) => _story('comparador', _Feed.failed);
Widget _comparisonStale(BuildContext _) =>
    _story('comparador', _Feed.stale, compared: _pair);
Widget _comparisonOffline(BuildContext _) =>
    _story('comparador', _Feed.offline, compared: _pair);

Widget _alerts(BuildContext _) => _story('alertas', _Feed.ready);
Widget _alertsFired(BuildContext _) => _story('alertas', _Feed.fired);
Widget _alertsFull(BuildContext _) => _story('alertas', _Feed.full);
Widget _alertsLoading(BuildContext _) => _story('alertas', _Feed.loading);
Widget _alertsEmpty(BuildContext _) => _story('alertas', _Feed.empty);
Widget _alertsFailed(BuildContext _) => _story('alertas', _Feed.failed);
Widget _alertsStale(BuildContext _) => _story('alertas', _Feed.stale);
Widget _alertsOffline(BuildContext _) => _story('alertas', _Feed.offline);

Widget _story(
  String tab,
  _Feed feed, {
  List<String> compared = const [],
  ExploreCriteria? search,
}) => _ExploreStory(
  key: ValueKey((tab, feed, compared.length, search)),
  search: search,
  tab: tab,
  feed: feed,
  compared: compared,
);

class _ExploreStory extends StatefulWidget {
  const _ExploreStory({
    super.key,
    required this.tab,
    required this.feed,
    required this.compared,
    this.search,
  });

  final String tab;

  /// A busca com que a história abre. Nula, a da tela.
  final ExploreCriteria? search;
  final _Feed feed;
  final List<String> compared;

  @override
  State<_ExploreStory> createState() => _ExploreStoryState();
}

class _ExploreStoryState extends State<_ExploreStory> {
  late final _quotes = _Quotes(widget.feed);
  late final _screener = _Screener(_quotes);
  final _portfolio = _Portfolio();

  @override
  void dispose() {
    _portfolio.close();
    super.dispose();
  }

  ExploreCatalogBloc _catalog() {
    final bloc = ExploreCatalogBloc(
      QueryExploreCatalog(_quotes),
      SearchScreener(_screener),
      LoadExploreProfiles(_quotes),
    );
    if (widget.search case final search?) {
      bloc.add(CatalogRequested(criteria: search));
    }
    // O dado antigo é uma segunda consulta que falha depois da primeira.
    if (widget.feed case _Feed.stale || _Feed.expired) {
      final funds = widget.tab == 'fiis';
      unawaited(
        bloc.stream
            .firstWhere(
              (s) =>
                  (funds ? s.funds : s.search).items.isNotEmpty ||
                  !funds && s.allCatalogItems.isNotEmpty,
              orElse: () => bloc.state,
            )
            .then((_) {
              if (bloc.isClosed) return;
              _quotes.broken = true;
              bloc.add(
                widget.tab == 'comparador'
                    ? const PoolRequested(reload: true)
                    : CatalogRequested(funds: funds),
              );
            }),
      );
    }
    return bloc;
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider(create: (_) => PortfolioFeed(_portfolio)),
      RepositoryProvider(
        create: (_) => AssetDestinations(
          compose: (
            _, {
            required initialTicker,
            required initialAssetClass,
          }) async {},
          amend: ({required transactionId}) => const SizedBox.shrink(),
          details:
              ({
                required asset,
                required marketOnly,
                required embedInDrawer,
                required showBackHeader,
                required onAlert,
                required onChart,
              }) => const CntEmptyState(
                kind: CntEmptyKind.unavailable,
                title: 'O Raio-X tem história própria',
              ),
        ),
      ),
    ],
    child: BlocProvider(
      create: (_) => PriceAlertsBloc(_AlertsFeed(widget.feed))
        ..add(
          const PriceAlertsSubscriptionRequested(
            ownerId: _owner,
            isAuthenticated: true,
          ),
        ),
      child: ConnectionScope(
        signal: FixedConnection(offline: widget.feed == _Feed.offline),
        child: Scaffold(
          backgroundColor: context.cnt.canvas,
          body: ExplorePage(
            initialTab: widget.tab,
            createCatalog: _catalog,
            createComparison: () => ExploreComparisonBloc(
              CompareSecurities(
                LoadExploreProfiles(_quotes),
                _Reports(_screener),
              ),
            )..add(ComparisonSelectionChanged(widget.compared)),
          ),
        ),
      ),
    ),
  );
}

class _Portfolio extends Cubit<PortfolioState> {
  _Portfolio() : super(const PortfolioState());
}

typedef _Security = ({
  String ticker,
  String name,
  String kind,
  String sector,
  double price,
  double change,
  double? pl,
  double? pvp,
  double? dy,
  double? roe,
});

/// Números fictícios.
const _securities = <_Security>[
  (
    ticker: 'PETR4',
    name: 'Petrobras',
    kind: 'Ações BR',
    sector: 'Petróleo',
    price: 36.42,
    change: -1.2,
    pl: 4.9,
    pvp: 1.1,
    dy: 14.2,
    roe: 28.4,
  ),
  (
    ticker: 'VALE3',
    name: 'Vale',
    kind: 'Ações BR',
    sector: 'Mineração',
    price: 62.18,
    change: .84,
    pl: 6.8,
    pvp: 1.4,
    dy: 9.4,
    roe: 19.6,
  ),
  (
    ticker: 'WEGE3',
    name: 'WEG',
    kind: 'Ações BR',
    sector: 'Bens industriais',
    price: 51.3,
    change: 2.14,
    pl: 31.2,
    pvp: 9.8,
    dy: 1.6,
    roe: 29.1,
  ),
  (
    ticker: 'ITUB4',
    name: 'Itaú Unibanco',
    kind: 'Ações BR',
    sector: 'Bancos',
    price: 38.05,
    change: .31,
    pl: 9.1,
    pvp: 1.9,
    dy: 7.1,
    roe: 21.3,
  ),
  (
    ticker: 'NUBR3',
    name: 'Nu Holdings',
    kind: 'Ações BR',
    sector: 'Bancos',
    price: 12.6,
    change: -.42,
    pl: null,
    pvp: null,
    dy: null,
    roe: 24,
  ),
  (
    ticker: 'AAPL',
    name: 'Apple',
    kind: 'Ações EUA',
    sector: 'Tecnologia',
    price: 231.5,
    change: .12,
    pl: 34.1,
    pvp: 52,
    dy: .4,
    roe: null,
  ),
  (
    ticker: 'HGLG11',
    name: 'CSHG Logística',
    kind: 'FIIs',
    sector: 'Logística',
    price: 158.2,
    change: .2,
    pl: null,
    pvp: .98,
    dy: 8.9,
    roe: null,
  ),
  (
    ticker: 'KNCR11',
    name: 'Kinea Rendimentos',
    kind: 'FIIs',
    sector: 'Papel',
    price: 104.1,
    change: .05,
    pl: null,
    pvp: 1.02,
    dy: 12.3,
    roe: null,
  ),
  (
    ticker: 'KNRI11',
    name: 'Kinea Renda Imobiliária',
    kind: 'FIIs',
    sector: 'Híbrido',
    price: 141.7,
    change: -.6,
    pl: null,
    pvp: .91,
    dy: 8.4,
    roe: null,
  ),
  (
    ticker: 'KDIF11',
    name: 'Kinea Infra',
    kind: 'Fundos Listados',
    sector: 'FI-Infra',
    price: 126.4,
    change: .18,
    pl: null,
    pvp: 1.01,
    dy: 11.2,
    roe: null,
  ),
  (
    ticker: 'SNAG11',
    name: 'Suno Agro',
    kind: 'Fundos Listados',
    sector: 'Fiagro',
    price: 9.8,
    change: -.3,
    pl: null,
    pvp: .96,
    dy: 13.6,
    roe: null,
  ),
];

final _today = DateTime.utc(2026, 12, 28);

class _Quotes implements MarketQuotesRepository {
  _Quotes(this.feed);
  final _Feed feed;

  /// As próximas consultas ao catálogo falham.
  bool broken = false;

  @override
  Future<Result<MarketCatalogPageEntity>> fetchCatalog({
    String market = 'todos',
    String? search,
    String? sector,
    int limit = 40,
    int page = 1,
    String? cursor,
    MarketRead? read,
  }) async {
    if (feed == _Feed.loading) return Completer<Never>().future;
    if (broken && feed == _Feed.expired) {
      return const Err(
        ServerFailure(message: 'A lista mudou.', code: 'expired'),
      );
    }
    if (broken || feed == _Feed.failed) return const Err(NetworkFailure());
    final text = (search ?? '').toLowerCase();
    final kind = switch (market) {
      'acoes' => 'Ações BR',
      'fiis' => 'FIIs',
      'eua' => 'Ações EUA',
      _ => null,
    };
    final items = [
      if (feed != _Feed.empty)
        for (final s in _securities)
          if ((kind == null || s.kind == kind) &&
              '${s.ticker} ${s.name} ${s.sector}'.toLowerCase().contains(text))
            MarketSearchItemEntity(
              symbol: s.ticker,
              displayTicker: s.ticker,
              name: s.name,
              exchange: s.kind == 'Ações EUA' ? 'NASDAQ' : 'B3',
              quoteType: 'EQUITY',
              assetClass: s.kind,
              currency: s.kind == 'Ações EUA' ? 'USD' : 'BRL',
              sector: s.sector,
              price: s.price,
              changePct: s.change,
            ),
    ];
    return Success(
      MarketCatalogPageEntity(
        items: items,
        totalCount: items.length,
        status: feed == _Feed.partial ? 'partial' : 'end',
        sectors: const [],
        brapiTokenConfigured: true,
        fetchedAt: _today,
      ),
    );
  }

  @override
  Future<Result<DynamicAssetProfileEntity>> fetchAssetProfile(
    String ticker, {
    MarketRead? read,
  }) async {
    final s = _securities.firstWhere((s) => s.ticker == ticker);
    final (:pl, :pvp) = (pl: s.pl, pvp: s.pvp);
    return Success(
      DynamicAssetProfileEntity(
        ticker: s.ticker,
        name: s.name,
        assetClass: s.kind,
        sector: s.sector,
        exchange: 'B3',
        currency: s.kind == 'Ações EUA' ? 'USD' : 'BRL',
        price: s.price,
        sparkline: const [],
        changePct: s.change,
        fiftyTwoWeekLow: s.price * .78,
        fiftyTwoWeekHigh: s.price * 1.16,
        annualDps5y: const [],
        dy12m: s.dy,
        fundamentals: AssetFundamentalsEntity(
          pl: pl,
          pvp: pvp,
          roePct: s.roe,
          lpa: pl == null ? null : s.price / pl,
          vpa: pvp == null ? null : s.price / pvp,
          valorMercadoBi: pl == null ? null : s.price * 6.4,
          liquidezMediaM: s.price / 4,
        ),
        events: const [],
        source: 'catalog',
        brapiEnhanced: false,
        fetchedAt: _today,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// O buscador, com as mesmas falhas do catálogo.
class _Screener extends SampleScreener {
  _Screener(this.quotes) : super(_listings);
  final _Quotes quotes;

  static final _listings = [
    for (final s in _securities)
      ScreenerListing(
        symbol: s.ticker,
        name: s.name,
        assetClass: s.kind,
        sector: s.sector,
        price: s.price,
        changePct: s.change,
        metrics: {
          ScreenerKey.pl: ?s.pl,
          ScreenerKey.pvp: ?s.pvp,
          ScreenerKey.dividendYieldPct: ?s.dy,
          ScreenerKey.roePct: ?s.roe,
          if (s.kind == 'Ações BR') ...{
            ScreenerKey.marketCapBn: s.price * 6.4,
            ScreenerKey.netMarginPct: ?(s.roe == null ? null : s.roe! * .8),
            ScreenerKey.evEbitda: ?(s.pl == null ? null : s.pl! * .7),
            // Banco não tem EBITDA.
            if (s.sector != 'Bancos') ScreenerKey.netDebtToEbitda: s.price / 40,
            ScreenerKey.revenueGrowthPct: s.price / 5 - 3,
          } else ...{
            ScreenerKey.lastDividend: s.price * .008,
            ScreenerKey.dailyTradedValueMn: s.price / 12,
            ScreenerKey.equityBn: s.price / 30,
            ScreenerKey.totalInvestors: s.price * 2100,
          },
        },
      ),
  ];

  @override
  Future<Result<Reading<ScreenerPage>>> searchScreener(
    ScreenerQuery query, {
    MarketRead? read,
  }) async {
    if (quotes.feed == _Feed.loading) return Completer<Never>().future;
    if (quotes.broken || quotes.feed == _Feed.failed) {
      return const Err(NetworkFailure());
    }
    return Success(
      ReadingReady(
        quotes.feed == _Feed.empty
            ? const SampleScreener([]).page(query)
            : page(query),
      ),
    );
  }
}

/// Sem balanços: o comparador usa o perfil e a linha do buscador.
class _Reports implements MarketIntelligenceRepository {
  const _Reports(this.screener);
  final _Screener screener;

  @override
  Future<Result<Reading<ScreenerPage>>> searchScreener(
    ScreenerQuery query, {
    MarketRead? read,
  }) => screener.searchScreener(query, read: read);

  @override
  Future<Result<CvmFinancialsEntity?>> getCvmFinancials(
    String ticker, {
    MarketRead? read,
  }) async => const Success(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _owner = 'catalogo';

class _AlertsFeed implements LiveMarketRepository {
  const _AlertsFeed(this.feed);
  final _Feed feed;

  static PriceAlertEntity _alert(
    String ticker,
    AlertRuleType rule,
    double target, {
    String? id,
    double? fired,
    bool? active,
  }) => PriceAlertEntity(
    id: id ?? ticker,
    ownerId: _owner,
    ticker: ticker,
    ruleType: rule,
    targetValue: target,
    note: '',
    active: active ?? fired == null,
    createdAt: _today,
    updatedAt: _today,
    lastFiredAt: fired == null ? null : _today,
    firedValue: fired,
  );

  static final _firedOnes = [
    _alert('PETR4', AlertRuleType.belowPrice, 37, fired: 36.42),
    _alert('WEGE3', AlertRuleType.dayUpPct, 2, fired: 2.14, active: true),
    _alert('VALE3', AlertRuleType.dayDownPct, 5),
    _alert('TAEE11', AlertRuleType.dividendAnnounced, 0),
  ];

  static final _fullOnes = [
    _alert('PETR4', AlertRuleType.belowPrice, 37, fired: 36.42),
    for (var i = 0; i < PriceAlertEntity.maxActive; i++)
      _alert('VALE3', AlertRuleType.belowPrice, 40.0 + i, id: 'limite-$i'),
  ];

  static final _saved = [
    for (final (ticker, rule, target) in [
      ('PETR4', AlertRuleType.belowPrice, 37.0),
      ('WEGE3', AlertRuleType.abovePrice, 56.0),
      ('ITUB4', AlertRuleType.belowPrice, 34.0),
      ('TAEE11', AlertRuleType.belowPrice, 32.5),
      ('AAPL', AlertRuleType.belowPrice, 200.0),
    ])
      _alert(ticker, rule, target),
  ];

  @override
  Stream<List<PriceAlertEntity>> watchPriceAlerts({
    required String ownerId,
    required bool isAuthenticated,
  }) async* {
    if (feed == _Feed.loading) await Completer<void>().future;
    if (feed == _Feed.failed) throw const NetworkFailure();
    yield switch (feed) {
      _Feed.empty => const [],
      _Feed.fired => _firedOnes,
      _Feed.full => _fullOnes,
      _ => _saved,
    };
    if (feed == _Feed.stale) throw const NetworkFailure();
  }

  @override
  Future<Result<PriceAlertEntity>> upsertPriceAlert({
    required String ownerId,
    required bool isAuthenticated,
    required PriceAlertEntity alert,
  }) async => const Err(NetworkFailure());

  @override
  Future<Result<void>> deletePriceAlert({
    required String ownerId,
    required bool isAuthenticated,
    required String alertId,
  }) async => const Err(NetworkFailure());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
