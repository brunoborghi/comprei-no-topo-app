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
    this.compareTickers = const ['ITUB4', 'BBAS3'],
    this.sectors = const [],
    this.totalCount = 0,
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
        isLoading,
        errorMessage,
      ];
}

@injectable
class ExploreCubit extends Cubit<ExploreState> {
  ExploreCubit(
    this._catalogService,
    this._marketRepository,
  ) : super(const ExploreState()) {
    unawaited(loadCatalog());
  }

  final ExploreCatalogService _catalogService;
  final MarketQuotesRepository _marketRepository;

  Future<void> loadCatalog({
    AssetClass? assetClass,
    bool clearClass = false,
    String? query,
    double? minDy,
    double? maxPvp,
    int page = 1,
    int limit = 40,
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
        isLoading: true,
      ),
    );

    final result = await _marketRepository.fetchCatalog(
      market: _mapAssetClassToMarket(nextClass),
      search: nextQuery.trim().isEmpty ? null : nextQuery.trim(),
      limit: limit,
      page: page,
    );

    if (isClosed) return;

    result.fold(
      onSuccess: (catalogPage) {
        final mapped = catalogPage.items
            .map(_mapSearchItemToSecurity)
            .toList(growable: false);
        final filtered = _applyClientMetricsFilter(
          mapped,
          minDy: nextMinDy,
          maxPvp: nextMaxPvp,
        );
        final mergedAll = _mergeCatalogPool(state.allCatalogItems, mapped);
        emit(
          ExploreState(
            selectedClass: nextClass,
            query: nextQuery,
            minDy: nextMinDy,
            maxPvp: nextMaxPvp,
            filteredItems: filtered,
            allCatalogItems: mergedAll,
            compareTickers: state.compareTickers,
            sectors: catalogPage.sectors,
            totalCount: catalogPage.totalCount,
            isLoading: false,
          ),
        );
      },
      onFailure: (failure) {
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
            isLoading: false,
            errorMessage: failure.message,
          ),
        );
      },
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
      if (current.length > 1) current.remove(upper);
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
        isLoading: state.isLoading,
        errorMessage: state.errorMessage,
      ),
    );
  }

  void setCompareTickers(List<String> tickers) {
    final clean = tickers
        .map((t) => t.trim().toUpperCase())
        .where((t) => t.isNotEmpty)
        .toSet()
        .take(4)
        .toList(growable: false);
    if (clean.isEmpty) return;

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
        isLoading: state.isLoading,
        errorMessage: state.errorMessage,
      ),
    );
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
    // Enrich with static reference metrics only if already present for the exact
    // ticker while strictly using the live price/name/sector from the .NET 10 API.
    final ref = _catalogService
        .filter(query: ticker)
        .cast<ScreenerSecurityEntity?>()
        .firstWhere(
          (e) => e != null && e.ticker.toUpperCase() == ticker,
          orElse: () => null,
        );

    return ScreenerSecurityEntity(
      ticker: ticker,
      name: item.name.isNotEmpty ? item.name : (ref?.name ?? ticker),
      assetClass: _parseAssetClass(item),
      sector: item.sector.isNotEmpty
          ? item.sector
          : (ref?.sector ?? 'Mercado Geral'),
      price: item.price ?? ref?.price ?? 0.0,
      pl: ref?.pl ?? 0.0,
      pvp: ref?.pvp ?? 0.0,
      dyPct: ref?.dyPct ?? 0.0,
      roePct: ref?.roePct ?? 0.0,
      evEbitda: ref?.evEbitda,
      roicPct: ref?.roicPct,
      netMarginPct: ref?.netMarginPct,
      debtEbitda: ref?.debtEbitda,
      cagrRev5yPct: ref?.cagrRev5yPct,
      cagrNet5yPct: ref?.cagrNet5yPct,
      annualVolatilityPct: ref?.annualVolatilityPct ?? 22.0,
      beta: ref?.beta ?? 0.85,
      fiiSegment: ref?.fiiSegment,
      vacancyPct: ref?.vacancyPct,
      capRatePct: ref?.capRatePct,
      lastDividendBrl: ref?.lastDividendBrl,
      dailyLiquidityM: item.volume != null
          ? (item.volume! / 1000000.0)
          : ref?.dailyLiquidityM,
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
