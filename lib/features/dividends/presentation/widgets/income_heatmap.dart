import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_heat_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/services/dividends_analytics_service.dart';
import '../../domain/services/income_by_position.dart';

/// Mapa de proventos por ativo e mês, seguido da regularidade de cada pagador.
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
    this.currentMonth,
  });

  final DividendsSummaryEntity summary;
  final IncomeByPosition report;

  /// A página à vista de [report].
  final List<DividendHeatmapRow> rows;
  final Map<String, AssetClass> classes;
  final bool byAsset, masked, complete;
  final int? currentMonth;
  final void Function(DividendHeatmapRow, int, IncomeMonth) onOpen;

  /// "jan" a "dez", na grafia de [CntFormat.month].
  static final months = List<String>.unmodifiable([
    for (var month = 1; month <= DateTime.monthsPerYear; month++)
      CntFormat.month(DateTime(2000, month)).split('/').first,
  ]);

  /// Área em que a grade ainda se lê com a regularidade ao lado, em 8 + 4.
  static const _besideWidth = 1400.0;

  IncomeMonth? _month(DividendHeatmapRow row, int index) =>
      summary.incomeMonths[(row.ticker, index + 1)];

  CntHeatValue? _value(DividendHeatmapRow row, int index) {
    final month = _month(row, index);
    if (month == null) return null;
    return month.received.isEmpty
        ? CntHeatValue.expected(month.expectedBrl)
        : CntHeatValue(row.monthlyValues[index], expected: month.expectedBrl);
  }

  @override
  Widget build(BuildContext context) {
    // Trocar de página não pode mudar a cor de um pagamento, nem os totais.
    var highest = 0.0;
    final totals = List.filled(months.length, 0.0);
    for (final row in report.rows) {
      for (var i = 0; i < months.length; i++) {
        final value = _value(row, i);
        if (value == null) continue;
        totals[i] += value.value;
        if (value.shown > highest) highest = value.shown;
      }
    }
    final paid = {for (final row in summary.heatmapRows) row.ticker};
    final payers = [
      for (final row in rows)
        if (paid.contains(row.ticker)) row,
    ];
    final grid = CntHeatGrid(
      title: 'Proventos por ativo e mês em ${summary.referenceYear}',
      columns: months,
      totalLabel: 'Recebido',
      columnTotals: totals,
      scaleMax: highest,
      perRow: byAsset,
      currentColumn: currentMonth,
      masked: masked,
      openHint: 'Ver registros do mês',
      onOpen: (row, month) => onOpen(
        rows[row],
        month,
        _month(rows[row], month) ?? const IncomeMonth(),
      ),
      rows: [
        for (final row in rows)
          CntHeatRow(
            label: row.ticker,
            detail: classes[row.ticker]?.label,
            values: [for (var i = 0; i < months.length; i++) _value(row, i)],
          ),
      ],
    );
    if (report.elapsed <= 0 || payers.isEmpty) return grid;
    return LayoutBuilder(
      builder: (context, box) {
        final beside =
            box.maxWidth >=
            MediaQuery.textScalerOf(context).scale(_besideWidth);
        final regularity = _Regularity(
          report: report,
          rows: payers,
          classes: classes,
          collapsible: !beside,
        );
        return beside
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x6,
                children: [
                  Expanded(flex: 2, child: grid),
                  Expanded(child: regularity),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CntSpace.x6,
                children: [grid, regularity],
              );
      },
    );
  }
}

/// Em quantos meses cada ativo pagou e quanto isso dá por mês. A grade não tem
/// lugar para os dois.
class _Regularity extends StatelessWidget {
  const _Regularity({
    required this.report,
    required this.rows,
    required this.classes,
    required this.collapsible,
  });
  final IncomeByPosition report;

  /// Ao lado da grade, fica sempre aberta.
  final bool collapsible;
  final List<DividendHeatmapRow> rows;
  final Map<String, AssetClass> classes;

  static Widget _columns(Widget asset, Widget frequency, Widget average) => Row(
    spacing: CntSpace.x3,
    children: [
      Expanded(flex: 4, child: asset),
      Expanded(
        flex: 3,
        child: Align(alignment: Alignment.centerRight, child: frequency),
      ),
      Expanded(
        flex: 3,
        child: Align(alignment: Alignment.centerRight, child: average),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    return CntSectionCard(
      embedded: true,
      collapsible: collapsible,
      rememberAs: collapsible ? 'proventos-regularidade' : null,
      title: 'Frequência e média por mês',
      count: rows.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntTableHeader(
            child: _columns(
              const Text('Ativo'),
              const Text('Frequência', textAlign: TextAlign.end),
              const Text('Média por mês', textAlign: TextAlign.end),
            ),
          ),
          for (final (i, row) in rows.indexed)
            CntDataRow(
              divider: i < rows.length - 1,
              child: _columns(
                CntAssetCell(
                  ticker: row.ticker,
                  name: classes[row.ticker]?.label,
                  accentColor: switch (classes[row.ticker]) {
                    final cls? => c.assetClassColor(cls.label),
                    null => c.primary,
                  },
                ),
                Text(
                  '${report.frequency(row)} de ${report.elapsed} meses',
                  style: t.label,
                  textAlign: TextAlign.end,
                ),
                CntAmount(
                  report.average(row.annualTotalBrl),
                  size: CntAmountSize.body,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
