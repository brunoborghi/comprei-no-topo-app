import 'dart:async';

import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/notifications/push_service.dart';
import 'package:comprei_no_topo_app/features/notices/domain/repositories/push_device_repository.dart';
import 'package:comprei_no_topo_app/features/notices/domain/usecases/notices_usecases.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

enum PushStatus {
  /// Sem titular, ou antes da primeira leitura.
  unknown,

  /// iOS, computador ou navegador sem Web Push.
  unsupported,

  /// Dá para ligar.
  off,

  /// O titular recusou. Só as configurações do sistema mudam isso.
  denied,
  on,
}

final class PushState extends Equatable {
  const PushState(this.status, {this.busy = false, this.error});

  final PushStatus status;
  final bool busy;
  final String? error;

  @override
  List<Object?> get props => [status, busy, error];
}

/// As notificações deste aparelho. Só [enable], num toque do titular, pede
/// permissão.
@lazySingleton
class PushCubit extends Cubit<PushState> {
  PushCubit(this._push, this._registeredOwner, this._register, this._unregister)
    : super(const PushState(PushStatus.unknown));

  final PushService _push;
  final PushDeviceOwner _registeredOwner;
  final RegisterPushDevice _register;
  final UnregisterPushDevice _unregister;

  static const _failed =
      'Não foi possível ligar as notificações. Tente de novo.';

  String? _owner;
  StreamSubscription<String>? _tokens;

  /// A ajuda para desbloquear é a do navegador, e não a do Android.
  bool get isWeb => _push.isWeb;

  Future<void> sessionStarted(String ownerId) async {
    _owner = ownerId;
    emit(const PushState(PushStatus.unknown));
    try {
      if (await _push.isSupported()) {
        final registered = _registeredOwner();
        // Outra conta ficou registrada, por uma sessão que caiu sem "Sair". Sem
        // o token, os avisos dela deixam de chegar aqui.
        if (registered != null && registered != ownerId) {
          await _push.deleteToken();
        }
      }
    } catch (_) {
      // A próxima abertura tenta de novo.
    }
    await _read(ownerId);
  }

  /// O registro sai em `SignOutUseCase`, com a sessão ainda aberta.
  void sessionEnded() {
    _owner = null;
    unawaited(_tokens?.cancel());
    _tokens = null;
    emit(const PushState(PushStatus.unknown));
  }

  /// A permissão pode ter mudado nas configurações do sistema.
  Future<void> refresh() async {
    final owner = _owner;
    if (owner != null && !state.busy) await _read(owner);
  }

  Future<void> _read(String owner) async {
    var status = PushStatus.unsupported;
    try {
      if (await _push.isSupported()) {
        final permission = await _push.permission();
        status = switch (permission) {
          PushPermission.denied => PushStatus.denied,
          PushPermission.granted when _registeredOwner() == owner =>
            PushStatus.on,
          _ => PushStatus.off,
        };
      }
    } catch (_) {
      status = PushStatus.unsupported;
    }
    if (!_current(owner) || state.busy) return;
    final started = status == PushStatus.on && state.status != PushStatus.on;
    emit(PushState(status));
    if (started) await _renew(owner);
  }

  /// O token pode ter mudado com o app fechado. A falha fica para a próxima vez.
  Future<void> _renew(String owner) async {
    _follow();
    try {
      await _save(owner, await _push.token());
    } catch (_) {
      // O registro anterior continua valendo.
    }
  }

  void _follow() => _tokens ??= _push.tokenChanges.listen((token) {
    final owner = _owner;
    if (owner != null && _registeredOwner() == owner) {
      unawaited(_save(owner, token));
    }
  }, onError: (Object _) {});

  Future<Result<void>?> _save(String owner, String? token) async =>
      token == null || !_current(owner)
      ? null
      : _register(
          owner,
          token: token,
          platform: _push.isWeb ? DevicePlatform.web : DevicePlatform.android,
        );

  /// Chame direto do toque: o navegador recusa o pedido feito depois.
  Future<void> enable() async {
    final owner = _owner;
    if (owner == null || state.busy) return;
    final asking = _push.request();
    emit(const PushState(PushStatus.off, busy: true));
    var next = const PushState(PushStatus.off, error: _failed);
    try {
      switch (await asking) {
        case PushPermission.denied:
          next = const PushState(PushStatus.denied);
        // O titular fechou o pedido sem responder.
        case PushPermission.undecided:
          next = const PushState(PushStatus.off);
        case PushPermission.granted:
          final saved = await _save(owner, await _push.token());
          if (saved?.isSuccess ?? false) {
            next = const PushState(PushStatus.on);
            _follow();
          }
      }
    } catch (_) {
      // Sem token: rede fora ou serviço de push do navegador indisponível.
    }
    if (_current(owner)) emit(next);
  }

  Future<void> disable() async {
    final owner = _owner;
    if (owner == null || state.busy) return;
    emit(const PushState(PushStatus.on, busy: true));
    final removed = await _unregister(owner);
    if (removed.isSuccess) {
      try {
        await _push.deleteToken();
      } catch (_) {
        // Sem o registro, o servidor já não envia.
      }
    }
    if (!_current(owner)) return;
    emit(
      removed.isSuccess
          ? const PushState(PushStatus.off)
          : const PushState(
              PushStatus.on,
              error:
                  'Não foi possível desligar as notificações. Tente de novo.',
            ),
    );
  }

  bool _current(String owner) => !isClosed && _owner == owner;

  @override
  Future<void> close() async {
    await _tokens?.cancel();
    return super.close();
  }
}
