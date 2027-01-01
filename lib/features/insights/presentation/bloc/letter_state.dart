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

/// Nada pôde ser lido.
final class LetterFailure extends LetterState {
  const LetterFailure({this.retrying = false});

  final bool retrying;

  @override
  List<Object?> get props => [retrying];
}

/// Falta parte da história da carteira, e não há carta guardada para mostrar.
final class LetterPartial extends LetterState {
  const LetterPartial();
}

final class LetterReady extends LetterState {
  const LetterReady({
    this.current,
    this.archive = const [],
    this.ai = const InsightAi(),
    this.nothingNew = false,
    this.stale = false,
    this.retrying = false,
  });

  /// A desta semana. Nula enquanto não foi escrita.
  final Letter? current;

  /// As anteriores, da mais nova à mais antiga.
  final List<Letter> archive;
  final InsightAi ai;
  final bool nothingNew;

  /// A releitura das cartas falhou, ou a carteira não está inteira para pedir a
  /// da semana. Valem as cartas anteriores.
  final bool stale;
  final bool retrying;

  @override
  List<Object?> get props => [
    current,
    archive,
    ai,
    nothingNew,
    stale,
    retrying,
  ];
}
