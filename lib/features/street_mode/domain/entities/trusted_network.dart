import 'package:equatable/equatable.dart';

/// A impressão de um ponto de acesso: só hashes, nunca o nome nem o
/// identificador.
final class NetworkMark extends Equatable {
  const NetworkMark({required this.nameHash, required this.pointHash});

  final String nameHash;
  final String pointHash;

  @override
  List<Object?> get props => [nameHash, pointHash];
}

/// Uma rede segura da conta, com o apelido que a pessoa digitou.
final class TrustedNetwork extends Equatable {
  TrustedNetwork({
    required this.id,
    required this.label,
    required this.nameHash,
    required List<String> points,
    Map<String, String> pointLabels = const {},
  }) : points = List.unmodifiable(points),
       pointLabels = Map.unmodifiable({
         for (final point in points) point: ?pointLabels[point],
       });

  static const maxPoints = 12;
  static const maxLabel = 40;

  final String id;
  final String label;
  final String nameHash;

  /// Na ordem de cadastro.
  final List<String> points;

  /// O nome que a pessoa deu a cada ponto, pelo hash dele. Um nome sem ponto em
  /// [points] é ignorado.
  final Map<String, String> pointLabels;

  TrustedNetwork copyWith({
    String? label,
    List<String>? points,
    Map<String, String>? pointLabels,
  }) => TrustedNetwork(
    id: id,
    label: label ?? this.label,
    nameHash: nameHash,
    points: points ?? this.points,
    pointLabels: pointLabels ?? this.pointLabels,
  );

  /// Em branco, o ponto volta a ficar sem nome.
  TrustedNetwork withPointLabel(String pointHash, String label) => copyWith(
    pointLabels: {...pointLabels, pointHash: label}
      ..removeWhere((_, label) => label.isEmpty),
  );

  @override
  List<Object?> get props => [id, label, nameHash, points, pointLabels];
}
