import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_resultados.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Reply = Result<Reading<CvmFinancialsEntity>>;

class _Repository implements MarketIntelligenceRepository {
  final calls =
      <
        ({
          String ticker,
          StatementPeriod period,
          MarketRead read,
          Completer<_Reply> reply,
        })
      >[];

  @override
  Future<_Reply> getFinancials(
    String ticker, {
    StatementPeriod period = StatementPeriod.annual,
    MarketRead? read,
  }) {
    final reply = Completer<_Reply>();
    calls.add((ticker: ticker, period: period, read: read!, reply: reply));
    return reply.future;
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Repository repository;
  late CvmFinancialsBloc bloc;
  setUp(() {
    repository = _Repository();
    bloc = CvmFinancialsBloc(repository);
    addTearDown(bloc.close);
  });

  Future<void> send(CvmFinancialsEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  Future<void> answer([_Reply? reply]) async {
    final call = repository.calls.last;
    call.reply.complete(
      reply ?? Success(ReadingReady(catalogResults(call.ticker, call.period))),
    );
    await pumpEventQueue();
  }

  const quarterly = CvmPeriodChanged(StatementPeriod.quarterly);
  const annual = CvmPeriodChanged(StatementPeriod.annual);

  test('abre no anual e pede o trimestral só quando escolhido', () async {
    await send(const CvmTickerChanged('cnta3.sa'));
    expect(bloc.state.loading, isTrue);
    await answer();
    expect(bloc.state.data?.period, 'annual');
    await send(quarterly);
    expect((bloc.state.loading, bloc.state.data), (true, null));
    await answer();
    expect(bloc.state.data?.period, 'quarterly');
    expect(
      [for (final call in repository.calls) (call.ticker, call.period)],
      [('CNTA3', StatementPeriod.annual), ('CNTA3', StatementPeriod.quarterly)],
    );
  });

  test('voltar ao período já lido não pede de novo', () async {
    await send(const CvmTickerChanged('CNTA3'));
    await answer();
    await send(quarterly);
    await answer();
    await send(annual);
    expect(bloc.state.data?.period, 'annual');
    await send(quarterly);
    expect(bloc.state.data?.period, 'quarterly');
    expect(repository.calls, hasLength(2));
  });

  test(
    'a troca cancela o pedido anterior e ignora a resposta tardia',
    () async {
      await send(const CvmTickerChanged('CNTA3'));
      await send(quarterly);
      expect(repository.calls.first.read.cancelled, isTrue);
      await answer();
      repository.calls.first.reply.complete(
        Success(ReadingReady(catalogResults('CNTA3', StatementPeriod.annual))),
      );
      await pumpEventQueue();
      expect(bloc.state.data?.period, 'quarterly');
    },
  );

  test('outro ativo mantém o período e não herda a leitura', () async {
    await send(const CvmTickerChanged('CNTA3'));
    await send(quarterly);
    await answer();
    await send(const CvmTickerChanged('CNTB4'));
    expect((bloc.state.data, bloc.state.loading), (null, true));
    expect(repository.calls.last.period, StatementPeriod.quarterly);
  });

  test('sem dado, falha e nova tentativa são estados diferentes', () async {
    await send(const CvmTickerChanged('CNTA3'));
    await answer(const Success(ReadingMissing(ReadingGap.notAvailable)));
    expect((bloc.state.notFound, bloc.state.failure), (true, null));
    await send(quarterly);
    await answer(const Err(NetworkFailure()));
    expect(bloc.state.failure, isA<NetworkFailure>());
    expect(bloc.state.notFound, isFalse);
    await send(const CvmTickerChanged('CNTA3'));
    await answer();
    expect(bloc.state.data?.period, 'quarterly');
  });

  test('fechar cancela o pedido', () async {
    await send(const CvmTickerChanged('CNTA3'));
    unawaited(bloc.close());
    expect(repository.calls.single.read.cancelled, isTrue);
    repository.calls.single.reply.complete(const Err(NetworkFailure()));
    await pumpEventQueue();
  });
}
