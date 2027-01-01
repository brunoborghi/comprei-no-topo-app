import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/portfolio_questions.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/question_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/portfolio_exposure_repository.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/usecases/load_portfolio_exposure.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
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
