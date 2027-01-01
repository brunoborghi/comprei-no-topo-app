import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/findings_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/widgetbook/fake_insights_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/findings_fixture.dart';

class _Market extends Mock implements MarketIntelligenceRepository {}

typedef _Answer = Result<Reading<FiiInsight>>;

const _down = NetworkFailure(code: 'offline', message: 'Sem conexão.');
const _weight = 'asset_weight:AAAA11:2027T1';

void main() {
  late FakeInsightsRepository account;
  late List<({String ticker, MarketRead read, Completer<_Answer> answer})>
  asked;
  late FindingsCubit cubit;

  setUp(() {
    account = FakeInsightsRepository();
    asked = [];
    final market = _Market();
    when(() => market.getFiiInsight(any(), read: any(named: 'read')))
        .thenAnswer((call) {
          final answer = Completer<_Answer>();
          asked.add((
            ticker: call.positionalArguments.single as String,
            read: call.namedArguments[#read] as MarketRead,
            answer: answer,
          ));
          return answer.future;
        });
    cubit = FindingsCubit()
      ..attach((
        seen: LoadSeenFindings(account),
        markSeen: MarkFindingsSeen(account),
        theses: LoadTheses(account),
        fund: LoadFiiInsight(market),
        now: () => findingsNow,
      ));
    addTearDown(cubit.close);
  });

  Future<void> show(PortfolioState portfolio) async {
    cubit.show(portfolio);
    await pumpEventQueue();
  }

  Future<void> open([bool value = true]) async {
    cubit.setOpen(value);
    await pumpEventQueue();
  }

  /// Vacância de [before] em março e [after] em setembro de 2026.
  Future<void> answer(int i, {double before = 5, double after = 5}) async {
    asked[i].answer.complete(
      Success(
        ReadingReady(
          FiiInsight(
            ticker: asked[i].ticker,
            source: 'brapi',
            fetchedAt: findingsNow,
            vacancyHistory: [
              FiiVacancyPoint(DateTime.utc(2026, 3, 31), before),
              FiiVacancyPoint(DateTime.utc(2026, 9, 30), after),
            ],
          ),
        ),
      ),
    );
    await pumpEventQueue();
  }

  Future<void> fail(int i) async {
    asked[i].answer.complete(const Err(_down));
    await pumpEventQueue();
  }

  FindingsReady ready() => cubit.state as FindingsReady;
  List<String> shown() => [
    for (final finding in ready().view.findings) finding.insight.id,
  ];
  List<String> fresh() => [
    for (final finding in ready().view.findings)
      if (finding.isNew) finding.insight.id,
  ];
  int calls(String name) => account.calls.where((call) => call == name).length;

  group('carteira', () {
    test('sem ela, carrega; parcial e com falha têm o estado delas', () async {
      expect(cubit.state, const FindingsLoading());
      await show(const PortfolioState(ownerId: 'uid', isAuthenticated: true));
      expect(cubit.state, const FindingsLoading());
      await show(
        const PortfolioState(
          ownerId: 'uid',
          isAuthenticated: true,
          status: PortfolioLoadStatus.failure,
          readFailed: true,
        ),
      );
      expect(cubit.state, const FindingsFailure());
      await show(findingsPortfolio({'AAAA11': 100}, revision: null));
      expect(cubit.state, const FindingsPartial());
      await show(findingsPortfolio({'AAAA11': 100}));
      expect(shown(), contains(_weight));
    });

    test('a lista é a mesma enquanto nada muda', () async {
      final portfolio = findingsPortfolio({'AAAA11': 100});
      await show(portfolio);
      final before = ready().findings;
      await show(portfolio);
      expect(ready().findings, same(before));
    });
  });

  group('vistos', () {
    test('o que a conta ainda não viu é novo, e marca em um pedido', () async {
      await show(findingsPortfolio({'AAAA11': 60, 'BBBB11': 40}));
      expect(cubit.state.hasNew, isTrue);
      await open();
      expect(fresh(), hasLength(2));
      cubit.markShown();
      // O ponto apaga sem esperar a resposta; o selo fica até sair da aba.
      expect(cubit.state.hasNew, isFalse);
      expect(fresh(), hasLength(2));
      cubit.markShown();
      await pumpEventQueue();
      expect(calls('markFindingsSeen'), 1);
      expect(account.seen, hasLength(2));
      await open(false);
      await open();
      expect(fresh(), isEmpty);
      expect(calls('loadSeenFindings'), 1);
    });

    test('outro aparelho já viu', () async {
      account.seen.add(_weight);
      await show(findingsPortfolio({'AAAA11': 100}));
      await open();
      expect(shown(), [_weight]);
      expect(fresh(), isEmpty);
      expect(cubit.state.hasNew, isFalse);
    });

    test('a leitura falha: sem selo, sem ponto e sem erro', () async {
      account.failure = _down;
      await show(findingsPortfolio({'AAAA11': 100}));
      account.failure = null;
      await open();
      expect(shown(), [_weight]);
      expect(fresh(), isEmpty);
      expect(cubit.state.hasNew, isFalse);
      // Foi exibido: outro aparelho não o dá como novo.
      expect(account.seen, {_weight});
      await open(false);
      await open();
      expect(calls('loadSeenFindings'), 1);
      expect(calls('markFindingsSeen'), 1);
    });

    test('a marcação falha: o ponto continua apagado', () async {
      await show(findingsPortfolio({'AAAA11': 100}));
      await open();
      account.failure = _down;
      cubit.markShown();
      await pumpEventQueue();
      expect(cubit.state, isA<FindingsReady>());
      expect(cubit.state.hasNew, isFalse);
    });

    test('a troca de conta recomeça, e a resposta antiga é ignorada', () async {
      final hold = Completer<void>();
      account
        ..seen.add(_weight)
        ..hold = hold.future;
      await show(findingsPortfolio({'AAAA11': 100}));
      account
        ..hold = null
        ..seen.clear();
      await show(findingsPortfolio({'AAAA11': 100}, ownerId: 'outra'));
      expect(cubit.state.hasNew, isTrue);
      account.seen.add(_weight);
      hold.complete();
      await pumpEventQueue();
      expect(cubit.state.hasNew, isTrue);
      await show(const PortfolioState());
      expect(cubit.state, const FindingsLoading());
    });
  });

  group('teses', () {
    Thesis thesis(ThesisStatus status) => Thesis(
      ticker: 'AAAA11',
      text: 'Paga bem.',
      version: 1,
      updatedAt: findingsNow,
      check: ThesisCheck(status: status, checkedAt: findingsNow),
    );

    test('a leitura falha e os outros achados seguem', () async {
      account.failure = _down;
      await show(findingsPortfolio({'AAAA11': 100}));
      expect(shown(), [_weight]);
      expect(ready().thesesPending, isFalse);
    });

    test('até a primeira resposta, falta saber das teses', () async {
      final gate = Completer<void>();
      account
        ..hold = gate.future
        ..theses['AAAA11'] = thesis(ThesisStatus.broken);
      await show(findingsPortfolio({'AAAA11': 100}));
      expect(shown(), [_weight]);
      expect(ready().thesesPending, isTrue);
      gate.complete();
      await pumpEventQueue();
      expect(ready().thesesPending, isFalse);
      expect(shown(), hasLength(2));
    });

    test('uma tese conferida depois entra na visita seguinte', () async {
      await show(findingsPortfolio({'AAAA11': 100}));
      expect(shown(), [_weight]);
      account.theses['AAAA11'] = thesis(ThesisStatus.broken);
      await open();
      expect(shown(), [_weight, 'thesis_changed:AAAA11:2027-01-15']);
    });
  });

  group('vacância', () {
    final five = {
      'AAAA11': 30.0,
      'BBBB11': 24.0,
      'CCCC11': 20.0,
      'DDDD11': 16.0,
      'EEEE11': 10.0,
    };

    test('só com a aba aberta, três por vez, do maior ao menor', () async {
      await show(findingsPortfolio(five));
      expect(asked, isEmpty);
      await open();
      expect(
        [for (final item in asked) item.ticker],
        ['AAAA11', 'BBBB11', 'CCCC11'],
      );
      await answer(1);
      expect(asked, hasLength(4));
      expect(asked.last.ticker, 'DDDD11');
    });

    test('entra no fim, sem mover os que já estão na tela', () async {
      await show(findingsPortfolio({'AAAA11': 82, 'BBBB11': 18}));
      await open();
      final before = shown();
      expect(before, isNotEmpty);
      await answer(0, before: 6, after: 9);
      await answer(1, before: 3, after: 9);
      expect(shown(), [
        ...before,
        'vacancy_up:AAAA11:2026-09',
        'vacancy_up:BBBB11:2026-09',
      ]);
      final found = ready().findings.firstWhere(
        (item) =>
            item.kind == InsightKind.vacancyUp && item.subject == 'AAAA11',
      );
      expect(found.metrics[InsightMetric.gapPp], 3);
      // Fora da aba, a ordem é a de prioridade: o de atenção passa à frente.
      await open(false);
      expect(
        shown().indexOf('vacancy_up:BBBB11:2026-09'),
        lessThan(shown().indexOf('vacancy_up:AAAA11:2026-09')),
      );
    });

    test(
      'um fundo falha: os outros valem, e a nova tentativa é dele',
      () async {
        await show(findingsPortfolio(five));
        await open();
        await fail(0);
        // Ainda pode chegar outro: o rodapé espera o fim.
        expect(ready().view.skippedFunds, 0);
        for (var i = 1; i < 5; i++) {
          await answer(i, before: 1, after: 4);
        }
        expect(ready().view.skippedFunds, 1);
        expect(
          ready().findings.where((item) => item.kind == InsightKind.vacancyUp),
          hasLength(4),
        );
        cubit
          ..retryFunds()
          ..retryFunds();
        await pumpEventQueue();
        expect(asked, hasLength(6));
        expect(asked.last.ticker, 'AAAA11');
        expect(ready().view.retryingFunds, isTrue);
        expect(ready().view.skippedFunds, 1);
        await answer(5);
        expect(ready().view.skippedFunds, 0);
        expect(ready().view.retryingFunds, isFalse);
      },
    );

    test('sem imóveis não é falha', () async {
      await show(findingsPortfolio({'AAAA11': 100}));
      await open();
      asked.single.answer.complete(
        const Success(ReadingMissing(ReadingGap.notApplicable)),
      );
      await pumpEventQueue();
      expect(ready().view.skippedFunds, 0);
    });

    test('a segunda visita não pede nada; outra revisão pede', () async {
      await show(findingsPortfolio({'AAAA11': 60, 'BBBB11': 40}));
      await open();
      await answer(0, before: 1, after: 4);
      await fail(1);
      await open(false);
      await open();
      expect(asked, hasLength(2));
      await show(findingsPortfolio({'AAAA11': 60, 'BBBB11': 40}, revision: 8));
      expect(asked, hasLength(4));
      // Enquanto relê, vale o que já se sabia.
      expect(shown(), contains('vacancy_up:AAAA11:2026-09'));
    });

    test('sair no meio cancela, e a volta pede só o que faltou', () async {
      await show(findingsPortfolio(five));
      await open();
      await answer(0);
      await open(false);
      expect(asked.every((item) => item.read.cancelled), isTrue);
      await answer(1, before: 1, after: 9);
      expect(shown(), isNot(contains('vacancy_up:BBBB11:2026-09')));
      expect(asked, hasLength(4));
      await open();
      expect(
        [for (final item in asked.skip(4)) item.ticker],
        ['BBBB11', 'CCCC11', 'DDDD11'],
      );
    });

    test('a troca de conta cancela', () async {
      await show(findingsPortfolio({'AAAA11': 100}));
      await open();
      await show(findingsPortfolio({'BBBB11': 100}, ownerId: 'outra'));
      expect(asked.first.read.cancelled, isTrue);
      await answer(0, before: 1, after: 9);
      expect(asked.last.ticker, 'BBBB11');
      expect(shown(), isNot(contains('vacancy_up:AAAA11:2026-09')));
    });

    test('no máximo quarenta fundos', () async {
      await show(
        findingsPortfolio({
          for (var i = 10; i < 60; i++)
            'AA$i'
                    '11':
                100.0 - i,
        }),
      );
      await open();
      for (var i = 0; i < asked.length; i++) {
        await answer(i);
      }
      expect(asked, hasLength(FindingsCubit.maxFunds));
    });
  });
}
