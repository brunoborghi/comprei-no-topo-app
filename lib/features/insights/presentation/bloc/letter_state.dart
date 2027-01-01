part of 'letter_cubit.dart';

sealed class LetterState extends Equatable {
  const LetterState();

  @override
  List<Object?> get props => const [];
}

/// Falta a primeira leitura das cartas guardadas.
final class LetterLoading extends LetterState {
  const LetterLoading();
}

final class LetterFailure extends LetterState {
  const LetterFailure();
}

final class LetterReady extends LetterState {
  const LetterReady({
    this.current,
    this.archive = const [],
    this.ai = const InsightAi(),
    this.nothingNew = false,
    this.stale = false,
  });

  /// A desta semana. Nula enquanto não foi escrita.
  final Letter? current;

  /// As anteriores, da mais nova à mais antiga.
  final List<Letter> archive;
  final InsightAi ai;
  final bool nothingNew;

  /// A releitura falhou. Valem as cartas anteriores.
  final bool stale;

  @override
  List<Object?> get props => [current, archive, ai, nothingNew, stale];
}
