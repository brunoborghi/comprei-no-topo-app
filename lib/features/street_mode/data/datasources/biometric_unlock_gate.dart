import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/street_channel.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:flutter/services.dart';

/// Só biometria de classe forte. A senha, o PIN e o padrão da tela não servem.
final class BiometricUnlockGate implements UnlockGate {
  const BiometricUnlockGate();

  @override
  Future<Result<UnlockAvailability>> availability() => _ask(
    'availability',
    UnlockAvailability.values,
    absent: UnlockAvailability.noHardware,
  );

  @override
  Future<Result<UnlockOutcome>> unlock(String reason) => _ask(
    'unlock',
    UnlockOutcome.values,
    absent: UnlockOutcome.failed,
    arguments: {'reason': reason},
  );

  /// O nome do valor é o do canal. [absent]: plataforma sem o canal.
  static Future<Result<T>> _ask<T extends Enum>(
    String method,
    List<T> values, {
    required T absent,
    Map<String, String>? arguments,
  }) async {
    try {
      final answer = await streetChannel.invokeMethod<String>(
        method,
        arguments,
      );
      return Success(values.asNameMap()[answer] ?? absent);
    } on MissingPluginException {
      return Success(absent);
    } on PlatformException catch (error) {
      return Err(
        PermissionFailure(
          message: 'Não foi possível usar a biometria deste aparelho.',
          code: error.code,
        ),
      );
    }
  }
}
