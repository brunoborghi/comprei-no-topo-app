import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../portfolio/domain/entities/portfolio_enums.dart';
import '../../domain/services/explore_catalog_service.dart';
import '../../domain/services/explore_listings.dart';
import '../../domain/usecases/load_explore_profiles.dart';
import '../../domain/usecases/query_explore_catalog.dart';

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
  final List<String> sectors;
  final int totalCount;
  final List<ScreenerSecurityEntity> fiiItems;
  final bool isLoading, loadingFiis, failedFiis;
  final int fiiTotal;
  final String catalogStatus, fiiStatus;
  final int fiiUnknown;
  final String? errorMessage;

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
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

sealed class ExploreCatalogEvent {
  const ExploreCatalogEvent();
}

final class CatalogRequested extends ExploreCatalogEvent {
  const CatalogRequested({
    this.assetClass,
    this.clearClass = false,
    this.query,
    this.minDy,
    this.maxPl,
    this.maxPvp,
    this.minRoe,
    this.append = false,
  });
  final AssetClass? assetClass;
  final bool clearClass, append;
  final String? query;
  final double? minDy, maxPl, maxPvp, minRoe;
  bool get local =>
      !append &&
      assetClass == null &&
      !clearClass &&
      query == null &&
      (minDy != null || maxPvp != null || maxPl != null || minRoe != null);
}

final class FundsRequested extends ExploreCatalogEvent {
  const FundsRequested({this.search, this.append = false});
  final String? search;
  final bool append;
}

final class VisibleProfilesRequested extends ExploreCatalogEvent {
  VisibleProfilesRequested(
    Iterable<ScreenerSecurityEntity> items, {
    this.funds = false,
  }) : items = List.unmodifiable(items);
  final List<ScreenerSecurityEntity> items;
  final bool funds;
}

/// Paging and visible profiles each have a lifetime per tab.
final class _CatalogReads {
  final pages = LatestMarketRead(), profiles = LatestMarketRead();
  String? cursor;
  int page = 1;
  void reset() {
    profiles.cancel();
    pages.cancel();
    cursor = null;
    page = 1;
  }
}

@injectable
class ExploreCatalogBloc extends Bloc<ExploreCatalogEvent, ExploreState> {
  ExploreCatalogBloc(this._query, this._profiles)
    : super(const ExploreState()) {
    on<CatalogRequested>(_catalog);
    on<FundsRequested>(_funds);
    on<VisibleProfilesRequested>(_visible);
    add(const CatalogRequested());
  }

  final QueryExploreCatalog _query;
  final LoadExploreProfiles _profiles;
  final _catalogReads = _CatalogReads(), _fundReads = _CatalogReads();
  String _fundSearch = '';
  List<ScreenerSecurityEntity> _universe = const [];

  List<ScreenerSecurityEntity> _filter(ExploreState criteria) =>
      ExploreListings.filter(
        _universe,
        minDy: criteria.minDy,
        maxPl: criteria.maxPl,
        maxPvp: criteria.maxPvp,
        minRoe: criteria.minRoe,
      );

  /// Quantos ativos já carregados atendem a [draft]. Outra classe ou outra
  /// busca depende de nova consulta: nulo.
  int? countFor(ExploreState draft) =>
      draft.selectedClass != state.selectedClass || state.isLoading
      ? null
      : _filter(draft).length;

  Future<void> _catalog(
    CatalogRequested event,
    Emitter<ExploreState> emit,
  ) async {
    final reads = _catalogReads;
    if (isClosed ||
        event.append &&
            (state.isLoading ||
                reads.cursor == null ||
                state.catalogStatus != 'continue')) {
      return;
    }
    final next = state.copyWith(
      selectedClass: event.assetClass,
      clearClass: event.clearClass,
      query: event.query,
      minDy: event.minDy,
      maxPl: event.maxPl,
      maxPvp: event.maxPvp,
      minRoe: event.minRoe,
    );
    // Local criteria can change while a page is on the wire.
    if (event.local) {
      emit(next.copyWith(filteredItems: _filter(next)));
      return;
    }
    final changed =
        next.selectedClass != state.selectedClass || next.query != state.query;
    if (!event.append) reads.reset();
    if (changed) _universe = const [];
    final read = reads.pages.start();
    emit(
      next.copyWith(
        isLoading: true,
        clearError: true,
        filteredItems: _filter(next),
        totalCount: changed ? 0 : null,
        sectors: changed ? const [] : null,
        catalogStatus: changed ? '' : null,
      ),
    );
    final result = await _query(
      read,
      assetClass: next.selectedClass,
      query: next.query,
      page: event.append ? reads.page + 1 : 1,
      cursor: reads.cursor,
    );
    if (read.cancelled || emit.isDone || isClosed) return;
    final data = result.dataOrNull;
    if (data == null) {
      final failure = result.failureOrNull!;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
          catalogStatus: failure.code == 'expired' ? 'expired' : 'interrupted',
        ),
      );
      return;
    }
    reads.cursor = data.next;
    reads.page = data.page;
    _universe = ExploreListings.merge(
      event.append ? _universe : const [],
      data.items,
    );
    emit(
      state.copyWith(
        filteredItems: _filter(state),
        allCatalogItems: ExploreListings.merge(
          state.allCatalogItems,
          data.items,
        ),
        sectors: data.sectors.isEmpty ? state.sectors : data.sectors,
        totalCount: data.status.isEmpty ? data.items.length : data.total,
        catalogStatus: data.status,
        isLoading: false,
        clearError: true,
      ),
    );
  }

  Future<void> _funds(FundsRequested event, Emitter<ExploreState> emit) async {
    final reads = _fundReads;
    if (isClosed ||
        event.append &&
            (state.loadingFiis ||
                reads.cursor == null ||
                state.fiiStatus != 'continue')) {
      return;
    }
    final search = event.search?.trim() ?? _fundSearch;
    final changed = search != _fundSearch;
    _fundSearch = search;
    if (!event.append) reads.reset();
    final read = reads.pages.start();
    emit(
      state.copyWith(
        loadingFiis: true,
        failedFiis: false,
        fiiItems: changed ? const [] : null,
        fiiTotal: changed ? 0 : null,
        fiiUnknown: changed ? 0 : null,
        fiiStatus: changed ? '' : null,
      ),
    );
    final result = await _query(
      read,
      assetClass: AssetClass.fiis,
      query: search,
      page: event.append ? reads.page + 1 : 1,
      cursor: reads.cursor,
    );
    if (read.cancelled || emit.isDone || isClosed) return;
    final data = result.dataOrNull;
    if (data == null) {
      emit(
        state.copyWith(
          loadingFiis: false,
          failedFiis: true,
          fiiStatus: result.failureOrNull?.code == 'expired'
              ? 'expired'
              : 'interrupted',
        ),
      );
      return;
    }
    reads.cursor = data.next;
    reads.page = data.page;
    emit(
      state.copyWith(
        allCatalogItems: ExploreListings.merge(
          state.allCatalogItems,
          data.items,
        ),
        fiiItems: ExploreListings.merge(
          event.append ? state.fiiItems : const [],
          data.items,
        ),
        loadingFiis: false,
        fiiTotal: data.total,
        fiiStatus: data.status,
        fiiUnknown: data.unknown,
      ),
    );
  }

  Future<void> _visible(
    VisibleProfilesRequested event,
    Emitter<ExploreState> emit,
  ) async {
    if (isClosed) return;
    final slot = event.funds ? _fundReads.profiles : _catalogReads.profiles;
    final pool = event.funds ? state.fiiItems : _universe;
    final unique = ExploreListings.unique(state.allCatalogItems);
    // Page callbacks run after layout and can belong to a displaced page.
    final current = Set<ScreenerSecurityEntity>.identity()..addAll(pool);
    final visible = {
      for (final item in event.items)
        if (current.contains(item) &&
            unique[item.ticker]?.identityKey == item.identityKey)
          item.identityKey: item,
    };
    if (visible.isEmpty) return;
    final read = slot.start();
    final updates = await _profiles(read, visible.values);
    if (read.cancelled || isClosed || emit.isDone || updates.isEmpty) return;
    final accepted = ExploreListings.unique(state.allCatalogItems);
    ScreenerSecurityEntity apply(ScreenerSecurityEntity item) {
      if (!identical(visible[item.identityKey], item) ||
          accepted[item.ticker]?.identityKey != item.identityKey) {
        return item;
      }
      return updates[item.identityKey] ?? item;
    }

    // Keep the two screens independent even for the same instrument.
    if (event.funds) {
      emit(
        state.copyWith(
          fiiItems: List.unmodifiable(state.fiiItems.map(apply)),
          allCatalogItems: List.unmodifiable(state.allCatalogItems.map(apply)),
        ),
      );
    } else {
      _universe = List.unmodifiable(_universe.map(apply));
      emit(
        state.copyWith(
          filteredItems: _filter(state),
          allCatalogItems: List.unmodifiable(state.allCatalogItems.map(apply)),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _catalogReads.reset();
    _fundReads.reset();
    return super.close();
  }
}
