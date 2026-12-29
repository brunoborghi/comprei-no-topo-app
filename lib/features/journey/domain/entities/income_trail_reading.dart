import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:equatable/equatable.dart';

enum IncomeStepStatus {
  covered,
  ongoing,

  /// Já foi coberto, e hoje a renda está abaixo.
  lapsed,
}

/// Um degrau diante da renda de hoje.
final class IncomeStepReading extends Equatable {
  const IncomeStepReading({
    required this.step,
    required this.status,
    required this.percent,
    required this.coveredAt,
    required this.height,
  });

  final IncomeStep step;
  final IncomeStepStatus status;

  /// Quanto a renda média cobre, arredondado para baixo. Só chega a 100 quando
  /// o degrau está coberto.
  final int percent;

  /// Fim do primeiro mês em que a renda média cobriu o degrau.
  final DateTime? coveredAt;

  /// Altura na escada, de 0 a 1, no logaritmo do valor. Indica ordem, e não
  /// proporção.
  final double height;

  @override
  List<Object?> get props => [step, status, percent, coveredAt, height];
}

/// A renda média e os degraus, no mês atual.
final class IncomeTrailReading extends Equatable {
  const IncomeTrailReading({
    required this.averageBrl,
    required this.hasIncome,
    required this.steps,
    required this.lastCovered,
    required this.climb,
  });

  final double averageBrl;

  /// Algum provento já foi recebido.
  final bool hasIncome;

  /// Do menor ao maior.
  final List<IncomeStepReading> steps;

  /// Último degrau coberto. -1 quando nenhum está.
  final int lastCovered;

  /// Quanto da subida para o próximo degrau já foi feito, de 0 a 1.
  final double climb;

  /// O menor degrau ainda não coberto. Nulo quando todos estão.
  IncomeStepReading? get next => steps.elementAtOrNull(lastCovered + 1);

  @override
  List<Object?> get props => [averageBrl, hasIncome, steps, lastCovered, climb];
}
