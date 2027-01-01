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
  }) : points = List.unmodifiable(points);

  static const maxPoints = 12;
  static const maxLabel = 40;

  final String id;
  final String label;
  final String nameHash;
  final List<String> points;

  TrustedNetwork copyWith({String? label, List<String>? points}) =>
      TrustedNetwork(
        id: id,
        label: label ?? this.label,
        nameHash: nameHash,
        points: points ?? this.points,
      );

  @override
  List<Object?> get props => [id, label, nameHash, points];
}
