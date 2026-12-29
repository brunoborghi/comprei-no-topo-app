import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_income_trail.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_income_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_reading.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/fire_goal.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/journey_fixture.dart';
import '../../../support/journey_income_fixture.dart';

void main() {
  late FakeJourneySettings repo;
  final light = incomeStep('s1', 'Conta de luz', 250);
  final full = journeyInput(
    incomeMonths: [
      for (var m = 1; m <= 12; m++)
        (month: '2026-${'$m'.padLeft(2, '0')}', total: 300),
    ],
  );
  JourneyIncomeReading reading({
    JourneyInput? input,
    String owner = 'uid',
    bool unavailable = false,
    FireGoal? goal = const FireGoal(8000, 4, 1),
  }) => JourneyIncomeReading(
    ownerId: owner,
    authenticated: true,
    input: input,
    unavailable: unavailable,
    goal: goal,
    assets: [incomeAsset('MXRF11')],
  );
  JourneyIncomeCubit build() =>
      JourneyIncomeCubit(BuildIncomeTrail(const MagicNumberService()), repo);
  Matcher ready(
    List<String> labels, {
    bool own = true,
    bool retrying = false,
    bool stale = false,
  }) => isA<JourneyIncomeReady>()
      .having(
        (s) => [for (final r in s.income.trail.steps) r.step.label],
        'degraus',
        labels,
      )
      .having((s) => s.settings != null, 'degraus próprios lidos', own)
      .having((s) => s.retrying, 'retrying', retrying)
      .having((s) => s.stale, 'stale', stale);
  const goal = [
    '10% da meta',
    '25% da meta',
    '50% da meta',
    '75% da meta',
    'Independência',
  ];
  final all = ['Conta de luz', ...goal];

  setUp(() => repo = FakeJourneySettings([light]));

  blocTest<JourneyIncomeCubit, JourneyIncomeState>(
    'espera a carteira e os degraus próprios',
    build: build,
    act: (cubit) async {
      cubit.portfolioChanged(reading());
      await pumpEventQueue();
      cubit.portfolioChanged(reading(input: full));
    },
    expect: () => [const JourneyIncomeLoading(), ready(all)],
    verify: (_) => expect(repo.reads, 1),
  );

  blocTest<JourneyIncomeCubit, JourneyIncomeState>(
    'uma cotação nova não lê os degraus de novo',
    build: build,
    act: (cubit) async {
      cubit.portfolioChanged(reading(input: full));
      await pumpEventQueue();
      cubit
        ..portfolioChanged(reading(input: full))
        ..portfolioChanged(reading(input: full, unavailable: true));
    },
    expect: () => [
      const JourneyIncomeLoading(),
      ready(all),
      ready(all, stale: true),
    ],
    verify: (_) => expect(repo.reads, 1),
  );

  blocTest<JourneyIncomeCubit, JourneyIncomeState>(
    'falha da carteira e história parcial',
    build: build,
    act: (cubit) async {
      cubit.portfolioChanged(reading(unavailable: true));
      await pumpEventQueue();
      cubit.portfolioChanged(reading(input: journeyInput(complete: false)));
    },
    expect: () => [const JourneyIncomeFailure(), const JourneyIncomePartial()],
  );

  blocTest<JourneyIncomeCubit, JourneyIncomeState>(
    'sem ler os degraus próprios, a escada da meta continua, e dá para tentar',
    setUp: () => repo.failRead = const NetworkFailure(),
    build: build,
    act: (cubit) async {
      cubit.portfolioChanged(reading(input: full));
      await pumpEventQueue();
      repo.failRead = null;
      await cubit.retrySettings();
    },
    expect: () => [
      const JourneyIncomeLoading(),
      ready(goal, own: false),
      ready(goal, own: false, retrying: true),
      ready(all),
    ],
  );

  blocTest<JourneyIncomeCubit, JourneyIncomeState>(
    'sem meta e sem degraus próprios, a trilha fica vazia',
    setUp: () => repo = FakeJourneySettings(),
    build: build,
    act: (cubit) => cubit.portfolioChanged(reading(input: full, goal: null)),
    expect: () => [const JourneyIncomeLoading(), ready(const [])],
  );

  blocTest<JourneyIncomeCubit, JourneyIncomeState>(
    'a gravação só muda a trilha depois de confirmada',
    build: build,
    act: (cubit) async {
      cubit.portfolioChanged(reading(input: full));
      await pumpEventQueue();
      final edited = [light, incomeStep('s2', 'Internet', 100)];
      repo.failSave = const NetworkFailure();
      expect(
        await cubit.saveSteps(edited, base: repo.saved),
        isA<NetworkFailure>(),
      );
      repo.failSave = null;
      expect(await cubit.saveSteps(edited, base: repo.saved), isNull);
    },
    expect: () => [
      const JourneyIncomeLoading(),
      ready(all),
      ready(['Internet', ...all]),
    ],
  );

  blocTest<JourneyIncomeCubit, JourneyIncomeState>(
    'o que outra tela gravou aparece; o de outra conta, não',
    build: build,
    act: (cubit) async {
      cubit.portfolioChanged(reading(input: full));
      await pumpEventQueue();
      repo
        ..announce(
          const JourneySettings(ownerId: 'outra', incomeSteps: <IncomeStep>[]),
        )
        ..announce(const JourneySettings(ownerId: 'uid'));
      await pumpEventQueue();
    },
    expect: () => [const JourneyIncomeLoading(), ready(all), ready(goal)],
  );

  blocTest<JourneyIncomeCubit, JourneyIncomeState>(
    'troca de conta durante a gravação: a conta B não muda',
    build: build,
    act: (cubit) async {
      cubit.portfolioChanged(reading(input: full));
      await pumpEventQueue();
      final base = repo.saved, hold = repo.hold = Completer<void>();
      final saving = cubit.saveSteps(const [], base: base);
      repo
        ..hold = null
        ..saved = const JourneySettings(ownerId: 'b');
      cubit.portfolioChanged(reading(input: full, owner: 'b'));
      await pumpEventQueue();
      hold.complete();
      await saving;
      await pumpEventQueue();
    },
    expect: () => [
      const JourneyIncomeLoading(),
      ready(all),
      const JourneyIncomeLoading(),
      ready(goal),
    ],
    verify: (cubit) =>
        expect((cubit.state as JourneyIncomeReady).settings?.ownerId, 'b'),
  );

  test('a leitura da carteira leva meta, ativos e total por ativo', () {
    final view = journeyPortfolio(journeySnapshot());
    final read = JourneyIncomeReading.of(view, now: journeyNow);
    expect(
      (read.ownerId, read.goal, read.input?.complete),
      ('uid', null, true),
    );
    // Com história e sem proventos na resposta, a renda não é zero.
    final missing = JourneyIncomeReading.of(
      journeyPortfolio(
        PortfolioSnapshot(revision: 7, transactions: [journeyTx('2026-01-05')]),
      ),
      now: journeyNow,
    );
    expect((missing.input, missing.unavailable), (null, true));
  });
}
