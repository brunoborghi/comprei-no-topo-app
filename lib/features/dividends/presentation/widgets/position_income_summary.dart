import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:material_ui/material_ui.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/services/income_by_position.dart';

class PositionIncomeSummary extends StatelessWidget {
  const PositionIncomeSummary({
    super.key,
    required this.report,
    required this.year,
    required this.filtered,
    required this.complete,
    this.loading = false,
  });

  /// Reserva o resumo e a barra enquanto o mapa carrega.
  final bool loading;
  final IncomeByPosition report;
  final int year;
  final bool filtered, complete;

  /// Área em que os indicadores e a origem ficam lado a lado.
  static const _besideWidth = 935.0;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final masked = context.select((PrivacyCubit cubit) => cubit.state);
    Widget money(double amount) => amount == 0 && !complete
        ? const Text(CntFormat.missing)
        : CntAmount(amount);
    String text(double amount) => masked
        ? CntChartFrame.maskedAmount
        : loading || amount == 0 && !complete
        ? CntFormat.missing
        : AppFormatters.brl(amount);
    return LayoutBuilder(
      builder: (context, box) {
        final strip = CntStatStrip(
          minItemWidth: 155,
          maxItemWidth: CntStatStrip.itemMax,
          children: [
            CntMetric(
              label: filtered ? 'Recebido na seleção' : 'Recebido em $year',
              value: loading
                  ? null
                  : report.rows.isEmpty
                  ? const Text(CntFormat.missing)
                  : money(report.total),
              caption: loading
                  ? null
                  : Text(
                      CntFormat.plural(
                        report.payers,
                        'ativo pagador',
                        'ativos pagadores',
                      ),
                    ),
            ),
            CntMetric(
              label: 'Média mensal',
              value: loading
                  ? null
                  : report.elapsed == 0 || report.rows.isEmpty
                  ? const Text(CntFormat.missing)
                  : money(report.average(report.total)),
              caption: Text(
                report.elapsed == 0
                    ? 'Ano futuro'
                    : 'Base de ${CntFormat.plural(report.elapsed, "mês", "meses")}',
              ),
            ),
          ],
        );
        final split = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: CntSpace.x3,
          children: [
            Text(
              filtered
                  ? 'Carteira em $year · ${text(report.yearTotal)}'
                  : 'Origem dos recebimentos em $year',
              style: t.label,
            ),
            CntSplitBar(
              parts: [
                CntSplitPart(
                  label: 'Posições atuais',
                  value: report.heldTotal,
                  color: c.primary,
                  text: text(report.heldTotal),
                ),
                CntSplitPart(
                  label: 'Fora da carteira',
                  value: report.outside,
                  color: c.borderStrong,
                  text: text(report.outside),
                ),
              ],
            ),
          ],
        );
        if (box.maxWidth >=
            MediaQuery.textScalerOf(context).scale(_besideWidth)) {
          return Row(
            spacing: CntSpace.x8,
            children: [
              Expanded(child: strip),
              Expanded(child: split),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x5,
          children: [strip, split],
        );
      },
    );
  }
}
