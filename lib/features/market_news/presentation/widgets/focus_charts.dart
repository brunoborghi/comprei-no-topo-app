import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:material_ui/material_ui.dart';

String formatFocusValue(double value, String unit) {
  final trimmed = unit.trim();
  if (trimmed == 'R\$' || trimmed.startsWith('R\$')) {
    return CntFormat.brl(value);
  }
  return '${CntFormat.decimal(value, decimals: 2)}$unit';
}

typedef _Reading = ({String label, double? value});

/// Use the publication date for each observation. Leave a break in the line
/// between non-consecutive reporting weeks, even around a change of year.
List<_Reading> _history(List<({String date, double median})> points) {
  final readings = <_Reading>[];
  DateTime? previous;
  for (final point in points) {
    final date = DateTime.parse(point.date);
    final monday = DateTime.utc(
      date.year,
      date.month,
      date.day - date.weekday + 1,
    );
    if (previous != null) {
      final weeks = monday.difference(previous).inDays ~/ 7;
      if (weeks > 52) {
        readings.add((label: 'Sem dados', value: null));
      } else {
        for (var i = 1; i < weeks; i++) {
          final gap = previous.add(Duration(days: i * 7));
          readings.add((
            label: '${CntFormat.dateBr(gap)} · semana sem dados',
            value: null,
          ));
        }
      }
    }
    readings.add((label: CntFormat.dateBr(date), value: point.median));
    previous = monday;
  }
  return readings;
}

class FocusCharts extends StatelessWidget {
  const FocusCharts({
    super.key,
    required this.indicator,
    required this.selectedYear,
    required this.onYearChanged,
  });

  final FocusIndicatorEntity indicator;
  final String? selectedYear;
  final ValueChanged<String> onYearChanged;

  @override
  Widget build(BuildContext context) {
    final weekly = indicator.publishedWeeks;
    final years = weekly.keys.toList();
    final annual = [
      for (final point in indicator.visibleHorizons)
        (label: point.year, value: point.value),
    ];
    final year = years.contains(selectedYear)
        ? selectedYear
        : years.firstOrNull;
    final unit = indicator.unit.trim();
    final currency = unit.startsWith(r'R$');
    final t = context.cntText;
    Widget area(
      List<_Reading> data, {
      required String id,
      int? selected,
      ValueChanged<int>? onSelect,
    }) {
      return CntChartFrame(
        key: ValueKey(id),
        labels: [for (final point in data) point.label],
        height: CntFocusHistoryChart.defaultHeight,
        selected: selected,
        onSelectionChanged: onSelect,
        series: [
          CntSeries(
            indicator.name,
            context.cnt.primary,
            (i) => data[i].value,
            showPoints: true,
          ),
        ],
        axisPrefix: currency ? r'R$ ' : '',
        axisSuffix: currency ? '' : unit,
        format: (value) => formatFocusValue(value, unit),
      );
    }

    Widget heading(String title, String subtitle, {Widget? action}) => Padding(
      padding: const EdgeInsets.only(bottom: CntSpace.x4),
      child: Wrap(
        spacing: CntSpace.x3,
        runSpacing: CntSpace.x3,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: CntSpace.x1,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: t.sectionTitle),
              ),
              Text(subtitle, style: t.label),
            ],
          ),
          ?action,
        ],
      ),
    );
    final projectionHeader = heading(
      'Projeções anuais · ${indicator.name}',
      'Mediana por ano de referência',
    );
    final projections = area(
      annual,
      id: 'focus-annual-${indicator.name}',
      selected: year == null ? null : years.indexOf(year),
      onSelect: year == null ? null : (index) => onYearChanged(years[index]),
    );
    final historyHeader = heading(
      'Histórico semanal',
      year == null ? indicator.name : '${indicator.name} · projeção para $year',
      action: years.length < 2
          ? null
          : CntSegmentedTabs<String>(
              items: [for (final year in years) (id: year, label: year)],
              selected: year,
              onChanged: onYearChanged,
            ),
    );
    final history = year == null
        ? Text('Sem observações semanais para este indicador.', style: t.label)
        // Sem o ano na chave: trocar de ano não refaz a entrada.
        : area(_history(weekly[year]!), id: 'focus-weekly-${indicator.name}');

    return LayoutBuilder(
      builder: (context, box) {
        final wide =
            box.maxWidth >= MediaQuery.textScalerOf(context).scale(1160);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide && year != null) ...[
              CntEqualHeightRow(
                gap: CntSpace.x8,
                children: [projectionHeader, historyHeader],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x8,
                children: [
                  Expanded(child: projections),
                  Expanded(child: history),
                ],
              ),
            ] else ...[
              projectionHeader,
              projections,
              SizedBox(height: context.cntDensity.sectionGap),
              historyHeader,
              history,
            ],
          ],
        );
      },
    );
  }
}
