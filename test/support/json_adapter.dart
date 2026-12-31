import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Transporte que devolve [body] e guarda os pedidos.
class JsonAdapter implements HttpClientAdapter {
  Object? body;
  int status = 200;

  /// Só responde ao cancelamento.
  bool hold = false;
  bool cancelled = false;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (hold) {
      await cancelFuture;
      cancelled = true;
    }
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
