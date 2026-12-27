import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The simulation in words. The screen opens with it.
class FireAnswer {
  const FireAnswer({
    required this.contributionBrl,
    required this.neededBrl,
    required this.balanceBrl,
    required this.progressPct,
    required this.years,
    required this.horizonYears,
    required this.realReturnPct,
    required this.withdrawalPct,
    required this.now,
    this.simulatedBalance = false,
  });

  final double contributionBrl, neededBrl, balanceBrl, progressPct;

  /// Null when the target stays out of the chosen horizon.
  final double? years;
  final int horizonYears;
  final double realReturnPct, withdrawalPct;
  final DateTime now;
  final bool simulatedBalance;

  static DateTime _arrival(DateTime now, double years) =>
      DateTime(now.year, now.month + (years * 12).round());

  /// `21 anos e 10 meses`
  static String span(double? years, int horizonYears) {
    if (years == null) return 'Não alcança em $horizonYears anos';
    if (years <= 0) return 'Já alcançado';
    final total = (years * 12).round();
    final span = [
      if (total >= 12) CntFormat.plural(total ~/ 12, 'ano', 'anos'),
      if (total % 12 > 0) CntFormat.plural(total % 12, 'mês', 'meses'),
    ].join(' e ');
    return span.isEmpty ? 'Menos de um mês' : span;
  }

  /// `out/2048`, or null when there is no future month to show.
  static String? month(double? years, DateTime now) =>
      years == null || years <= 0
      ? null
      : CntFormat.month(_arrival(now, years));

  /// `21 anos e 10 meses · out/2048`
  static String deadline(double? years, DateTime now, int horizonYears) =>
      [span(years, horizonYears), ?month(years, now)].join(' · ');

  String get headline {
    final needed = CntFormat.brlWords(neededBrl);
    final years = this.years;
    if (years != null && years <= 0) {
      return simulatedBalance
          ? 'O saldo simulado já alcança os $needed necessários'
          : 'Sua carteira já alcança os $needed necessários';
    }
    final start = contributionBrl > 0
        ? 'Investindo ${CntFormat.brl(contributionBrl)} por mês'
        : 'Sem novos aportes';
    return years == null
        ? '$start, você não chega a $needed em $horizonYears anos'
        : '$start, você chega a $needed em ${CntFormat.month(_arrival(now, years))}';
  }

  /// What can change the outcome, only when the target is out of reach.
  String? get advice => years != null
      ? null
      : horizonYears < 40
      ? 'Aumente o aporte, escolha um prazo maior ou reduza a renda desejada.'
      : 'Aumente o aporte ou reduza a renda desejada.';

  String get premises =>
      'Considera retorno de ${CntFormat.percent(realReturnPct, decimals: 1, showPlusSign: false)} ao ano acima da inflação e retirada de ${CntFormat.percent(withdrawalPct, decimals: 1, showPlusSign: false)} do patrimônio por ano.';
}

class FireAnswerPanel extends StatelessWidget {
  const FireAnswerPanel(this.answer, {super.key});

  /// Null while the wallet loads.
  final FireAnswer? answer;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final answer = this.answer;
    if (answer == null) {
      return const CntAreaSkeleton.custom(
        label: 'Calculando a projeção',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [CntBone(.8, 26), CntBone(.5, 14), CntBone(1, 8)],
        ),
      );
    }
    if (context.select((PrivacyCubit p) => p.state)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(
            'Mostre os valores para ver quando você chega lá',
            style: t.pageTitle,
          ),
          Text(answer.premises, style: t.label),
        ],
      );
    }
    final progress = CntFormat.percent(
      answer.progressPct,
      decimals: 1,
      showPlusSign: false,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(answer.headline, style: t.pageTitle),
        ),
        if (answer.advice case final advice?) ...[
          const SizedBox(height: 6),
          Text(advice, style: t.bodySemiBold),
        ],
        const SizedBox(height: 6),
        Text(answer.premises, style: t.label),
        const SizedBox(height: 16),
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (answer.progressPct / 100).clamp(0, 1),
              minHeight: 8,
              backgroundColor: c.elevated,
              valueColor: AlwaysStoppedAnimation(c.primary),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${CntFormat.brlWords(answer.balanceBrl)} de ${CntFormat.brlWords(answer.neededBrl)} · $progress do caminho',
          style: t.labelSemiBold,
        ),
      ],
    );
  }
}
