import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';

abstract interface class MarketQuotesRepository {
  /// Fetches batch live quotes from `GET /api/market/quotes?tickers=...` (up to 35 tickers).
  Future<Result<MarketQuotesBatchEntity>> fetchQuotes(List<String> tickers);

  /// Searches B3 and Global symbols via `GET /api/market/search?q=...`.
  Future<Result<List<MarketSearchItemEntity>>> searchSymbols(String query);
}
