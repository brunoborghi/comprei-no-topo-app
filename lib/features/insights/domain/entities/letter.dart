import 'package:equatable/equatable.dart';

/// Um trecho da carta, sobre um achado enviado no pedido.
final class LetterItem extends Equatable {
  const LetterItem({required this.findingId, required this.text});

  final String findingId;
  final String text;

  @override
  List<Object?> get props => [findingId, text];
}

/// A carta de uma semana, escrita pela IA. Uma por titular por semana.
final class Letter extends Equatable {
  const Letter({
    required this.week,
    required this.weekStart,
    required this.generatedAt,
    required this.opening,
    required this.items,
    required this.findingIds,
    required this.closing,
  });

  /// Semana ISO no fuso de Brasília, `AAAA-Sww`. É o identificador.
  final String week;

  /// A segunda-feira da semana.
  final DateTime weekStart;
  final DateTime generatedAt;
  final String opening;

  /// De um a três. Vazia quando a carta só tem a Travessia.
  final List<LetterItem> items;

  /// Os achados enviados no pedido. O item só pode falar de um deles.
  final List<String> findingIds;
  final String closing;

  @override
  List<Object?> get props => [
    week,
    weekStart,
    generatedAt,
    opening,
    items,
    findingIds,
    closing,
  ];
}
