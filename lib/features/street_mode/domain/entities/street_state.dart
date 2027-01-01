import 'package:equatable/equatable.dart';

/// Onde o app roda. Em [other] (iPhone e computador) o modo ainda não existe.
enum StreetPlatform { android, web, other }

enum StreetStatus {
  /// Modo desligado na conta.
  off,

  /// Modo ligado, em rede segura.
  home,

  /// Fora de rede segura, sem desbloqueio válido.
  locked,

  /// Fora de rede segura, depois da biometria.
  unlocked,

  /// A configuração da conta ainda não foi lida.
  unknown;

  /// O app pode carregar e mostrar a carteira.
  bool get isOpen => this == off || this == home || this == unlocked;
}

/// Por que o app está bloqueado.
enum StreetReason {
  street,
  newPoint,
  noPermission,
  locationOff,
  noBiometrics(canUnlock: false),

  /// Não há desbloqueio agora, mas dá para tentar de novo.
  biometricsLocked(canUnlock: false),
  biometricsChanged(canUnlock: false),
  web;

  const StreetReason({this.canUnlock = true});
  final bool canUnlock;
}

final class StreetState extends Equatable {
  const StreetState._(this.status) : reason = null;

  const StreetState.locked(StreetReason this.reason)
    : status = StreetStatus.locked;

  static const off = StreetState._(StreetStatus.off);
  static const home = StreetState._(StreetStatus.home);
  static const unlocked = StreetState._(StreetStatus.unlocked);
  static const unknown = StreetState._(StreetStatus.unknown);

  final StreetStatus status;

  /// Só em [StreetStatus.locked].
  final StreetReason? reason;

  @override
  List<Object?> get props => [status, reason];
}

/// O desbloqueio em memória, nunca em disco. [leftAt] é quando o app saiu da
/// tela. Nulo, ele está nela.
final class StreetPass extends Equatable {
  const StreetPass({this.leftAt});

  final DateTime? leftAt;

  @override
  List<Object?> get props => [leftAt];
}
