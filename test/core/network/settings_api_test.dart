import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/remote_settings_source.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/core/network/settings_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

final class _Server implements HttpClientAdapter {
  _Server(this.reply);
  ResponseBody Function() reply;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? body,
    Future<void>? cancel,
  ) async {
    requests.add(options);
    return reply();
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object? body, {int status = 200, String? etag}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        'content-type': ['application/json'],
        if (etag != null) 'etag': [etag],
      },
    );

const _market = {'open': true, 'nextChangeAt': '2027-01-08T21:20:00Z'};
const _sessions = {
  'b3': _market,
  'us': {'open': false, 'nextChangeAt': '2027-01-08T14:30:00Z'},
  'fx': _market,
  'crypto': {'open': true, 'nextChangeAt': null},
};

Map<String, Object?> _body({Object? sessions}) => {
  'revision': 4,
  'values': {'refresh.b3Seconds': 60},
  'sessions': sessions,
  'serverTime': '2027-01-08T14:00:00Z',
};

void main() {
  (SettingsApi, _Server, Dio) build(ResponseBody Function() reply) {
    final server = _Server(reply);
    // O cliente de verdade, com a nova tentativa automática dele.
    final dio = DioClientFactory.create(baseUrl: 'https://api.example')
      ..httpClientAdapter = server;
    addTearDown(dio.close);
    return (SettingsApi(dio), server, dio);
  }

  test('lê revisão, mercados e ETag', () async {
    final (api, server, _) = build(
      () => _json(_body(sessions: _sessions), etag: 'W/"a"'),
    );
    final read = (await api.read()).dataOrNull! as SettingsChanged;
    expect(server.requests.single.path, '/api/v1/config');
    expect(server.requests.single.headers, isNot(contains('If-None-Match')));
    expect(read.settings, const RemoteSettings(revision: 4));
    expect(read.etag, 'W/"a"');
    expect(read.sessions!.b3.open, isTrue);
    expect(read.sessions!.us.nextChangeAt, DateTime.utc(2027, 1, 8, 14, 30));
    expect(read.sessions!.crypto.nextChangeAt, isNull);
  });

  test('mercados ausentes ou ilegíveis ficam para a regra local', () async {
    for (final sessions in [
      null,
      'x',
      {..._sessions}..remove('fx'),
      {
        ..._sessions,
        'b3': {'open': 'sim', 'nextChangeAt': null},
      },
      {
        ..._sessions,
        'b3': {'open': true, 'nextChangeAt': 'amanhã'},
      },
    ]) {
      final (api, _, _) = build(() => _json(_body(sessions: sessions)));
      final read = (await api.read()).dataOrNull! as SettingsChanged;
      expect(read.sessions, isNull, reason: '$sessions');
    }
  });

  test('manda o ETag e entende 304', () async {
    final (api, server, _) = build(() => ResponseBody.fromString('', 304));
    final result = await api.read(etag: 'W/"a"');
    expect(result.dataOrNull, isA<SettingsUnchanged>());
    expect(server.requests.single.headers['If-None-Match'], 'W/"a"');
  });

  test('falha sem nova tentativa automática', () async {
    final (api, server, _) = build(() => _json({'error': 'x'}, status: 503));
    expect((await api.read()).isErr, isTrue);
    expect(server.requests, hasLength(1));
  });

  test('corpo sem values é falha', () async {
    final (api, _, dio) = build(() => _json({'revision': 1}));
    expect((await api.read()).failureOrNull?.code, 'invalid_format');
    expect(SettingsApi.settingsOf(dio), RemoteSettings.defaults);
  });

  test('leitura cancelada não chega à rede', () async {
    final (api, _, _) = build(() => _json(_body()));
    final signal = CancellationSignal()..cancel();
    expect((await api.read(signal: signal)).failureOrNull?.code, 'cancelled');
  });

  test('a camada de dados vê a última leitura até a troca de conta', () async {
    final (api, server, dio) = build(() => _json(_body()));
    final session = SessionAccess()..bind(dio);
    expect(SettingsApi.settingsOf(dio), RemoteSettings.defaults);
    await api.read();
    expect(SettingsApi.settingsOf(dio).revision, 4);
    server.reply = () => _json(null, status: 500);
    await api.read();
    expect(SettingsApi.settingsOf(dio).revision, 4);
    session.invalidate();
    expect(SettingsApi.settingsOf(dio), RemoteSettings.defaults);
  });
}
