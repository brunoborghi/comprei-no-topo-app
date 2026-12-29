part of 'journey_bloc.dart';

sealed class JourneyState extends Equatable {
  const JourneyState();

  @override
  List<Object?> get props => const [];
}

final class JourneyLoading extends JourneyState {
  const JourneyLoading();
}

/// A carteira não tem transação nem saldo.
final class JourneyEmpty extends JourneyState {
  const JourneyEmpty();
}

/// Falta parte da história. Nenhum marco pode ser dado como certo.
final class JourneyPartial extends JourneyState {
  const JourneyPartial({this.retrying = false});
  final bool retrying;

  @override
  List<Object?> get props => [retrying];
}

final class JourneyReady extends JourneyState {
  JourneyReady(this.journey, {required this.year, this.stale = false});

  final Journey journey;
  final int year;

  /// A atualização falhou. Vale a leitura anterior.
  final bool stale;

  /// O que a página desenha, montado uma vez por estado.
  late final JourneyView view = JourneyView.of(journey);

  @override
  List<Object?> get props => [journey, year, stale];
}

final class JourneyFailure extends JourneyState {
  const JourneyFailure();
}
