import 'dart:async';

import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_memory.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_habits.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/prepare_month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_closing_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_habits_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_recall_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_habits_reading.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/journey_fixture.dart';
import '../../../support/journey_income_fixture.dart';

void main() {
  late FakeJourneySettings repo;
  late SharedDevicePreferences preferences;
  late JourneyHabitsCubit cubit;

  JourneyHabitsCubit build() => JourneyHabitsCubit(
    BuildHabits(PrepareMonthClosing(const MagicNumberService())),
    repo,
    preferences,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    repo = FakeJourneySettings();
    cubit = build();
    addTearDown(() => cubit.close());
  });

  JourneyHabitsReading reading({String owner = 'uid', int without = 0}) =>
      JourneyHabitsReading(
        ownerId: owner,
        authenticated: true,
        input: journeyInput(
          transactions: [journeyTx('2026-01-10')],
          balances: journeyBalances(
            '2026-01',
            List.filled(12, 1000),
            contributions: {
              for (var m = 1; m <= 12; m++)
                '2026-${'$m'.padLeft(2, '0')}': m <= 12 - without ? 500 : 0,
            },
          ),
        ),
      );
  JourneyHabitsReady ready() => cubit.state as JourneyHabitsReady;

  test('fecha o mês só depois da confirmação', () async {
    cubit.portfolioChanged(reading());
    expect(cubit.state, const JourneyHabitsLoading());
    await pumpEventQueue();
    final before = ready(), draft = before.habits.closings!.latest!;
    repo.hold = Completer<void>();
    final closing = cubit.closeMonth(
      draft,
      ClosingTax.none,
      base: before.settings!,
    );
    await pumpEventQueue();
    expect(cubit.state, before);
    repo.hold!.complete();
    expect(await closing, isNull);
    expect(ready().habits.closings!.closed, isTrue);
    expect(cubit.state.closings.single.month, '2026-11');
    expect(cubit.state.closings.single.record.tax, ClosingTax.none);
  });

  test('a falha mantém o mês aberto', () async {
    cubit.portfolioChanged(reading());
    await pumpEventQueue();
    final before = ready();
    repo.failSave = const NetworkFailure();
    final failure = await cubit.closeMonth(
      before.habits.closings!.latest!,
      null,
      base: before.settings!,
    );
    expect(failure, isA<NetworkFailure>());
    expect(cubit.state, before);
  });

  test('fechado em outro aparelho: recarrega antes de responder', () async {
    cubit.portfolioChanged(reading());
    await pumpEventQueue();
    final before = ready();
    repo.saved = JourneySettings(
      ownerId: 'uid',
      closings: [MonthClosing(month: '2026-11', closedAt: journeyNow)],
    );
    final failure = await cubit.closeMonth(
      before.habits.closings!.latest!,
      ClosingTax.paid,
      base: before.settings!,
    );
    expect(failure, isA<ConflictFailure>());
    expect(ready().habits.closings!.closed, isTrue);
    expect(cubit.state.closings.single.record.tax, isNull);
  });

  test('sem os fechamentos, a constância continua, e dá para tentar', () async {
    repo.failRead = const NetworkFailure();
    cubit.portfolioChanged(reading());
    await pumpEventQueue();
    expect(ready().habits.contributions.length, 12);
    expect(ready().habits.closings, isNull);
    repo.failRead = null;
    await cubit.retrySettings();
    expect(ready().habits.closings, isNotNull);
  });

  test('conta A, troca, conta B: a resposta de A é descartada', () async {
    repo.hold = Completer<void>();
    cubit.portfolioChanged(reading());
    await pumpEventQueue();
    repo.saved = JourneySettings(
      ownerId: 'b',
      closings: [MonthClosing(month: '2026-10', closedAt: journeyNow)],
    );
    cubit.portfolioChanged(reading(owner: 'b'));
    repo.hold!.complete();
    await pumpEventQueue();
    expect(ready().settings!.ownerId, 'b');
    expect(cubit.state.closings.single.month, '2026-10');
  });

  test('o fim da sequência é contado uma vez', () async {
    cubit.portfolioChanged(reading(without: 3));
    await pumpEventQueue();
    expect(ready().announceEnd, isTrue);
    cubit.endShown();
    // Continua até a pessoa sair.
    cubit.portfolioChanged(reading(without: 3));
    expect(ready().announceEnd, isTrue);
    expect(preferences.journeySeen('uid'), {'streak-ended/2026-01'});
    await cubit.close();
    cubit = build()..portfolioChanged(reading(without: 3));
    await pumpEventQueue();
    expect(ready().announceEnd, isFalse);
    expect(ready().habits.contributions.longest, 9);
  });

  test('metas: as sugeridas não são da pessoa', () {
    bool hasTargets(PortfolioSnapshot snapshot) => JourneyHabitsReading.of(
      journeyPortfolio(snapshot),
      now: journeyNow,
    ).portfolio.hasTargets;
    expect(hasTargets(const PortfolioSnapshot()), isFalse);
    expect(hasTargets(const PortfolioSnapshot(targetRevision: 1)), isTrue);
    expect(
      hasTargets(const PortfolioSnapshot(classTargets: {AssetClass.fiis: 100})),
      isTrue,
    );
  });

  group('roteiro', () {
    late Completer<ClosingTax?> answer;
    late int reads, cancels, disposals;
    final saved = <ClosingTax?>[];
    Failure? failure;
    late JourneyClosingCubit flow;

    setUp(() {
      answer = Completer();
      reads = cancels = disposals = 0;
      saved.clear();
      failure = null;
      flow = JourneyClosingCubit(
        tax: (
          read: () {
            reads++;
            return answer.future;
          },
          cancel: () => cancels++,
          dispose: () => disposals++,
        ),
        save: (tax) async {
          saved.add(tax);
          return failure;
        },
      );
    });

    test('lê ao chegar ao passo e guarda a resposta', () async {
      expect(reads, 0);
      final entering = flow.enterTax();
      expect(flow.state.readingTax, isTrue);
      answer.complete(ClosingTax.below);
      await entering;
      expect(flow.state.tax, ClosingTax.below);
      await flow.enterTax();
      expect(reads, 1);
      await flow.save();
      expect(saved, [ClosingTax.below]);
      expect(flow.state.closed, isTrue);
      await flow.close();
      expect(disposals, 1);
    });

    test('sair do passo cancela, e a resposta tardia não vale', () async {
      final entering = flow.enterTax();
      flow.leaveTax();
      expect((cancels, flow.state.readingTax), (1, false));
      answer.complete(ClosingTax.paid);
      await entering;
      expect(flow.state.tax, isNull);
      failure = const NetworkFailure();
      await flow.save();
      expect(saved, [null]);
      expect(flow.state.closed, isFalse);
      expect(flow.state.failure, isA<NetworkFailure>());
      await flow.close();
    });
  });

  group('aviso na Visão geral', () {
    late JourneyRecallCubit recall;
    setUp(() {
      recall = JourneyRecallCubit(preferences, repo);
      addTearDown(recall.close);
    });
    void show(int day) => recall.show(
      ownerId: 'uid',
      authenticated: true,
      input: journeyInput(
        transactions: [journeyTx('2026-02-10')],
        now: DateTime.utc(2026, 12, day),
      ),
      assets: const [],
    );

    test('lê uma vez nos dez primeiros dias, e o mês fechado sai', () async {
      show(3);
      expect(recall.state, const JourneyRecallNone());
      show(3);
      await pumpEventQueue();
      expect(repo.reads, 1);
      expect(
        (recall.state as JourneyRecallShown).memory,
        const ClosingMemory('2026-11'),
      );
      repo.announce(
        JourneySettings(
          ownerId: 'uid',
          closings: [MonthClosing(month: '2026-11', closedAt: journeyNow)],
        ),
      );
      await pumpEventQueue();
      expect(recall.state, const JourneyRecallNone());
    });

    test('fora da janela ou dispensado, não lê a conta', () async {
      show(11);
      await preferences.markJourneySeen('uid', 'closing-available/2026-11');
      show(3);
      await pumpEventQueue();
      expect(repo.reads, 0);
    });

    test('sem a leitura, não há aviso', () async {
      repo.failRead = const NetworkFailure();
      show(3);
      await pumpEventQueue();
      expect(recall.state, const JourneyRecallNone());
    });
  });
}
