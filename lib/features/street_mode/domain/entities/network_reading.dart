import 'package:equatable/equatable.dart';

/// O Wi-Fi conectado agora, como o sistema informou. Fica só em memória: nunca
/// vai para log, disco ou servidor.
final class NetworkReading extends Equatable {
  const NetworkReading({
    required this.name,
    required this.point,
    required this.allowed,
    required this.locationOn,
  });

  /// Plataforma sem leitura de Wi-Fi.
  const NetworkReading.none()
    : name = null,
      point = null,
      allowed = true,
      locationOn = true;

  final String? name;
  final String? point;

  /// A permissão de localização foi concedida.
  final bool allowed;

  /// A localização do aparelho está ligada.
  final bool locationOn;

  @override
  List<Object?> get props => [name, point, allowed, locationOn];

  /// Sem o nome nem o identificador, para não vazarem num log.
  @override
  String toString() =>
      'NetworkReading(allowed: $allowed, locationOn: $locationOn)';
}
