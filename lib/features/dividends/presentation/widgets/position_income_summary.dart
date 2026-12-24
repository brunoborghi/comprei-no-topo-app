import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:material_ui/material_ui.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

import '../../domain/services/income_by_position.dart';

class PositionIncomeSummary extends StatelessWidget {
  const PositionIncomeSummary({
    super.key,
    required this.report,
    required this.year,
    required this.filtered,
    required this.complete,
  });
  final IncomeByPosition report;
  final int year;
  final bool filtered, complete;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    String money(double amount) =>
        amount == 0 && !complete ? 'N/D' : AppFormatters.brl(amount);
    Widget metric(
      String label,
      String value,
      String note, {
      bool featured = false,
    }) => CntMetric(
      label: label,
      value: Text(value),
      caption: Text(note),
      tone: featured ? CntCardTone.featured : CntCardTone.standard,
    );
    final received = metric(
      filtered ? 'Recebido na seleção' : 'Recebido em $year',
      report.rows.isEmpty ? '—' : money(report.total),
      CntFormat.plural(report.payers, 'ativo pagador', 'ativos pagadores'),
      featured: true,
    );
    final average = metric(
      'Média mensal',
      report.elapsed == 0 || report.rows.isEmpty
          ? '—'
          : money(report.average(report.total)),
      report.elapsed == 0
          ? 'Ano futuro'
          : 'Base de ${CntFormat.plural(report.elapsed, "mês", "meses")}',
    );
    final split = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          filtered
              ? 'Carteira em $year · ${money(report.yearTotal)}'
              : 'Origem dos recebimentos em $year',
          style: t.label,
        ),
        const SizedBox(height: 8),
        if (report.yearTotal > 0 &&
            report.heldTotal >= 0 &&
            report.outside >= 0)
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: report.heldTotal / report.yearTotal,
              backgroundColor: c.borderStrong,
              color: c.primary,
              minHeight: 7,
            ),
          ),
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: 16,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            children: [
              for (final part in [
                ('Posições atuais', report.heldTotal, c.primary),
                ('Fora da carteira', report.outside, c.borderStrong),
              ])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(radius: 4, backgroundColor: part.$3),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '${part.$1}  ${money(part.$2)}',
                        style: t.labelSemiBold,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
    Widget rule() => Container(
      width: 1,
      height: 54,
      color: c.borderSubtle,
      margin: const EdgeInsets.symmetric(horizontal: 20),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        if (width >= 935) {
          return Row(
            children: [
              Expanded(flex: 3, child: received),
              rule(),
              Expanded(flex: 3, child: average),
              rule(),
              Expanded(flex: 6, child: split),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CntMetricGrid(minWidth: 155, children: [received, average]),
            const SizedBox(height: 18),
            split,
          ],
        );
      },
    );
  }
}
