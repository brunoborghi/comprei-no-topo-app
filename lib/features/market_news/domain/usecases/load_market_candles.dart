import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';

import '../entities/market_intelligence_entities.dart';
import '../repositories/live_market_repository.dart';

final class LoadMarketCandles {
  const LoadMarketCandles(this._market);
  final LiveMarketRepository _market;

  Future<Result<CandleSeriesEntity>> call(
    MarketRead read, {
    required String symbol,
    required String range,
    required String interval,
  }) async {
    final result = await _market.fetchCandles(
      symbol: symbol,
      range: range,
      interval: interval,
      read: read,
    );
    final data = result.dataOrNull;
    if (data == null) return result;
    String normalize(String value) =>
        value.trim().toUpperCase().replaceFirst(RegExp(r'\.SA$'), '');
    if (normalize(data.symbol) != normalize(symbol) ||
        data.range != range ||
        data.interval != interval) {
      return const Err(
        ServerFailure(
          code: 'market_candle_mismatch',
          message: 'Série incompatível com a consulta.',
        ),
      );
    }
    return result;
  }
}
