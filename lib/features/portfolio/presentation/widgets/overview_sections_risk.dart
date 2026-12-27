part of 'overview_sections.dart';

/// Section 2 (Right): Saúde e risco da carteira (1:1 with `PortfolioHealthRiskCard`).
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
    return CntSectionCard(
      embedded: true,
      title: 'Saúde e risco da carteira',
      subtitle: 'Como o dinheiro está distribuído e quanto costuma variar',
      action: CntActionLink(
        label: 'Risco',
        onTap: () => context.go(AppDestination.risco.path),
      ),
      child: _metrics(context),
    );
  }

  Widget _metrics(BuildContext context) {
    final c = context.cnt;
    final estimate = report?.portfolio?.volatility?.value == null
        ? estimateVolatility(returnReport)
        : null;
    final metrics = _computeHealthMetrics(
      summary,
      assets,
      report: report,
      estimate: estimate,
    );
    final hhiColor = metrics.hhi < 1500
        ? c.positive
        : metrics.hhi < 2500
        ? c.warning
        : c.negative;

    final cells = [
      _RiskMetricCell(
        loading: summary == null,
        term: CntTerm.oscilacao,
        value: metrics.volatilityPct == null
            ? '—'
            : CntFormat.percent(metrics.volatilityPct!, decimals: 1),
        caption: estimate == null
            ? PortfolioRiskMetrics.portfolioCaption(report, 'volatility')
            : 'Estimado · ${estimate.months} meses analisados',
        valueColor: c.textPrimary,
      ),
      _RiskMetricCell(
        loading: summary == null,
        term: CntTerm.retornoPeloRisco,
        value: metrics.sharpe == null
            ? '—'
            : CntFormat.decimal(metrics.sharpe!, decimals: 2),
        caption: PortfolioRiskMetrics.portfolioCaption(report, 'sharpe'),
        valueColor: metrics.sharpe == null
            ? c.textSecondary
            : metrics.sharpe! >= 1
            ? c.positive
            : metrics.sharpe! >= 0.4
            ? c.warning
            : c.textPrimary,
      ),
      _RiskMetricCell(
        loading: summary == null,
        term: CntTerm.reacaoBolsa,
        value: metrics.beta == null
            ? '—'
            : CntFormat.decimal(metrics.beta!, decimals: 2),
        caption: PortfolioRiskMetrics.portfolioCaption(report, 'beta'),
        valueColor: metrics.beta == null ? c.textSecondary : c.info,
      ),
      _RiskMetricCell(
        loading: summary == null,
        term: CntTerm.diversificacao,
        value: PortfolioRiskMetrics.diversification(metrics.hhi),
        caption: metrics.hhi <= 0
            ? 'Sem saldo para calcular'
            : 'Índice ${CntFormat.decimal(metrics.hhi, decimals: 0)} de 10.000',
        valueColor: metrics.hhi <= 0 ? c.textSecondary : hhiColor,
      ),
      _RiskMetricCell(
        loading: summary == null,
        term: CntTerm.perdaMesRuim,
        value: metrics.volatilityPct == null
            ? '—'
            : '-${AppFormatters.brl(metrics.varMonthly95Brl)}',
        caption: metrics.volatilityPct == null
            ? 'Depende da oscilação anual'
            : 'Pode passar em 5 de cada 100 meses',
        maskedPlaceholder: r'R$ •••',
        valueColor: metrics.volatilityPct == null
            ? c.textSecondary
            : c.negative,
      ),
      _RiskMetricCell(
        loading: summary == null,
        label: 'Maior posição',
        value: metrics.topAssetTicker == null
            ? '—'
            : CntFormat.percent(metrics.topAssetWeightPct, decimals: 1),
        maskedPlaceholder: '•••%',
        caption: metrics.topAssetTicker ?? 'Sem posição disponível',
        valueColor: metrics.topAssetTicker == null
            ? c.textSecondary
            : c.textPrimary,
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final columns = switch (width) {
          >= 1380 => 6,
          >= 660 => 3,
          >= 390 => 2,
          _ => 1,
        };
        final border = BorderSide(
          color: c.highContrast ? c.borderStrong : c.borderSubtle,
        );
        return DecoratedBox(
          decoration: BoxDecoration(
            color: c.elevated.withValues(alpha: .34),
            borderRadius: CntRadius.panels,
            border: Border.fromBorderSide(border),
          ),
          child: Column(
            children: [
              for (var start = 0; start < cells.length; start += columns)
                CntEqualHeightRow(
                  gap: 0,
                  children: [
                    for (var i = 0; i < columns; i++)
                      Container(
                        decoration: BoxDecoration(
                          border: Border(
                            left: i > 0 ? border : BorderSide.none,
                            top: start > 0 ? border : BorderSide.none,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: cells[start + i],
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _RiskMetricCell extends StatelessWidget {
  const _RiskMetricCell({
    this.label,
    this.term,
    required this.loading,
    required this.value,
    required this.caption,
    required this.valueColor,
    this.maskedPlaceholder,
  });

  final String? label;
  final CntTerm? term;
  final bool loading;
  final String value;
  final String caption;
  final Color valueColor;
  final String? maskedPlaceholder;

  @override
  Widget build(BuildContext context) => CntMetric(
    tone: CntCardTone.inset,
    label: label,
    term: term,
    valueColor: valueColor,
    value: loading
        ? null
        : maskedPlaceholder == null
        ? Text(value)
        : CntMaskedValue(value, placeholder: maskedPlaceholder!),
    caption: Text(caption),
  );
}

class _HealthMetrics {
  const _HealthMetrics({
    required this.volatilityPct,
    required this.sharpe,
    required this.beta,
    required this.hhi,
    required this.varMonthly95Brl,
    required this.topAssetTicker,
    required this.topAssetWeightPct,
  });

  final double? volatilityPct;
  final double? sharpe;
  final double? beta;
  final double hhi;
  final double varMonthly95Brl;
  final String? topAssetTicker;
  final double topAssetWeightPct;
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
      sharpe: null,
      beta: null,
      hhi: 0,
      varMonthly95Brl: 0,
      topAssetTicker: null,
      topAssetWeightPct: 0,
    );
  }
  final total = summary.totalBalanceBrl;

  final riskSummary = PortfolioRiskMetrics(report);
  final hhi = PortfolioRiskMetrics.concentration(assets);
  PortfolioAssetEntity? topAsset;

  for (final a in assets) {
    if (topAsset == null || a.balanceBrl > topAsset.balanceBrl) {
      topAsset = a;
    }
  }

  final vol = riskSummary.weightedVolatilityPct ?? estimate?.pct;
  final monthlyVol = vol == null ? null : (vol / 100) / math.sqrt(12);
  final var95 = monthlyVol == null ? null : total * monthlyVol * 1.645;

  return _HealthMetrics(
    volatilityPct: vol,
    sharpe: riskSummary.estimatedSharpe,
    beta: riskSummary.weightedBeta,
    hhi: hhi,
    varMonthly95Brl: var95 ?? 0,
    topAssetTicker: topAsset?.ticker,
    topAssetWeightPct: topAsset != null
        ? (topAsset.balanceBrl / total) * 100
        : 0,
  );
}
