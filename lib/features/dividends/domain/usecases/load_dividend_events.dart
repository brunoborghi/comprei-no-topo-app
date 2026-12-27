import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';

typedef DividendEvents = Map<String, List<CorporateEventEntity>>;

/// Only the requested symbols can replace a previous successful batch.
final class LoadDividendEvents {
  const LoadDividendEvents(this._repository);
  final MarketQuotesRepository _repository;
  static const batchSize = 12;
  Future<Result<DividendEvents>> call(List<String> tickers) async {
    if (tickers.isEmpty || tickers.length > batchSize) {
      return const Err(
        ValidationFailure(
          message: 'Não foi possível conferir estes proventos.',
        ),
      );
    }
    try {
      final result = await _repository.fetchCorporateEvents(
        tickers,
        range: '5y',
      );
      final batch = result.dataOrNull;
      if (batch == null) return Err(result.failureOrNull!);
      final events = <String, List<CorporateEventEntity>>{};
      for (final item in batch.eventsByTicker.entries) {
        final key = item.key.trim().toUpperCase();
        if (!tickers.contains(key) ||
            events.containsKey(key) ||
            item.value.any(
              (event) => event.ticker.trim().toUpperCase() != key,
            )) {
          return const Err(
            ServerFailure(
              message: 'Os proventos recebidos são de outro ativo.',
            ),
          );
        }
        events[key] = List.unmodifiable(item.value);
      }
      return Success(Map.unmodifiable(events));
    } on Exception {
      return const Err(NetworkFailure());
    }
  }
}
