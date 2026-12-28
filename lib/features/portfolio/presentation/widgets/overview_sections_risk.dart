part of 'overview_sections.dart';

/// Up to three risk signals. The full set stays in Risco e metas, except for
/// the loss in a bad month, which only appears here.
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
    final masked = context.select<PrivacyCubit, bool>((c) => c.state);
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
    // Every reading here describes the wallet, so the captions hide with it.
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
      helpDetail: masked ? null : detail,
      valueTone: tone,
      value: summary == null ? null : value,
      caption: masked || summary == null ? null : Text(caption),
    );
    return CntSectionCard(
      title: 'Saúde e risco da carteira',
      subtitle: 'Como o dinheiro está distribuído e quanto costuma variar',
      action: CntActionLink(
        label: 'Ver risco',
        onTap: () => context.go(AppDestination.risco.path),
      ),
      child: CntStatStrip(
        children: [
          metric(
            CntTerm.diversificacao,
            value: CntMaskedValue(
              PortfolioRiskMetrics.diversification(metrics.hhi),
              placeholder: '•••••',
            ),
            caption: metrics.hhi <= 0
                ? 'Sem saldo para calcular'
                : 'As 3 maiores somam ${CntFormat.percent(metrics.topThreePct, decimals: 1)}',
            detail: PortfolioRiskMetrics.diversificationDetail(metrics.hhi),
            tone: metrics.hhi >= 2500 ? CntTone.warning : null,
          ),
          metric(
            CntTerm.oscilacao,
            value: volatility == null
                ? const CntAmount(null)
                : CntMaskedValue(
                    CntFormat.percent(volatility, decimals: 1),
                    placeholder: '•••••',
                  ),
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
                ? 'Depende da oscilação anual'
                : 'Pode passar em 5 de cada 100 meses',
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
