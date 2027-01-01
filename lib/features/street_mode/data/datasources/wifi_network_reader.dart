import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/street_channel.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/network_reading.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/network_reader.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

/// O Wi-Fi do Android. O `network_info_plus` lê, mas não avisa quando a rede
/// muda: o aviso vem do sistema, por `StreetChannel.kt`.
final class WifiNetworkReader implements NetworkReader {
  WifiNetworkReader([NetworkInfo? info]) : _info = info ?? NetworkInfo();

  final NetworkInfo _info;

  /// O sistema disse que não há Wi-Fi. Logo depois da queda, a leitura ainda
  /// pode trazer a rede que acabou de sair.
  bool _lost = false;

  late final StreamController<void> _changes = StreamController.broadcast(
    onListen: () => streetChannel.setMethodCallHandler((call) async {
      if (call.method != 'networkChanged' && call.method != 'networkLost') {
        return;
      }
      _lost = call.method == 'networkLost';
      _changes.add(null);
    }),
    onCancel: () {
      _lost = false;
      streetChannel.setMethodCallHandler(null);
    },
  );

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<Result<NetworkReading>> read() async {
    try {
      final (permission, service, name, point) = await (
        Permission.locationWhenInUse.status,
        Permission.locationWhenInUse.serviceStatus,
        _info.getWifiName(),
        _info.getWifiBSSID(),
      ).wait;
      return Success(
        NetworkReading(
          name: _lost ? null : name,
          point: _lost ? null : point,
          allowed: permission.isGranted,
          locationOn: service.isEnabled,
        ),
      );
    } catch (_) {
      // O erro pode trazer o nome da rede: ele não vai adiante.
      return const Err(
        PermissionFailure(message: 'Não foi possível ler o Wi-Fi.'),
      );
    }
  }

  @override
  Future<Result<bool>> requestPermission() async {
    try {
      return Success((await Permission.locationWhenInUse.request()).isGranted);
    } catch (_) {
      return const Err(
        PermissionFailure(message: 'Não foi possível pedir a permissão.'),
      );
    }
  }
}
