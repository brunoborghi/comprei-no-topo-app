import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';

void main() {
  for (final size in [36, 101, 230]) {
    test('keeps every ticker in batches of at most 100 for $size', () async {
      final dio = Dio();
      final symbols = List.generate(size, (i) => 'TEST$i');
      final sent = <String>[];
      var requests = 0;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            final batch = (o.queryParameters['tickers'] as String).split(',');
            expect(batch.length, lessThanOrEqualTo(100));
            requests++;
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
      expect(requests, (size / 100).ceil());
      expect(result.requestedCount, size);
    });
  }
}
