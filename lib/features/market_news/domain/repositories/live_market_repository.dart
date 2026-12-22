import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';

abstract interface class LiveMarketRepository {
  Future<Result<CandleSeriesEntity>> fetchCandles({
    required String symbol,
    String range = '6mo',
    String interval = '1d',
  });

  Future<Result<List<NewsItemEntity>>> fetchNews({
    List<String> portfolioTickers = const [],
  });

  Future<Result<FocusBulletinEntity>> fetchFocusIndicators();
  Future<Result<List<MarketEventEntity>>> fetchMarketCalendar({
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
