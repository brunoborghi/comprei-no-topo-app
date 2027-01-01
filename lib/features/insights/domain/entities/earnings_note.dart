import 'package:equatable/equatable.dart';

/// O último balanço em linguagem simples, escrito pela IA. É o mesmo texto para
/// todas as contas: não traz dado da carteira.
final class EarningsNote extends Equatable {
  const EarningsNote({
    required this.ticker,
    required this.quarter,
    required this.generatedAt,
    required this.headline,
    required this.changes,
    required this.attention,
  });

  final String ticker;

  /// O trimestre do demonstrativo: "3T26".
  final String quarter;
  final DateTime generatedAt;
  final String headline;

  /// Três mudanças.
  final List<String> changes;

  /// Um ponto de atenção.
  final String attention;

  @override
  List<Object?> get props => [
    ticker,
    quarter,
    generatedAt,
    headline,
    changes,
    attention,
  ];
}
