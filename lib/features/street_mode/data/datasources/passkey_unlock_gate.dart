import 'dart:convert';

import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/passkey_browser.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/passkey_browser_stub.dart'
    if (dart.library.js_interop) 'package:comprei_no_topo_app/features/street_mode/data/datasources/passkey_browser_web.dart'
    as platform;
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A passkey da Web, conferida só no navegador. Ela prova que a pessoa foi
/// verificada, não que usou biometria: o PIN do aparelho também serve (V-03).
final class PasskeyUnlockGate implements UnlockGate, PasskeyEnrollment {
  const PasskeyUnlockGate({
    required this.owner,
    required this.store,
    this.browser = platform.passkeyBrowser,
  });

  /// O titular da sessão, para conferir o `userHandle`.
  final String? Function() owner;

  /// Onde fica o identificador da credencial deste navegador.
  final SharedPreferences store;

  final PasskeyBrowser browser;

  static String _key(String ownerId) => 'comprei_no_topo_passkey_$ownerId';

  /// O que a passkey guarda para dizer de quem é, sem revelar a conta.
  static Uint8List _handle(String ownerId) =>
      Uint8List.fromList(sha256.convert(utf8.encode(ownerId)).bytes);

  bool _isEnrolled(String ownerId) => store.containsKey(_key(ownerId));

  @override
  Future<Result<UnlockAvailability>> availability() async {
    if (!browser.isSupported) {
      return const Success(UnlockAvailability.noHardware);
    }
    final ownerId = owner();
    return Success(
      ownerId != null && _isEnrolled(ownerId)
          ? UnlockAvailability.ready
          : UnlockAvailability.noneEnrolled,
    );
  }

  /// [reason] não aparece: a janela da passkey é do navegador.
  @override
  Future<Result<UnlockOutcome>> unlock(String reason) => _guard((
    ownerId,
  ) async {
    if (!_isEnrolled(ownerId)) return UnlockOutcome.failed;
    final answer = await browser.ask();
    return answer.verified && listEquals(answer.userHandle, _handle(ownerId))
        ? UnlockOutcome.ok
        : UnlockOutcome.failed;
  });

  /// Criar de novo troca o identificador guardado. Uma falha mantém o anterior.
  @override
  Future<Result<UnlockOutcome>> create() => _guard((ownerId) async {
    final id = await browser.create(_handle(ownerId));
    final saved = await store.setString(_key(ownerId), base64Url.encode(id));
    return saved ? UnlockOutcome.ok : UnlockOutcome.failed;
  });

  /// A passkey continua no aparelho: só o sistema a apaga.
  @override
  Future<Result<void>> remove() async {
    final ownerId = owner();
    if (ownerId != null) await store.remove(_key(ownerId));
    return const Success(null);
  }

  /// Toda recusa conta como cancelamento, sem olhar o erro: no Windows ele vem
  /// sem nome.
  Future<Result<UnlockOutcome>> _guard(
    Future<UnlockOutcome> Function(String ownerId) body,
  ) async {
    final ownerId = owner();
    if (ownerId == null || !browser.isSupported) {
      return const Success(UnlockOutcome.failed);
    }
    try {
      return Success(await body(ownerId));
    } catch (_) {
      return const Success(UnlockOutcome.canceled);
    }
  }
}
