import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/services/dividends_analytics_service.dart';
import '../../domain/services/income_by_position.dart';

/// Month cells use the same scale, labels and audit action at every breakpoint.
class IncomeHeatmap extends StatelessWidget {
  const IncomeHeatmap({
    super.key,
    required this.summary,
    required this.report,
    required this.rows,
    required this.classes,
    required this.byAsset,
    required this.masked,
    required this.complete,
    required this.onOpen,
  });

  final DividendsSummaryEntity summary;
  final IncomeByPosition report;
  final List<DividendHeatmapRow> rows;
  final Map<String, AssetClass> classes;
  final bool byAsset, masked, complete;
  final void Function(DividendHeatmapRow, int, IncomeMonth) onOpen;

  static const months = [
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
  ];
  static const _gap = 6.0;

  /// Passo da escala de intensidade, ou nulo quando não há valor.
  static int? _level(double value, double max, int steps) =>
      value > 0 ? (value / max * steps).ceil().clamp(1, steps) - 1 : null;

  String get _empty => complete ? '—' : 'N/D';

  String _label(IncomeMonth? month, double value) {
    if (masked) return '•••';
    if (month == null) return _empty;
    if (month.received.isEmpty) return 'Prev.';
    final amount = CntFormat.decimal(
      value,
      decimals: value != 0 && value.abs() < 1 ? 2 : 0,
    );
    return month.expected.isEmpty ? amount : '$amount*';
  }

  Widget _cell(
    BuildContext context,
    DividendHeatmapRow row,
    int index,
    double max,
    List<Color> inks, {
    required bool showMonth,
  }) {
    final c = context.cnt, t = context.cntText;
    final month = summary.incomeMonths[(row.ticker, index + 1)];
    final value = row.monthlyValues[index];
    final level = masked ? null : _level(value, max, inks.length);
    final bg = masked
        ? c.elevated
        : level == null
        ? c.fieldWell
        : c.sequential[level];
    final ink = level == null ? c.textSecondary : inks[level];
    final label = _label(month, value);
    final period = '${row.ticker} · ${months[index]}/${summary.referenceYear}';
    final detail = masked
        ? 'Valor protegido'
        : month == null
        ? (complete ? 'Sem registros' : 'Cobertura não confirmada')
        : [
            if (month.received.isNotEmpty)
              'Recebido ${AppFormatters.brl(value)}',
            if (month.expected.isNotEmpty)
              'Previsto ${AppFormatters.brl(month.expectedBrl)}',
          ].join(' · ');
    return Tooltip(
      message: '$period\n$detail',
      child: CntPressable(
        key: ValueKey('income-${row.ticker}-$index'),
        borderRadius: CntRadius.smallCorners,
        haptic: CntHapticLevel.selection,
        onTap: () => onOpen(row, index, month ?? const IncomeMonth()),
        child: Container(
          constraints: BoxConstraints(
            minHeight: math.max(44, MediaQuery.textScalerOf(context).scale(44)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: CntRadius.smallCorners,
            border: c.highContrast ? Border.all(color: c.borderStrong) : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showMonth)
                Text(
                  months[index],
                  style: t.micro.copyWith(fontSize: 12, color: ink),
                ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: t.labelSemiBold.copyWith(
                    color: ink,
                    fontSize: 13,
                    fontWeight: level == null
                        ? FontWeight.w400
                        : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final chart = context.cntChart;
    final inks = [for (final step in c.sequential) chart.inkOn(step)];
    final paid = {for (final row in summary.heatmapRows) row.ticker};
    // A page change must not alter the intensity of a given payment.
    final globalMax = report.rows
        .expand((r) => r.monthlyValues)
        .fold<double>(1, math.max);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / scale;
        final showFrequency = !masked && report.elapsed > 0;
        final wide = width >= (showFrequency ? 1010 : 900);
        final columns = width >= 765
            ? 12
            : width >= 425
            ? 6
            : width >= 278
            ? 4
            : width >= 195
            ? 3
            : 2;
        final heading = t.labelSemiBold.copyWith(color: c.textSecondary);
        final gap = _gap * scale.clamp(1, 1.5);

        // A shared template keeps the month labels and totals on the same axes.
        Widget line(
          Widget identity,
          Widget frequency,
          List<Widget> cells,
          Widget amount,
        ) => Row(
          children: [
            SizedBox(width: 142 * scale, child: identity),
            if (showFrequency)
              SizedBox(
                width: 112 * scale,
                child: FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: frequency,
                ),
              ),
            Expanded(
              child: Row(
                spacing: gap,
                children: [for (final cell in cells) Expanded(child: cell)],
              ),
            ),
            SizedBox(width: 142 * scale, child: amount),
          ],
        );
        Widget buildRow(DividendHeatmapRow row) {
          final ticker = row.ticker;
          final cls = classes[ticker];
          final received = paid.contains(ticker);
          final max = byAsset
              ? row.monthlyValues.fold<double>(1, math.max)
              : globalMax;
          final recurrence = received && showFrequency
              ? '${report.frequency(row)} de ${report.elapsed} meses'
              : '—';
          final identity = Row(
            children: [
              if (width >= 285) ...[
                CntAssetMonogram(
                  ticker: ticker,
                  size: 30,
                  accentColor: cls == null
                      ? c.primary
                      : c.assetClassColor(cls.label),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticker,
                      style: t.labelSemiBold,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (!wide && received && showFrequency)
                      Text(recurrence, style: t.micro)
                    else if (cls != null)
                      Text(
                        cls.label,
                        style: t.micro,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          );
          final amount = FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CntMaskedValue(
                  received ? AppFormatters.brl(row.annualTotalBrl) : _empty,
                  placeholder: 'R\$ •••',
                  style: t.labelSemiBold,
                ),
                if (showFrequency && received)
                  Text(
                    '${AppFormatters.brl(report.average(row.annualTotalBrl))}/mês',
                    style: t.micro,
                  ),
              ],
            ),
          );
          Widget cell(int index) =>
              _cell(context, row, index, max, inks, showMonth: !wide);
          if (wide) {
            return line(
              identity,
              Text(recurrence, style: t.micro),
              List.generate(12, cell),
              amount,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (width < 235) ...[
                identity,
                const SizedBox(height: 5),
                amount,
              ] else
                Row(
                  spacing: 8,
                  children: [
                    Expanded(child: identity),
                    Flexible(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: amount,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 10),
              for (int start = 0; start < 12; start += columns) ...[
                if (start != 0) SizedBox(height: gap),
                Row(
                  spacing: gap,
                  children: [
                    for (int i = start; i < start + columns; i++)
                      Expanded(child: cell(i)),
                  ],
                ),
              ],
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide) ...[
              line(
                Text('Ativo', style: heading),
                Text('Frequência', style: heading),
                [
                  for (final m in months)
                    Text(m, style: heading, textAlign: TextAlign.center),
                ],
                Text('Recebido', style: heading, textAlign: TextAlign.end),
              ),
              const SizedBox(height: 12),
            ],
            for (final (index, row) in rows.indexed) ...[
              if (index != 0)
                if (wide)
                  SizedBox(height: gap)
                else
                  Divider(
                    height: 32,
                    thickness: 1,
                    color: c.borderSubtle.withValues(
                      alpha: c.borderSubtle.a * .6,
                    ),
                  ),
              buildRow(row),
            ],
          ],
        );
      },
    );
  }
}
