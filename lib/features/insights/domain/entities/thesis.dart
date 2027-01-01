import 'package:equatable/equatable.dart';

/// Como a tese ficou diante do último dado público. É uma leitura da IA sobre a
/// frase da pessoa, não uma recomendação.
enum ThesisStatus { standing, doubtful, broken, noData }

/// O resultado de uma conferência.
final class ThesisCheck extends Equatable {
  const ThesisCheck({
    required this.status,
    required this.checkedAt,
    this.reason,
    this.referencePeriod,
  });

  final ThesisStatus status;
  final DateTime checkedAt;

  /// Escrito pela IA. Nulo sem dado para conferir, ou se foi reprovado.
  final String? reason;

  /// O trimestre do dado usado: "3T26".
  final String? referencePeriod;

  @override
  List<Object?> get props => [status, checkedAt, reason, referencePeriod];
}

/// Por que a pessoa tem o ativo, nas palavras dela.
final class Thesis extends Equatable {
  const Thesis({
    required this.ticker,
    required this.text,
    required this.version,
    required this.updatedAt,
    this.check,
  });

  static const maxLength = 240;

  final String ticker;
  final String text;

  /// Muda a cada gravação: recusa a edição feita sobre uma versão anterior.
  final int version;
  final DateTime updatedAt;

  /// Nulo antes da primeira conferência.
  final ThesisCheck? check;

  @override
  List<Object?> get props => [ticker, text, version, updatedAt, check];
}
