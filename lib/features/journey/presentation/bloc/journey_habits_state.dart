part of 'journey_habits_cubit.dart';

sealed class JourneyHabitsState extends Equatable {
  const JourneyHabitsState();

  /// Os meses fechados já lidos. Vazio também enquanto não se sabe.
  List<MonthClosing> get closings => switch (this) {
    JourneyHabitsReady(:final settings?) => settings.closings,
    _ => const [],
  };

  @override
  List<Object?> get props => const [];
}

/// Falta a carteira ou a primeira leitura dos fechamentos.
final class JourneyHabitsLoading extends JourneyHabitsState {
  const JourneyHabitsLoading();
}

/// Falta parte da história: a sequência não é certa.
final class JourneyHabitsPartial extends JourneyHabitsState {
  const JourneyHabitsPartial();
}

final class JourneyHabitsFailure extends JourneyHabitsState {
  const JourneyHabitsFailure();
}

final class JourneyHabitsReady extends JourneyHabitsState {
  const JourneyHabitsReady(
    this.habits, {
    required this.settings,
    this.retrying = false,
    this.announceEnd = false,
  });

  final JourneyHabits habits;

  /// O que está gravado na conta. Nulo quando a leitura falhou: vale só a
  /// constância.
  final JourneySettings? settings;

  /// A leitura dos fechamentos está sendo refeita.
  final bool retrying;

  /// O fim da última sequência ainda não tinha sido mostrado.
  final bool announceEnd;

  @override
  List<Object?> get props => [habits, settings, retrying, announceEnd];
}
