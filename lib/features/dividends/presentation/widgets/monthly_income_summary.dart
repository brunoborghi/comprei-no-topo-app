import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class MonthlyIncomeSummary extends StatelessWidget {
  const MonthlyIncomeSummary({
    super.key,
    required this.ticker,
    required this.period,
    required this.receivedBrl,
    required this.receivedCount,
    required this.expectedBrl,
    required this.expectedCount,
    required this.complete,
    required this.onOpenLedger,
  });

  final String ticker, period;
  final double receivedBrl, expectedBrl;
  final int receivedCount, expectedCount;
  final bool? complete;
  final VoidCallback onOpenLedger;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final c = context.cnt;
    final masked = context.watch<PrivacyCubit>().state;
    Widget metric(String label, double value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: t.label),
        CntMaskedValue(
          AppFormatters.brl(value),
          style: t.kpiValueSm.copyWith(
            color: !masked && value < 0 ? c.negative : c.textPrimary,
          ),
          maxLines: null,
          overflow: TextOverflow.visible,
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('$ticker · $period', style: t.sectionTitle),
        if (complete != true)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(LucideIcons.triangleAlert, size: 18, color: c.warning),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    complete == false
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
            complete == true
                ? 'Sem lançamentos neste mês.'
                : 'Nenhum lançamento disponível para conferir.',
            style: t.body,
          )
        else
          Wrap(
            spacing: 24,
            runSpacing: 12,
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
