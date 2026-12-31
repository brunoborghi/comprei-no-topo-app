import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/pagination/cnt_paged_collection.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../market_news/domain/entities/fundamentals_readings.dart';
import '../../../market_news/domain/usecases/load_fundamentals.dart';
import '../../../portfolio/domain/entities/portfolio_enums.dart';
import '../../domain/services/explore_catalog_service.dart';
import '../../domain/services/explore_listings.dart';
import '../../domain/usecases/load_explore_profiles.dart';
import '../../domain/usecases/query_explore_catalog.dart';

enum ExploreStatus { idle, loading, ready, failed }

/// O que falta numa lista do catálogo. O buscador responde sempre por inteiro.
enum ExploreGap { none, partial, expired }

/// Uma das duas listas de Explorar: o que ela pediu e o que tem à vista.
final class ExploreList extends Equatable {
  const ExploreList({
    this.criteria = const ExploreCriteria(),
    this.items = const [],
    this.total = 0,
    this.page = 1,
    this.pageSize = CntPagedCollection.defaultPageSize,
    this.sectors = const [],
    this.status = ExploreStatus.idle,
    this.gap = ExploreGap.none,
    this.hasMore = false,
    this.appending = false,
  });

  final ExploreCriteria criteria;

  /// A página [page] ou, depois de um "carregar mais", tudo até ela.
  final List<ScreenerSecurityEntity> items;

  /// Tudo que atende, e não só [items].
  final int total;
  final int page, pageSize;
  final List<String> sectors;
  final ExploreStatus status;
  final ExploreGap gap;
  final bool hasMore;

  /// A consulta em curso, ou a que falhou, é a do próximo lote.
  final bool appending;

  bool get loading => status == ExploreStatus.loading;
  bool get failed => status == ExploreStatus.failed;
  bool get waiting =>
      items.isEmpty && (loading || status == ExploreStatus.idle);

  @override
  List<Object?> get props => [
    criteria,
    items,
    total,
    page,
    pageSize,
    sectors,
    status,
    gap,
    hasMore,
    appending,
  ];

  ExploreList copyWith({
    ExploreCriteria? criteria,
    List<ScreenerSecurityEntity>? items,
    int? total,
    int? page,
    int? pageSize,
    List<String>? sectors,
    ExploreStatus? status,
    ExploreGap? gap,
    bool? hasMore,
    bool? appending,
  }) => ExploreList(
    criteria: criteria ?? this.criteria,
    items: items ?? this.items,
    total: total ?? this.total,
    page: page ?? this.page,
    pageSize: pageSize ?? this.pageSize,
    sectors: sectors ?? this.sectors,
    status: status ?? this.status,
    gap: gap ?? this.gap,
    hasMore: hasMore ?? this.hasMore,
    appending: appending ?? this.appending,
  );
}

final class ExploreState extends Equatable {
  const ExploreState({
    this.search = const ExploreList(),
    this.funds = const ExploreList(
      criteria: ExploreCriteria(assetClass: AssetClass.fiis),
    ),
    this.allCatalogItems = const [],
    this.isLoading = true,
    this.errorMessage,
  });

  /// A aba Buscar ativos e a de fundos imobiliários.
  final ExploreList search, funds;

  /// O que o comparador e os alertas consultam: o início do catálogo e o que as
  /// listas já trouxeram. [isLoading] e [errorMessage] são desse catálogo.
  final List<ScreenerSecurityEntity> allCatalogItems;
  final bool isLoading;
  final String? errorMessage;

  @override
  List<Object?> get props => [
    search,
    funds,
    allCatalogItems,
    isLoading,
    errorMessage,
  ];

  ExploreState copyWith({
    ExploreList? search,
    ExploreList? funds,
    List<ScreenerSecurityEntity>? allCatalogItems,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) => ExploreState(
    search: search ?? this.search,
    funds: funds ?? this.funds,
    allCatalogItems: allCatalogItems ?? this.allCatalogItems,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );
}

sealed class ExploreCatalogEvent {
  const ExploreCatalogEvent();
}

/// Pede uma lista. Sem nenhum campo, repete a consulta: atualiza ou tenta de
/// novo.
final class CatalogRequested extends ExploreCatalogEvent {
  const CatalogRequested({
    this.criteria,
    this.page,
    this.pageSize,
    this.append = false,
    this.funds = false,
    this.waited = Duration.zero,
  });

  final ExploreCriteria? criteria;
  final int? page, pageSize;

  /// O lote depois do último, junto do que já está à vista.
  final bool append;

  /// A lista da aba de fundos imobiliários.
  final bool funds;

  /// O que quem chama já esperou, como a pausa da digitação.
  final Duration waited;

  /// O texto buscado. Nulo, o de antes.
  String? get query => criteria?.query;

  bool get repeats =>
      criteria == null && page == null && pageSize == null && !append;
}

/// O início do catálogo, para o comparador e os alertas. Vem uma vez só.
final class PoolRequested extends ExploreCatalogEvent {
  const PoolRequested({this.reload = false});
  final bool reload;
}

/// A faixa de 52 semanas destes ativos, que só o perfil traz.
final class ProfilesRequested extends ExploreCatalogEvent {
  ProfilesRequested(Iterable<String> tickers)
    : tickers = Set.unmodifiable(tickers.map((t) => t.toUpperCase()));
  final Set<String> tickers;
}

/// A consulta em curso de uma lista.
final class _ListReads {
  final read = LatestMarketRead();
  String? cursor;

  /// As linhas à vista são de outra ordem ou de outra página.
  bool outdated = false;
}

typedef _Fetched = ({
  List<ScreenerSecurityEntity> items,
  List<String> sectors,
  int total,
  bool hasMore,
  ExploreGap gap,
});

@injectable
class ExploreCatalogBloc extends Bloc<ExploreCatalogEvent, ExploreState> {
  ExploreCatalogBloc(this._catalog, this._screener, this._profiles)
    : super(const ExploreState()) {
    on<CatalogRequested>(_list);
    on<PoolRequested>(_pool);
    on<ProfilesRequested>(_ranges);
  }

  final QueryExploreCatalog _catalog;
  final SearchScreener _screener;
  final LoadExploreProfiles _profiles;
  final _searchReads = _ListReads(), _fundReads = _ListReads();
  final _poolRead = LatestMarketRead();
  final _profileRead = MarketRead();
  bool _poolAsked = false;

  /// Os ativos cujo perfil já foi pedido. Outra leitura do catálogo traz outro
  /// objeto, sem a faixa, e ele é pedido de novo.
  final _profiled = Set<ScreenerSecurityEntity>.identity();

  /// Filtro, ordem e página esperam por uma mudança seguinte.
  static const _pause = Duration(milliseconds: 400);

  Future<void> _list(CatalogRequested event, Emitter<ExploreState> emit) async {
    final reads = event.funds ? _fundReads : _searchReads;
    ExploreList current() => event.funds ? state.funds : state.search;
    void put(ExploreList list, {List<ScreenerSecurityEntity>? pool}) => emit(
      event.funds
          ? state.copyWith(funds: list, allCatalogItems: pool)
          : state.copyWith(search: list, allCatalogItems: pool),
    );
    final now = current();
    // Tentar de novo repete o lote que falhou.
    final append = event.append || event.repeats && now.failed && now.appending;
    if (isClosed ||
        append && (now.loading || !now.hasMore || now.failed && event.append)) {
      return;
    }

    final criteria = event.criteria ?? now.criteria;
    final changed = criteria != now.criteria;
    final market = criteria.market;
    // A ordem não muda quais ativos atendem.
    final sameItems = criteria == now.criteria.sortedBy(criteria.chosenSort);
    final started = now.status != ExploreStatus.idle;
    if (started && event.criteria != null && event.page == null) {
      final sameSize = (event.pageSize ?? now.pageSize) == now.pageSize;
      if (!changed && sameSize && !now.failed) return;
      if (changed && sameItems && market == null) {
        // O catálogo não ordena: a tela ordena o que já veio.
        put(now.copyWith(criteria: criteria));
        return;
      }
    }

    final size = event.pageSize ?? now.pageSize;
    if (started && market == null && !changed && size != now.pageSize) {
      // As linhas do catálogo já estão aqui: a tela as divide em páginas.
      put(now.copyWith(pageSize: size));
      return;
    }
    final page = append
        ? now.page + 1
        : event.page ??
              (changed || size != now.pageSize || now.items.length > size
                  ? 1
                  : now.page);
    final moved =
        !append &&
        (changed || size != now.pageSize || page != now.page && !event.repeats);
    reads.outdated = reads.outdated || moved;
    if (!append) reads.cursor = null;
    final read = reads.read.start(fresh: started && event.repeats);
    final kept = sameItems ? now : null;
    put(
      ExploreList(
        criteria: criteria,
        items: kept?.items ?? const [],
        total: kept?.total ?? 0,
        page: append ? now.page : page,
        pageSize: size,
        sectors: criteria.assetClass == now.criteria.assetClass
            ? now.sectors
            : const [],
        status: ExploreStatus.loading,
        gap: kept?.gap ?? ExploreGap.none,
        hasMore: kept?.hasMore ?? false,
        appending: append,
      ),
    );

    if (started && moved) await _settle(_pause - event.waited, read);
    if (read.cancelled) return;
    final fetched = await (market == null
        ? _fromCatalog(read, criteria, page, reads)
        : _fromScreener(
            read,
            criteria.toQuery(market, page: page, limit: size),
          ));
    if (read.cancelled || emit.isDone || isClosed) return;

    final (:data, :expired) = fetched;
    final latest = current();
    if (data == null) {
      final outdated = reads.outdated && !append;
      put(
        latest.copyWith(
          items: outdated ? const [] : null,
          total: outdated ? 0 : null,
          page: outdated ? null : now.page,
          status: ExploreStatus.failed,
          gap: expired ? ExploreGap.expired : null,
          // O cursor do catálogo não vale mais: a lista recomeça.
          hasMore: market == null ? false : null,
          appending: append && market != null,
        ),
      );
      return;
    }
    reads.outdated = false;
    if (data.items.isEmpty && data.total > 0 && page > 1 && !append) {
      // A lista encolheu desde a última consulta.
      add(CatalogRequested(page: 1, funds: event.funds));
      return;
    }
    put(
      latest.copyWith(
        items: append
            ? ExploreListings.merge(latest.items, data.items)
            : data.items,
        total: data.total,
        page: page,
        sectors: data.sectors.isEmpty ? null : data.sectors,
        status: ExploreStatus.ready,
        gap: data.gap,
        hasMore: data.hasMore,
        appending: false,
      ),
      pool: ExploreListings.pool(state.allCatalogItems, data.items),
    );
  }

  /// Espera [wait], ou até outra consulta tomar o lugar desta.
  static Future<void> _settle(Duration wait, MarketRead read) async {
    final done = Completer<void>();
    final timer = Timer(wait.isNegative ? Duration.zero : wait, done.complete);
    final forget = read.onCancel(() {
      timer.cancel();
      if (!done.isCompleted) done.complete();
    });
    await done.future;
    forget();
  }

  Future<({_Fetched? data, bool expired})> _fromScreener(
    MarketRead read,
    ScreenerQuery query,
  ) async {
    final result = await _screener(query, read: read);
    final page = result.dataOrNull?.dataOrNull;
    if (page == null) return (data: null, expired: false);
    return (
      data: (
        items: List<ScreenerSecurityEntity>.unmodifiable(
          page.items.map(ExploreListings.fromScreener),
        ),
        sectors: page.sectors,
        total: page.totalCount,
        hasMore: page.hasMore,
        gap: ExploreGap.none,
      ),
      expired: false,
    );
  }

  Future<({_Fetched? data, bool expired})> _fromCatalog(
    MarketRead read,
    ExploreCriteria criteria,
    int page,
    _ListReads reads,
  ) async {
    final result = await _catalog(
      read,
      assetClass: criteria.assetClass,
      query: criteria.query,
      page: page,
      cursor: reads.cursor,
    );
    final data = result.dataOrNull;
    if (data == null) {
      return (data: null, expired: result.failureOrNull?.code == 'expired');
    }
    if (!read.cancelled) reads.cursor = data.next;
    return (
      data: (
        items: data.items,
        sectors: data.sectors,
        total: data.status.isEmpty ? data.items.length : data.total,
        hasMore: data.status == 'continue',
        gap: data.status == 'partial' ? ExploreGap.partial : ExploreGap.none,
      ),
      expired: false,
    );
  }

  Future<void> _pool(PoolRequested event, Emitter<ExploreState> emit) async {
    if (isClosed || _poolAsked && !event.reload) return;
    _poolAsked = true;
    final read = _poolRead.start(fresh: event.reload);
    if (event.reload) {
      _profiled.clear();
      emit(state.copyWith(isLoading: true, clearError: true));
    }
    final result = await _catalog(read, assetClass: null, query: '');
    if (read.cancelled || emit.isDone || isClosed) return;
    final data = result.dataOrNull;
    emit(
      data == null
          ? state.copyWith(
              isLoading: false,
              errorMessage: result.failureOrNull!.message,
            )
          : state.copyWith(
              isLoading: false,
              clearError: true,
              allCatalogItems: ExploreListings.pool(
                state.allCatalogItems,
                data.items,
              ),
            ),
    );
  }

  Future<void> _ranges(
    ProfilesRequested event,
    Emitter<ExploreState> emit,
  ) async {
    final wanted = [
      for (final s in ExploreListings.unique(state.allCatalogItems).values)
        if (event.tickers.contains(s.ticker) &&
            s.low52 == null &&
            _profiled.add(s))
          s,
    ];
    if (wanted.isEmpty || isClosed) return;
    final updates = await _profiles(_profileRead, wanted);
    if (emit.isDone || isClosed || updates.isEmpty) return;
    final asked = Set<ScreenerSecurityEntity>.identity()..addAll(wanted);
    emit(
      state.copyWith(
        allCatalogItems: List.unmodifiable([
          for (final s in state.allCatalogItems)
            asked.contains(s) ? updates[s.identityKey] ?? s : s,
        ]),
      ),
    );
  }

  @override
  Future<void> close() {
    _searchReads.read.cancel();
    _fundReads.read.cancel();
    _poolRead.cancel();
    _profileRead.cancel();
    return super.close();
  }
}
