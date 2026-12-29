import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_income_stairs.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/income_snowball.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/income_trail.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_income_trail.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_mapper.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/fire_goal.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/journey_fixture.dart';
import '../../../support/journey_income_fixture.dart';

void main() {
  const dry = CntVoiceCopy(), playful = CntVoiceCopy(playful: true);
  JourneyIncome income(
    double from,
    double to,
    List<IncomeStep> own, {
    FireGoal? goal,
    List<SnowballReading> snowball = const [],
  }) => JourneyIncome(
    trail: IncomeTrail(
      journeyInput(
        incomeMonths: [
          for (final (year, total) in [(2025, from), (2026, to)])
            for (var m = 1; m <= 12; m++)
              (month: '$year-${'$m'.padLeft(2, '0')}', total: total),
        ],
      ),
    ).read(IncomeStep.trail(goal, own)),
    snowball: snowball,
  );

  test('situação, valor e próximo degrau', () {
    final view = journeyIncomeView(
      income(100, 100, [
        incomeStep('a', 'Streaming', 50),
        incomeStep('b', 'Conta de luz', 250),
        incomeStep('c', 'Mercado', 1200),
      ]),
      dry,
    );
    expect(
      [for (final s in view.steps) (s.label, s.value, s.status, s.state)],
      [
        (
          'Streaming',
          'R\$\u00A050,00',
          'Coberto · jun 2025',
          CntIncomeStairState.covered,
        ),
        ('Conta de luz', 'R\$\u00A0250,00', '40%', CntIncomeStairState.next),
        ('Mercado', 'R\$\u00A01.200,00', '8%', CntIncomeStairState.distant),
      ],
    );
    expect((view.next?.label, view.next?.missing), ('Conta de luz', 60));
    expect(view.next?.fromGoal, isFalse);
  });

  test('já coberto, nas duas vozes; na meta, só o seco', () {
    final fallen = income(200, 100, [
      incomeStep('a', 'Conta de luz', 200),
    ], goal: const FireGoal(1500, 4, 1));
    // 10% da meta são 150: também já foi coberto.
    List<String> status(CntVoiceCopy voice) => [
      for (final s in journeyIncomeView(fallen, voice).steps.take(2)) s.status,
    ];
    expect(status(dry), ['Já coberto, hoje em 66%', 'Já coberto, hoje em 50%']);
    expect(status(playful), [
      'Já coberto, hoje em 66%',
      'Já pagou. Deu uma escorregada · 50%',
    ]);
    expect(journeyNextStep(fallen.trail)?.fromGoal, isTrue);
  });

  test('todos cobertos: sem próximo degrau', () {
    final view = journeyIncomeView(
      income(100, 100, [incomeStep('a', 'Streaming', 50)]),
      dry,
    );
    expect((view.next, view.lastCovered, view.climb), (null, 0, 0));
  });

  test('o anel só chega a 100% com o Magic Number atingido', () {
    SnowballReading item(double quantity) => SnowballReading(
      ticker: 'MXRF11',
      quantity: quantity,
      magicUnits: 1000,
      incomePct: 17.6,
    );
    final view = journeyIncomeView(
      income(1, 1, const [], snowball: [item(1507), item(1000), item(999.9)]),
      dry,
    );
    expect([for (final s in view.snowball) s.magicPct], [150, 100, 99]);
    expect(view.snowball.first.incomePct, 18);
  });

  test('título do marco, nas duas vozes; na meta, só o seco', () {
    List<String> titles(String id, String label) => [
      for (final voice in [dry, playful])
        JourneyMarkView.of(
          JourneyPin(
            id: 'income-step/$id',
            kind: JourneyKind.incomeStep,
            date: DateTime.utc(2026),
            label: label,
          ),
        ).title(voice),
    ];
    expect(titles('s1', 'Conta de luz'), [
      'Proventos cobrem Conta de luz',
      'Conta de luz agora é por conta da casa',
    ]);
    expect(titles('goal-25', '25% da meta').toSet(), {
      'Proventos cobrem 25% da meta',
    });
    expect(titles('goal-100', 'Independência').toSet(), {
      'Proventos cobrem a meta de independência',
    });
  });
}
