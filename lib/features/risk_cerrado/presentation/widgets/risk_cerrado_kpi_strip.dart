import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/management_volatility.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class RiskKpiStrip extends StatelessWidget {
  const RiskKpiStrip({super.key, this.summary, this.estimate});
  final ManagementVolatility? estimate;
  final RiskMetricsSummary? summary;
  @override
  Widget build(BuildContext context) {
    final summary = this.summary;
    final fallback = summary?.weightedVolatilityPct == null ? estimate : null;
    final volatility = summary?.weightedVolatilityPct ?? fallback?.pct;
    final c = context.cnt;
    final masked =
        summary != null && context.select<PrivacyCubit, bool>((c) => c.state);
    Widget metric({
      required String label,
      required String? value,
      required String caption,
      required Color valueColor,
      bool percentage = false,
      bool featured = false,
    }) => CntMetric(
      label: label,
      tone: featured ? CntCardTone.featured : CntCardTone.standard,
      valueColor: masked ? c.textSecondary : valueColor,
      value: value == null
          ? null
          : CntMaskedValue(
              value,
              overflow: TextOverflow.visible,
              placeholder: percentage ? '•••%' : '•••',
            ),
      caption: masked ? null : Text(caption),
    );
    final cards = [
      metric(
        label: 'Índice de Sharpe',
        value: summary == null
            ? null
            : summary.estimatedSharpe == null
            ? '—'
            : CntFormat.decimal(summary.estimatedSharpe!, decimals: 2),
        caption: summary == null ? '' : summary.caption('sharpe'),
        valueColor:
            summary != null &&
                summary.estimatedSharpe != null &&
                summary.estimatedSharpe! >= 0.8
            ? c.positive
            : c.textPrimary,
      ),
      metric(
        label: 'Volatilidade Anual',
        percentage: true,
        value: summary == null
            ? null
            : volatility == null
            ? '—'
            : CntFormat.percent(volatility, decimals: 1),
        caption: summary == null
            ? ''
            : fallback != null
            ? 'Estimado · TWR com RDB · ${fallback.months} meses'
            : summary.caption('volatility'),
        valueColor: c.textPrimary,
      ),
      metric(
        label: 'Beta vs IBOV',
        value: summary == null
            ? null
            : summary.weightedBeta == null
            ? '—'
            : CntFormat.decimal(summary.weightedBeta!, decimals: 2),
        caption: summary == null ? '' : summary.caption('beta'),
        valueColor: c.textPrimary,
      ),
      metric(
        label: 'Concentração Top 3',
        featured: true,
        percentage: true,
        value: summary == null
            ? null
            : CntFormat.percent(summary.top3ConcentrationPct, decimals: 1),
        caption: 'Peso das 3 maiores posições',
        valueColor: summary != null && summary.top3ConcentrationPct > 55
            ? c.warning
            : c.positive,
      ),
      metric(
        label: 'Índice HHI',
        value: summary == null
            ? null
            : summary.hhi > 0
            ? CntFormat.decimal(summary.hhi, decimals: 0)
            : '—',
        caption: 'Maior índice indica maior concentração',
        valueColor: summary != null && summary.hhi >= 2500
            ? c.warning
            : c.textPrimary,
      ),
    ];

    final ordered = [
      for (final i in const [3, 4, 0, 1, 2]) cards[i],
    ];
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= MediaQuery.textScalerOf(context).scale(900)) {
          return CntMetricGrid(minWidth: 165, children: ordered);
        }
        return Column(
          spacing: 20,
          children: [
            CntMetricGrid(minWidth: 138, children: ordered.take(2).toList()),
            CntMetricGrid(minWidth: 138, children: ordered.skip(2).toList()),
          ],
        );
      },
    );
  }
}

