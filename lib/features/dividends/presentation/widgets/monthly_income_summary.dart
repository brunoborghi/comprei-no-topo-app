import '../../domain/services/dividend_ledger_service.dart';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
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
    required this.coverage,
    required this.onOpenLedger,
    this.yearShare,
  });

  final String ticker, period;
  final double receivedBrl, expectedBrl;
  final int receivedCount, expectedCount;
  final DividendCoverage coverage;
  final VoidCallback onOpenLedger;

  /// Percentual do mês no total do ano do ativo.
  final double? yearShare;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final masked = context.select((PrivacyCubit c) => c.state);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        Text('$ticker · $period', style: t.sectionTitle),
        if (!coverage.canConfirmAbsence)
          CntNotice(
            type: CntNoticeType.warning,
            message: coverage == DividendCoverage.partial
                ? 'Cobertura parcial. Alguns pagamentos podem faltar.'
                : 'Cobertura não confirmada. Confira os registros disponíveis.',
          ),
        if (receivedCount == 0 && expectedCount == 0)
          CntEmptyState(
            kind: coverage.canConfirmAbsence
                ? CntEmptyKind.done
                : CntEmptyKind.unavailable,
            size: CntStateSize.inline,
            title: coverage.canConfirmAbsence
                ? 'Sem registros neste mês'
                : 'Nenhum registro disponível para conferir',
          )
        else
          CntStatStrip(
            minItemWidth: 154,
            children: [
              if (receivedCount > 0)
                CntMetric(
                  label: masked || receivedBrl > 0
                      ? 'Recebido'
                      : receivedBrl < 0
                      ? 'Saldo negativo'
                      : 'Saldo líquido',
                  valueTone: !masked && receivedBrl < 0
                      ? CntTone.negative
                      : null,
                  value: CntAmount(receivedBrl, tone: receivedBrl < 0),
                ),
              if (expectedCount > 0)
                CntMetric(label: 'Previsto', value: CntAmount(expectedBrl)),
              if (yearShare case final share?)
                CntMetric(
                  label: 'Peso no ano do ativo',
                  value: CntMaskedValue(
                    CntFormat.percent(share, decimals: 1),
                    placeholder: '•••%',
                  ),
                ),
            ],
          ),
        CntButton.secondary(
          label: 'Conferir no extrato',
          icon: LucideIcons.receiptText,
          expand: true,
          onPressed: onOpenLedger,
        ),
      ],
    );
  }
}
