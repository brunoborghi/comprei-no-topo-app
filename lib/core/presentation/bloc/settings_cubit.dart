import 'dart:async';

import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';
import 'package:comprei_no_topo_app/core/contracts/remote_settings_source.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class SettingsState extends Equatable {
  const SettingsState({required this.settings, required this.sessions});

  /// Sem resposta da API: os padrões do código e a regra local de pregão.
  factory SettingsState.initial(DateTime now) => SettingsState(
    settings: RemoteSettings.defaults,
    sessions: MarketSessions.local(
      now,
      b3: RemoteSettings.defaults.b3Hours,
      us: RemoteSettings.defaults.usHours,
    ),
  );

  final RemoteSettings settings;
  final MarketSessions sessions;

  @override
  List<Object?> get props => [settings, sessions];
}

/// A configuração em uso. Nenhuma tela espera por ela: o estado começa nos
/// padrões e uma falha mantém o que já se sabia.
@lazySingleton
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._source) : super(SettingsState.initial(clock.now()));

  static const readEvery = Duration(seconds: 300);

  /// Na volta do segundo plano, uma leitura mais nova que isto ainda serve.
  static const freshFor = Duration(seconds: 60);

  /// Folga para a API virar o estado do mercado antes da leitura.
  static const afterChange = Duration(seconds: 5);

  final RemoteSettingsSource _source;
  String? _owner, _etag;
  bool _foreground = true;
  DateTime? _readAt;
  Timer? _timer;
  CancellationSignal? _signal;
  Future<void>? _reading;

  /// Chamado depois da entrada validada. A mesma conta não relê.
  void signedIn(String ownerId) {
    if (isClosed || _owner == ownerId) return;
    _reset();
    _owner = ownerId;
    unawaited(refresh());
  }

  void signedOut() {
    if (isClosed || _owner == null) return;
    _reset();
  }

  void setForeground(bool foreground) {
    if (isClosed || _foreground == foreground) return;
    _foreground = foreground;
    _timer?.cancel();
    if (!foreground || _owner == null || _reading != null) return;
    final readAt = _readAt;
    if (readAt == null || clock.now().difference(readAt) > freshFor) {
      unawaited(refresh());
    } else {
      _schedule();
    }
  }

  /// Lê agora. Pedidos ao mesmo tempo esperam a mesma leitura.
  Future<void> refresh() =>
      isClosed || _owner == null ? Future<void>.value() : _reading ??= _read();

  Future<void> _read() async {
    final signal = _signal = CancellationSignal();
    _timer?.cancel();
    _readAt = clock.now();
    final result = await _source.read(etag: _etag, signal: signal);
    if (isClosed || signal.cancelled) return;
    _signal = null;
    _reading = null;
    final now = clock.now();
    final read = result.dataOrNull;
    if (read is SettingsChanged) _etag = read.etag;
    final settings = read is SettingsChanged ? read.settings : state.settings;
    final (b3, us) = (settings.b3Hours, settings.usHours);
    final sessions = read is SettingsChanged
        ? read.sessions ?? MarketSessions.local(now, b3: b3, us: us)
        : state.sessions;
    emit(
      SettingsState(
        settings: settings,
        // Um estado que já virou não pode parar nem manter a recarga.
        sessions: sessions.renewed(now, b3: b3, us: us),
      ),
    );
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    final readAt = _readAt;
    if (!_foreground || readAt == null) return;
    var due = readAt.add(readEvery);
    final change = state.sessions.nextChangeAt?.add(afterChange);
    if (change != null && change.isBefore(due)) due = change;
    final wait = due.difference(clock.now());
    _timer = Timer(wait.isNegative ? Duration.zero : wait, refresh);
  }

  void _reset() {
    _signal?.cancel();
    _signal = null;
    _reading = null;
    _timer?.cancel();
    _owner = null;
    _etag = null;
    _readAt = null;
    emit(SettingsState.initial(clock.now()));
  }

  @override
  Future<void> close() {
    _signal?.cancel();
    _timer?.cancel();
    return super.close();
  }
}
