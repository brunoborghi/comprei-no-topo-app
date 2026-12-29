import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_next.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_habits_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_income_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_tops_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_habits_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// O texto de um próximo passo, na voz escolhida.
String journeyNextText(JourneyNext next, CntVoiceCopy voice) => switch (next) {
  NextClosing(:final month) => voice.nextClosing(closingMonthName(month)),
  NextIncomeStep(:final label, :final missingPct, :final fromGoal) =>
    voice.nextIncomeStep(missingPct, label, fromGoal: fromGoal),
  NextContribution() => voice.nextContribution,
  NextTop(:final ticker, :final distancePct) => voice.nextTop(
    ticker,
    // Ainda não superou: zero seria falso.
    CntFormat.percent(math.max(.1, distancePct), decimals: 1),
  ),
};

/// Os próximos passos da carteira aberta. Precisa dos mesmos Cubits das outras
/// fontes e não faz nenhuma leitura. Espera saber do fechamento e dos degraus,
/// para um passo mais importante não empurrar o que já apareceu. O de topo é o
/// último da lista e pode chegar depois, com os preços.
List<JourneyStepLink> journeySteps(
  BuildContext context, {
  required ValueChanged<JourneyClosingView> onClose,
  required VoidCallback onIncome,
  required VoidCallback onContribute,
  required ValueChanged<String> onOpenAsset,
}) {
  final habits = context.select((JourneyHabitsCubit cubit) => cubit.state);
  final income = context.select((JourneyIncomeCubit cubit) => cubit.state);
  final crossing = context.select(
    (JourneyTopsCubit cubit) => switch (cubit.state) {
      JourneyTopsEvaluated(:final content) => content.tops.crossing,
      _ => null,
    },
  );
  final report = context.select(
    (PortfolioFeed feed) => feed.state.snapshot.returnReport,
  );
  if (habits is JourneyHabitsLoading || income is JourneyIncomeLoading) {
    return const [];
  }
  final ready = habits is JourneyHabitsReady ? habits.habits : null;
  final voice = CntVoice.of(context);
  final steps = journeyNext(
    habits: ready,
    contributedThisMonth: ready == null
        ? null
        : contributedInMonth(report, ready.today),
    trail: income is JourneyIncomeReady && income.nextStepKnown
        ? income.income.trail
        : null,
    crossings: [
      for (final item in crossing ?? const [])
        (ticker: item.ticker, changePct: item.changePct),
    ],
  );
  return [
    for (final step in steps)
      (
        text: journeyNextText(step, voice),
        onTap: switch (step) {
          NextClosing() => () {
            if ((ready == null
                    ? null
                    : JourneyClosingView.of(
                        ready.closings?.latest,
                        ready.contributions,
                      ))
                case final closing?) {
              onClose(closing);
            }
          },
          NextIncomeStep() => onIncome,
          NextContribution() => onContribute,
          NextTop(:final ticker) => () => onOpenAsset(ticker),
        },
      ),
  ];
}
