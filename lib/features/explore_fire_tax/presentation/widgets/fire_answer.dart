import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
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
          ? 'Patrimônio alvo $needed · saldo simulado'
          : 'Patrimônio alvo $needed';
    }
    final start = contributionBrl > 0
        ? 'aporte ${CntFormat.brl(contributionBrl)} por mês'
        : 'sem aportes';
    return years == null
        ? 'Patrimônio alvo $needed · $start'
        : 'Patrimônio alvo $needed · $start · ${CntFormat.month(_arrival(now, years))}';
  }

  /// A resposta curta, com o ano à parte para ganhar destaque.
  (String, String?) get verdict {
    final years = this.years;
    if (years == null) {
      return ('Meta não alcançada em $horizonYears anos', null);
    }
    if (years <= 0) return ('Meta alcançada', null);
    return ('Prazo estimado:', '${_arrival(now, years).year}');
  }

  /// A resposta em poucas palavras, para um rótulo que já diz do que se trata.
  String get brief {
    final (lead, year) = verdict;
    return year ?? lead;
  }

  /// What can change the outcome, only when the target is out of reach.
  String? get advice => years != null
      ? null
      : horizonYears < 40
      ? 'Aumente o aporte, escolha um prazo maior ou reduza a renda desejada.'
      : 'Aumente o aporte ou reduza a renda desejada.';

  String get premises =>
      'Retorno real ${CntFormat.percent(realReturnPct, decimals: 1, showPlusSign: false)} a.a. · taxa de retirada ${CntFormat.percent(withdrawalPct, decimals: 1, showPlusSign: false)} a.a.';
}

class FireAnswerPanel extends StatelessWidget {
  const FireAnswerPanel(this.answer, {super.key});

  /// Null while the wallet loads.
  final FireAnswer? answer;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final answer = this.answer;
    if (answer == null) {
      return const CntAreaSkeleton.custom(
        label: 'Calculando a projeção',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x3,
          children: [
            CntBone(.6, CntSpace.x12),
            CntBone(.8, CntSpace.x5),
            CntBone(1, CntSize.progress),
          ],
        ),
      );
    }
    final scaler = CntTextStyles.displayScaler(context);
    final masked = context.select((PrivacyCubit p) => p.state);
    final progress = CntFormat.percent(
      answer.progressPct,
      decimals: 1,
      showPlusSign: false,
    );
    // Oculta, a frase é sempre a mesma: nem alcançar a meta ela conta.
    final (lead, year) = masked ? ('Prazo estimado:', null) : answer.verdict;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        Semantics(
          liveRegion: true,
          header: true,
          child: MaskReveal(
            masked: masked,
            child: Text.rich(
              TextSpan(
                text: lead,
                children: [
                  if (masked)
                    maskedSpan(
                      ' •••',
                      t.hero.copyWith(color: context.cnt.textSecondary),
                    )
                  else if (year != null)
                    TextSpan(text: ' $year', style: t.hero),
                ],
              ),
              semanticsLabel: masked ? '$lead $maskedValueLabel' : null,
              style: t.display,
              textScaler: scaler,
            ),
          ),
        ),
        CntReadingWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x2,
            children: [
              CntMaskedValue(
                answer.headline,
                placeholder: r'Patrimônio alvo R$ ••• · aporte R$ ••• por mês',
                style: t.body,
                maxLines: null,
              ),
              if (!masked)
                if (answer.advice case final advice?)
                  Text(advice, style: t.bodyStrong),
              Text(answer.premises, style: t.caption),
            ],
          ),
        ),
        const SizedBox(height: CntSpace.x2),
        CntProgress(
          answer.progressPct / 100,
          label: 'Patrimônio acumulado',
          target: 1,
          detail: CntMaskedValue(
            '${CntFormat.brlWords(answer.balanceBrl)} de ${CntFormat.brlWords(answer.neededBrl)} · $progress',
            placeholder: 'R\$ ••• de R\$ ••• · $progress',
            maxLines: null,
          ),
        ),
      ],
    );
  }
}
