import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';

/// A frase e os caminhos da aba Risco, para os seletores da página.
abstract final class RiskReading {
  static CntReadout lead(RiskMetricsSummary? summary) => summary == null
      ? CntReadout.none
      : riskLead(
          diversification: PortfolioRiskMetrics.diversification(summary.hhi),
          positions: summary.cerradoAllocations
              .where((row) => row.currentBalanceBrl > 0)
              .length,
          topThreePct: summary.top3ConcentrationPct,
        );

  /// A classe mais longe da meta salva. Classe sem meta não entra.
  static CntPath? goal(
    PortfolioSummaryEntity? summary,
    Map<AssetClass, double> targets,
  ) {
    if (summary == null) return null;
    final current = {
      for (final entry in summary.allocations)
        entry.assetClass: entry.actualPct,
    };
    return goalDriftPath([
      for (final MapEntry(key: cls, value: target) in targets.entries)
        if (target > 0)
          (name: cls.label, driftPp: (current[cls] ?? 0) - target),
    ]);
  }

  static CntPath? position(RiskMetricsSummary? summary) => topPositionPath([
    for (final row
        in summary?.cerradoAllocations ?? const <CerradoAssetAllocation>[])
      (ticker: row.ticker, weightPct: row.currentWeightPct),
  ]);
}
