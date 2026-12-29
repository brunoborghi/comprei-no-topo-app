part of 'journey_bloc.dart';

sealed class JourneyEvent extends Equatable {
  const JourneyEvent();
}

/// Uma leitura da carteira. Sem [input], ela ainda não chegou.
final class JourneyPortfolioChanged extends JourneyEvent {
  const JourneyPortfolioChanged({
    required this.ownerId,
    required this.authenticated,
    required this.input,
    this.pending = false,
    this.unavailable = false,
  });

  final String ownerId;
  final bool authenticated;
  final JourneyInput? input;

  /// Há uma leitura em andamento.
  final bool pending;

  /// A última leitura falhou.
  final bool unavailable;

  @override
  List<Object?> get props => [
    ownerId,
    authenticated,
    input,
    pending,
    unavailable,
  ];
}

final class JourneyYearChanged extends JourneyEvent {
  const JourneyYearChanged(this.year);
  final int year;

  @override
  List<Object?> get props => [year];
}
