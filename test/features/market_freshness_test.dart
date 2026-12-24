import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';

void main() {
  for (final size in [36, 71]) {
    test('keeps every ticker in batches of at most 35 for $size', () async {
      final dio = Dio();
      final symbols = List.generate(size, (i) => 'TEST$i');
      final sent = <String>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            final batch = (o.queryParameters['tickers'] as String).split(',');
            expect(batch.length, lessThanOrEqualTo(35));
            sent.addAll(batch);
            h.resolve(
              Response(
                requestOptions: o,
                data: <String, dynamic>{
                  'quotes': <String, dynamic>{},
                  'requestedCount': batch.length,
                },
              ),
            );
          },
        ),
      );
      final result = await MarketRemoteDataSourceImpl(dio).fetchQuotes(symbols);
      expect(sent, symbols);
      expect(result.requestedCount, size);
    });
  }
}
