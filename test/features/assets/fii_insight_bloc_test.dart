import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/fii_insight_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements MarketIntelligenceRepository {}

typedef _Answer = Result<Reading<FiiInsight>>;

FiiInsight _fund(String ticker) =>
    FiiInsight(ticker: ticker, source: 'brapi', fetchedAt: DateTime(2026));

void main() {
  late List<({String ticker, MarketRead? read, Completer<_Answer> answer})>
  asked;
  late FiiInsightBloc bloc;

  setUp(() {
    asked = [];
    final repository = _Repository();
    when(() => repository.getFiiInsight(any(), read: any(named: 'read')))
        .thenAnswer((call) {
          final answer = Completer<_Answer>();
          asked.add((
            ticker: call.positionalArguments.single as String,
            read: call.namedArguments[#read] as MarketRead?,
            answer: answer,
          ));
          return answer.future;
        });
    bloc = FiiInsightBloc(LoadFiiInsight(repository));
    addTearDown(bloc.close);
  });

  Future<void> ask(String ticker) async {
    bloc.add(FiiInsightRequested(ticker));
    await pumpEventQueue();
  }

  test('carrega e entrega o fundo pedido', () async {
    await ask(' cntf11 ');
    expect(asked.single.ticker, 'CNTF11');
    expect(bloc.state.loading, isTrue);
    asked.single.answer.complete(Success(ReadingReady(_fund('CNTF11'))));
    await pumpEventQueue();
    expect(bloc.state.loading, isFalse);
    expect(bloc.state.data, _fund('CNTF11'));
    expect(bloc.state.failure, isNull);
  });

  test('ausência não é falha', () async {
    await ask('CNTF11');
    asked.single.answer.complete(
      const Success(ReadingMissing(ReadingGap.notApplicable)),
    );
    await pumpEventQueue();
    expect(bloc.state.gap, ReadingGap.notApplicable);
    expect(bloc.state.failure, isNull);
    expect(bloc.state.data, isNull);
  });

  test('falha, e a nova tentativa a apaga', () async {
    await ask('CNTF11');
    asked.single.answer.complete(const Err(NetworkFailure()));
    await pumpEventQueue();
    expect(bloc.state.failure, isA<NetworkFailure>());
    await ask('CNTF11');
    expect((bloc.state.loading, bloc.state.failure), (true, null));
    asked.last.answer.complete(Success(ReadingReady(_fund('CNTF11'))));
    await pumpEventQueue();
    expect(bloc.state.data, isNotNull);
  });

  test(
    'outro fundo cancela o anterior, e a resposta atrasada não vale',
    () async {
      await ask('CNTA11');
      await ask('CNTB11');
      expect(asked.first.read!.cancelled, isTrue);
      asked.last.answer.complete(Success(ReadingReady(_fund('CNTB11'))));
      await pumpEventQueue();
      asked.first.answer.complete(Success(ReadingReady(_fund('CNTA11'))));
      await pumpEventQueue();
      expect(bloc.state.data!.ticker, 'CNTB11');
    },
  );

  test('fechar cancela a leitura pendente', () async {
    await ask('CNTF11');
    final closing = bloc.close();
    expect(asked.single.read!.cancelled, isTrue);
    asked.single.answer.complete(const Err(NetworkFailure()));
    await closing;
  });
}
