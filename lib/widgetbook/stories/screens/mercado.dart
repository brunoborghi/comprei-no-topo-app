import 'dart:async';
import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/macro_strip_preferences.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_reference_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/live_market_page.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Mercado.
const mercadoScreens = <ScreenStory>[
  ScreenStory('Mercado', [
    ScreenState('Pronto', _ready),
    ScreenState('Fora da carteira', _outside),
    ScreenState('Carregando', _loading),
    ScreenState('Carteira vazia', _empty),
    ScreenState('Falha', _failed),
    ScreenState('Dado antigo', _stale),
    ScreenState('Sem conexão', _offline),
    ScreenState('Valores ocultos', _ready, masked: true),
  ]),
];

Widget _ready(BuildContext _) => const MercadoStory(MercadoState.ready);
Widget _outside(BuildContext _) =>
    const MercadoStory(MercadoState.ready, symbol: 'PETR4');
Widget _loading(BuildContext _) => const MercadoStory(MercadoState.loading);
Widget _empty(BuildContext _) => const MercadoStory(MercadoState.empty);
Widget _failed(BuildContext _) => const MercadoStory(MercadoState.failed);
Widget _stale(BuildContext _) => const MercadoStory(MercadoState.stale);
Widget _offline(BuildContext _) => const MercadoStory(MercadoState.offline);

enum MercadoState { ready, loading, empty, failed, stale, offline }

/// A página do Mercado com cotações inventadas. Os blocos vêm do registro do
/// app, e por isso a história troca as consultas dele ao abrir.
class MercadoStory extends StatefulWidget {
  const MercadoStory(this.state, {super.key, this.symbol});

  final MercadoState state;

  /// O ativo aberto. Nulo, o de maior peso da carteira.
  final String? symbol;

  @override
  State<MercadoStory> createState() => _MercadoStoryState();
}

class _MercadoStoryState extends State<MercadoStory> {
  late final _portfolio = _Portfolio(widget.state);

  @override
  void initState() {
    super.initState();
    final candles = LoadMarketCandles(_Candles(widget.state));
    final quotes = _Quotes(widget.state);
    _register(() => LiveMarketBloc(candles));
    _register(() => MarketReferenceBloc(candles));
    _register(() => MarketIndicesBloc(quotes, const _Strip()));
    _register(() => MarketSearchBloc(quotes));
  }

  static void _register<T extends Object>(T Function() create) {
    if (getIt.isRegistered<T>()) getIt.unregister<T>();
    getIt.registerFactory<T>(create);
  }

  @override
  void dispose() {
    unawaited(_portfolio.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<PortfolioFeed>.value(value: PortfolioFeed(_portfolio)),
      RepositoryProvider<PortfolioRefresh>.value(value: _portfolio),
    ],
    child: ConnectionScope(
      signal: FixedConnection(offline: widget.state == MercadoState.offline),
      child: MarketActions(
        compose: (_, {required initialTicker, initialAssetClass}) async {},
        openDetails: (_, {required ticker, position, price}) async {},
        briefing: ({required headlines, required focusIndicators}) =>
            const SizedBox.shrink(),
        child: LiveMarketPage(initialSymbol: widget.symbol),
      ),
    ),
  );
}

final class _Portfolio extends Cubit<PortfolioView>
    implements PortfolioRefresh {
  _Portfolio(MercadoState state)
    : super(
        PortfolioState(
          status: state == MercadoState.loading
              ? PortfolioLoadStatus.loading
              : PortfolioLoadStatus.ready,
          snapshot: PortfolioSnapshot(
            assets: switch (state) {
              MercadoState.loading || MercadoState.empty => const [],
              _ => _assets,
            },
          ),
        ),
      );

  @override
  void requestQuotes({Object? markets, Object? symbols}) {}
  @override
  void reloadAfterImport(PortfolioView origin) {}
  @override
  void retry(PortfolioView origin) {}
}

final _day = DateTime.utc(2026, 12, 29);

final _assets = [
  for (final (ticker, name, kind, currency, price, change, weight) in const [
    ('VALE3', 'Vale', AssetClass.acoesBr, CurrencyCode.brl, 61.42, 1.84, 30.0),
    (
      'ITUB4',
      'Itaú Unibanco',
      AssetClass.acoesBr,
      CurrencyCode.brl,
      38.9,
      .6,
      20.0,
    ),
    (
      'HGLG11',
      'CSHG Logística',
      AssetClass.fiis,
      CurrencyCode.brl,
      158.3,
      -.21,
      15.0,
    ),
    ('AAPL', 'Apple', AssetClass.stocksEua, CurrencyCode.usd, 251.7, .9, 12.0),
    (
      'IVVB11',
      'iShares S&P 500',
      AssetClass.etfs,
      CurrencyCode.brl,
      402.5,
      .4,
      11.0,
    ),
    (
      'BTC',
      'Bitcoin',
      AssetClass.cripto,
      CurrencyCode.brl,
      523480.0,
      -2.1,
      12.0,
    ),
  ])
    PortfolioAssetEntity(
      id: ticker,
      ownerId: 'guest',
      ticker: ticker,
      name: name,
      assetClass: kind,
      sector: '',
      currency: currency,
      quantity: 10,
      avgPrice: price * .9,
      currentPrice: price,
      dailyChangePct: change,
      fxRate: 1,
      balanceBrl: price * 10,
      investedBrl: price * 9,
      weightPct: weight,
      createdAt: _day,
      updatedAt: _day,
    ),
];

Map<String, dynamic> _clock(MercadoState state) {
  final now = DateTime.now().toUtc();
  final stale = state == MercadoState.stale || state == MercadoState.offline;
  return {
    'session': 'REGULAR',
    'operational': !stale,
    'source': 'brapi',
    'tradedAt': now
        .subtract(stale ? const Duration(days: 3) : Duration.zero)
        .toIso8601String(),
    'collectedAt': now.toIso8601String(),
  };
}

final class _Strip implements MacroStripPreferences {
  const _Strip();
  @override
  Future<Result<List<String>>> read() async =>
      const Success(MacroStripPreferences.defaults);
  @override
  Future<Result<void>> write(List<String> symbols) async => const Success(null);
}

/// Só as velas: a página não pede mais nada daqui.
final class _Candles implements LiveMarketRepository {
  const _Candles(this.state);
  final MercadoState state;

  static const _levels = {
    '^BVSP': 131420.0,
    '^GSPC': 5982.4,
    'USDBRL=X': 5.72,
    'IFIX.SA': 3348.1,
    'BTC-USD': 96450.0,
  };

  @override
  Future<Result<CandleSeriesEntity>> fetchCandles({
    required String symbol,
    String range = '6mo',
    String interval = '1d',
    MarketRead? read,
  }) async {
    if (state == MercadoState.loading) return Completer<Never>().future;
    if (state == MercadoState.failed) return const Err(NetworkFailure());
    final level = _levels[symbol] ?? 61.42;
    final now = DateTime.now().toUtc();
    final seed = symbol.length;
    double at(int i) =>
        level * (1 - (90 - i) * .0012 + math.sin((i + seed) / 7) * .03);
    return Success(
      CandleSeriesEntity(
        symbol: symbol,
        resolvedSymbol: symbol,
        name: symbol,
        exchange: 'B3',
        currency: 'BRL',
        range: range,
        interval: interval,
        isIntraday: false,
        clock: _clock(state),
        regularMarketPrice: at(90),
        changePct: 1.84,
        fetchedAt: now,
        bars: [
          for (var i = 0; i <= 90; i++)
            CandleBarEntity(
              time: now.millisecondsSinceEpoch ~/ 1000 - (90 - i) * 86400,
              open: at(i) * .996,
              high: at(i) * 1.012,
              low: at(i) * .985,
              close: at(i),
              volume: 18400000,
            ),
        ],
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _Quotes implements MarketQuotesRepository {
  const _Quotes(this.state);
  final MercadoState state;

  @override
  Future<Result<MarketQuotesBatchEntity>> fetchQuotes(
    List<String> tickers, {
    MarketRead? read,
  }) async {
    if (state == MercadoState.loading) return Completer<Never>().future;
    if (state == MercadoState.failed) return const Err(NetworkFailure());
    final now = DateTime.now().toUtc();
    return Success(
      MarketQuotesBatchEntity(
        quotes: {
          for (final (i, symbol) in tickers.indexed)
            symbol: LiveQuoteEntity(
              ticker: symbol,
              price: _Candles._levels[symbol] ?? 61.42,
              currency: symbol == 'BTC-USD' ? 'USD' : 'BRL',
              source: 'brapi',
              updatedAt: now,
              changePct: i.isEven ? 1.12 : -.38,
              clock: _clock(state),
            ),
        },
        liveCount: tickers.length,
        requestedCount: tickers.length,
        fetchedAt: now,
      ),
    );
  }

  @override
  Future<Result<List<MarketSearchItemEntity>>> searchSymbols(
    String query, {
    String? market,
    MarketRead? read,
  }) async => const Success([
    MarketSearchItemEntity(
      symbol: 'PETR4.SA',
      displayTicker: 'PETR4',
      name: 'Petrobras',
      exchange: 'B3',
      quoteType: 'EQUITY',
    ),
  ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
