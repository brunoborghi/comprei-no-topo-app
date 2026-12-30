import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:dio/dio.dart';

/// Lê a conexão nas consultas que o app já faz. Entra por último na fila de
/// interceptadores, e por isso só vê a falha depois das novas tentativas.
///
/// Demora e erro do servidor não contam: a rede respondeu ou ainda pode
/// responder.
final class ConnectionMonitor extends Interceptor implements ConnectionSignal {
  final _changes = StreamController<bool>.broadcast(sync: true);
  bool _offline = false;

  @override
  bool get offline => _offline;

  @override
  Stream<bool> get changes => _changes.stream;

  void _set(bool offline) {
    if (_offline == offline || _changes.isClosed) return;
    _offline = offline;
    _changes.add(offline);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _set(false);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response != null) {
      _set(false);
    } else if (err.type == DioExceptionType.connectionError) {
      _set(true);
    }
    handler.next(err);
  }

  Future<void> close() => _changes.close();
}
