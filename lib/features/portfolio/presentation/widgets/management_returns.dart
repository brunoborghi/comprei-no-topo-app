import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:material_ui/material_ui.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

import '../../domain/entities/management_report.dart';
import 'management_returns_table.dart';

/// A single report drives the graph, its method selector and its audit rows.
class ManagementReturns extends StatefulWidget {
  const ManagementReturns({
    super.key,
    required this.report,
    required this.masked,
    this.limit,
    this.initiallyExpanded = false,
    this.auditOnly = false,
  });
  final ManagementReport report;
  final bool masked;
  final int? limit;
  final bool initiallyExpanded, auditOnly;

  @override
  State<ManagementReturns> createState() => _ManagementReturnsState();
}

class _ManagementReturnsState extends State<ManagementReturns> {
  bool? selectedDaily;
  late bool expanded = widget.initiallyExpanded;
  static String _pct(double? n) =>
      n == null ? 'Indisponível' : CntFormat.percent(n, showPlusSign: true);
  static String _month(String key) => CntFormat.monthKey(key);

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final daily = selectedDaily ?? report.prefersDaily ?? true;
    final window =
        (selectedDaily == null
                ? report.primary
                : daily
                ? report.daily
                : report.dietz)
            ?.select(widget.limit);
    final alternative = daily ? report.dietz : report.daily;
    final t = context.cntText;
    if (window == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntNotice(
            type: CntNoticeType.info,
            message: 'Rentabilidade indisponível para esta série.',
          ),
          if (alternative != null)
            OutlinedButton(
              onPressed: () => setState(() => selectedDaily = !daily),
              child: Text(
                'Ver ${alternative.daily ? 'cálculo diário' : 'método mensal, sem RDB'}',
              ),
            ),
        ],
      );
    }
    final rows = window.months;
    final last = rows.lastOrNull;
    final total = window.accumulated.lastOrNull;
    final points = <BenchmarkReturnPoint>[];
    // The accumulated series stops at its first missing link. Later monthly
    // rates remain available in the audit and in shorter continuous windows.
    for (final (index, rate) in window.accumulated.indexed) {
      if (rate == null) break;
      points.add(
        BenchmarkReturnPoint(
          label: _month(rows[index].month),
          personalPct: rate,
          cdiPct: double.nan,
          ipcaPct: double.nan,
          ibovPct: double.nan,
          ifixPct: double.nan,
          sp500Pct: double.nan,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (report.daily != null && report.dietz != null)
          CntUnderlineTabs<bool>(
            wrap: true,
            selected: daily,
            items: [
              (id: true, label: report.daily!.label, count: null),
              (id: false, label: report.dietz!.label, count: null),
            ],
            onChanged: (value) => setState(() => selectedDaily = value),
          )
        else
          Text(window.label, style: t.bodySemiBold),
        if (!daily && report.daily == null)
          Text(
            'Cálculo diário indisponível agora. Mostrando o método mensal.',
            style: t.label,
          ),
        Text(
          '${window.statusLabel} · Até ${CntFormat.dateBr(window.through)}',
          style: t.label,
        ),
        if (widget.masked)
          const Text(
            'Rentabilidade protegida. Selecione “Mostrar valores” para consultar os resultados.',
          )
        else if (last == null)
          const Text('Sem competências nesta revisão.')
        else ...[
          if (!widget.auditOnly) ...[
            CntMetricGrid(
              minWidth: 182,
              children: [
                _figure(
                  context,
                  window.fromOrigin ? 'Desde a origem' : 'No período',
                  total,
                ),
                _figure(
                  context,
                  '${_month(last.month)}${last.provisional ? " · em andamento" : ""}',
                  last.available ? last.returnPct : null,
                ),
                if (daily) ...[
                  _figure(
                    context,
                    'Método mensal no período',
                    window.dietzAccumulated.lastOrNull,
                  ),
                  _figure(
                    context,
                    'Método mensal no mês',
                    last.available ? last.dietzPct : null,
                  ),
                ],
              ],
            ),
            Text(
              '${_month(rows.first.month)} a ${_month(last.month)}',
              style: t.label,
            ),
            if (points.length < rows.length)
              CntNotice(
                type: CntNoticeType.warning,
                message:
                    'Acumulado interrompido em ${_month(rows[points.length].month)}. Confira os motivos no histórico ou selecione um período contínuo.',
              ),
            if (points.isNotEmpty)
              CntBenchmarkReturnChart(
                key: ValueKey((
                  'graph',
                  window.revision,
                  window.through,
                  daily,
                  widget.limit,
                )),
                data: points,
                activeBenchmarks: const {},
                height: 220,
              ),
            OutlinedButton(
              onPressed: () => setState(() => expanded = !expanded),
              child: Text(
                expanded ? 'Fechar histórico' : 'Histórico mensal e anual',
              ),
            ),
          ],
          if (expanded || widget.auditOnly) ...[
            Text('Uso gerencial · Revisão ${window.revision}', style: t.label),
            ManagementReturnsTable(
              key: ValueKey((
                'table',
                window.revision,
                window.through,
                daily,
                widget.limit,
              )),
              window: window,
              masked: widget.masked,
            ),
          ],
        ],
      ],
    );
  }

  Widget _figure(BuildContext context, String label, double? value) =>
      CntMetric(
        label: label,
        value: Text(_pct(value)),
        valueColor: value == null || value == 0
            ? null
            : value > 0
            ? context.cnt.positive
            : context.cnt.negative,
      );
}
