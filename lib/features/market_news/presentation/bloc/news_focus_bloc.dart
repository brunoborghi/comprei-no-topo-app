import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

sealed class NewsFocusEvent extends Equatable {
  const NewsFocusEvent();

  @override
  List<Object?> get props => [];
}

final class NewsFocusLoaded extends NewsFocusEvent {
  const NewsFocusLoaded({required this.portfolioTickers});

  final List<String> portfolioTickers;

  @override
  List<Object?> get props => [portfolioTickers];
}

enum NewsSection { feed, focus, calendar }

final class NewsSectionRequested extends NewsFocusEvent {
  const NewsSectionRequested(this.section);
  final NewsSection section;
  @override
  List<Object?> get props => [section];
}

final class NewsPortfolioOnlyToggled extends NewsFocusEvent {
  const NewsPortfolioOnlyToggled(this.onlyPortfolio);

  final bool onlyPortfolio;

  @override
  List<Object?> get props => [onlyPortfolio];
}

final class NewsCalendarPortfolioOnlyToggled extends NewsFocusEvent {
  const NewsCalendarPortfolioOnlyToggled(this.onlyPortfolio);

  final bool onlyPortfolio;

  @override
  List<Object?> get props => [onlyPortfolio];
}

final class NewsCalendarCategoryChanged extends NewsFocusEvent {
  const NewsCalendarCategoryChanged(this.category);

  final String? category;

  @override
  List<Object?> get props => [category];
}

enum NewsFocusStatus { initial, loading, ready, failure }

final class NewsFocusState extends Equatable {
  const NewsFocusState({
    this.status = NewsFocusStatus.initial,
    this.portfolioTickers = const [],
    this.allNews = const [],
    this.visibleNews = const [],
    this.portfolioNewsCount = 0,
    this.onlyPortfolio = false,
    this.focusIndicators = const [],
    this.focusPending = false,
    this.focusFailed = false,
    this.focusSource = '',
    this.focusUpdatedAt = '',
    this.allEvents = const [],
    this.visibleEvents = const [],
    this.selectedEventCategory,
    this.calendarOnlyPortfolio = false,
    this.calendarFailed = false,
    this.calendarPending = false,
    this.errorMessage,
  });

  final NewsFocusStatus status;
  final List<String> portfolioTickers;
  final List<NewsItemEntity> allNews;
  final List<NewsItemEntity> visibleNews;

  /// Quantas de [allNews] citam um ativo da carteira, com ou sem filtro.
  final int portfolioNewsCount;
  final bool onlyPortfolio;
  final List<FocusIndicatorEntity> focusIndicators;
  final bool focusPending, focusFailed;
  final String focusSource;
  final String focusUpdatedAt;
  final List<MarketEventEntity> allEvents;
  final List<MarketEventEntity> visibleEvents;
  final String? selectedEventCategory;
  final bool calendarOnlyPortfolio;
  final bool calendarFailed, calendarPending;
  final String? errorMessage;

  @override
  List<Object?> get props => [
    status,
    portfolioTickers,
    allNews,
    visibleNews,
    portfolioNewsCount,
    onlyPortfolio,
    focusIndicators,
    focusPending,
    focusFailed,
    focusSource,
    focusUpdatedAt,
    allEvents,
    visibleEvents,
    selectedEventCategory,
    calendarOnlyPortfolio,
    calendarFailed,
    calendarPending,
    errorMessage,
  ];
}

@injectable
class NewsFocusBloc extends Bloc<NewsFocusEvent, NewsFocusState> {
  NewsFocusBloc(this._repository) : super(const NewsFocusState()) {
    on<NewsFocusLoaded>(_load);
    on<NewsSectionRequested>((event, emit) => _request(event.section, emit));
    on<NewsPortfolioOnlyToggled>(
      (event, emit) => emit(_state(onlyPortfolio: event.onlyPortfolio)),
    );
    on<NewsCalendarCategoryChanged>(
      (event, emit) => emit(_state(category: event)),
    );
    on<NewsCalendarPortfolioOnlyToggled>(
      (event, emit) => emit(_state(calendarOnlyPortfolio: event.onlyPortfolio)),
    );
  }

  final LiveMarketRepository _repository;
  final _reads = {
    for (final section in NewsSection.values) section: LatestMarketRead(),
  };
  bool _started = false;

  NewsFocusState _state({
    List<String>? portfolio,
    List<NewsItemEntity>? news,
    List<MarketEventEntity>? events,
    FocusBulletinEntity? bulletin,
    NewsFocusStatus? status,
    String? error,
    bool? onlyPortfolio,
    bool? calendarOnlyPortfolio,
    NewsCalendarCategoryChanged? category,
    bool? focusPending,
    bool? calendarPending,
    bool? focusFailed,
    bool? calendarFailed,
  }) {
    final tickers = portfolio ?? state.portfolioTickers;
    final articles = news ?? state.allNews;
    final calendar = events ?? state.allEvents;
    final mine = onlyPortfolio ?? state.onlyPortfolio;
    final owned = calendarOnlyPortfolio ?? state.calendarOnlyPortfolio;
    final selected = category == null
        ? state.selectedEventCategory
        : category.category;
    final aboutPortfolio = _aboutPortfolio(articles, tickers);
    return NewsFocusState(
      portfolioTickers: tickers,
      status: status ?? state.status,
      errorMessage: status == null ? state.errorMessage : error,
      allNews: articles,
      onlyPortfolio: mine,
      visibleNews: mine ? aboutPortfolio : articles,
      portfolioNewsCount: aboutPortfolio.length,
      allEvents: calendar,
      calendarOnlyPortfolio: owned,
      selectedEventCategory: selected,
      visibleEvents: _filterEvents(calendar, selected, tickers, owned),
      focusPending: focusPending ?? state.focusPending,
      focusFailed: focusFailed ?? state.focusFailed,
      calendarPending: calendarPending ?? state.calendarPending,
      calendarFailed: calendarFailed ?? state.calendarFailed,
      focusIndicators: bulletin?.indicators ?? state.focusIndicators,
      focusSource: bulletin?.source ?? state.focusSource,
      focusUpdatedAt: bulletin?.updatedAt ?? state.focusUpdatedAt,
    );
  }

  Future<void> _load(
    NewsFocusLoaded event,
    Emitter<NewsFocusState> emit,
  ) async {
    if (isClosed) return;
    final symbols = List<String>.unmodifiable(
      event.portfolioTickers
          .map((t) => t.trim().toUpperCase())
          .where((t) => t.isNotEmpty)
          .toSet(),
    );
    final first = !_started;
    _started = true;
    final changed = symbols.join(',') != state.portfolioTickers.join(',');
    if (changed || first) {
      emit(
        _state(
          portfolio: symbols,
          news: const [],
          events: const [],
          status: NewsFocusStatus.loading,
          calendarFailed: false,
          calendarPending: true,
          focusPending: first ? true : null,
          focusFailed: first ? false : null,
        ),
      );
    }
    // Focus is independent of the investor's holdings.
    await Future.wait([
      if (first) _request(NewsSection.focus, emit),
      _request(NewsSection.calendar, emit),
      _request(NewsSection.feed, emit),
    ]);
  }

  Future<void> _request(
    NewsSection section,
    Emitter<NewsFocusState> emit,
  ) async {
    if (isClosed) return;
    final read = _reads[section]!.start();
    final tickers = state.portfolioTickers;
    bool active() => !isClosed && !emit.isDone && !read.cancelled;
    switch (section) {
      case NewsSection.focus:
        emit(_state(focusPending: true, focusFailed: false));
        final result = await _repository.fetchFocusIndicators(read: read);
        if (active()) {
          emit(
            _state(
              focusPending: false,
              focusFailed: result.failureOrNull != null,
              bulletin: result.dataOrNull,
            ),
          );
        }
      case NewsSection.calendar:
        emit(_state(calendarPending: true, calendarFailed: false));
        final result = await _repository.fetchMarketCalendar(
          tickers: tickers,
          read: read,
        );
        if (active()) {
          emit(
            _state(
              calendarPending: false,
              calendarFailed: result.failureOrNull != null,
              events: result.dataOrNull,
            ),
          );
        }
      case NewsSection.feed:
        emit(_state(status: NewsFocusStatus.loading));
        final result = await _repository.fetchNews(
          portfolioTickers: tickers,
          read: read,
        );
        if (!active()) return;
        final error = result.failureOrNull;
        emit(
          _state(
            news: result.dataOrNull,
            status: error == null
                ? NewsFocusStatus.ready
                : NewsFocusStatus.failure,
            error: error?.message,
          ),
        );
    }
  }

  @override
  Future<void> close() {
    for (final read in _reads.values) {
      read.cancel();
    }
    return super.close();
  }

  List<NewsItemEntity> _aboutPortfolio(
    List<NewsItemEntity> items,
    List<String> ownedTickers,
  ) {
    final owned = ownedTickers.map(_symbol).toSet();
    return items
        .where(
          (item) => item.relatedTickers.any((t) => owned.contains(_symbol(t))),
        )
        .toList(growable: false);
  }

  String _symbol(String raw) =>
      raw.trim().toUpperCase().replaceFirst(RegExp(r'\.SA$'), '');
  List<MarketEventEntity> _filterEvents(
    List<MarketEventEntity> events,
    String? category,
    List<String> portfolioTickers,
    bool onlyPortfolio,
  ) {
    final owned = portfolioTickers.map(_symbol).toSet();
    return events
        .where((e) {
          if (category != null &&
              category.isNotEmpty &&
              e.category != category) {
            return false;
          }
          final ticker = _symbol(e.ticker ?? '');
          return !onlyPortfolio || ticker.isEmpty || owned.contains(ticker);
        })
        .toList(growable: false);
  }
}
