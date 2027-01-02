import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/network_reading.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/network_reader.dart';

/// Na Web não há como ler o Wi-Fi: toda sessão é rua.
final class NoNetworkReader implements NetworkReader {
  const NoNetworkReader();

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<Result<NetworkReading>> read() async =>
      const Success(NetworkReading.none());

  @override
  Future<Result<bool>> requestPermission() async => const Success(false);
}
