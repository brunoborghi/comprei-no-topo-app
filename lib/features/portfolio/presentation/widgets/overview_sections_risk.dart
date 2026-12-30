part of 'overview_sections.dart';

/// Up to three risk signals. The full set stays in Risco e metas, except for
/// the monthly VaR, which only appears here.
class PortfolioHealthRiskCard extends StatelessWidget {
  final RiskReport? report;
  final ReturnReport? returnReport;
  const PortfolioHealthRiskCard({
    this.returnReport,
    this.report,
    super.key,
    required this.summary,
    required this.assets,
  });

  final PortfolioSummaryEntity? summary;
  final List<PortfolioAssetEntity> assets;

  @override
  Widget build(BuildContext context) {
    final estimate = report?.portfolio?.volatility?.value == null
        ? estimateVolatility(returnReport)
        : null;
    final metrics = _computeHealthMetrics(
      summary,
      assets,
      report: report,
      estimate: estimate,
    );
    final volatility = metrics.volatilityPct;
    CntMetric metric(
      CntTerm term, {
      required Widget value,
      required String caption,
      CntTone? tone,
      String? detail,
    }) => CntMetric(
      // Neighbours of slightly different width keep one baseline.
      tone: CntCardTone.inset,
      term: term,
      loadingArea: SkeletonArea.overview,
      helpDetail: detail,
      valueTone: tone,
      value: summary == null ? null : value,
      caption: summary == null ? null : Text(caption),
    );
    return CntSectionCard(
      title: 'Risco',
      minInlineWidth: OverviewBlock.threeWide,
      action: CntActionLink(
        label: 'Ver risco',
        onTap: () => context.go(AppDestination.risco.path),
      ),
      child: CntStatStrip(
        maxItemWidth: CntStatStrip.itemMax,
        children: [
          metric(
            CntTerm.diversificacao,
            value: Text(PortfolioRiskMetrics.diversification(metrics.hhi)),
            caption: metrics.hhi <= 0
                ? 'Sem saldo para calcular'
                : 'Top 3: ${CntFormat.percent(metrics.topThreePct, decimals: 1)}',
            detail: PortfolioRiskMetrics.diversificationDetail(metrics.hhi),
            tone: metrics.hhi >= 2500 ? CntTone.warning : null,
          ),
          metric(
            CntTerm.oscilacao,
            value: volatility == null
                ? const CntAmount(null)
                : Text(CntFormat.percent(volatility, decimals: 1)),
            caption: estimate == null
                ? PortfolioRiskMetrics.portfolioCaption(report, 'volatility')
                : 'Estimado · ${estimate.months} meses analisados',
          ),
          metric(
            CntTerm.perdaMesRuim,
            value: CntAmount(
              volatility == null ? null : -metrics.varMonthly95Brl,
              tone: true,
            ),
            caption: volatility == null
                ? 'Depende da volatilidade anual'
                : '95% de confiança',
          ),
        ],
      ),
    );
  }
}

class _HealthMetrics {
  const _HealthMetrics({
    required this.volatilityPct,
    required this.hhi,
    required this.topThreePct,
    required this.varMonthly95Brl,
  });

  final double? volatilityPct;
  final double hhi, topThreePct;
  final double varMonthly95Brl;
}

_HealthMetrics _computeHealthMetrics(
  PortfolioSummaryEntity? summary,
  List<PortfolioAssetEntity> assets, {
  RiskReport? report,
  ManagementVolatility? estimate,
}) {
  if (summary == null || assets.isEmpty || summary.totalBalanceBrl <= 0) {
    return const _HealthMetrics(
      volatilityPct: null,
      hhi: 0,
      topThreePct: 0,
      varMonthly95Brl: 0,
    );
  }
  final total = summary.totalBalanceBrl;

  final riskSummary = PortfolioRiskMetrics(report);
  final hhi = PortfolioRiskMetrics.concentration(assets);
  final vol = riskSummary.weightedVolatilityPct ?? estimate?.pct;
  final monthlyVol = vol == null ? null : (vol / 100) / math.sqrt(12);
  final var95 = monthlyVol == null ? null : total * monthlyVol * 1.645;

  return _HealthMetrics(
    volatilityPct: vol,
    hhi: hhi,
    topThreePct: PortfolioRiskMetrics.topThreePct(assets),
    varMonthly95Brl: var95 ?? 0,
  );
}
