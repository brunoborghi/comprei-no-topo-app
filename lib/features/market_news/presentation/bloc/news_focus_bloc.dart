import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/shared/news/news_labels.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

sealed class NewsFocusEvent extends Equatable {
  const NewsFocusEvent();

  @override
  List<Object?> get props => [];
}

/// Os ativos da carteira. Recarrega só as seções já abertas, e abre [sections].
final class NewsFocusLoaded extends NewsFocusEvent {
  const NewsFocusLoaded({
    required this.portfolioTickers,
    this.sections = const {...NewsSection.values},
  });

  final List<String> portfolioTickers;
  final Set<NewsSection> sections;

  @override
  List<Object?> get props => [portfolioTickers, sections];
}

enum NewsSection { feed, focus, calendar }

/// A aba da seção apareceu. Só a primeira vez faz o pedido.
final class NewsSectionOpened extends NewsFocusEvent {
  const NewsSectionOpened(this.section);
  final NewsSection section;
  @override
  List<Object?> get props => [section];
}

/// Atualizar ou tentar de novo.
final class NewsSectionRequested extends NewsFocusEvent {
  const NewsSectionRequested(this.section);
  final NewsSection section;
  @override
  List<Object?> get props => [section];
}

/// O ativo do endereço. Fora da carteira, passa a entrar no pedido do feed.
final class NewsTickerRequested extends NewsFocusEvent {
  const NewsTickerRequested(this.ticker);
  final String ticker;
  @override
  List<Object?> get props => [ticker];
}

/// Os filtros que a API aplica. Trocar um deles pede a lista de novo.
final class NewsFeedFiltered extends NewsFocusEvent {
  const NewsFeedFiltered({
    this.relevantOnly = false,
    this.eventTypes = const {},
  });
  final bool relevantOnly;
  final Set<NewsEventType> eventTypes;
  @override
  List<Object?> get props => [relevantOnly, eventTypes];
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
    this.filteredNews = const [],
    this.relevantOnly = false,
    this.eventTypes = const {},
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

  /// O feed sem filtro. A frase de abertura e o resumo do dia partem dele, e por
  /// isso não mudam com os filtros.
  final List<NewsItemEntity> allNews;

  /// A resposta da API com [relevantOnly] e [eventTypes].
  final List<NewsItemEntity> filteredNews;
  final bool relevantOnly;
  final Set<NewsEventType> eventTypes;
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

  bool get filtering => relevantOnly || eventTypes.isNotEmpty;

  /// A resposta que a lista mostra, antes de "Somente minha carteira".
  List<NewsItemEntity> get feed => filtering ? filteredNews : allNews;

  @override
  List<Object?> get props => [
    status,
    portfolioTickers,
    allNews,
    filteredNews,
    relevantOnly,
    eventTypes,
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
    on<NewsSectionRequested>((event, emit) {
      _opened.add(event.section);
      return _request(event.section, emit, fresh: true);
    });
    on<NewsSectionOpened>((event, emit) async {
      if (_opened.add(event.section)) await _request(event.section, emit);
    });
    on<NewsTickerRequested>((event, emit) async {
      final ticker = _symbol(event.ticker);
      if (ticker.isEmpty || ticker == _ticker) return;
      _ticker = ticker;
      // Antes da primeira carga, o ativo só fica anotado para ela.
      if (_opened.contains(NewsSection.feed) && !_owns(ticker)) {
        await _request(NewsSection.feed, emit);
      }
    });
    on<NewsFeedFiltered>((event, emit) async {
      // A lista do filtro anterior não responde ao novo.
      emit(_state(filter: event, filtered: const []));
      await _request(NewsSection.feed, emit);
    });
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
  final _opened = <NewsSection>{};
  bool _started = false;
  String? _ticker;

  bool _owns(String ticker) =>
      state.portfolioTickers.any((owned) => _symbol(owned) == ticker);

  NewsFocusState _state({
    List<String>? portfolio,
    List<NewsItemEntity>? news,
    List<NewsItemEntity>? filtered,
    NewsFeedFiltered? filter,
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
    final matched = filtered ?? state.filteredNews;
    final relevant = filter?.relevantOnly ?? state.relevantOnly;
    final types = filter?.eventTypes ?? state.eventTypes;
    final shown = relevant || types.isNotEmpty ? matched : articles;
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
      filteredNews: matched,
      relevantOnly: relevant,
      eventTypes: types,
      visibleNews: mine ? _aboutPortfolio(shown, tickers) : shown,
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
          filtered: const [],
          events: const [],
          status: NewsFocusStatus.loading,
          calendarFailed: false,
          calendarPending: true,
          focusPending: first ? true : null,
          focusFailed: first ? false : null,
        ),
      );
    }
    final opening = event.sections.difference(_opened);
    _opened.addAll(event.sections);
    // Focus is independent of the investor's holdings.
    await Future.wait([
      for (final section in const [
        NewsSection.focus,
        NewsSection.calendar,
        NewsSection.feed,
      ])
        if (section == NewsSection.focus
            ? opening.contains(section)
            : _opened.contains(section))
          _request(section, emit),
    ]);
  }

  Future<void> _request(
    NewsSection section,
    Emitter<NewsFocusState> emit, {
    bool fresh = false,
  }) async {
    if (isClosed) return;
    final read = _reads[section]!.start(fresh: fresh);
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
        final asked = [
          if (_ticker case final ticker? when !_owns(ticker)) ticker,
          ...tickers,
        ];
        final filtering = state.filtering;
        Future<Result<FeedItems<NewsItemEntity>>> fetch(NewsFeedQuery query) =>
            _repository.fetchNewsFeed(query, read: read);
        // Com filtro, o feed inteiro só é lido se ainda não estiver aqui. Se ele
        // falhar, a lista filtrada continua valendo.
        final whole = !filtering || state.allNews.isEmpty
            ? fetch(NewsFeedQuery(tickers: asked))
            : null;
        final matched = filtering
            ? fetch(
                NewsFeedQuery(
                  tickers: asked,
                  minImportance: state.relevantOnly ? newsRelevance : null,
                  eventTypes: state.eventTypes,
                ),
              )
            : null;
        final news = await whole, filtered = await matched;
        if (!active()) return;
        final error = (filtered ?? news)?.failureOrNull;
        emit(
          _state(
            news: news?.dataOrNull,
            filtered: filtered?.dataOrNull,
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
