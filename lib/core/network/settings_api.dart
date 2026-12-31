import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';
import 'package:comprei_no_topo_app/core/contracts/remote_settings_source.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/cancellable_request.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/core/network/json_values.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// `GET /api/v1/config`. Sem nova tentativa automática: a próxima leitura já
/// está marcada por quem chama.
@LazySingleton(as: RemoteSettingsSource)
final class SettingsApi implements RemoteSettingsSource {
  SettingsApi(this._dio);

  final Dio _dio;

  static final _current = Expando<(int?, RemoteSettings)>();

  /// A última configuração lida por [client] nesta sessão, para a camada de
  /// dados. Sem leitura, ou depois da troca de conta, os padrões. A tela lê o
  /// `SettingsCubit`.
  static RemoteSettings settingsOf(Dio client) {
    final known = _current[client];
    return known != null && known.$1 == SessionAccess.generationOf(client)
        ? known.$2
        : RemoteSettings.defaults;
  }

  @override
  Future<Result<SettingsRead>> read({
    String? etag,
    CancellationSignal? signal,
  }) async {
    final generation = SessionAccess.generationOf(_dio);
    final request = CancellableRequest(signal);
    try {
      final response = await _dio.get<Object?>(
        '/api/v1/config',
        cancelToken: request.token,
        options: Options(
          headers: {'If-None-Match': ?etag},
          validateStatus: (status) =>
              status == 304 || status != null && status >= 200 && status < 300,
          extra: {'sessionGeneration': ?generation, 'skipAutomaticRetry': true},
        ),
      );
      if (response.statusCode == 304) return const Success(SettingsUnchanged());
      final body = response.data;
      if (body is! Map || body['values'] is! Map) return _invalidFormat;
      final settings = RemoteSettings.read(
        jsonMap(body['values']),
        revision: jsonCount(body['revision']) ?? 0,
      );
      _current[_dio] = (generation, settings);
      return Success(
        SettingsChanged(
          settings,
          sessions: _sessions(body['sessions']),
          etag: response.headers.value('etag'),
        ),
      );
    } on DioException catch (e) {
      return Err(DioClientFactory.mapDioException(e));
    } finally {
      request.dispose();
    }
  }

  /// Um mercado ilegível invalida o conjunto: vale a regra de reserva.
  static MarketSessions? _sessions(Object? raw) {
    if (raw is! Map) return null;
    MarketSession? market(String name) {
      final value = raw[name];
      if (value is! Map) return null;
      final open = value['open'];
      final next = value['nextChangeAt'];
      final at = jsonDate(next)?.toUtc();
      return open is bool && (next == null || at != null)
          ? MarketSession(open: open, nextChangeAt: at)
          : null;
    }

    final (b3, us, fx, crypto) = (
      market('b3'),
      market('us'),
      market('fx'),
      market('crypto'),
    );
    return b3 == null || us == null || fx == null || crypto == null
        ? null
        : MarketSessions(b3: b3, us: us, fx: fx, crypto: crypto);
  }

  static const _invalidFormat = Err<SettingsRead>(
    ServerFailure(message: CntFailureCopy.unavailable, code: 'invalid_format'),
  );
}
