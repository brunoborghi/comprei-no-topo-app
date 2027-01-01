import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/ai_budget.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/portfolio_questions.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/question_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/questions_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/portfolio_exposure_repository.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/usecases/load_portfolio_exposure.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/widgetbook/fake_insights_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/journey_fixture.dart' show journeyPortfolio;
import '../../support/questions_fixture.dart';

class _Portfolio extends Cubit<PortfolioState> {
  _Portfolio(super.initialState);
  void show(PortfolioState state) => emit(state);
}

class _Exposure implements PortfolioExposureRepository {
  final pending = <Completer<Result<Reading<PortfolioExposure>>>>[];
  CancellationSignal? read;

  @override
  Future<Result<Reading<PortfolioExposure>>> getExposure(
    String ownerId, {
    CancellationSignal? read,
  }) {
    this.read = read;
    pending.add(Completer());
    return pending.last.future;
  }
}

Result<Reading<PortfolioExposure>> _sector(String name) => Success(
  ReadingReady(
    PortfolioExposure(
      asOf: DateTime(2026, 12, 28),
      source: 'teste',
      sectors: [ExposureSlice(name, 30)],
    ),
  ),
);

void main() {
  late _Portfolio portfolio;
  late QuestionCubit cubit;
  late _Exposure exposure;
  late List<Completer<BenchmarkHistory>> benchmarks;

  Future<void> settle() => Future<void>.delayed(Duration.zero);
  QuestionReady ready() => cubit.state as QuestionReady;
  T answer<T extends QuestionAnswer>() =>
      [for (final item in ready().solved) item.answer].whereType<T>().single;
  void start() => cubit.start(
    PortfolioFeed(portfolio),
    now: () => questionsNow,
    loadBenchmarks: (_) {
      benchmarks.add(Completer());
      return benchmarks.last.future;
    },
    loadExposure: LoadPortfolioExposure(exposure),
  );

  setUp(() {
    portfolio = _Portfolio(journeyPortfolio(questionSnapshot()));
    cubit = QuestionCubit();
    exposure = _Exposure();
    benchmarks = [];
  });
  tearDown(() async {
    await cubit.close();
    await portfolio.close();
  });

  test('responde na hora, e o que vem da rede entra depois', () async {
    start();
    expect(ready().solved, hasLength(QuestionId.values.length));
    expect(answer<VersusIndexes>().months.last.ibovPct, isNull);
    expect(answer<Concentration>().sector, isNull);
    benchmarks.single.complete(questionBovespa());
    exposure.pending.single.complete(_sector('Bancos'));
    await settle();
    expect(answer<VersusIndexes>().months.last.ibovPct, isNotNull);
    expect(answer<Concentration>().sector?.name, 'Bancos');
  });

  test('falha dos índices e do setor não vira erro', () async {
    start();
    final before = cubit.state;
    benchmarks.single.completeError(Exception('sem rede'));
    exposure.pending.single.complete(
      const Err(ServerFailure(code: 'x', message: 'x')),
    );
    await settle();
    expect(cubit.state, before);
  });

  test('a mesma revisão não repete as leituras; outra relê o setor', () async {
    start();
    benchmarks.single.complete(questionBovespa());
    exposure.pending.single.complete(_sector('Bancos'));
    await settle();
    portfolio.show(
      portfolio.state.copyWith(snapshot: questionSnapshot(withIncome: false)),
    );
    await settle();
    expect(exposure.pending, hasLength(1));
    portfolio.show(journeyPortfolio(questionSnapshot(revision: 8)));
    await settle();
    expect(benchmarks, hasLength(1));
    expect(exposure.pending, hasLength(2));
    exposure.pending.last.complete(
      const Success(ReadingMissing(ReadingGap.notAvailable)),
    );
    await settle();
    expect(answer<Concentration>().sector, isNull);
  });

  test('o setor de uma revisão anterior é descartado', () async {
    start();
    portfolio.show(journeyPortfolio(questionSnapshot(revision: 8)));
    await settle();
    exposure.pending.first.complete(_sector('Velho'));
    await settle();
    expect(answer<Concentration>().sector, isNull);
  });

  test('fechar cancela a leitura e ignora o que chega', () async {
    start();
    await cubit.close();
    expect(exposure.read!.cancelled, isTrue);
    benchmarks.single.complete(questionBovespa());
    exposure.pending.single.complete(_sector('Bancos'));
    await settle();
  });

  group('leitura da carteira', () {
    test('ainda não chegou, falhou ou veio parcial', () async {
      portfolio.show(const PortfolioState(ownerId: 'uid'));
      start();
      expect(cubit.state, isA<QuestionLoading>());
      portfolio.show(
        const PortfolioState(
          ownerId: 'uid',
          isAuthenticated: true,
          status: PortfolioLoadStatus.failure,
          readFailed: true,
        ),
      );
      await settle();
      expect(cubit.state, isA<QuestionFailure>());
      portfolio.show(journeyPortfolio(questionSnapshot(revision: null)));
      await settle();
      expect(cubit.state, isA<QuestionPartial>());
      // Sem a história inteira, nada é lido da rede.
      expect(exposure.pending, isEmpty);
    });

    test('a releitura que falha mantém as respostas e avisa', () async {
      start();
      final solved = ready().solved;
      portfolio.show(portfolio.state.copyWith(readFailed: true));
      await settle();
      expect(ready().stale, isTrue);
      expect(ready().solved, solved);
      portfolio.show(portfolio.state.copyWith(readFailed: false));
      await settle();
      expect(ready().stale, isFalse);
    });

    test('carteira vazia não tem o que perguntar', () {
      portfolio.show(journeyPortfolio(const PortfolioSnapshot(revision: 1)));
      start();
      expect(ready().nothingToAsk, isTrue);
      expect(exposure.pending, isEmpty);
    });
  });

  group('Explicar', () {
    const id = QuestionId.concentration;
    late FakeInsightsRepository api;
    late int reloads;
    late void Function() onReload;

    setUp(() {
      api = FakeInsightsRepository(
        budget: const AiBudget(used: 2, limit: 12),
        explanation: 'A carteira se apoia em poucos nomes.',
      );
      reloads = 0;
      onReload = () {};
    });

    void open() => cubit.start(
      PortfolioFeed(portfolio),
      now: () => questionsNow,
      loadBudget: LoadAiBudget(api),
    );
    Future<void> explain([QuestionId question = id]) => cubit.explain(
      question,
      ask: ExplainAnswer(api),
      reload: () {
        reloads++;
        onReload();
      },
    );
    QuestionView view([QuestionId question = id]) => ready()
        .view(aiEnabled: true)
        .questions
        .firstWhere((item) => item.id == question);
    int asked() => api.calls.where((call) => call.startsWith('explain')).length;
    void reread({required int revision, bool failed = false}) {
      final before = portfolio.state;
      portfolio
        ..show(before.copyWith(readInProgress: true))
        ..show(
          before.copyWith(
            readInProgress: false,
            readFailed: failed,
            snapshot: questionSnapshot(revision: revision),
          ),
        );
    }

    test('nada é pedido sem toque', () async {
      open();
      await settle();
      expect(api.calls, ['loadBudget']);
      expect(view().ai.status, InsightAiStatus.ready);
    });

    test('pede com os fatos, e a resposta do cálculo fica', () async {
      open();
      final before = view().answer, held = Completer<void>();
      api.hold = held.future;
      final asking = explain();
      expect(view().ai.status, InsightAiStatus.loading);
      expect(view().answer, before);
      expect(view(QuestionId.marketDrop).ai.status, InsightAiStatus.ready);
      await explain();
      expect(asked(), 1);
      held.complete();
      await asking;
      expect(view().explanation?.text, api.explanation);
      expect(view().answer, before);
      expect(api.sentFacts, isNotEmpty);
      await explain();
      expect(asked(), 1);
    });

    test('cada pergunta tem fatos que a API aceita', () async {
      open();
      for (final question in QuestionId.values) {
        api.sentFacts = null;
        await explain(question);
        expect(api.sentFacts, isNotEmpty, reason: question.id);
        expect(view(question).explanation, isNotNull, reason: question.id);
      }
    });

    test('o teto do dia não é falha, e vale até o dia virar', () async {
      var now = questionsNow;
      cubit.start(PortfolioFeed(portfolio), now: () => now);
      api.failure = InsightFailure(InsightRefusal.dailyLimit);
      await explain();
      expect(view().ai.status, InsightAiStatus.dailyLimit);
      expect(view().answer, isNotNull);
      await explain();
      expect(asked(), 1);
      portfolio.show(journeyPortfolio(questionSnapshot(revision: 8)));
      await settle();
      expect(view().ai.status, InsightAiStatus.dailyLimit);
      now = now.add(const Duration(days: 1));
      portfolio.show(journeyPortfolio(questionSnapshot(revision: 9)));
      await settle();
      expect(view().ai.status, InsightAiStatus.ready);
    });

    for (final refusal in [
      InsightRefusal.unknownQuestion,
      InsightRefusal.noFacts,
      InsightRefusal.textRejected,
      InsightRefusal.unavailable,
      InsightRefusal.portfolioConflict,
    ]) {
      test('${refusal.name}: avisa, mantém a conta e deixa repetir', () async {
        open();
        api.failure = InsightFailure(refusal);
        await explain();
        expect(view().ai.status, InsightAiStatus.failed);
        expect(view().answer, isNotNull);
        expect(reloads, 0);
        api.failure = null;
        await explain();
        expect(view().explanation, isNotNull);
      });
    }

    test('texto com número que não foi enviado é descartado', () async {
      open();
      api.explanation = 'A maior posição tem 87% da carteira.';
      await explain();
      expect(view().explanation, isNull);
      expect(view().ai.status, InsightAiStatus.failed);
    });

    test('revisão velha: relê a carteira e pede de novo, uma vez', () async {
      open();
      api.failure = InsightFailure(InsightRefusal.staleRevision);
      onReload = () {
        api.failure = null;
        reread(revision: 8);
      };
      await explain();
      expect(reloads, 1);
      expect(asked(), 2);
      expect(view().explanation, isNotNull);
    });

    test('ainda velha na segunda, falha sem insistir', () async {
      open();
      api.failure = InsightFailure(InsightRefusal.staleRevision);
      onReload = () => reread(revision: 8);
      await explain();
      expect((reloads, asked()), (1, 2));
      expect(view().ai.status, InsightAiStatus.failed);
    });

    test('a releitura que falha não repete o pedido', () async {
      open();
      api.failure = InsightFailure(InsightRefusal.staleRevision);
      onReload = () => reread(revision: 7, failed: true);
      await explain();
      expect((reloads, asked()), (1, 1));
      expect(view().ai.status, InsightAiStatus.failed);
    });

    test('a carteira muda durante o pedido: vale o texto da nova', () async {
      open();
      final held = Completer<void>();
      api.hold = held.future;
      final asking = explain();
      portfolio.show(journeyPortfolio(questionSnapshot(revision: 8)));
      await settle();
      expect(view().ai.status, InsightAiStatus.loading);
      held.complete();
      await asking;
      expect((reloads, asked()), (0, 2));
      expect(view().explanation, isNotNull);
    });

    test('outra revisão esquece a explicação; outro preço, não', () async {
      open();
      await explain();
      portfolio.show(
        portfolio.state.copyWith(snapshot: questionSnapshot(withIncome: false)),
      );
      await settle();
      expect(view().explanation, isNotNull);
      portfolio.show(journeyPortfolio(questionSnapshot(revision: 8)));
      await settle();
      expect(view().explanation, isNull);
    });

    test('avisa quantas restam quando são poucas', () async {
      api.budget = const AiBudget(used: 8, limit: 12);
      open();
      await settle();
      expect(view().ai.fewRemaining, isNull);
      api.budget = const AiBudget(used: 9, limit: 12);
      await explain();
      await settle();
      expect(view().ai.fewRemaining, 3);
    });

    test('a sessão que acaba descarta o que chega', () async {
      open();
      final held = Completer<void>();
      api.hold = held.future;
      final asking = explain(), before = cubit.state;
      await cubit.close();
      held.complete();
      await asking;
      expect(cubit.state, before);
    });

    test('pedido cancelado volta ao botão, sem aviso', () async {
      open();
      api.failure = const ServerFailure(code: 'cancelled', message: '');
      await explain();
      expect(view().ai.status, InsightAiStatus.ready);
    });
  });

  test('com a IA desligada, as contas ficam', () {
    start();
    final off = ready().view(aiEnabled: false),
        on = ready().view(aiEnabled: true);
    expect(identical(on, ready().view(aiEnabled: true)), isTrue);
    for (final (i, question) in off.questions.indexed) {
      expect(question.answer?.figures, on.questions[i].answer?.figures);
      expect(question.answer?.note, on.questions[i].answer?.note);
      if (question.answer != null) {
        expect(question.ai.status, InsightAiStatus.off);
      }
    }
  });
}
