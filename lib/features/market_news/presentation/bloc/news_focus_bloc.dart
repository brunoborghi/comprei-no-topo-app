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
    this.focusSource = '',
    this.focusUpdatedAt = '',
    this.allEvents = const [],
    this.visibleEvents = const [],
    this.selectedEventCategory,
    this.calendarOnlyPortfolio = false,
    this.errorMessage,
  });

  final NewsFocusStatus status;
  final List<String> portfolioTickers;
  final List<NewsItemEntity> allNews;
  final List<NewsItemEntity> visibleNews;
  final bool onlyPortfolio;
  final List<FocusIndicatorEntity> focusIndicators;
  final String focusSource;
  final String focusUpdatedAt;
  final List<MarketEventEntity> allEvents;
  final List<MarketEventEntity> visibleEvents;
  final String? selectedEventCategory;
  final bool calendarOnlyPortfolio;
  final String? errorMessage;

  @override
  List<Object?> get props => [
        status,
        portfolioTickers,
        allNews,
        visibleNews,
        onlyPortfolio,
        focusIndicators,
        focusSource,
        focusUpdatedAt,
        allEvents,
        visibleEvents,
        selectedEventCategory,
        calendarOnlyPortfolio,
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
    final normalizedTickers = event.portfolioTickers
        .map((t) => t.trim().toUpperCase())
        .where((t) => t.isNotEmpty)
        .toList(growable: false);

    emit(
      NewsFocusState(
        status: NewsFocusStatus.loading,
        portfolioTickers: normalizedTickers,
        allNews: state.allNews,
        visibleNews: state.visibleNews,
        onlyPortfolio: state.onlyPortfolio,
        focusIndicators: state.focusIndicators,
        focusSource: state.focusSource,
        focusUpdatedAt: state.focusUpdatedAt,
        allEvents: state.allEvents,
        visibleEvents: state.visibleEvents,
        selectedEventCategory: state.selectedEventCategory,
        calendarOnlyPortfolio: state.calendarOnlyPortfolio,
      ),
    );

    final focusResult = await _repository.fetchFocusIndicators();
    final calendarResult = await _repository.fetchMarketCalendar(
      tickers: normalizedTickers,
    );
    final bulletin = focusResult.dataOrNull;
    final focus = bulletin?.indicators ?? const <FocusIndicatorEntity>[];
    final focusSource = bulletin?.source ?? '';
    final focusUpdatedAt = bulletin?.updatedAt ?? '';
    final events = calendarResult.dataOrNull ?? const <MarketEventEntity>[];

    emit(
      NewsFocusState(
        status: NewsFocusStatus.loading,
        portfolioTickers: normalizedTickers,
        allNews: state.allNews,
        visibleNews: state.visibleNews,
        onlyPortfolio: state.onlyPortfolio,
        focusIndicators: focus,
        focusSource: focusSource,
        focusUpdatedAt: focusUpdatedAt,
        allEvents: events,
        visibleEvents: _filterEvents(
          events,
          state.selectedEventCategory,
          state.portfolioTickers,
          state.calendarOnlyPortfolio,
        ),
        selectedEventCategory: state.selectedEventCategory,
        calendarOnlyPortfolio: state.calendarOnlyPortfolio,
      ),
    );

    final result = await _repository.fetchNews(
      portfolioTickers: normalizedTickers,
    );

    result.fold(
      onSuccess: (items) {
        emit(
          NewsFocusState(
            status: NewsFocusStatus.ready,
            portfolioTickers: normalizedTickers,
            allNews: items,
            visibleNews:
                _filterNews(items, normalizedTickers, state.onlyPortfolio),
            onlyPortfolio: state.onlyPortfolio,
            focusIndicators: focus,
            focusSource: focusSource,
            focusUpdatedAt: focusUpdatedAt,
            allEvents: events,
            visibleEvents: _filterEvents(
              events,
              state.selectedEventCategory,
              normalizedTickers,
              state.calendarOnlyPortfolio,
            ),
            selectedEventCategory: state.selectedEventCategory,
            calendarOnlyPortfolio: state.calendarOnlyPortfolio,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          NewsFocusState(
            status: NewsFocusStatus.failure,
            portfolioTickers: normalizedTickers,
            allNews: state.allNews,
            visibleNews: state.visibleNews,
            onlyPortfolio: state.onlyPortfolio,
            focusIndicators: focus,
            focusSource: focusSource,
            focusUpdatedAt: focusUpdatedAt,
            allEvents: events,
            visibleEvents: _filterEvents(
              events,
              state.selectedEventCategory,
              normalizedTickers,
              state.calendarOnlyPortfolio,
            ),
            selectedEventCategory: state.selectedEventCategory,
            calendarOnlyPortfolio: state.calendarOnlyPortfolio,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  void _onPortfolioOnlyToggled(
    NewsPortfolioOnlyToggled event,
    Emitter<NewsFocusState> emit,
  ) {
    emit(
      NewsFocusState(
        status: state.status,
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
        errorMessage: state.errorMessage,
      ),
    );
  }

  List<NewsItemEntity> _filterNews(
    List<NewsItemEntity> items,
    List<String> ownedTickers,
    bool onlyPortfolio,
  ) {
    if (!onlyPortfolio) return items;
    final ownedSet = ownedTickers.toSet();
    return items
        .where(
          (item) => item.relatedTickers.any(
            (t) => ownedSet.contains(t.toUpperCase()),
          ),
        )
        .toList(growable: false);
  }

  List<MarketEventEntity> _filterEvents(
    List<MarketEventEntity> events,
    String? category,
    List<String> portfolioTickers,
    bool onlyPortfolio,
  ) {
    final owned = portfolioTickers.map((t) => t.toUpperCase()).toSet();
    return events.where((e) {
      if (category != null && category.isNotEmpty && e.category != category) {
        return false;
      }
      if (!onlyPortfolio) return true;
      final ticker = e.ticker?.trim().toUpperCase();
      if (ticker == null || ticker.isEmpty) return true;
      return owned.contains(ticker);
    }).toList(growable: false);
  }
}
