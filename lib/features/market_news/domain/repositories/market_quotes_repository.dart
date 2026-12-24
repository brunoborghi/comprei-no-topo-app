import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';

abstract interface class MarketQuotesRepository {
  /// Fetches batch live quotes from `GET /api/market/quotes?tickers=...` (up to 35 tickers).
  Future<Result<MarketQuotesBatchEntity>> fetchQuotes(List<String> tickers);

  /// Searches B3 and Global symbols via `GET /api/market/search?q=...&market=...`.
  Future<Result<List<MarketSearchItemEntity>>> searchSymbols(
    String query, {
    String? market,
  });

  /// Fetches paginated universal market catalog from `GET /api/market/catalog`.
  Future<Result<MarketCatalogPageEntity>> fetchCatalog({
    String market = 'todos',
    String? search,
    String? sector,
    int limit = 40,
    int page = 1,
    String? cursor,
  });

  /// Fetches dynamic on-demand asset profile from `GET /api/market/profile/{ticker}`.
  Future<Result<DynamicAssetProfileEntity>> fetchAssetProfile(String ticker);

  /// Fetches batch corporate events (dividends, JCP, splits, bonuses) from `GET /api/market/events`.
  Future<Result<CorporateEventsBatchEntity>> fetchCorporateEvents(
    List<String> tickers, {
    String range = '5y',
  });
}
