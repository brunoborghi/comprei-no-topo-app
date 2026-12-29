import 'package:comprei_no_topo_app/core/network/connection_monitor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Responde o que [next] manda, sem rede.
class _Adapter implements HttpClientAdapter {
  late ResponseBody Function(RequestOptions options) next;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async => next(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  test('Só a falha de rede conta como falta de conexão', () async {
    final monitor = ConnectionMonitor();
    final adapter = _Adapter();
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))
      ..httpClientAdapter = adapter
      ..interceptors.add(monitor);
    final changes = <bool>[];
    monitor.changes.listen(changes.add);
    Future<void> get(ResponseBody Function(RequestOptions) next) async {
      adapter.next = next;
      try {
        await dio.get<String>('/api');
      } on DioException catch (_) {}
    }

    Never fail(RequestOptions options, DioExceptionType type) =>
        throw DioException(requestOptions: options, type: type);
    ResponseBody ok(RequestOptions _) => ResponseBody.fromString('{}', 200);

    await get(ok);
    await get((o) => fail(o, DioExceptionType.receiveTimeout));
    await get((o) => fail(o, DioExceptionType.cancel));
    expect(monitor.offline, isFalse);
    await get((o) => fail(o, DioExceptionType.connectionError));
    await get((o) => fail(o, DioExceptionType.connectionError));
    expect(monitor.offline, isTrue);
    await get((o) => fail(o, DioExceptionType.receiveTimeout));
    expect(monitor.offline, isTrue, reason: 'A demora não diz que voltou');
    await get((_) => ResponseBody.fromString('', 500));
    expect(monitor.offline, isFalse, reason: 'O servidor respondeu');
    expect(changes, [true, false]);
    await monitor.close();
  });
}
