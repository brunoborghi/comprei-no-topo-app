import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class OverviewMarketPulseState extends Equatable {
  const OverviewMarketPulseState({
    this.loadingFocus = true,
    this.loadingNews = true,
    this.focusIndicators = const <FocusIndicatorEntity>[],
    this.news = const <NewsItemEntity>[],
  });

  final bool loadingFocus;
  final bool loadingNews;
  final List<FocusIndicatorEntity> focusIndicators;
  final List<NewsItemEntity> news;

  OverviewMarketPulseState copyWith({
    bool? loadingFocus,
    bool? loadingNews,
    List<FocusIndicatorEntity>? focusIndicators,
    List<NewsItemEntity>? news,
  }) {
    return OverviewMarketPulseState(
      loadingFocus: loadingFocus ?? this.loadingFocus,
      loadingNews: loadingNews ?? this.loadingNews,
      focusIndicators: focusIndicators ?? this.focusIndicators,
      news: news ?? this.news,
    );
  }

  @override
  List<Object?> get props => [loadingFocus, loadingNews, focusIndicators, news];
}

@injectable
final class OverviewMarketPulseCubit extends Cubit<OverviewMarketPulseState> {
  OverviewMarketPulseCubit(this._liveMarketRepository)
    : super(const OverviewMarketPulseState());

  final LiveMarketRepository _liveMarketRepository;

  Future<void> loadFocus() async {
    final result = await _liveMarketRepository.fetchFocusIndicators();
    if (isClosed) return;
    emit(
      state.copyWith(
        loadingFocus: false,
        focusIndicators: result.dataOrNull?.indicators ?? const [],
      ),
    );
  }

  Future<void> loadNews({required List<String> portfolioTickers}) async {
    final result = await _liveMarketRepository.fetchNews(
      portfolioTickers: portfolioTickers,
    );
    if (isClosed) return;
    emit(
      state.copyWith(
        loadingNews: false,
        news: result.dataOrNull ?? const [],
      ),
    );
  }
}
