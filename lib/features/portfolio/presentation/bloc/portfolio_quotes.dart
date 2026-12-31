import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/quote_markets.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'portfolio_session.dart';

final class PortfolioQuotes {
  PortfolioQuotes(
    this.session,
    this._marketQuotesRepository,
    this._valuationService,
  );
  final PortfolioSession session;
  final MarketQuotesRepository _marketQuotesRepository;
  final PortfolioValuationService _valuationService;

  /// A API aceita até 105 por pedido.
  static const int _quoteChunkSize = 100;
  static const List<String> _nonListedPrefixes = [
    'RDB-',
    'PREV-',
    'TESOURO-',
    'TD-',
    'CDB-',
    'LCI-',
    'LCA-',
  ];

  String _lastAutoQuotesKey = '';
  bool _hydrationPrimed = false;
  final Set<String> knownListedTickers = <String>{};

  static bool isListedQuoteAsset(AssetClass assetClass, String ticker) {
    if (assetClass == AssetClass.rendaFixa ||
        assetClass == AssetClass.tesouro ||
        assetClass == AssetClass.previdenciaOutros) {
      return false;
    }
    final upper = ticker.trim().toUpperCase();
    if (upper.isEmpty) return false;
    return !_nonListedPrefixes.any(upper.startsWith);
  }

  void reset() {
    _lastAutoQuotesKey = '';
    _hydrationPrimed = false;
    knownListedTickers.clear();
  }

  Set<String> observe(PortfolioSnapshot rawSnapshot) {
    final listedTickers =
        rawSnapshot.assets
            .where(
              (a) =>
                  !a.isCustomCurveAsset &&
                  isListedQuoteAsset(a.assetClass, a.ticker),
            )
            .map((a) => a.ticker.trim().toUpperCase())
            .toSet()
            .toList()
          ..sort();
    final autoKey = '${session.state.ownerId}|${listedTickers.join(',')}';
    if (listedTickers.isNotEmpty && autoKey != _lastAutoQuotesKey) {
      _lastAutoQuotesKey = autoKey;
      session.add(const PortfolioLiveQuotesRequested());
    }

    final listedSet = listedTickers.toSet();
    var hydrating = session.state.hydratingTickers;
    if (!_hydrationPrimed) {
      _hydrationPrimed = true;
      knownListedTickers
        ..clear()
        ..addAll(listedSet);
    } else {
      final fresh = listedSet.difference(knownListedTickers).toList();
      knownListedTickers.addAll(listedSet);
      if (fresh.isNotEmpty) {
        hydrating = {...hydrating, ...fresh};
        session.add(
          PortfolioListedAssetsHydrationRequested(fresh, epoch: session.epoch),
        );
      }
    }

    return hydrating;
  }

  int? _refreshingEpoch;

  Future<void> refresh(
    PortfolioLiveQuotesRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    if (session.state.summary == null ||
        session.state.readFailed ||
        session.state.readInProgress ||
        session.state.status == PortfolioLoadStatus.refreshing) {
      return;
    }
    final epoch = session.epoch;
    if (_refreshingEpoch == epoch || session.isClosed()) return;
    _refreshingEpoch = epoch;
    try {
      await _refresh(event, epoch, emit);
    } finally {
      if (_refreshingEpoch == epoch) _refreshingEpoch = null;
    }
  }

  Future<void> _refresh(
    PortfolioLiveQuotesRequested event,
    int epoch,
    Emitter<PortfolioState> emit,
  ) async {
    final markets = event.markets;
    final requestTickers = <String>{
      for (final asset in session.state.snapshot.assets)
        if (!asset.isCustomCurveAsset &&
            isListedQuoteAsset(asset.assetClass, asset.ticker) &&
            (markets?.contains(QuoteMarkets.ofAsset(asset)) ?? true))
          asset.ticker.trim().toUpperCase(),
      for (final symbol in [...QuoteMarkets.benchmarks, ...event.symbols])
        if (markets?.contains(MarketKind.of(symbol)) ?? true)
          symbol.trim().toUpperCase(),
    };
    if (requestTickers.isEmpty) return;

    emit(
      session.state.copyWith(
        status: session.state.summary != null
            ? PortfolioLoadStatus.refreshing
            : PortfolioLoadStatus.loading,
        clearError: true,
      ),
    );

    // A read replaces what it asked for, including omitted symbols. The quotes
    // of the markets left out stay as they were.
    final mergedQuotes = <String, LiveQuoteEntity>{
      if (markets != null)
        for (final entry in session.state.liveQuotes.entries)
          if (!requestTickers.contains(entry.key)) entry.key: entry.value,
    };
    DateTime? latestFetchedAt;
    var anySuccess = false;

    for (var i = 0; i < requestTickers.length; i += _quoteChunkSize) {
      final chunk = requestTickers
          .skip(i)
          .take(_quoteChunkSize)
          .toList(growable: false);
      final result = await _marketQuotesRepository.fetchQuotes(chunk);
      if (epoch != session.epoch || session.isClosed() || emit.isDone) return;
      result.fold(
        onSuccess: (batch) {
          anySuccess = true;
          mergedQuotes.addAll(batch.quotes);
          latestFetchedAt = batch.fetchedAt;
        },
        onFailure: (_) {},
      );
    }

    if (epoch != session.epoch ||
        emit.isDone ||
        session.state.readFailed ||
        session.state.readInProgress ||
        session.state.status != PortfolioLoadStatus.refreshing) {
      return;
    }
    final enriched = apply(session.state.snapshot, mergedQuotes);
    emit(
      session.state.copyWith(
        status: PortfolioLoadStatus.ready,
        snapshot: enriched,
        summary: _valuationService.computeSummary(enriched),
        liveQuotes: mergedQuotes,
        isLiveMarketConnected: mergedQuotes.values.any(
          (quote) => quote.clock['operational'] == true,
        ),
        lastQuotesUpdatedAt: latestFetchedAt,
        quotesSettled: true,
        clearError: anySuccess,
      ),
    );
  }

  Future<void> hydrate(
    PortfolioListedAssetsHydrationRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    final epoch = session.epoch;
    if (session.isClosed() ||
        emit.isDone ||
        (event.epoch != null && event.epoch != epoch)) {
      return;
    }
    final tickers = event.tickers
        .map((t) => t.trim().toUpperCase())
        .where((t) => t.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (tickers.isEmpty) return;

    emit(
      session.state.copyWith(
        hydratingTickers: {...session.state.hydratingTickers, ...tickers},
      ),
    );

    final quotesResult = await _marketQuotesRepository.fetchQuotes(tickers);
    if (epoch != session.epoch || emit.isDone) return;
    quotesResult.fold(
      onSuccess: (batch) {
        final merged = <String, LiveQuoteEntity>{
          ...session.state.liveQuotes,
          ...batch.quotes,
        };
        final enriched = apply(session.state.snapshot, merged);
        emit(
          session.state.copyWith(
            snapshot: enriched,
            summary: _valuationService.computeSummary(enriched),
            liveQuotes: merged,
            lastQuotesUpdatedAt: batch.fetchedAt,
          ),
        );
      },
      onFailure: (_) {},
    );

    for (final ticker in tickers) {
      final profileResult = await _marketQuotesRepository.fetchAssetProfile(
        ticker,
      );
      if (epoch != session.epoch || emit.isDone) return;
      profileResult.fold(
        onSuccess: (profile) {
          final assets = [
            for (final asset in session.state.snapshot.assets)
              if (asset.ticker.trim().toUpperCase() == ticker)
                asset.copyWith(
                  name: asset.name.trim().isEmpty ? profile.name : asset.name,
                  sector:
                      asset.sector.trim().isEmpty || asset.sector == 'Importado'
                      ? profile.sector
                      : asset.sector,
                  dy12m: asset.dy12m ?? profile.dy12m,
                  currentPrice:
                      asset.pricing != null ||
                          !asset.effectiveDisplayProfile.hasUnitPrice ||
                          asset.currentPrice > 0 ||
                          !profile.priceAvailable
                      ? asset.currentPrice
                      : profile.price,
                )
              else
                asset,
          ];
          final snapshot = session.state.snapshot.copyWith(assets: assets);
          emit(
            session.state.copyWith(
              snapshot: snapshot,
              summary: _valuationService.computeSummary(snapshot),
            ),
          );
        },
        onFailure: (_) {},
      );
    }
    final events = await _marketQuotesRepository.fetchCorporateEvents(tickers);

    if (epoch != session.epoch || emit.isDone) return;
    // The attempt is over either way: a ticker whose quote and profile both
    // failed must not stay "syncing" forever.
    final remaining = {...session.state.hydratingTickers}..removeAll(tickers);
    emit(session.state.copyWith(hydratingTickers: remaining));
    final snapshot = session.state.snapshot;
    final batch = events.dataOrNull;
    final current =
        session.state.isAuthenticated &&
        snapshot.revision != null &&
        snapshot.projectionRevision == snapshot.revision;
    // A confirmed projection and a complete, empty event response need no
    // financial command or second full read. Keep the legacy recovery path.
    if (current &&
        batch != null &&
        batch.tickersCount == tickers.length &&
        batch.totalEvents == 0 &&
        batch.eventsByTicker.values.every((events) => events.isEmpty)) {
      return;
    }
    session.add(const PortfolioReconcileRequested(silent: true));
  }

  PortfolioSnapshot apply(
    PortfolioSnapshot rawSnapshot,
    Map<String, LiveQuoteEntity> quotes,
  ) {
    final quoteInputs = <String, QuoteUpdateInput>{
      for (final entry in quotes.entries)
        if (entry.value.clock['operational'] == true ||
            entry.value.source == 'brapi' ||
            entry.value.source == 'yahoo')
          entry.key.toUpperCase(): QuoteUpdateInput(
            price: entry.value.price,
            operational: entry.value.clock['operational'] == true,
            changePct: switch (entry.value.clock['previousClose']) {
              num previous when previous.isFinite && previous > 0 =>
                entry.value.changePct,
              _ => null,
            },
            currency: entry.value.currency,
            label: 'Ao vivo (${entry.value.source})',
          ),
    };

    final fx = quoteInputs['USDBRL=X'];
    final usdRate = fx != null && fx.operational ? fx.price : null;
    final updatedAssets = _valuationService.applyLiveQuotes(
      // Never carry an old daily move from a stored position into a new pulse.
      assets: [
        for (final asset in rawSnapshot.assets)
          if (asset.dailyChangePct != null || asset.priceChangePct != 0)
            asset.copyWith(clearDailyChange: true, priceChangePct: 0)
          else
            asset,
      ],
      quotes: quoteInputs,
      usdBrlRate: usdRate,
    );

    return rawSnapshot.copyWith(assets: updatedAssets);
  }
}
