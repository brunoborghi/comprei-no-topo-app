part of 'journey_income_cubit.dart';

sealed class JourneyIncomeState extends Equatable {
  const JourneyIncomeState();

  /// Os degraus próprios já lidos. Vazio também enquanto não se sabe.
  List<IncomeStep> get ownSteps => switch (this) {
    JourneyIncomeReady(:final settings?) => settings.incomeSteps,
    _ => const [],
  };

  @override
  List<Object?> get props => const [];
}

/// Falta a carteira ou a primeira leitura dos degraus próprios.
final class JourneyIncomeLoading extends JourneyIncomeState {
  const JourneyIncomeLoading();
}

/// Falta parte da história: nem a média nem o primeiro mês são certos.
final class JourneyIncomePartial extends JourneyIncomeState {
  const JourneyIncomePartial();
}

final class JourneyIncomeFailure extends JourneyIncomeState {
  const JourneyIncomeFailure();
}

final class JourneyIncomeReady extends JourneyIncomeState {
  const JourneyIncomeReady(
    this.income, {
    required this.settings,
    this.retrying = false,
    this.stale = false,
  });

  final JourneyIncome income;

  /// O que está gravado na conta. Nulo quando a leitura falhou: valem só os
  /// degraus da meta.
  final JourneySettings? settings;

  /// A leitura dos degraus próprios está sendo refeita.
  final bool retrying;

  /// A atualização da carteira falhou. Vale a leitura anterior.
  final bool stale;

  /// O próximo degrau é certo. Sem os degraus próprios, um menor que o da meta
  /// ficaria de fora.
  bool get nextStepKnown => settings != null && income.trail.hasIncome;

  @override
  List<Object?> get props => [income, settings, retrying, stale];
}
