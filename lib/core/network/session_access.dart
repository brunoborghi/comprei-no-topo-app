import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A geração distingue inclusive duas entradas consecutivas do mesmo titular.
final class SessionAccess {
  static final _sessions = Expando<SessionAccess>();
  static final _clients = Expando<SessionAccess>();
  void bind(Dio client) => _clients[client] = this;
  static int? generationOf(Dio client) => _clients[client]?.generation;
  static SessionAccess forAuth(FirebaseAuth auth) =>
      _sessions[auth] ??= SessionAccess();

  int _generation = 0;
  int get generation => _generation;
  String? _owner;
  bool _authorized = false;
  CancelToken _cancel = CancelToken();
  CancelToken get cancel => _cancel;
  Future<String?>? _refresh;
  int _tokenVersion = 0;
  int get tokenVersion => _tokenVersion;
  String? _lastRefresh;

  Future<String?> refreshAfter(int version, Future<String?> Function() load) {
    if (version < _tokenVersion) return Future.value(_lastRefresh);
    return refresh(load);
  }

  final Set<CancelToken> _requests = {};

  int begin(String uid) {
    if (_owner != uid) {
      invalidate();
      _owner = uid;
    }
    return _generation;
  }

  bool matches(String? uid, int generation) =>
      uid != null && uid == _owner && generation == _generation;

  bool allows(String? uid, int generation) =>
      _authorized && matches(uid, generation);

  bool approve(String uid, int generation) {
    if (!matches(uid, generation)) return false;
    _authorized = true;
    return true;
  }

  void track(RequestOptions options) {
    options.cancelToken ??= CancelToken();
    _requests.add(options.cancelToken!);
  }

  void complete(RequestOptions options) =>
      _requests.remove(options.cancelToken);

  Future<String?> refresh(Future<String?> Function() load) {
    final current = _generation;
    return _refresh ??= Future.sync(load)
        .then((value) {
          if (current != _generation) return null;
          _tokenVersion++;
          _lastRefresh = value;
          return value;
        })
        .whenComplete(() {
          if (current == _generation) _refresh = null;
        });
  }

  void Function()? onRevoked;

  void revoke() {
    invalidate();
    onRevoked?.call();
  }

  void invalidate() {
    _generation++;
    _tokenVersion = 0;
    _lastRefresh = null;
    _owner = null;
    _authorized = false;
    _refresh = null;
    _cancel.cancel('Sessão encerrada');
    _cancel = CancelToken();
    for (final request in _requests) {
      if (!request.isCancelled) request.cancel('Sessão encerrada');
    }
    _requests.clear();
  }
}

/// Apenas chaves legadas sem titular. Nunca apaga recibos pendentes.
Future<void> clearLegacyPrivateData(SharedPreferences prefs) async {
  for (final key in const [
    'comprei_no_topo_local_portfolio_v1',
    'comprei_no_topo_price_alerts_v1',
    'comprei_no_topo_cerrado_notes_v1',
  ]) {
    if (prefs.containsKey(key) && !await prefs.remove(key)) {
      throw StateError('Falha ao limpar dados locais de uma sessão anterior.');
    }
  }
}
