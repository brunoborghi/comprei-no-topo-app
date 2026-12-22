import 'dart:async';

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
    this.filteredItems = const [],
    this.allCatalogItems = const [],
    this.compareTickers = const [],
    this.sectors = const [],
    this.totalCount = 0,
    this.fiiItems = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final AssetClass? selectedClass;
  final String query;
  final double minDy;
  final double maxPvp;
  final List<ScreenerSecurityEntity> filteredItems;
  final List<ScreenerSecurityEntity> allCatalogItems;
  final List<String> compareTickers;
  final List<String> sectors;
  final int totalCount;
  final List<ScreenerSecurityEntity> fiiItems;
  final bool isLoading;
  final String? errorMessage;

  List<ScreenerSecurityEntity> get compareSecurities {
    final pool = allCatalogItems.isNotEmpty ? allCatalogItems : filteredItems;
    return pool
        .where((s) => compareTickers.contains(s.ticker))
        .toList(growable: false);
  }

  @override
  List<Object?> get props => [
        selectedClass,
        query,
        minDy,
        maxPvp,
        filteredItems,
        allCatalogItems,
        compareTickers,
        sectors,
        totalCount,
        fiiItems,
        isLoading,
        errorMessage,
      ];
}

@injectable
class ExploreCubit extends Cubit<ExploreState> {
  ExploreCubit(this._marketRepository) : super(const ExploreState()) {
    unawaited(loadCatalog());
  }

  final MarketQuotesRepository _marketRepository;

  Future<void> loadCatalog({
    AssetClass? assetClass,
    bool clearClass = false,
    String? query,
    double? minDy,
    double? maxPvp,
    int page = 1,
    int limit = 60,
  }) async {
    final nextClass = clearClass ? null : (assetClass ?? state.selectedClass);
    final nextQuery = query ?? state.query;
    final nextMinDy = minDy ?? state.minDy;
    final nextMaxPvp = maxPvp ?? state.maxPvp;

    emit(
      ExploreState(
        selectedClass: nextClass,
        query: nextQuery,
        minDy: nextMinDy,
        maxPvp: nextMaxPvp,
        filteredItems: state.filteredItems,
        allCatalogItems: state.allCatalogItems,
        compareTickers: state.compareTickers,
        sectors: state.sectors,
        totalCount: state.totalCount,
        fiiItems: state.fiiItems,
        isLoading: true,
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
      );
      if (isClosed) return;
      var stop = false;
      result.fold(
        onSuccess: (catalogPage) {
          collected.addAll(catalogPage.items.map(_mapSearchItemToSecurity));
          totalCount = catalogPage.totalCount;
          if (catalogPage.sectors.isNotEmpty) sectors = catalogPage.sectors;
          if (catalogPage.items.isEmpty) stop = true;
        },
        onFailure: (failure) {
          error = failure.message;
          stop = true;
        },
      );
      if (stop) break;
      currentPage += 1;
    } while (collected.length < totalCount && currentPage <= 10);

    if (error != null && collected.isEmpty) {
      emit(
        ExploreState(
          selectedClass: nextClass,
          query: nextQuery,
          minDy: nextMinDy,
          maxPvp: nextMaxPvp,
          filteredItems: const [],
          allCatalogItems: state.allCatalogItems,
          compareTickers: state.compareTickers,
          sectors: state.sectors,
          totalCount: state.totalCount,
          fiiItems: state.fiiItems,
          isLoading: false,
          errorMessage: error,
        ),
      );
      return;
    }

    final filtered = _applyClientMetricsFilter(
      collected,
      minDy: nextMinDy,
      maxPvp: nextMaxPvp,
    );
    emit(
      ExploreState(
        selectedClass: nextClass,
        query: nextQuery,
        minDy: nextMinDy,
        maxPvp: nextMaxPvp,
        filteredItems: filtered,
        allCatalogItems: _mergeCatalogPool(state.allCatalogItems, collected),
        compareTickers: state.compareTickers,
        sectors: sectors,
        totalCount: totalCount == 0 ? collected.length : totalCount,
        fiiItems: state.fiiItems,
        isLoading: false,
      ),
    );
  }

  Future<void> loadFiis() async {
    final collected = <ScreenerSecurityEntity>[];
    var page = 1;
    var total = 0;
    do {
      final result = await _marketRepository.fetchCatalog(
        market: 'fiis',
        limit: 60,
        page: page,
      );
      if (isClosed) return;
      var stop = false;
      result.fold(
        onSuccess: (catalogPage) {
          collected.addAll(catalogPage.items.map(_mapSearchItemToSecurity));
          total = catalogPage.totalCount;
          if (catalogPage.items.isEmpty) stop = true;
        },
        onFailure: (_) => stop = true,
      );
      if (stop) break;
      page += 1;
    } while (collected.length < total && page <= 10);

    emit(
      ExploreState(
        selectedClass: state.selectedClass,
        query: state.query,
        minDy: state.minDy,
        maxPvp: state.maxPvp,
        filteredItems: state.filteredItems,
        allCatalogItems: _mergeCatalogPool(state.allCatalogItems, collected),
        compareTickers: state.compareTickers,
        sectors: state.sectors,
        totalCount: state.totalCount,
        fiiItems: collected,
        isLoading: false,
        errorMessage: state.errorMessage,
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
  }) {
    unawaited(
      loadCatalog(
        assetClass: assetClass,
        clearClass: clearClass,
        query: query,
        minDy: minDy,
        maxPvp: maxPvp,
      ),
    );
  }

  void toggleCompareTicker(String ticker) {
    final upper = ticker.toUpperCase();
    final current = List<String>.from(state.compareTickers);
    if (current.contains(upper)) {
      current.remove(upper);
    } else if (current.length < 4) {
      current.add(upper);
    }

    emit(
      ExploreState(
        selectedClass: state.selectedClass,
        query: state.query,
        minDy: state.minDy,
        maxPvp: state.maxPvp,
        filteredItems: state.filteredItems,
        allCatalogItems: state.allCatalogItems,
        compareTickers: current,
        sectors: state.sectors,
        totalCount: state.totalCount,
        fiiItems: state.fiiItems,
        isLoading: state.isLoading,
        errorMessage: state.errorMessage,
      ),
    );
    unawaited(hydrateProfiles(current));
  }

  void setCompareTickers(List<String> tickers) {
    final clean = tickers
        .map((t) => t.trim().toUpperCase())
        .where((t) => t.isNotEmpty)
        .toSet()
        .take(4)
        .toList(growable: false);

    emit(
      ExploreState(
        selectedClass: state.selectedClass,
        query: state.query,
        minDy: state.minDy,
        maxPvp: state.maxPvp,
        filteredItems: state.filteredItems,
        allCatalogItems: state.allCatalogItems,
        compareTickers: clean,
        sectors: state.sectors,
        totalCount: state.totalCount,
        fiiItems: state.fiiItems,
        isLoading: state.isLoading,
        errorMessage: state.errorMessage,
      ),
    );
    unawaited(hydrateProfiles(clean));
  }

  String _mapAssetClassToMarket(AssetClass? assetClass) {
    if (assetClass == null) return 'todos';
    return switch (assetClass) {
      AssetClass.acoesBr => 'acoes',
      AssetClass.fiis => 'fiis',
      AssetClass.bdrs => 'bdrs',
      AssetClass.stocksEua => 'eua',
      AssetClass.cripto => 'cripto',
      AssetClass.tesouro ||
      AssetClass.rendaFixa ||
      AssetClass.previdenciaOutros =>
        'todos',
    };
  }

  AssetClass _parseAssetClass(MarketSearchItemEntity item) {
    final raw = item.assetClass.toLowerCase();
    final qt = item.quoteType.toLowerCase();
    if (raw.contains('fii')) return AssetClass.fiis;
    if (raw.contains('cripto') || qt == 'cryptocurrency') {
      return AssetClass.previdenciaOutros;
    }
    if (raw.contains('eua') || raw.contains('stock') || item.currency == 'USD') {
      return AssetClass.stocksEua;
    }
    if (raw.contains('tesouro')) return AssetClass.tesouro;
    if (raw.contains('renda fixa')) return AssetClass.rendaFixa;
    if (raw.contains('prev')) return AssetClass.previdenciaOutros;
    return AssetClass.acoesBr;
  }

  ScreenerSecurityEntity _mapSearchItemToSecurity(MarketSearchItemEntity item) {
    final ticker = item.displayTicker.trim().toUpperCase();
    return ScreenerSecurityEntity(
      ticker: ticker,
      name: item.name.isNotEmpty ? item.name : ticker,
      assetClass: _parseAssetClass(item),
      sector: item.sector.isNotEmpty ? item.sector : 'Mercado Geral',
      price: item.price ?? 0.0,
      pl: 0.0,
      pvp: 0.0,
      dyPct: 0.0,
      roePct: 0.0,
      annualVolatilityPct: null,
      beta: null,
      fiiSegment: item.sector.trim().isEmpty ||
              item.sector.toLowerCase().contains('miscellaneous')
          ? null
          : item.sector,
      dailyLiquidityM:
          item.volume != null ? (item.volume! / 1000000.0) : null,
    );
  }

  ScreenerSecurityEntity _mergeProfile(
    ScreenerSecurityEntity item,
    DynamicAssetProfileEntity profile,
  ) {
    final fundamentals = profile.fundamentals;
    final lastDividend = profile.events
        .where((e) => e.amountPerShare != null && e.amountPerShare! > 0)
        .toList()
      ..sort((a, b) => b.exDate.compareTo(a.exDate));
    return ScreenerSecurityEntity(
      ticker: item.ticker,
      name: profile.name.isNotEmpty ? profile.name : item.name,
      assetClass: item.assetClass,
      sector: profile.sector.trim().isNotEmpty ? profile.sector : item.sector,
      price: profile.price > 0 ? profile.price : item.price,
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

  Future<void> hydrateProfiles(Iterable<String> tickers) async {
    final wanted = tickers
        .map((t) => t.trim().toUpperCase())
        .where((t) => t.isNotEmpty)
        .toSet();
    if (wanted.isEmpty) return;
    final updates = <String, ScreenerSecurityEntity>{};
    final pending = <String>[];
    for (final ticker in wanted) {
      final current = [
        ...state.filteredItems,
        ...state.fiiItems,
        ...state.allCatalogItems,
      ].where((item) => item.ticker == ticker).firstOrNull;
      if (current == null) continue;
      if (current.pl > 0 || current.pvp > 0 || current.dyPct > 0) continue;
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
        if (current == null) continue;
        updates[ticker] = _mergeProfile(current, profile);
      }
    }
    if (updates.isEmpty || isClosed) return;
    ScreenerSecurityEntity apply(ScreenerSecurityEntity item) =>
        updates[item.ticker] ?? item;
    emit(
      ExploreState(
        selectedClass: state.selectedClass,
        query: state.query,
        minDy: state.minDy,
        maxPvp: state.maxPvp,
        filteredItems: state.filteredItems.map(apply).toList(growable: false),
        allCatalogItems:
            state.allCatalogItems.map(apply).toList(growable: false),
        compareTickers: state.compareTickers,
        sectors: state.sectors,
        totalCount: state.totalCount,
        fiiItems: state.fiiItems.map(apply).toList(growable: false),
        isLoading: state.isLoading,
        errorMessage: state.errorMessage,
      ),
    );
  }

  List<ScreenerSecurityEntity> _applyClientMetricsFilter(
    List<ScreenerSecurityEntity> items, {
    required double minDy,
    required double maxPvp,
  }) {
    if (minDy <= 0 && maxPvp >= 50) return items;
    return items.where((item) {
      if (minDy > 0 && item.dyPct < minDy) return false;
      if (maxPvp < 50 && item.pvp > 0 && item.pvp > maxPvp) return false;
      return true;
    }).toList(growable: false);
  }

  List<ScreenerSecurityEntity> _mergeCatalogPool(
    List<ScreenerSecurityEntity> existing,
    List<ScreenerSecurityEntity> incoming,
  ) {
    final map = <String, ScreenerSecurityEntity>{
      for (final item in existing) item.ticker: item,
      for (final item in incoming) item.ticker: item,
    };
    return map.values.toList(growable: false);
  }
}
