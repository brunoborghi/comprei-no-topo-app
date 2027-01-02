import 'package:comprei_no_topo_app/core/error/result.dart';

/// O ajuste do sistema que resolve um motivo de bloqueio. O nome é o do canal.
enum StreetSettingsKind {
  /// Os detalhes do app, onde está a permissão de localização.
  app,
  location,

  /// O cadastro de biometria ou, sem ele, a tela de segurança.
  biometrics,
}

/// O que o modo rua pede à tela e aos ajustes do aparelho.
abstract interface class StreetDevice {
  /// Recusa captura de tela e esconde o app no seletor de apps.
  Future<Result<void>> setSecure(bool secure);

  Future<Result<void>> openSettings(StreetSettingsKind kind);
}

/// Web e iPhone: não há o que fazer.
final class NoStreetDevice implements StreetDevice {
  const NoStreetDevice();

  @override
  Future<Result<void>> setSecure(bool secure) async => const Success(null);

  @override
  Future<Result<void>> openSettings(StreetSettingsKind kind) async =>
      const Success(null);
}
