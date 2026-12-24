import 'package:bloc_concurrency/bloc_concurrency.dart';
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
    on<NewsFocusLoaded>(_onLoaded, transformer: restartable());
    on<NewsPortfolioOnlyToggled>(_onPortfolioOnlyToggled);
    on<NewsCalendarCategoryChanged>(_onCalendarCategoryChanged);
    on<NewsCalendarPortfolioOnlyToggled>(_onCalendarPortfolioOnlyToggled);
  }

  final LiveMarketRepository _repository;

  Future<void> _onLoaded(
    NewsFocusLoaded event,
    Emitter<NewsFocusState> emit,
  ) async {
    final tickers = event.portfolioTickers
        .map((t) => t.trim().toUpperCase())
        .where((t) => t.isNotEmpty)
        .toSet()
        .toList();
    final same = tickers.join(',') == state.portfolioTickers.join(',');
    var news = same ? state.allNews : const <NewsItemEntity>[];
    var events = same ? state.allEvents : const <MarketEventEntity>[];
    var focus = state.focusIndicators;
    var source = state.focusSource, updated = state.focusUpdatedAt;
    var status = NewsFocusStatus.loading;
    var calendarPending = true,
        focusPending = true,
        calendarFailed = false,
        focusFailed = false;
    String? error;
    void publish() {
      if (emit.isDone) return;
      emit(
        NewsFocusState(
          status: status,
          portfolioTickers: tickers,
          allNews: news,
          visibleNews: _filterNews(news, tickers, state.onlyPortfolio),
          onlyPortfolio: state.onlyPortfolio,
          focusIndicators: focus,
          focusPending: focusPending,
          focusFailed: focusFailed,
          focusSource: source,
          focusUpdatedAt: updated,
          allEvents: events,
          visibleEvents: _filterEvents(
            events,
            state.selectedEventCategory,
            tickers,
            state.calendarOnlyPortfolio,
          ),
          selectedEventCategory: state.selectedEventCategory,
          calendarOnlyPortfolio: state.calendarOnlyPortfolio,
          calendarPending: calendarPending,
          calendarFailed: calendarFailed,
          errorMessage: error,
        ),
      );
    }

    publish();
    await Future.wait([
      _repository.fetchFocusIndicators().then((res) {
        focusPending = false;
        focusFailed = res.failureOrNull != null;
        final bulletin = res.dataOrNull;
        if (bulletin != null) {
          focus = bulletin.indicators;
          source = bulletin.source;
          updated = bulletin.updatedAt;
        }
        publish();
      }),
      _repository.fetchMarketCalendar(tickers: tickers).then((res) {
        calendarPending = false;
        calendarFailed = res.failureOrNull != null;
        events = res.dataOrNull ?? events;
        publish();
      }),
      _repository.fetchNews(portfolioTickers: tickers).then((res) {
        news = res.dataOrNull ?? news;
        error = res.failureOrNull?.message;
        status = error == null
            ? NewsFocusStatus.ready
            : NewsFocusStatus.failure;
        publish();
      }),
    ]);
  }

  void _onPortfolioOnlyToggled(
    NewsPortfolioOnlyToggled event,
    Emitter<NewsFocusState> emit,
  ) {
    emit(
      NewsFocusState(
        status: state.status,
        focusPending: state.focusPending,
        focusFailed: state.focusFailed,
        calendarFailed: state.calendarFailed,
        calendarPending: state.calendarPending,
        errorMessage: state.errorMessage,
        portfolioTickers: state.portfolioTickers,
        allNews: state.allNews,
        visibleNews: _filterNews(
          state.allNews,
          state.portfolioTickers,
          event.onlyPortfolio,
        ),
        onlyPortfolio: event.onlyPortfolio,
        focusIndicators: state.focusIndicators,
        focusSource: state.focusSource,
        focusUpdatedAt: state.focusUpdatedAt,
        allEvents: state.allEvents,
        visibleEvents: state.visibleEvents,
        selectedEventCategory: state.selectedEventCategory,
        calendarOnlyPortfolio: state.calendarOnlyPortfolio,
      ),
    );
  }

  void _onCalendarCategoryChanged(
    NewsCalendarCategoryChanged event,
    Emitter<NewsFocusState> emit,
  ) {
    emit(
      NewsFocusState(
        status: state.status,
        focusPending: state.focusPending,
        focusFailed: state.focusFailed,
        calendarFailed: state.calendarFailed,
        calendarPending: state.calendarPending,
        errorMessage: state.errorMessage,
        portfolioTickers: state.portfolioTickers,
        allNews: state.allNews,
        visibleNews: state.visibleNews,
        onlyPortfolio: state.onlyPortfolio,
        focusIndicators: state.focusIndicators,
        focusSource: state.focusSource,
        focusUpdatedAt: state.focusUpdatedAt,
        allEvents: state.allEvents,
        visibleEvents: _filterEvents(
          state.allEvents,
          event.category,
          state.portfolioTickers,
          state.calendarOnlyPortfolio,
        ),
        selectedEventCategory: event.category,
        calendarOnlyPortfolio: state.calendarOnlyPortfolio,
      ),
    );
  }

  void _onCalendarPortfolioOnlyToggled(
    NewsCalendarPortfolioOnlyToggled event,
    Emitter<NewsFocusState> emit,
  ) {
    emit(
      NewsFocusState(
        status: state.status,
        focusPending: state.focusPending,
        focusFailed: state.focusFailed,
        calendarFailed: state.calendarFailed,
        calendarPending: state.calendarPending,
        errorMessage: state.errorMessage,
        portfolioTickers: state.portfolioTickers,
        allNews: state.allNews,
        visibleNews: state.visibleNews,
        onlyPortfolio: state.onlyPortfolio,
        focusIndicators: state.focusIndicators,
        focusSource: state.focusSource,
        focusUpdatedAt: state.focusUpdatedAt,
        allEvents: state.allEvents,
        visibleEvents: _filterEvents(
          state.allEvents,
          state.selectedEventCategory,
          state.portfolioTickers,
          event.onlyPortfolio,
        ),
        selectedEventCategory: state.selectedEventCategory,
        calendarOnlyPortfolio: event.onlyPortfolio,
      ),
    );
  }

  List<NewsItemEntity> _filterNews(
    List<NewsItemEntity> items,
    List<String> ownedTickers,
    bool onlyPortfolio,
  ) {
    if (!onlyPortfolio) return items;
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
