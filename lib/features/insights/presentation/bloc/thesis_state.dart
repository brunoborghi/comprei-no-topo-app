part of 'thesis_cubit.dart';

sealed class ThesisState extends Equatable {
  const ThesisState();

  @override
  List<Object?> get props => const [];
}

/// Falta a leitura das teses da conta.
final class ThesisLoading extends ThesisState {
  const ThesisLoading();
}

final class ThesisFailure extends ThesisState {
  const ThesisFailure();
}

final class ThesisReady extends ThesisState {
  const ThesisReady({
    this.thesis,
    this.ai = const InsightAi(),
    this.save = ThesisSave.idle,
  });

  /// Nula quando a pessoa ainda não escreveu.
  final Thesis? thesis;
  final InsightAi ai;
  final ThesisSave save;

  @override
  List<Object?> get props => [thesis, ai, save];
}
