part of 'findings_cubit.dart';

sealed class FindingsState extends Equatable {
  const FindingsState();

  /// Há achado que a conta ainda não viu. Acende o ponto na navegação.
  bool get hasNew => switch (this) {
    FindingsReady(:final findings, :final seen?) => findings.any(
      (finding) => !seen.contains(finding.id),
    ),
    _ => false,
  };

  @override
  List<Object?> get props => const [];
}

/// Falta a carteira.
final class FindingsLoading extends FindingsState {
  const FindingsLoading();
}

/// Falta parte da história: nenhum achado é certo.
final class FindingsPartial extends FindingsState {
  const FindingsPartial();
}

final class FindingsFailure extends FindingsState {
  const FindingsFailure();
}

final class FindingsReady extends FindingsState {
  const FindingsReady(
    this.findings, {
    this.seen,
    this.skippedFunds = const {},
    this.stale = false,
  });

  /// Na ordem de prioridade.
  final List<Insight> findings;

  /// Os identificadores que a conta já viu. Nulo quando a leitura falhou ou não
  /// terminou: aí nenhum achado é dado como novo.
  final Set<String>? seen;

  /// Fundos imobiliários cuja vacância não pôde ser lida.
  final Set<String> skippedFunds;

  /// A atualização da carteira falhou. Vale a leitura anterior.
  final bool stale;

  @override
  List<Object?> get props => [findings, seen, skippedFunds, stale];
}
