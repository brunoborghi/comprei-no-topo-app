import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';

abstract interface class LiveMarketRepository {
  Future<Result<CandleSeriesEntity>> fetchCandles({
    required String symbol,
    String range = '6mo',
    String interval = '1d',
    MarketRead? read,
  });

  Future<Result<List<NewsItemEntity>>> fetchNews({
    MarketRead? read,
    List<String> portfolioTickers = const [],
  });

  /// Versão 3 do feed, com o resumo e os filtros. [fetchNews] segue na 2.
  Future<Result<FeedItems<NewsItemEntity>>> fetchNewsFeed(
    NewsFeedQuery query, {
    MarketRead? read,
  });

  Future<Result<FocusBulletinEntity>> fetchFocusIndicators({MarketRead? read});
  Future<Result<List<MarketEventEntity>>> fetchMarketCalendar({
    MarketRead? read,
    List<String> tickers = const [],
    String? from,
    String? to,
    String? category,
  });

  Stream<List<PriceAlertEntity>> watchPriceAlerts({
    required String ownerId,
    required bool isAuthenticated,
  });

  Future<Result<PriceAlertEntity>> upsertPriceAlert({
    required String ownerId,
    required bool isAuthenticated,
    required PriceAlertEntity alert,
  });

  Future<Result<void>> deletePriceAlert({
    required String ownerId,
    required bool isAuthenticated,
    required String alertId,
  });
}
