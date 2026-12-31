import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class MarketOverviewEvent {
  const MarketOverviewEvent();
}

final class OverviewFocusRequested extends MarketOverviewEvent {
  const OverviewFocusRequested({this.retry = false});

  /// Lê de novo depois de uma falha.
  final bool retry;
}

final class OverviewNewsRequested extends MarketOverviewEvent {
  OverviewNewsRequested(Iterable<String> tickers, {this.retry = false})
    : tickers = List.unmodifiable(tickers);

  final List<String> tickers;
  final bool retry;
}

final class MarketOverviewState extends Equatable {
  const MarketOverviewState({this.focus, this.news});

  final Result<FocusBulletinEntity>? focus;
  final Result<List<NewsItemEntity>>? news;

  @override
  List<Object?> get props => [focus, news];
}

/// One panel per owner. Focus is independent of portfolio readiness.
/// A second ready transition must not repeat a pending or completed read.
final class MarketOverviewBloc
    extends Bloc<MarketOverviewEvent, MarketOverviewState> {
  MarketOverviewBloc(LiveMarketRepository repository)
    : super(const MarketOverviewState()) {
    on<OverviewFocusRequested>((event, emit) async {
      if (event.retry && (state.focus?.isErr ?? false)) {
        emit(MarketOverviewState(news: state.news));
      }
      if (state.focus != null) return;
      final result = await repository.fetchFocusIndicators(read: _focus);
      if (isClosed || emit.isDone) return;
      emit(MarketOverviewState(focus: result, news: state.news));
    }, transformer: droppable());
    on<OverviewNewsRequested>((event, emit) async {
      if (event.retry && (state.news?.isErr ?? false)) {
        emit(MarketOverviewState(focus: state.focus));
      }
      if (state.news != null) return;
      final result = await repository.fetchNewsFeed(
        NewsFeedQuery(tickers: event.tickers, maxItems: headlines),
        read: _news,
      );
      if (isClosed || emit.isDone) return;
      emit(MarketOverviewState(focus: state.focus, news: result));
    }, transformer: droppable());
  }

  /// Quantas manchetes o painel mostra.
  static const headlines = 4;

  final _focus = MarketRead(), _news = MarketRead();
  @override
  Future<void> close() {
    _focus.cancel();
    _news.cancel();
    return super.close();
  }
}
