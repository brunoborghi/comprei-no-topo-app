import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/benchmark_history.dart';

@LazySingleton(as: BenchmarkHistoryLoader)
class BenchmarkApi implements BenchmarkHistoryLoader {
  const BenchmarkApi(this._dio);
  final Dio _dio;

  @override
  Future<BenchmarkHistory> load(String owner) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/portfolio/benchmarks',
      options: Options(extra: {'expectedOwnerId': owner}),
    );
    final indices = response.data?['indices'];
    if (indices is! List) throw const FormatException();
    final result =
        <String, ({String currency, Map<String, double> returnsPct})>{};
    for (final entry in indices.whereType<Map>()) {
      final symbol = entry['symbol'],
          currency = entry['currency'],
          raw = entry['returnsPct'];
      if (symbol is! String || currency is! String || raw is! Map) continue;
      final rates = <String, double>{};
      for (final item in raw.entries) {
        final month = item.key, value = item.value;
        if (month is String && value is num && value.isFinite && value > -100) {
          rates[month] = value.toDouble();
        }
      }
      result[symbol] = (currency: currency, returnsPct: rates);
    }
    return result;
  }
}
