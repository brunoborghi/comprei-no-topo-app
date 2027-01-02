import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/street_channel.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:flutter/services.dart';

/// Só biometria de classe forte. A senha, o PIN e o padrão da tela não servem.
final class BiometricUnlockGate implements UnlockGate, BiometricBinding {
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

  @override
  Future<Result<UnlockOutcome>> bind(String reason) => _ask(
    'bind',
    UnlockOutcome.values,
    absent: UnlockOutcome.failed,
    arguments: {'reason': reason},
  );

  @override
  Future<Result<bool>> changed() => _invoke(
    () async =>
        await streetChannel.invokeMethod<bool>('biometricsChanged') ?? false,
    absent: false,
  );

  @override
  Future<Result<void>> adopt() =>
      _invoke(() => streetChannel.invokeMethod<void>('adopt'), absent: null);

  /// O nome do valor é o do canal. [absent]: plataforma sem o canal.
  static Future<Result<T>> _ask<T extends Enum>(
    String method,
    List<T> values, {
    required T absent,
    Map<String, String>? arguments,
  }) => _invoke(() async {
    final answer = await streetChannel.invokeMethod<String>(method, arguments);
    return values.asNameMap()[answer] ?? absent;
  }, absent: absent);

  static Future<Result<T>> _invoke<T>(
    Future<T> Function() call, {
    required T absent,
  }) async {
    try {
      return Success(await call());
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
