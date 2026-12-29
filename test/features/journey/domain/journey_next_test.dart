import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_trail_reading.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_next.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_habits.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/prepare_month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_next_source.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/journey_fixture.dart';

void main() {
  final build = BuildHabits(PrepareMonthClosing(const MagicNumberService()));

  /// Aportes de setembro a novembro, e dezembro ainda sem.
  JourneyHabits habits({
    int day = 28,
    List<String> closed = const [],
    bool known = true,
    int streak = 3,
  }) => build(
    journeyInput(
      transactions: [journeyTx('2026-07-01')],
      balances: journeyBalances(
        '2026-07',
        [1, 1, 1, 1, 1, 1],
        contributions: {
          for (final (i, month) in [
            '2026-11',
            '2026-10',
            '2026-09',
            '2026-08',
            '2026-07',
          ].indexed)
            month: i < streak ? 1 : 0,
          '2026-12': 0,
        },
      ),
      now: DateTime.utc(2026, 12, day),
    ).withClosings([
      for (final month in closed)
        MonthClosing(month: month, closedAt: journeyNow),
    ]),
    const ClosingPortfolio(),
    closingsKnown: known,
  );

  IncomeTrailReading trail(int percent, {bool custom = true}) =>
      IncomeTrailReading(
        averageBrl: 85,
        hasIncome: true,
        lastCovered: -1,
        climb: percent / 100,
        steps: [
          IncomeStepReading(
            step: IncomeStep(
              id: custom ? 's1' : 'goal-10',
              label: custom ? 'Conta de luz' : '10% da meta',
              monthlyBrl: 100,
              custom: custom,
            ),
            status: IncomeStepStatus.ongoing,
            percent: percent,
            coveredAt: null,
            height: 1,
          ),
        ],
      );

  const near = [(ticker: 'WEGE3', changePct: -3.0)];
  const closing = NextClosing('2026-11');
  const step = NextIncomeStep(
    label: 'Conta de luz',
    missingPct: 15,
    fromGoal: false,
  );
  const top = NextTop(ticker: 'WEGE3', distancePct: 3);
  final done = habits(closed: ['2026-11']);

  test('quatro possíveis: só os dois de maior prioridade, na ordem', () {
    expect(
      journeyNext(
        habits: habits(),
        contributedThisMonth: false,
        trail: trail(85),
        crossings: near,
      ),
      [closing, step],
    );
    expect(
      journeyNext(
        habits: done,
        contributedThisMonth: false,
        trail: trail(85),
        crossings: near,
      ),
      [step, const NextContribution()],
    );
    expect(
      journeyNext(habits: done, contributedThisMonth: false, crossings: near),
      [const NextContribution(), top],
    );
  });

  test('sem as origens, nenhum passo', () {
    expect(journeyNext(), isEmpty);
    expect(journeyNext(trail: trail(85)), [step]);
    expect(journeyNext(crossings: near), [top]);
    expect(journeyNext(habits: habits()), [closing]);
  });

  test('fechamento: só o mês que acabou por último, e só se for sabido', () {
    // Outubro ainda pode ser fechado na aba, mas não é o próximo passo.
    expect(done.closings!.previous, isNotNull);
    expect(journeyNext(habits: done), isEmpty);
    expect(journeyNext(habits: habits(known: false)), isEmpty);
  });

  test('degrau: a partir de 80%', () {
    expect(journeyNext(trail: trail(79)), isEmpty);
    expect(journeyNext(trail: trail(80)), hasLength(1));
    expect(journeyNext(trail: trail(99, custom: false)), [
      const NextIncomeStep(label: '10% da meta', missingPct: 1, fromGoal: true),
    ]);
    expect(
      journeyNext(
        trail: const IncomeTrailReading(
          averageBrl: 0,
          hasIncome: false,
          steps: [],
          lastCovered: -1,
          climb: 0,
        ),
      ),
      isEmpty,
    );
  });

  test('aporte: depois do dia 20, sem aporte e com três meses de pé', () {
    List<JourneyNext> at(
      int day, {
      bool? contributed = false,
      int streak = 3,
    }) => journeyNext(
      habits: habits(day: day, closed: ['2026-11'], streak: streak),
      contributedThisMonth: contributed,
    );
    expect(at(20), isEmpty);
    expect(at(21), [const NextContribution()]);
    expect(at(21, contributed: true), isEmpty);
    // Sem informação não é "sem aporte".
    expect(at(21, contributed: null), isEmpty);
    expect(at(21, streak: 2), isEmpty);
  });

  test('topo: a 5% ou menos, a compra mais perto', () {
    List<JourneyNext> of(List<OpenCrossing> crossings) =>
        journeyNext(crossings: crossings);
    expect(of([(ticker: 'A', changePct: -5.01)]), isEmpty);
    expect(of([(ticker: 'A', changePct: double.nan)]), isEmpty);
    expect(of([(ticker: 'A', changePct: -5)]), hasLength(1));
    expect(
      of([
        (ticker: 'C', changePct: -4),
        (ticker: 'B', changePct: -2),
        (ticker: 'A', changePct: -2),
      ]),
      [const NextTop(ticker: 'A', distancePct: 2)],
    );
  });

  test('o aporte do mês distingue zero de sem informação', () {
    ReturnReport report(String month, double? flow) => ReturnReport(
      revision: '7',
      through: '2026-12-28',
      legacy: false,
      management: const ManagementReport.empty(),
      portfolio: ReturnSeries(
        scope: 'portfolio',
        points: [
          ReturnPoint(
            input: ReturnInput(
              month: month,
              balance: 1,
              capital: 1,
              flow: flow,
            ),
          ),
        ],
      ),
    );
    bool? read(ReturnReport? report) => contributedInMonth(report, journeyNow);
    expect(read(report('2026-12', 1500)), isTrue);
    expect(read(report('2026-12', 0)), isFalse);
    expect(read(report('2026-12', -10)), isFalse);
    expect(read(report('2026-12', null)), isNull);
    expect(read(report('2026-11', 1500)), isNull);
    expect(read(null), isNull);
  });

  test('os textos nas duas vozes', () {
    const all = [closing, step, NextContribution(), top];
    String read(JourneyNext next, bool playful) =>
        journeyNextText(next, CntVoiceCopy(playful: playful));
    expect(
      [for (final next in all) read(next, false)],
      [
        'Fechar novembro',
        'Faltam 15% para Conta de luz',
        'Este mês ainda sem aporte',
        'WEGE3 a 3,0% de superar o topo',
      ],
    );
    expect(
      [for (final next in all) read(next, true)],
      [
        'Novembro acabou. Dois minutos e fecha',
        '15% para se livrar de Conta de luz',
        'O mês está acabando. Só avisando',
        'WEGE3 quase lá. Sem pressão',
      ],
    );
    expect(
      read(const NextTop(ticker: 'WEGE3', distancePct: .01), false),
      'WEGE3 a 0,1% de superar o topo',
    );
  });
}
