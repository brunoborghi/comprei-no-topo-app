import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:dio/dio.dart';

typedef _Key = (int?, Uri, CancelToken?);

/// Shares only outstanding market GETs. Separate cancellation tokens are
/// independent requests. The next tick or manual action can always retry.
final class MarketReads {
  MarketReads(this._dio);

  // Macro and Focus decode the same public response. Each reader owns its
  // cancellation. Never share a request between clients or session generations.
  static final _macroCalls = Expando<Map<int?, _MacroCall>>();
  Future<Response<Map<String, dynamic>>> macro(CancelToken? reader) async {
    if (reader?.isCancelled == true) throw reader!.cancelError!;
    final calls = _macroCalls[_dio] ??= <int?, _MacroCall>{};
    final current = generation;
    final call = calls.putIfAbsent(current, () {
      final token = CancelToken();
      return _MacroCall(
        token,
        get('/api/market/macro', const {}, cancelToken: token).whenComplete(() {
          if (identical(calls[current]?.token, token)) calls.remove(current);
        }),
      );
    });
    call.readers++;
    try {
      return await Future.any([
        call.response,
        if (reader != null)
          reader.whenCancel.then<Response<Map<String, dynamic>>>(
            (error) => throw error,
          ),
      ]);
    } finally {
      if (--call.readers == 0 && identical(calls[current], call)) {
        calls.remove(current);
        call.token.cancel();
      }
    }
  }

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
        _active.removeWhere((k, _) => k == key);
      }
    });
  }
}

final class _MacroCall {
  _MacroCall(this.token, this.response);
  final CancelToken token;
  final Future<Response<Map<String, dynamic>>> response;
  int readers = 0;
}
