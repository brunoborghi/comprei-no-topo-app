import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/street_channel.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/street_device.dart';
import 'package:flutter/services.dart';

/// A outra ponta é `StreetDevice.kt`.
final class StreetDeviceChannel implements StreetDevice {
  const StreetDeviceChannel();

  @override
  Future<Result<void>> setSecure(bool secure) async {
    try {
      await streetChannel.invokeMethod<void>('setSecure', {'secure': secure});
      return const Success(null);
    } on PlatformException {
      return const Err(_notSecured);
    } on MissingPluginException {
      return const Err(_notSecured);
    }
  }

  @override
  Future<Result<void>> openSettings(StreetSettingsKind kind) async {
    try {
      final opened = await streetChannel.invokeMethod<bool>('openSettings', {
        'kind': kind.name,
      });
      return opened ?? false ? const Success(null) : const Err(_notOpened);
    } on PlatformException {
      return const Err(_notOpened);
    } on MissingPluginException {
      return const Err(_notOpened);
    }
  }

  static const _notSecured = PermissionFailure(
    message: 'Não foi possível proteger a tela deste aparelho.',
  );
  static const _notOpened = PermissionFailure(
    message: 'Não foi possível abrir os ajustes deste aparelho.',
  );
}
