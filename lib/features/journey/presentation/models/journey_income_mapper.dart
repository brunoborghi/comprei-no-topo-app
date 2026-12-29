import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_income_stairs.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_trail_reading.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/income_snowball.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_income_trail.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart'
    show dryVoice;

/// Leva a trilha calculada à aba Renda, na voz escolhida.
JourneyIncomeView journeyIncomeView(JourneyIncome income, CntVoiceCopy voice) {
  final trail = income.trail;
  return JourneyIncomeView(
    averageBrl: trail.averageBrl,
    lastCovered: trail.lastCovered,
    climb: trail.climb,
    next: journeyNextStep(trail),
    steps: [
      for (final (i, reading) in trail.steps.indexed)
        CntIncomeStair(
          label: reading.step.label,
          value: CntFormat.brl(reading.step.monthlyBrl),
          status: _status(reading, voice),
          state: switch (reading.status) {
            IncomeStepStatus.covered => CntIncomeStairState.covered,
            IncomeStepStatus.lapsed => CntIncomeStairState.lapsed,
            IncomeStepStatus.ongoing =>
              i == trail.lastCovered + 1
                  ? CntIncomeStairState.next
                  : CntIncomeStairState.distant,
          },
          height: reading.height,
        ),
    ],
    snowball: [for (final item in income.snowball) _snowball(item)],
  );
}

/// O cartão "Próximo degrau". Nulo quando todos estão cobertos ou não há degrau.
JourneyNextStep? journeyNextStep(IncomeTrailReading trail) =>
    switch (trail.next) {
      final next? => JourneyNextStep(
        label: next.step.label,
        percent: next.percent,
        fromGoal: !next.step.custom,
      ),
      null => null,
    };

String _status(IncomeStepReading reading, CntVoiceCopy voice) =>
    switch (reading.status) {
      IncomeStepStatus.covered => [
        'Coberto',
        if (reading.coveredAt case final date?)
          CntFormat.month(date).replaceFirst('/', ' '),
      ].join(' · '),
      IncomeStepStatus.ongoing => '${reading.percent}%',
      // Nos degraus da meta, o texto é sempre o seco.
      IncomeStepStatus.lapsed =>
        (reading.step.custom ? voice : dryVoice).lapsedStep(reading.percent),
    };

/// Para baixo: 100 só quando o Magic Number foi atingido.
JourneySnowball _snowball(SnowballReading item) => JourneySnowball(
  ticker: item.ticker,
  magicPct: item.reached
      ? item.magicPct.floor()
      : item.magicPct.floor().clamp(0, 99),
  incomePct: item.incomePct.round(),
);
