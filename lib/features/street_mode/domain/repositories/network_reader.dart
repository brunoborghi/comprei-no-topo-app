import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/network_reading.dart';

/// O Wi-Fi conectado. Não lê nem guarda coordenada.
abstract interface class NetworkReader {
  Future<Result<NetworkReading>> read();

  /// O sistema avisou que a rede mudou. Sem sondagem por tempo.
  Stream<void> get changes;

  /// Abre o pedido do sistema. Chame só depois de explicar o motivo.
  Future<Result<bool>> requestPermission();
}
