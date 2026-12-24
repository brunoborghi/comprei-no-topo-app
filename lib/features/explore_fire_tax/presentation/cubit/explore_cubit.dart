import 'dart:convert';
import 'dart:async';

import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';

import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class ExploreState extends Equatable {
  const ExploreState({
    this.selectedClass,
    this.query = '',
    this.minDy = 0.0,
    this.maxPvp = 50.0,
    this.maxPl = 50.0,
    this.minRoe = 0.0,
    this.filteredItems = const [],
    this.allCatalogItems = const [],
    this.compareTickers = const [],
    this.sectors = const [],
    this.totalCount = 0,
    this.fiiItems = const [],
    this.isLoading = true,
    this.loadingFiis = false,
    this.failedFiis = false,
    this.fiiTotal = 0,
    this.catalogStatus = "",
    this.fiiStatus = "",
    this.fiiUnknown = 0,
    this.comparing = false,
    this.ratios = const {},
    this.errorMessage,
  });

  final AssetClass? selectedClass;
  final String query;
  final double minDy;
  final double maxPvp;
  final double maxPl;
  final double minRoe;
  final List<ScreenerSecurityEntity> filteredItems;
  final List<ScreenerSecurityEntity> allCatalogItems;
  final List<String> compareTickers;
  final List<String> sectors;
  final int totalCount;
  final List<ScreenerSecurityEntity> fiiItems;
  final bool isLoading, loadingFiis, failedFiis;
  final int fiiTotal;
  final String catalogStatus, fiiStatus;
  final int fiiUnknown;
  final bool comparing;
  final Map<String, CvmRatiosEntity> ratios;
  final String? errorMessage;

  List<ScreenerSecurityEntity> get compareSecurities {
    final pool = allCatalogItems.isNotEmpty ? allCatalogItems : filteredItems;
    final byTicker = <String, ScreenerSecurityEntity>{};
    final conflicts = <String>{};
    for (final s in pool) {
      if (byTicker[s.ticker] != null &&
          byTicker[s.ticker]!.identityKey != s.identityKey) {
        conflicts.add(s.ticker);
      }
      byTicker[s.ticker] = s;
    }
    byTicker.removeWhere((key, _) => conflicts.contains(key));
    return [for (final ticker in compareTickers) ?byTicker[ticker]];
  }

  @override
  List<Object?> get props => [
    selectedClass,
    query,
    minDy,
    maxPvp,
    maxPl,
    minRoe,
    filteredItems,
    allCatalogItems,
    compareTickers,
    sectors,
    totalCount,
    fiiItems,
    isLoading,
    loadingFiis,
    failedFiis,
    fiiTotal,
    catalogStatus,
    fiiStatus,
    fiiUnknown,
    comparing,
    ratios,
    errorMessage,
  ];

  ExploreState copyWith({
    AssetClass? selectedClass,
    bool clearClass = false,
    String? query,
    double? minDy,
    double? maxPvp,
    double? maxPl,
    double? minRoe,
    List<ScreenerSecurityEntity>? filteredItems,
    List<ScreenerSecurityEntity>? allCatalogItems,
    List<String>? compareTickers,
    List<String>? sectors,
    int? totalCount,
    List<ScreenerSecurityEntity>? fiiItems,
    bool? isLoading,
    bool? loadingFiis,
    bool? failedFiis,
    int? fiiTotal,
    String? catalogStatus,
    String? fiiStatus,
    int? fiiUnknown,
    bool? comparing,
    Map<String, CvmRatiosEntity>? ratios,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ExploreState(
      selectedClass: clearClass ? null : (selectedClass ?? this.selectedClass),
      query: query ?? this.query,
      minDy: minDy ?? this.minDy,
      maxPvp: maxPvp ?? this.maxPvp,
      maxPl: maxPl ?? this.maxPl,
      minRoe: minRoe ?? this.minRoe,
      filteredItems: filteredItems ?? this.filteredItems,
      allCatalogItems: allCatalogItems ?? this.allCatalogItems,
      compareTickers: compareTickers ?? this.compareTickers,
      sectors: sectors ?? this.sectors,
      totalCount: totalCount ?? this.totalCount,
      fiiItems: fiiItems ?? this.fiiItems,
      isLoading: isLoading ?? this.isLoading,
      loadingFiis: loadingFiis ?? this.loadingFiis,
      failedFiis: failedFiis ?? this.failedFiis,
      fiiTotal: fiiTotal ?? this.fiiTotal,
      catalogStatus: catalogStatus ?? this.catalogStatus,
      fiiStatus: fiiStatus ?? this.fiiStatus,
      fiiUnknown: fiiUnknown ?? this.fiiUnknown,
      comparing: comparing ?? this.comparing,
      ratios: ratios ?? this.ratios,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

@injectable
class ExploreCubit extends Cubit<ExploreState> {
  ExploreCubit(this._marketRepository, [this._intelligence])
    : super(const ExploreState()) {
    unawaited(loadCatalog());
  }

  final MarketQuotesRepository _marketRepository;
  final MarketIntelligenceRepository? _intelligence;
  int _comparisonRequest = 0;
  int _request = 0;
  String? _cursor, _fundCursor;
  int _page = 1, _fundPage = 1, _size = 60;
  Future<void> moreCatalog() => loadCatalog(page: _page + 1, limit: _size);
  // Compatibility with responses predating revision cursors.
  static bool _hasPage(int next, int size, int total) =>
      next <= 25 && (next - 1) * size.clamp(1, 60) < total;
  List<ScreenerSecurityEntity> _universe = const [];

  Future<void> loadCatalog({
    AssetClass? assetClass,
    bool clearClass = false,
    String? query,
    double? minDy,
    double? maxPvp,
    double? maxPl,
    double? minRoe,
    int page = 1,
    int limit = 60,
  }) async {
    final request = ++_request;
    _size = limit;
    if (page == 1) {
      _cursor = null;
      _page = 1;
    }
    var status = "";
    final nextClass = clearClass ? null : (assetClass ?? state.selectedClass);
    final nextQuery = query ?? state.query;
    final nextMinDy = minDy ?? state.minDy;
    final nextMaxPvp = maxPvp ?? state.maxPvp;
    final nextMaxPl = maxPl ?? state.maxPl;
    final nextMinRoe = minRoe ?? state.minRoe;

    final sameQuery =
        nextClass == state.selectedClass &&
        nextQuery == state.query &&
        nextMinDy == state.minDy &&
        nextMaxPvp == state.maxPvp &&
        nextMaxPl == state.maxPl &&
        nextMinRoe == state.minRoe;
    if (!sameQuery) _universe = const [];
    emit(
      state.copyWith(
        filteredItems: sameQuery ? state.filteredItems : const [],
        selectedClass: nextClass,
        clearClass: clearClass,
        query: nextQuery,
        minDy: nextMinDy,
        maxPvp: nextMaxPvp,
        maxPl: nextMaxPl,
        minRoe: nextMinRoe,
        isLoading: true,
        clearError: true,
      ),
    );

    final collected = <ScreenerSecurityEntity>[];
    var totalCount = 0;
    var sectors = state.sectors;
    String? error;
    var currentPage = page;
    do {
      final result = await _marketRepository.fetchCatalog(
        market: _mapAssetClassToMarket(nextClass),
        search: nextQuery.trim().isEmpty ? null : nextQuery.trim(),
        limit: limit,
        page: currentPage,
        cursor: _cursor,
      );
      if (isClosed || request != _request) return;
      var stop = false;
      result.fold(
        onSuccess: (catalogPage) {
          collected.addAll(catalogPage.items.map(_mapSearchItemToSecurity));
          totalCount = catalogPage.totalCount;
          status = catalogPage.status ?? "";
          if (status.isNotEmpty) {
            stop = true;
            if (status == "interrupted" || status == "expired") {
              error = "Consulta interrompida";
              return;
            }
            _cursor = catalogPage.nextCursor;
            _page = currentPage;
          }
          if (catalogPage.sectors.isNotEmpty) sectors = catalogPage.sectors;
          if (catalogPage.items.isEmpty && nextClass != AssetClass.fiis) {
            stop = true;
          }
        },
        onFailure: (failure) {
          error = failure.message;
          stop = true;
        },
      );
      if (stop) break;
      currentPage += 1;
    } while (_hasPage(currentPage, limit, totalCount));

    if (error != null) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: error,
          catalogStatus: status == "expired" ? "expired" : "interrupted",
        ),
      );
      return;
    }

    _universe = _mergeCatalogPool(page > 1 ? _universe : const [], collected);
    final filtered = _applyClientMetricsFilter(
      _universe,
      minDy: nextMinDy,
      maxPvp: nextMaxPvp,
      maxPl: nextMaxPl,
      minRoe: nextMinRoe,
    );
    emit(
      state.copyWith(
        filteredItems: filtered,
        allCatalogItems: _mergeCatalogPool(state.allCatalogItems, collected),
        sectors: sectors,
        totalCount: status.isEmpty ? collected.length : totalCount,
        catalogStatus: status.isEmpty && totalCount > 1500 ? "partial" : status,
        isLoading: false,
        clearError: true,
      ),
    );
    if (state.compareTickers.isNotEmpty) {
      unawaited(refreshComparison());
    }
  }

  int _fundRequest = 0;
  String _fundSearch = "";
  Future<void> loadFiis({bool append = false, String? search}) async {
    var status = "";
    var unknown = 0;
    if (append && (state.loadingFiis || state.fiiStatus != "continue")) return;
    final request = ++_fundRequest;
    final changed = search != null && search.trim() != _fundSearch;
    if (search != null) _fundSearch = search.trim();
    emit(
      state.copyWith(
        loadingFiis: true,
        failedFiis: false,
        fiiItems: changed ? const [] : null,
        fiiStatus: changed ? "" : null,
      ),
    );
    bool failed = false;
    final collected = <ScreenerSecurityEntity>[];
    var page = append ? _fundPage + 1 : 1;
    var total = 0;
    do {
      final result = await _marketRepository.fetchCatalog(
        market: 'fiis',
        limit: 60,
        page: page,
        cursor: append ? _fundCursor : null,
        search: _fundSearch.isEmpty ? null : _fundSearch,
      );
      if (isClosed || request != _fundRequest) return;
      var stop = false;
      result.fold(
        onSuccess: (catalogPage) {
          collected.addAll(catalogPage.items.map(_mapSearchItemToSecurity));
          total = catalogPage.totalCount;
          status = catalogPage.status ?? "";
          unknown = catalogPage.unknownCount;
          if (status.isNotEmpty) {
            stop = true;
            if (status == "interrupted" || status == "expired") {
              failed = true;
              return;
            }
            _fundCursor = catalogPage.nextCursor;
            _fundPage = page;
          }
        },
        onFailure: (_) {
          failed = true;
          stop = true;
        },
      );
      if (stop) break;
      page += 1;
    } while (_hasPage(page, 60, total));

    if (failed) {
      emit(
        state.copyWith(
          loadingFiis: false,
          failedFiis: true,
          fiiStatus: status == "expired" ? "expired" : "interrupted",
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        allCatalogItems: _mergeCatalogPool(state.allCatalogItems, collected),
        fiiItems: _mergeCatalogPool(
          append ? state.fiiItems : const [],
          collected,
        ),
        loadingFiis: false,
        fiiTotal: total,
        fiiStatus: status.isEmpty && total > 1500 ? "partial" : status,
        fiiUnknown: unknown,
      ),
    );
  }

  Future<DynamicAssetProfileEntity?> loadAssetProfile(String ticker) async {
    final res = await _marketRepository.fetchAssetProfile(ticker);
    return res.dataOrNull;
  }

  void setFilters({
    AssetClass? assetClass,
    bool clearClass = false,
    String? query,
    double? minDy,
    double? maxPvp,
    double? maxPl,
    double? minRoe,
  }) {
    final metricsOnly =
        assetClass == null &&
        !clearClass &&
        query == null &&
        (minDy != null || maxPvp != null || maxPl != null || minRoe != null);
    if (metricsOnly && _universe.isNotEmpty && !state.isLoading) {
      final next = state.copyWith(
        minDy: minDy,
        maxPvp: maxPvp,
        maxPl: maxPl,
        minRoe: minRoe,
      );
      emit(
        next.copyWith(
          filteredItems: _applyClientMetricsFilter(
            _universe,
            minDy: next.minDy,
            maxPvp: next.maxPvp,
            maxPl: next.maxPl,
            minRoe: next.minRoe,
          ),
        ),
      );
      return;
    }
    unawaited(
      loadCatalog(
        assetClass: assetClass,
        clearClass: clearClass,
        query: query,
        minDy: minDy,
        maxPvp: maxPvp,
        maxPl: maxPl,
        minRoe: minRoe,
      ),
    );
  }

  Future<void> refreshComparison({bool force = false}) async {
    final request = ++_comparisonRequest;
    final selected = state.compareSecurities;
    emit(state.copyWith(comparing: selected.isNotEmpty));
    if (selected.isEmpty) return;
    final ratios = <String, CvmRatiosEntity>{};
    final repo = _intelligence;
    Future<void> financials(ScreenerSecurityEntity security) async {
      if (repo == null ||
          security.assetClass != AssetClass.acoesBr ||
          !RegExp(r'^[A-Z]{4}\d{1,2}$').hasMatch(security.ticker)) {
        return;
      }
      try {
        final data = await repo.getCvmFinancials(security.ticker);
        if (data == null ||
            data.ticker != security.ticker ||
            !const {'dump', 'dadosdemercado_api'}.contains(data.source)) {
          return;
        }
        final r = data.ratios;
        if (r.fiscalYear != null) {
          ratios[security.ticker] = r;
          return;
        }
        final rows = data.incomes.reversed.take(6).toList();
        final fullPeriod =
            rows.length == 6 &&
            rows.asMap().entries.every(
              (e) => e.value.year == rows.first.year - e.key,
            );
        // Old dumps have no independent ROIC observation.
        ratios[security.ticker] = CvmRatiosEntity(
          fiscalYear: r.fiscalYear,
          reasons: r.reasons,
          roePct: r.roePct,
          roicPct: data.source == 'dump' ? null : r.roicPct,
          netMarginPct: r.netMarginPct,
          ebitdaMarginPct: r.ebitdaMarginPct,
          netDebtToEbitda: r.netDebtToEbitda,
          currentLiquidity: r.currentLiquidity,
          cagrRevenue5yPct: fullPeriod && rows.every((r) => r.revenueBn > 0)
              ? r.cagrRevenue5yPct
              : null,
          cagrNetIncome5yPct: fullPeriod && rows.every((r) => r.netIncomeBn > 0)
              ? r.cagrNetIncome5yPct
              : null,
        );
      } on Exception {
        // CVM is optional. Preserve the quote and allow an explicit retry.
      }
    }

    await Future.wait([
      hydrateProfiles(state.compareTickers, force: force),
      ...selected
          .where((s) => force || !state.ratios.containsKey(s.ticker))
          .map(financials),
    ]);
    if (!isClosed && request == _comparisonRequest) {
      emit(
        state.copyWith(
          comparing: false,
          ratios: {...state.ratios}
            ..removeWhere(
              (key, _) => force && state.compareTickers.contains(key),
            )
            ..addAll(ratios),
        ),
      );
    }
  }

  void toggleCompareTicker(String ticker) {
    final upper = ticker.toUpperCase();
    final current = List<String>.from(state.compareTickers);
    if (current.contains(upper)) {
      current.remove(upper);
    } else if (current.length < 4) {
      current.add(upper);
    }

    emit(state.copyWith(compareTickers: current));
    unawaited(refreshComparison());
  }

  void setCompareTickers(List<String> tickers) {
    final clean = tickers
        .map((t) => t.trim().toUpperCase())
        .where((t) => t.isNotEmpty)
        .toSet()
        .take(4)
        .toList(growable: false);

    emit(state.copyWith(compareTickers: clean));
    unawaited(refreshComparison());
  }

  String _mapAssetClassToMarket(AssetClass? assetClass) {
    if (assetClass == null) return 'todos';
    return switch (assetClass) {
      AssetClass.etfs => 'etfs',
      AssetClass.acoesBr => 'acoes',
      AssetClass.fiis => 'fiis',
      AssetClass.bdrs => 'bdrs',
      AssetClass.stocksEua => 'eua',
      AssetClass.cripto => 'cripto',
      AssetClass.tesouro ||
      AssetClass.rendaFixa ||
      AssetClass.previdenciaOutros => 'todos',
    };
  }

  AssetClass _parseAssetClass(MarketSearchItemEntity item) {
    final raw = item.assetClass.toLowerCase();
    final qt = item.quoteType.toLowerCase();
    if (raw.contains('fii')) return AssetClass.fiis;
    if (raw.contains('cripto') || qt == 'cryptocurrency') {
      return AssetClass.previdenciaOutros;
    }
    if (raw.contains('eua') ||
        raw.contains('stock') ||
        item.currency == 'USD') {
      return AssetClass.stocksEua;
    }
    if (raw.contains('tesouro')) return AssetClass.tesouro;
    if (raw.contains('renda fixa')) return AssetClass.rendaFixa;
    if (raw.contains('prev')) return AssetClass.previdenciaOutros;
    return AssetClass.acoesBr;
  }

  ScreenerSecurityEntity _mapSearchItemToSecurity(MarketSearchItemEntity item) {
    final ticker = item.displayTicker.trim().toUpperCase();
    final now = DateTime.now().toUtc();
    final trace = item.trace;
    final price = trace == null ? item.price : trace.value('price', now);
    return ScreenerSecurityEntity(
      ticker: ticker,
      catalogTrace: trace,
      listingKey:
          trace?.instrumentId ??
          jsonEncode([
            item.exchange,
            item.currency,
            item.quoteType,
            item.assetClass,
            item.symbol,
          ]),
      name: item.name.isNotEmpty ? item.name : ticker,
      assetClass: _parseAssetClass(item),
      sector: item.sector.isNotEmpty ? item.sector : 'Mercado Geral',
      price: price ?? 0.0,
      change: trace == null ? item.changePct : trace.value('changePct', now),
      unavailable: {
        if (price == null) ScreenerMetric.price,
        ScreenerMetric.pl,
        ScreenerMetric.pvp,
        ScreenerMetric.dy,
        ScreenerMetric.roe,
      },
      pl: 0.0,
      pvp: 0.0,
      dyPct: 0.0,
      roePct: 0.0,
      annualVolatilityPct: null,
      beta: null,
      fiiSegment:
          ['', 'fii', 'fiis'].contains(item.sector.trim().toLowerCase()) ||
              item.sector.toLowerCase().contains('miscellaneous')
          ? null
          : item.sector,
      dailyLiquidityM: null,
    );
  }

  ScreenerSecurityEntity _mergeProfile(
    ScreenerSecurityEntity item,
    DynamicAssetProfileEntity profile,
  ) {
    final fundamentals = profile.fundamentals;
    final lastDividend =
        profile.events
            .where((e) => e.amountPerShare != null && e.amountPerShare! > 0)
            .toList()
          ..sort((a, b) => b.exDate.compareTo(a.exDate));
    return ScreenerSecurityEntity(
      ticker: item.ticker,
      catalogTrace: item.catalogTrace,
      listingKey: item.listingKey,
      name: profile.name.isNotEmpty ? profile.name : item.name,
      assetClass: item.assetClass,
      sector: profile.sector.trim().isNotEmpty ? profile.sector : item.sector,
      price: profile.priceAvailable ? profile.price : item.price,
      // Profile change may use the start of a historical chart. Keep the daily catalog change.
      change: item.change,
      low52: (profile.fiftyTwoWeekLow ?? 0) > 0
          ? profile.fiftyTwoWeekLow
          : item.low52,
      high52: (profile.fiftyTwoWeekHigh ?? 0) > 0
          ? profile.fiftyTwoWeekHigh
          : item.high52,
      lpa: fundamentals.lpa ?? item.lpa,
      vpa: fundamentals.vpa ?? item.vpa,
      marketCapBi: fundamentals.valorMercadoBi ?? item.marketCapBi,
      unavailable: {
        ...item.unavailable.where(
          (key) => switch (key) {
            ScreenerMetric.price => !profile.priceAvailable,
            ScreenerMetric.pl => fundamentals.pl == null,
            ScreenerMetric.pvp => fundamentals.pvp == null,
            ScreenerMetric.dy =>
              profile.dy12m == null && fundamentals.dividendYieldPct == null,
            ScreenerMetric.roe => fundamentals.roePct == null,
          },
        ),
      },
      pl: fundamentals.pl ?? item.pl,
      pvp: fundamentals.pvp ?? item.pvp,
      dyPct: profile.dy12m ?? fundamentals.dividendYieldPct ?? item.dyPct,
      roePct: fundamentals.roePct ?? item.roePct,
      evEbitda: item.evEbitda,
      roicPct: item.roicPct,
      netMarginPct: item.netMarginPct,
      debtEbitda: item.debtEbitda,
      cagrRev5yPct: item.cagrRev5yPct,
      cagrNet5yPct: item.cagrNet5yPct,
      annualVolatilityPct: item.annualVolatilityPct,
      beta: item.beta,
      fiiSegment: item.fiiSegment,
      vacancyPct: item.vacancyPct,
      capRatePct: item.capRatePct,
      lastDividendBrl: lastDividend.isEmpty
          ? item.lastDividendBrl
          : lastDividend.first.amountPerShare,
      dailyLiquidityM: fundamentals.liquidezMediaM ?? item.dailyLiquidityM,
    );
  }

  Future<void> hydrateProfiles(
    Iterable<String> tickers, {
    bool force = false,
  }) async {
    final wanted = tickers
        .map((t) => t.trim().toUpperCase())
        .where((t) => t.isNotEmpty)
        .toSet();
    if (wanted.isEmpty) return;
    final updates = <String, ScreenerSecurityEntity>{};
    final pending = <String>[];
    bool ambiguous(String ticker) =>
        [...state.filteredItems, ...state.fiiItems, ...state.allCatalogItems]
            .where((item) => item.ticker == ticker)
            .map((item) => item.identityKey)
            .toSet()
            .length >
        1;
    for (final ticker in wanted) {
      final current = [
        ...state.filteredItems,
        ...state.fiiItems,
        ...state.allCatalogItems,
      ].where((item) => item.ticker == ticker).firstOrNull;
      if (current == null || ambiguous(ticker)) continue;
      if (!force && current.unavailable.isEmpty) continue;
      pending.add(ticker);
    }
    for (var i = 0; i < pending.length; i += 4) {
      final chunk = pending.skip(i).take(4);
      final profiles = await Future.wait(chunk.map(loadAssetProfile));
      if (isClosed) return;
      for (final profile in profiles) {
        if (profile == null) continue;
        final ticker = profile.ticker.trim().toUpperCase();
        final current = [
          ...state.filteredItems,
          ...state.fiiItems,
          ...state.allCatalogItems,
        ].where((item) => item.ticker == ticker).firstOrNull;
        if (current == null || ambiguous(ticker)) continue;
        updates[current.identityKey] = _mergeProfile(current, profile);
      }
    }
    if (updates.isEmpty || isClosed) return;
    ScreenerSecurityEntity apply(ScreenerSecurityEntity item) =>
        updates[item.identityKey] ?? item;
    _universe = _universe.map(apply).toList(growable: false);
    final merged = state.copyWith(
      filteredItems: state.filteredItems.map(apply).toList(growable: false),
      allCatalogItems: state.allCatalogItems.map(apply).toList(growable: false),
      fiiItems: state.fiiItems.map(apply).toList(growable: false),
    );
    emit(
      merged.copyWith(
        filteredItems: _applyClientMetricsFilter(
          _universe,
          minDy: merged.minDy,
          maxPvp: merged.maxPvp,
          maxPl: merged.maxPl,
          minRoe: merged.minRoe,
        ),
      ),
    );
  }

  List<ScreenerSecurityEntity> _applyClientMetricsFilter(
    List<ScreenerSecurityEntity> items, {
    required double minDy,
    required double maxPvp,
    required double maxPl,
    required double minRoe,
  }) {
    if (minDy <= 0 && maxPvp >= 50 && maxPl >= 50 && minRoe <= 0) {
      return items;
    }
    return items
        .where((item) {
          return matchesExploreMetrics(
            item,
            minDy: minDy,
            maxPvp: maxPvp,
            maxPl: maxPl,
            minRoe: minRoe,
          );
        })
        .toList(growable: false);
  }

  List<ScreenerSecurityEntity> _mergeCatalogPool(
    List<ScreenerSecurityEntity> existing,
    List<ScreenerSecurityEntity> incoming,
  ) {
    final map = <String, ScreenerSecurityEntity>{
      for (final item in existing) item.identityKey: item,
      for (final item in incoming) item.identityKey: item,
    };
    return map.values.toList(growable: false);
  }
}

bool matchesExploreMetrics(
  ScreenerSecurityEntity item, {
  required double minDy,
  required double maxPvp,
  required double maxPl,
  required double minRoe,
}) {
  if (minDy > 0 && item.dyPct < minDy) return false;
  if (maxPvp < 50 && item.pvp > 0 && item.pvp > maxPvp) return false;
  if (maxPl < 50 && item.pl > 0 && item.pl > maxPl) return false;
  if (minRoe > 0 && item.roePct > 0 && item.roePct < minRoe) {
    return false;
  }
  return true;
}
