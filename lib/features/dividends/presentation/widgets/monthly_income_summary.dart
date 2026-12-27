import '../../domain/services/dividend_ledger_service.dart';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

class MonthlyIncomeSummary extends StatelessWidget {
  const MonthlyIncomeSummary({
    super.key,
    required this.ticker,
    required this.period,
    required this.receivedBrl,
    required this.receivedCount,
    required this.expectedBrl,
    required this.expectedCount,
    required this.coverage,
    required this.onOpenLedger,
  });

  final String ticker, period;
  final double receivedBrl, expectedBrl;
  final int receivedCount, expectedCount;
  final DividendCoverage coverage;
  final VoidCallback onOpenLedger;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final c = context.cnt;
    final masked = context.select((PrivacyCubit c) => c.state);
    Widget metric(String label, double value) => CntMetric(
      label: label,
      valueColor: !masked && value < 0 ? c.negative : c.textPrimary,
      value: CntMaskedValue(
        AppFormatters.brl(value),
        overflow: TextOverflow.visible,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('$ticker · $period', style: t.sectionTitle),
        if (!coverage.canConfirmAbsence)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(LucideIcons.triangleAlert, size: 18, color: c.warning),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    coverage == DividendCoverage.partial
                        ? 'Cobertura parcial. Alguns pagamentos podem faltar.'
                        : 'Cobertura não confirmada. Confira os lançamentos disponíveis.',
                    style: t.label.copyWith(color: c.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        if (receivedCount == 0 && expectedCount == 0)
          Text(
            coverage.canConfirmAbsence
                ? 'Sem lançamentos neste mês.'
                : 'Nenhum lançamento disponível para conferir.',
            style: t.body,
          )
        else
          CntMetricGrid(
            minWidth: 154,
            children: [
              if (receivedCount > 0)
                metric(
                  masked
                      ? 'Recebido'
                      : receivedBrl < 0
                      ? 'Saldo negativo'
                      : receivedBrl == 0
                      ? 'Saldo líquido'
                      : 'Recebido',
                  receivedBrl,
                ),
              if (expectedCount > 0) metric('Previsto', expectedBrl),
            ],
          ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: onOpenLedger,
          child: const Text('Conferir no extrato'),
        ),
      ],
    );
  }
}
