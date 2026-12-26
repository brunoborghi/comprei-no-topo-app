import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/management_volatility.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Section 2 (Right): Saúde e Risco da Carteira (1:1 with `PortfolioHealthRiskCard`).
class PortfolioHealthRiskCard extends StatelessWidget {
  final Map? report;
  final Map<String, dynamic>? returnReport;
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
      title: 'Saúde e Risco da Carteira',
      subtitle: 'Risco e concentração · N/D indica dados insuficientes',
      action: CntActionLink(
        label: 'Risco',
        onTap: () => context.go(AppDestination.risco.path),
      ),
      child: _metrics(context),
    );
  }

  Widget _metrics(BuildContext context) {
    final c = context.cnt;
    final estimate = report?['portfolio']?['volatility']?['value'] == null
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
    final hhiLabel = metrics.hhi < 1500
        ? 'Diversificada'
        : metrics.hhi < 2500
        ? 'Moderada'
        : 'Concentrada';

    final cells = [
      _RiskMetricCell(
        loading: summary == null,
        label: 'Volatilidade anual',
        value: metrics.volatilityPct == null
            ? 'N/D'
            : CntFormat.percent(metrics.volatilityPct!, decimals: 1),
        caption: estimate == null
            ? RiskMetricsSummary.portfolioCaption(report, 'volatility')
            : 'Estimado · TWR com RDB · ${estimate.months} meses',
        valueColor: c.textPrimary,
      ),
      _RiskMetricCell(
        loading: summary == null,
        label: 'Índice de Sharpe',
        value: metrics.sharpe == null
            ? 'N/D'
            : CntFormat.decimal(metrics.sharpe!, decimals: 2),
        caption: RiskMetricsSummary.portfolioCaption(report, 'sharpe'),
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
        label: 'Beta vs IBOV',
        value: metrics.beta == null
            ? 'N/D'
            : CntFormat.decimal(metrics.beta!, decimals: 2),
        caption: RiskMetricsSummary.portfolioCaption(report, 'beta'),
        valueColor: metrics.beta == null ? c.textSecondary : c.info,
      ),
      _RiskMetricCell(
        loading: summary == null,
        label: 'Índice HHI',
        value: metrics.hhi <= 0
            ? "N/D"
            : CntFormat.decimal(metrics.hhi, decimals: 0),
        caption: metrics.hhi <= 0 ? "Sem posição positiva" : hhiLabel,
        valueColor: metrics.hhi <= 0 ? c.textSecondary : hhiColor,
      ),
      _RiskMetricCell(
        loading: summary == null,
        label: 'VaR mensal (95%)',
        value: metrics.volatilityPct == null
            ? 'N/D'
            : '-${AppFormatters.brl(metrics.varMonthly95Brl)}',
        caption: 'Perda mensal estimada a 95% de confiança',
        maskedPlaceholder: r'R$ •••',
        valueColor: metrics.volatilityPct == null
            ? c.textSecondary
            : c.negative,
      ),
      _RiskMetricCell(
        loading: summary == null,
        label: 'Maior posição individual',
        value: metrics.topAssetTicker == null
            ? 'N/D'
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
    required this.label,
    required this.loading,
    required this.value,
    required this.caption,
    required this.valueColor,
    this.maskedPlaceholder,
  });

  final String label;
  final bool loading;
  final String value;
  final String caption;
  final Color valueColor;
  final String? maskedPlaceholder;

  @override
  Widget build(BuildContext context) => CntMetric(
    tone: CntCardTone.inset,
    label: label,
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
  Map? report,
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

  // Single source of truth shared with `Risco e Metas` (`RiskCerradoService`).
  final riskSummary = const RiskCerradoService().compute(
    assets: assets,
    cerradoNotes: const {},
    report: report,
  );

  final hhi = riskSummary.hhi;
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

