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
    this.allEvents = const [],
    this.visibleEvents = const [],
    this.selectedEventCategory,
    this.errorMessage,
  });

  final NewsFocusStatus status;
  final List<String> portfolioTickers;
  final List<NewsItemEntity> allNews;
  final List<NewsItemEntity> visibleNews;
  final bool onlyPortfolio;
  final List<FocusIndicatorEntity> focusIndicators;
  final List<MarketEventEntity> allEvents;
  final List<MarketEventEntity> visibleEvents;
  final String? selectedEventCategory;
  final String? errorMessage;

  @override
  List<Object?> get props => [
        status,
        portfolioTickers,
        allNews,
        visibleNews,
        onlyPortfolio,
        focusIndicators,
        allEvents,
        visibleEvents,
        selectedEventCategory,
        errorMessage,
      ];
}

@injectable
class NewsFocusBloc extends Bloc<NewsFocusEvent, NewsFocusState> {
  NewsFocusBloc(this._repository) : super(const NewsFocusState()) {
    on<NewsFocusLoaded>(_onLoaded, transformer: restartable());
    on<NewsPortfolioOnlyToggled>(_onPortfolioOnlyToggled);
    on<NewsCalendarCategoryChanged>(_onCalendarCategoryChanged);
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

    final focus = _repository.getFocusIndicators();
    final events = _repository.getMarketCalendar();

    emit(
      NewsFocusState(
        status: NewsFocusStatus.loading,
        portfolioTickers: normalizedTickers,
        allNews: state.allNews,
        visibleNews: state.visibleNews,
        onlyPortfolio: state.onlyPortfolio,
        focusIndicators: focus,
        allEvents: events,
        visibleEvents: _filterEvents(events, state.selectedEventCategory),
        selectedEventCategory: state.selectedEventCategory,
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
            allEvents: events,
            visibleEvents: _filterEvents(events, state.selectedEventCategory),
            selectedEventCategory: state.selectedEventCategory,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          NewsFocusState(
            status: NewsFocusStatus.failure,
            portfolioTickers: normalizedTickers,
            focusIndicators: focus,
            allEvents: events,
            visibleEvents: _filterEvents(events, state.selectedEventCategory),
            selectedEventCategory: state.selectedEventCategory,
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
        allEvents: state.allEvents,
        visibleEvents: state.visibleEvents,
        selectedEventCategory: state.selectedEventCategory,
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
        allEvents: state.allEvents,
        visibleEvents: _filterEvents(state.allEvents, event.category),
        selectedEventCategory: event.category,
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
  ) {
    if (category == null || category.isEmpty) return events;
    return events.where((e) => e.category == category).toList(growable: false);
  }
}
