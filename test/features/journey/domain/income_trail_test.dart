import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_trail_reading.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/income_trail.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_engine.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/fire_goal.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/journey_fixture.dart';

IncomeStep step(String label, double value) =>
    IncomeStep(id: label, label: label, monthlyBrl: value);

/// [count] meses seguidos de [total] a partir de [year]-[month].
List<IncomeMonthTotal> months(int year, int month, int count, double total) => [
  for (var i = 0; i < count; i++)
    if (DateTime.utc(year, month + i) case final date)
      (month: '${date.year}-${'${date.month}'.padLeft(2, '0')}', total: total),
];

IncomeTrail trail(List<IncomeMonthTotal> income, {DateTime? now}) =>
    IncomeTrail(journeyInput(incomeMonths: income, now: now));

void main() {
  test('doze meses de história', () {
    expect(trail(months(2026, 1, 12, 500)).averageBrl, closeTo(500, 1e-9));
  });

  test('seis meses de história também dividem por 12', () {
    expect(trail(months(2026, 7, 6, 200)).averageBrl, closeTo(100, 1e-9));
  });

  test('mês corrente parcial entra; mês futuro e valor não finito não', () {
    final reading = trail([
      ...months(2025, 12, 12, 100), // dez/2025 já saiu da janela
      (month: '2026-12', total: 40),
      (month: '2027-01', total: 9999),
      (month: 'x', total: 9999),
      (month: '2026-11', total: double.nan),
    ]);
    expect(reading.averageBrl, closeTo((11 * 100 + 40) / 12, 1e-9));
  });

  test(
    'degrau igual à média está coberto, apesar da soma em ponto flutuante',
    () {
      final income = trail(months(2026, 1, 12, 0.1));
      final reading = income.read([step('Exato', .1)]);
      expect(reading.steps.single.status, IncomeStepStatus.covered);
      // Um centavo a mais já não está.
      expect(
        income.read([step('Acima', .11)]).steps.single.status,
        IncomeStepStatus.ongoing,
      );
    },
  );

  test('coberto, próximo e percentual', () {
    final reading = trail(months(2026, 1, 12, 300)).read([
      step('Conta de luz', 250),
      step('Mercado', 1200),
      step('Aluguel', 3000),
    ]);
    expect(
      [for (final s in reading.steps) (s.status, s.percent)],
      [
        (IncomeStepStatus.covered, 100),
        (IncomeStepStatus.ongoing, 25),
        (IncomeStepStatus.ongoing, 10),
      ],
    );
    expect(reading.lastCovered, 0);
    expect(reading.next?.step.label, 'Mercado');
    expect(reading.climb, closeTo(50 / 950, 1e-9));
    // 3.600 acumulados cobrem 250 por mês em outubro.
    expect(reading.steps.first.coveredAt, DateTime.utc(2026, 10, 31));
    expect(reading.steps[1].coveredAt, isNull);
  });

  test('não chega a 100% antes de cobrir', () {
    final reading = trail(months(2026, 1, 12, 249.99))
        .read([step('Conta de luz', 250)]);
    expect(reading.steps.single.percent, 99);
    expect(reading.steps.single.status, IncomeStepStatus.ongoing);
  });

  test('renda que caiu: já coberto, com o percentual de hoje', () {
    final reading = trail([
      ...months(2024, 4, 12, 250),
      ...months(2025, 4, 21, 150),
    ]).read([step('Conta de luz', 250), step('Mercado', 1200)]);
    final fallen = reading.steps.first;
    expect(fallen.status, IncomeStepStatus.lapsed);
    expect(fallen.percent, 60);
    expect(fallen.coveredAt, DateTime.utc(2025, 3, 31));
    expect(reading.next, fallen);
    expect(reading.lastCovered, -1);
    expect(reading.climb, closeTo(.6, 1e-9));
  });

  test('nenhum provento, nenhum degrau e todos cobertos', () {
    final none = trail(const []).read([step('Streaming', 55)]);
    expect((none.hasIncome, none.averageBrl, none.climb), (false, 0, 0));
    expect(none.steps.single.percent, 0);
    final bare = trail(months(2026, 1, 12, 10)).read(const []);
    expect((bare.hasIncome, bare.next, bare.lastCovered), (true, null, -1));
    final all = trail(months(2026, 1, 12, 100)).read([step('Streaming', 55)]);
    expect((all.next, all.climb, all.lastCovered), (null, 0, 0));
  });

  test('altura no logaritmo do valor', () {
    double at(double value) => IncomeTrail.height(value, least: 55, most: 8000);
    expect((at(55), at(8000)), (0, 1));
    expect(at(250), closeTo(math.log(250 / 55) / math.log(8000 / 55), 1e-12));
    expect(IncomeTrail.height(55, least: 55, most: 55), 1);
  });

  group('marco do degrau', () {
    List<JourneyPin> pins(
      List<IncomeMonthTotal> income,
      List<IncomeStep> steps, {
      bool complete = true,
    }) => [
      for (final pin in JourneyEngine.pins(
        JourneyInput(
          transactions: const [],
          balances: const [],
          incomeMonths: income,
          incomeEntries: const [],
          complete: complete,
          now: journeyNow,
          incomeSteps: steps,
        ),
      ))
        if (pin.kind == JourneyKind.incomeStep) pin,
    ];
    final fallen = [...months(2024, 1, 12, 250), ...months(2025, 1, 24, 10)];

    test('a primeira vez, no passado, e continua se a renda cair', () {
      final pin = pins(fallen, [step('luz', 250)]).single;
      expect(pin.id, 'income-step/luz');
      expect(pin.date, DateTime.utc(2024, 12, 31));
      expect(pin.label, 'luz');
      expect(pin.amountBrl, isNull);
    });

    test('no mês corrente, a data é hoje', () {
      expect(
        pins(months(2026, 1, 12, 250), [step('luz', 250)]).single.date,
        DateTime.utc(2026, 12, 28),
      );
    });

    test('degrau apagado, nunca coberto ou história parcial: sem marco', () {
      expect(pins(fallen, const []), isEmpty);
      expect(pins(fallen, [step('luz', 251)]), isEmpty);
      expect(pins(fallen, [step('luz', 250)], complete: false), isEmpty);
    });

    test('mudar o valor recalcula a data', () {
      expect(
        pins(fallen, [step('luz', 125)]).single.date,
        DateTime.utc(2024, 6, 30),
      );
    });

    test('os degraus da meta também viram marco', () {
      final ids = [
        for (final pin in pins(
          fallen,
          IncomeStep.ladder(const FireGoal(1000, 4, 1)),
        ))
          pin.id,
      ];
      expect(ids, ['income-step/goal-10', 'income-step/goal-25']);
    });
  });
}
