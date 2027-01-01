import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/network/cancellable_request.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// As onze rotas da Bússola. Devolve o corpo; quem lê é o repositório.
@lazySingleton
class InsightsApi {
  const InsightsApi(this._dio);
  final Dio _dio;

  Future<Object?> budget(String owner, CancellationSignal? signal) =>
      _send('GET', '/api/v1/ai/budget', owner, signal);

  Future<Object?> seenFindings(String owner, CancellationSignal? signal) =>
      _send('GET', '/api/v1/ai/findings/seen', owner, signal);

  Future<Object?> markFindingsSeen(
    String owner,
    List<String> ids,
    CancellationSignal? signal,
  ) => _send('PUT', '/api/v1/ai/findings/seen', owner, signal, {'ids': ids});

  Future<Object?> letters(String owner, CancellationSignal? signal) =>
      _send('GET', '/api/v1/ai/letters', owner, signal);

  Future<Object?> writeLetter(
    String owner,
    Map<String, Object?> body,
    CancellationSignal? signal,
  ) => _send('POST', '/api/v1/ai/letters', owner, signal, body);

  Future<Object?> explain(
    String owner,
    Map<String, Object?> body,
    CancellationSignal? signal,
  ) => _send('POST', '/api/v1/ai/explanations', owner, signal, body);

  Future<Object?> theses(String owner, CancellationSignal? signal) =>
      _send('GET', '/api/v1/ai/theses', owner, signal);

  Future<Object?> saveThesis(
    String owner,
    String ticker,
    Map<String, Object?> body,
    CancellationSignal? signal,
  ) => _send(
    'PUT',
    '/api/v1/ai/theses/${Uri.encodeComponent(ticker)}',
    owner,
    signal,
    body,
  );

  Future<Object?> deleteThesis(
    String owner,
    String ticker,
    CancellationSignal? signal,
  ) => _send(
    'DELETE',
    '/api/v1/ai/theses/${Uri.encodeComponent(ticker)}',
    owner,
    signal,
  );

  Future<Object?> checkThesis(
    String owner,
    String ticker,
    bool force,
    CancellationSignal? signal,
  ) => _send(
    'POST',
    '/api/v1/ai/theses/${Uri.encodeComponent(ticker)}/check',
    owner,
    signal,
    {'force': force},
  );

  Future<Object?> earningsNote(
    String owner,
    String ticker,
    CancellationSignal? signal,
  ) => _send(
    'POST',
    '/api/v1/ai/earnings-notes/${Uri.encodeComponent(ticker)}',
    owner,
    signal,
  );

  Future<Object?> _send(
    String method,
    String path,
    String owner,
    CancellationSignal? signal, [
    Map<String, Object?>? body,
  ]) async {
    final generation = SessionAccess.generationOf(_dio);
    final request = CancellableRequest(signal);
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        cancelToken: request.token,
        options: DioClientFactory.aiRequestOptions().copyWith(
          method: method,
          extra: {'expectedOwnerId': owner, 'sessionGeneration': ?generation},
        ),
      );
      // A sessão pode mudar entre a resposta e quem a espera.
      if (generation != SessionAccess.generationOf(_dio)) {
        throw DioException(
          requestOptions: response.requestOptions,
          type: DioExceptionType.cancel,
        );
      }
      return response.data;
    } finally {
      request.dispose();
    }
  }
}
