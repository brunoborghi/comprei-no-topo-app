import 'package:comprei_no_topo_app/core/error/result.dart';

enum UnlockAvailability {
  ready,

  /// Sem biometria forte cadastrada. Na Web, sem passkey neste navegador.
  noneEnrolled,

  /// Sem sensor de classe forte. Na Web, navegador sem suporte.
  noHardware,
}

enum UnlockOutcome {
  ok,
  canceled,
  lockedTemporarily,
  lockedPermanently,
  failed,
}

/// A prova de que a pessoa está presente: biometria no Android, passkey na Web.
abstract interface class UnlockGate {
  Future<Result<UnlockAvailability>> availability();

  /// [reason] aparece na tela do sistema. Não leva apelido de rede nem valor.
  Future<Result<UnlockOutcome>> unlock(String reason);
}
