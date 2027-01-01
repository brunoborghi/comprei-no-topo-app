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
    this.fresh = const {},
    this.order = const [],
    this.skippedFunds = const {},
    this.retryingFunds = false,
    this.stale = false,
    this.thesesPending = false,
  });

  /// Na ordem de prioridade.
  final List<Insight> findings;

  /// Os identificadores que a conta já viu. Nulo quando a leitura falhou ou não
  /// terminou: aí nenhum achado é dado como novo.
  final Set<String>? seen;

  /// Os que eram novos quando apareceram nesta visita à aba. Seguem com o selo
  /// até a pessoa sair, mesmo já marcados como vistos.
  final Set<String> fresh;

  /// A ordem da visita à aba: o que chega depois entra no fim.
  final List<String> order;

  /// Fundos imobiliários cuja vacância não pôde ser lida.
  final Set<String> skippedFunds;
  final bool retryingFunds;

  /// A atualização da carteira falhou. Vale a leitura anterior.
  final bool stale;

  /// A primeira leitura das teses ainda não respondeu: falta saber se há achado
  /// de tese mudada. A falha também é resposta.
  final bool thesesPending;

  /// O que a aba mostra.
  FindingsView get view {
    final known = {for (final item in findings) item.id: item};
    return FindingsView(
      findings: [
        for (final id in {...order, ...known.keys})
          if (known[id] case final finding?)
            FindingView(
              finding,
              isNew: fresh.contains(id) || seen?.contains(id) == false,
            ),
      ],
      skippedFunds: skippedFunds.length,
      retryingFunds: retryingFunds,
    );
  }

  @override
  List<Object?> get props => [
    findings,
    seen,
    fresh,
    order,
    skippedFunds,
    retryingFunds,
    stale,
    thesesPending,
  ];
}
