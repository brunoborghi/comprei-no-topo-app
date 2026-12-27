import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:material_ui/material_ui.dart';

/// Display-ready values in the order of [AssetComparison.tickers].
class ComparisonRow {
  const ComparisonRow({
    required this.group,
    required this.label,
    required this.values,
    this.periods,
    this.highlights,
    this.highlightLabel = 'Destaque',
  });
  final String group, label, highlightLabel;
  final List<String> values;
  final List<String?>? periods;
  final List<bool>? highlights;
}

class AssetComparison extends StatefulWidget {
  const AssetComparison({
    super.key,
    required this.tickers,
    required this.rows,
    this.initialMetric,
    this.onMetricChanged,
  });
  final List<String> tickers;
  final List<ComparisonRow> rows;
  final String? initialMetric;
  final ValueChanged<String>? onMetricChanged;

  @override
  State<AssetComparison> createState() => _AssetComparisonState();
}

class _AssetComparisonState extends State<AssetComparison> {
  late String? _metric = widget.initialMetric;

  @override
  Widget build(BuildContext context) {
    final rows = widget.rows, tickers = widget.tickers;
    if (rows.isEmpty || tickers.isEmpty) return const SizedBox.shrink();
    final t = context.cntText, c = context.cnt;
    final current =
        rows.where((r) => r.label == _metric).firstOrNull ?? rows.first;
    Widget value(ComparisonRow row, int index) {
      final highlight = row.highlights?[index] ?? false;
      final period = row.periods?[index];
      final text = row.values[index];
      return Semantics(
        label: [
          tickers[index],
          row.label,
          text == 'N/D' ? 'Indisponível' : text,
          ?period,
          if (highlight) row.highlightLabel,
        ].join(', '),
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              text,
              textAlign: TextAlign.end,
              style: t.tableValue.copyWith(
                color: text == 'N/D'
                    ? c.textSecondary
                    : highlight
                    ? c.accent
                    : c.textPrimary,
              ),
            ),
            if (period != null)
              Text(period, style: t.micro, textAlign: TextAlign.end),
            if (highlight)
              Text(
                row.highlightLabel,
                style: t.micro.copyWith(color: c.accent),
                textAlign: TextAlign.end,
              ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final compact =
            MediaQuery.sizeOf(context).width < 768 ||
            constraints.maxWidth < (220 + tickers.length * 135) * scale;
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CntSelectField<String>(
                label: 'Indicador',
                value: current.label,
                options: {for (final r in rows) r.label: r.label},
                onChanged: (label) {
                  setState(() => _metric = label);
                  widget.onMetricChanged?.call(label);
                },
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < tickers.length; i++)
                CntDataRow(
                  index: i,
                  inset: 10,
                  child: Row(
                    children: [
                      Expanded(child: Text(tickers[i], style: t.tableValue)),
                      Expanded(flex: 2, child: value(current, i)),
                    ],
                  ),
                ),
            ],
          );
        }

        // Repeat asset names at each section to keep long comparisons readable.
        Widget line(ComparisonRow row, {bool header = false}) => Row(
          children: [
            SizedBox(
              width: 200 * scale,
              child: Text(
                header ? row.group : row.label,
                style: header ? CntTableHeader.style(context) : t.body,
              ),
            ),
            for (var i = 0; i < tickers.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: header
                      ? Semantics(
                          header: true,
                          child: Text(
                            tickers[i],
                            style: t.labelSemiBold.copyWith(color: c.accent),
                            textAlign: TextAlign.end,
                          ),
                        )
                      : value(row, i),
                ),
              ),
          ],
        );
        return Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i == 0 || rows[i - 1].group != rows[i].group)
                CntTableHeader(inset: 12, child: line(rows[i], header: true)),
              CntDataRow(index: i, inset: 12, child: line(rows[i])),
            ],
          ],
        );
      },
    );
  }
}
