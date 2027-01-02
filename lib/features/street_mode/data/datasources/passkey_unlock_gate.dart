import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A passkey da Web. Ainda indisponível: a frente 2D de `modo-rua` a cria e a
/// usa por `package:web`.
final class PasskeyUnlockGate implements UnlockGate {
  const PasskeyUnlockGate({required this.owner, required this.store});

  /// O titular da sessão, para conferir o `userHandle`.
  final String? Function() owner;

  /// Onde fica o identificador da credencial deste navegador.
  final SharedPreferences store;

  @override
  Future<Result<UnlockAvailability>> availability() async =>
      const Success(UnlockAvailability.noHardware);

  @override
  Future<Result<UnlockOutcome>> unlock(String reason) async =>
      const Success(UnlockOutcome.failed);
}
