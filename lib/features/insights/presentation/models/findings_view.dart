import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:equatable/equatable.dart';

/// Um achado e se a conta ainda não o viu.
final class FindingView extends Equatable {
  const FindingView(this.insight, {this.isNew = false});

  final Insight insight;
  final bool isNew;

  CntPathTarget get target => switch (insight.target) {
    InsightTarget.asset => CntPathTarget.asset(insight.subject),
    InsightTarget.positions => const CntPathTarget.destination(
      AppDestination.ativos,
    ),
    InsightTarget.risk => const CntPathTarget.destination(AppDestination.risco),
    InsightTarget.goals => CntPathTarget.goals,
    InsightTarget.dividends => const CntPathTarget.destination(
      AppDestination.proventos,
    ),
    InsightTarget.receivables => CntPathTarget.receivables,
    InsightTarget.journeyLine => const CntPathTarget.destination(
      AppDestination.travessia,
      tab: 'linha',
    ),
    InsightTarget.overview => const CntPathTarget.destination(
      AppDestination.visaoGeral,
    ),
  };

  @override
  List<Object?> get props => [insight, isNew];
}

/// A aba Achados, na ordem de prioridade.
final class FindingsView extends Equatable {
  const FindingsView({
    required this.findings,
    this.skippedFunds = 0,
    this.retryingFunds = false,
  });

  final List<FindingView> findings;

  /// Fundos imobiliários cuja vacância não pôde ser lida.
  final int skippedFunds;
  final bool retryingFunds;

  int countOf(InsightLevel level) =>
      findings.where((finding) => finding.insight.level == level).length;

  bool get hasNew => findings.any((finding) => finding.isNew);

  @override
  List<Object?> get props => [findings, skippedFunds, retryingFunds];
}
