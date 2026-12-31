import 'package:comprei_no_topo_app/core/error/result.dart';

/// O nome é o valor do contrato.
enum DevicePlatform { android, ios, web }

/// O registro deste aparelho para receber push. O token é segredo: nunca vai
/// para log nem para tela.
abstract interface class PushDeviceRepository {
  /// O titular que ligou os avisos neste aparelho. Nulo, ninguém ligou.
  String? get registeredOwner;

  /// Cria ou renova o registro. O mesmo aparelho reaproveita o documento.
  Future<Result<void>> register(
    String ownerId, {
    required String token,
    required DevicePlatform platform,
  });

  /// Apaga o registro. Chame antes de encerrar a sessão: depois dela as regras
  /// recusam.
  Future<Result<void>> unregister(String ownerId);
}
