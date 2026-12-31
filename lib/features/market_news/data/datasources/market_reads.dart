import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/core/network/settings_api.dart';
import 'package:dio/dio.dart';

typedef MarketBody = Response<Map<String, dynamic>>;

/// O prazo da guarda de cada leitura de mercado. Cotação, vela intradiária e
/// busca não têm guarda.
enum MarketKeep {
  news,
  macro,
  profile,
  history,
  events,
  financials;

  /// Só a vela diária e a semanal têm guarda.
  static MarketKeep? candles(String interval) =>
      interval == '1d' || interval == '1wk' ? history : null;

  Duration of(RemoteSettings settings) => switch (this) {
    news => settings.keepNews,
    macro => settings.keepMacro,
    profile => settings.keepProfile,
    history => settings.keepHistory,
    events => settings.keepEvents,
    financials => settings.keepFinancials,
  };
}

/// O pedido de quem tocou em atualizar: ignora a guarda e a substitui.
final class FreshReadToken extends CancelToken {}

/// As leituras de mercado de uma sessão. Com [MarketKeep], a resposta vale pelo
/// prazo da configuração, e os leitores do mesmo endereço dividem o pedido em
/// voo, cada um com o seu cancelamento. Sem ele, só se divide o pedido em voo do
/// mesmo leitor.
final class MarketReads {
  MarketReads(this._dio);

  /// Quantas respostas a guarda tem. Acima disso, sai a mais antiga.
  static const capacity = 200;

  // A guarda é do cliente, e não de quem lê: Visão geral e Panorama chegam por
  // repositórios diferentes.
  static final _guards = Expando<_Guard>();

  final Dio _dio;
  final _active = <(int?, Uri, CancelToken?), Future<MarketBody>>{};

  int? get generation => SessionAccess.generationOf(_dio);

  void checkSession(int? expected, String path) {
    if (generation != expected) {
      throw DioException(
        requestOptions: RequestOptions(path: path),
        type: DioExceptionType.cancel,
      );
    }
  }

  Future<MarketBody> macro(CancelToken? reader) => get(
    '/api/market/macro',
    const {},
    keep: MarketKeep.macro,
    cancelToken: reader,
  );

  /// [retry] mantém a nova tentativa automática do cliente.
  Future<MarketBody> get(
    String path,
    Map<String, Object> query, {
    MarketKeep? keep,
    CancelToken? cancelToken,
    bool retry = false,
    Duration? receiveTimeout,
  }) {
    // Normalize the identity only. The wire order and batch boundaries
    // follow the first caller, including batches of more than 35 symbols.
    final address = Uri(
      path: path,
      queryParameters: {
        for (final name in query.keys.toList()..sort())
          name: name == 'tickers'
              ? ('${query[name]}'.split(',')..sort()).join(',')
              : '${query[name]}',
      },
    );
    Future<MarketBody> ask(CancelToken? token) =>
        _ask(path, query, token, retry, receiveTimeout);
    if (keep != null) return _kept(address, keep, cancelToken, ask);
    final key = (generation, address, cancelToken);
    return _active.putIfAbsent(
      key,
      () => ask(cancelToken).whenComplete(() {
        _active.removeWhere((k, _) => k == key);
      }),
    );
  }

  Future<MarketBody> _ask(
    String path,
    Map<String, Object> query,
    CancelToken? token,
    bool retry,
    Duration? receiveTimeout,
  ) async {
    final current = generation;
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
      cancelToken: token,
      options: Options(
        receiveTimeout: receiveTimeout,
        extra: {
          'sessionGeneration': ?current,
          if (!retry) 'skipAutomaticRetry': true,
        },
      ),
    );
    checkSession(current, path);
    return response;
  }

  Future<MarketBody> _kept(
    Uri address,
    MarketKeep keep,
    CancelToken? reader,
    Future<MarketBody> Function(CancelToken token) ask,
  ) async {
    if (reader?.isCancelled == true) throw reader!.cancelError!;
    final guard = (_guards[_dio] ??= _Guard())..enter(generation);
    if (reader is! FreshReadToken) {
      final known = guard.kept[address];
      // O prazo é o de agora: a configuração chega depois da abertura.
      final life = keep.of(SettingsApi.settingsOf(_dio));
      if (known != null && clock.now().difference(known.at) < life) {
        return known.response;
      }
    }
    final flights = guard.flights;
    final flight = flights[address] ??= _Flight();
    flight.response ??= ask(flight.token)
        .then((response) {
          if (_worthKeeping(response.data)) guard.store(address, response);
          return response;
        })
        .whenComplete(() {
          if (identical(flights[address], flight)) flights.remove(address);
        });
    flight.readers++;
    try {
      return await Future.any([
        flight.response!,
        if (reader != null)
          reader.whenCancel.then<MarketBody>((error) => throw error),
      ]);
    } finally {
      if (--flight.readers == 0 && identical(flights[address], flight)) {
        flights.remove(address);
        flight.token.cancel();
      }
    }
  }

  /// Uma resposta `200` que só diz que a fonte falhou fica fora, para "Tentar de
  /// novo" consultar outra vez.
  static bool _worthKeeping(Map<String, dynamic>? body) {
    if (body == null || body.isEmpty) return false;
    final coverage = body['coverage'];
    if (coverage is Map && coverage['status'] == 'unavailable') return false;
    if (const {'expired', 'interrupted'}.contains(body['status'])) return false;
    final bars = body['bars'];
    return bars is! List || bars.isNotEmpty;
  }
}

final class _Guard {
  int? _generation;
  var flights = <Uri, _Flight>{};
  final kept = <Uri, ({MarketBody response, DateTime at})>{};

  /// Outra sessão começa sem nada da anterior.
  void enter(int? generation) {
    if (generation == _generation) return;
    _generation = generation;
    kept.clear();
    flights = {};
  }

  void store(Uri address, MarketBody response) {
    kept
      ..remove(address)
      ..[address] = (response: response, at: clock.now());
    if (kept.length > MarketReads.capacity) kept.remove(kept.keys.first);
  }
}

final class _Flight {
  final token = CancelToken();
  Future<MarketBody>? response;
  int readers = 0;
}
