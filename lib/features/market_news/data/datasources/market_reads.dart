import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:dio/dio.dart';

typedef _Key = (int?, Uri, CancelToken?);

/// Shares only outstanding market GETs. Separate cancellation tokens are
/// independent requests. The next tick or manual action can always retry.
final class MarketReads {
  MarketReads(this._dio);

  final Dio _dio;
  final _active = <_Key, Future<Response<Map<String, dynamic>>>>{};

  int? get generation => SessionAccess.generationOf(_dio);

  void checkSession(int? expected, String path) {
    if (generation != expected) {
      throw DioException(
        requestOptions: RequestOptions(path: path),
        type: DioExceptionType.cancel,
      );
    }
  }

  Future<Response<Map<String, dynamic>>> get(
    String path,
    Map<String, String> query, {
    CancelToken? cancelToken,
  }) {
    final current = generation;
    // Normalize the identity only. The wire order and batch boundaries
    // follow the first caller, including batches of more than 35 symbols.
    final tickers = query['tickers'];
    final identity = tickers == null
        ? query
        : {...query, 'tickers': (tickers.split(',')..sort()).join(',')};
    final key = (
      current,
      Uri(path: path, queryParameters: identity),
      cancelToken,
    );
    return _active.putIfAbsent(key, () async {
      try {
        final response = await _dio.get<Map<String, dynamic>>(
          path,
          queryParameters: query,
          cancelToken: cancelToken,
          options: Options(
            extra: {'sessionGeneration': ?current, 'skipAutomaticRetry': true},
          ),
        );
        checkSession(current, path);
        return response;
      } finally {
        _active.remove(key);
      }
    });
  }
}
