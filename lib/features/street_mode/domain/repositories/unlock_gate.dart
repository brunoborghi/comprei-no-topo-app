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

  /// A biometria do aparelho não é a que esta instalação reconhece.
  changed,
}

/// A prova de que a pessoa está presente: biometria no Android, passkey na Web.
abstract interface class UnlockGate {
  Future<Result<UnlockAvailability>> availability();

  /// [reason] aparece na tela do sistema. Não leva apelido de rede nem valor.
  Future<Result<UnlockOutcome>> unlock(String reason);
}

/// A biometria que esta instalação reconhece. Só o portão do Android a tem. Uma
/// digital ou um rosto cadastrado depois a invalida.
abstract interface class BiometricBinding {
  /// Há biometria para usar, mas não a reconhecida.
  Future<Result<bool>> changed();

  /// Pede a biometria e, aceita, passa a reconhecer a cadastrada agora.
  Future<Result<UnlockOutcome>> bind(String reason);

  /// Reconhece a cadastrada agora, sem pedir nada. Sem nenhuma, a que vier
  /// depois conta como mudança. Só age no aparelho que ainda não tem a chave.
  Future<Result<void>> adopt();
}

/// Cadastro da passkey deste navegador. Só o portão da Web o tem.
abstract interface class PasskeyEnrollment {
  /// Cria a passkey. Não desbloqueia: isso é de [UnlockGate.unlock].
  Future<Result<UnlockOutcome>> create();

  /// Esquece a passkey neste navegador.
  Future<Result<void>> remove();
}
