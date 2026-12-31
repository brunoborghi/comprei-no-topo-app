import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/options_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements MarketIntelligenceRepository {}

typedef _Overview = Result<Reading<OptionsOverview>>;
typedef _Chain = Result<Reading<OptionChain>>;

final _january = DateTime(2027, 1, 15), _february = DateTime(2027, 2, 19);

OptionsOverview _options({List<DateTime>? expirations}) => OptionsOverview(
  ticker: 'CNTA4',
  source: 'brapi',
  fetchedAt: DateTime(2026, 12, 30),
  expirations: expirations ?? [_january],
  reasons: [if (expirations?.isEmpty ?? false) 'no_options'],
);

OptionSeries _series(String symbol, OptionSide side, double? strike) =>
    OptionSeries(symbol: symbol, side: side, strike: strike);

OptionChain _chain(DateTime expiration, {double? price = 20.4}) => OptionChain(
  ticker: 'CNTA4',
  expiration: expiration,
  source: 'brapi',
  fetchedAt: DateTime(2026, 12, 30),
  underlyingPrice: price,
  series: [
    _series('C19', OptionSide.call, 19),
    _series('P19', OptionSide.put, 19),
    _series('C20', OptionSide.call, 20),
    _series('C21', OptionSide.call, 21),
    _series('P30', OptionSide.put, 30),
    _series('CX', OptionSide.call, null),
  ],
);

void main() {
  setUpAll(() => registerFallbackValue(_january));

  group('visão geral', () {
    late Completer<_Overview> answer;
    late List<MarketRead?> reads;
    late OptionsBloc bloc;

    setUp(() {
      reads = [];
      final repository = _Repository();
      when(() => repository.getOptions(any(), read: any(named: 'read')))
          .thenAnswer((call) {
            reads.add(call.namedArguments[#read] as MarketRead?);
            answer = Completer();
            return answer.future;
          });
      bloc = OptionsBloc(LoadOptions(repository));
      addTearDown(bloc.close);
    });

    Future<void> ask(_Overview reply) async {
      bloc.add(const OptionsRequested(' cnta4 '));
      await pumpEventQueue();
      expect((bloc.state.ticker, bloc.state.loading), ('CNTA4', true));
      answer.complete(reply);
      await pumpEventQueue();
      expect(bloc.state.loading, isFalse);
    }

    test('com vencimentos', () async {
      await ask(Success(ReadingReady(_options())));
      expect(bloc.state.data, _options());
      expect(bloc.state.absent, isFalse);
    });

    test('sem vencimentos, o ativo não tem opções', () async {
      await ask(Success(ReadingReady(_options(expirations: []))));
      expect(bloc.state.absent, isTrue);
    });

    test('fonte sem resposta não é ativo sem opções', () async {
      await ask(const Success(ReadingMissing(ReadingGap.notAvailable)));
      expect(bloc.state.absent, isFalse);
      expect(bloc.state.failure, isNull);
      await ask(const Success(ReadingMissing(ReadingGap.notApplicable)));
      expect(bloc.state.absent, isTrue);
    });

    test('a nova tentativa apaga a falha', () async {
      await ask(const Err(NetworkFailure()));
      expect(bloc.state.failure, isA<NetworkFailure>());
      await ask(Success(ReadingReady(_options())));
      expect(bloc.state.failure, isNull);
    });

    test('fechar cancela o que está pendente', () async {
      bloc.add(const OptionsRequested('CNTA4'));
      await pumpEventQueue();
      await bloc.close();
      expect(reads.single!.cancelled, isTrue);
      answer.complete(Success(ReadingReady(_options())));
      await pumpEventQueue();
    });
  });

  group('grade', () {
    late List<
      ({
        DateTime at,
        OptionSide? side,
        MarketRead? read,
        Completer<_Chain> answer,
      })
    >
    asked;
    late OptionChainBloc bloc;

    setUp(() {
      asked = [];
      final repository = _Repository();
      when(
        () => repository.getOptionChain(
          any(),
          any(),
          side: any(named: 'side'),
          read: any(named: 'read'),
        ),
      ).thenAnswer((call) {
        final answer = Completer<_Chain>();
        asked.add((
          at: call.positionalArguments[1] as DateTime,
          side: call.namedArguments[#side] as OptionSide?,
          read: call.namedArguments[#read] as MarketRead?,
          answer: answer,
        ));
        return answer.future;
      });
      bloc = OptionChainBloc(LoadOptionChain(repository), 'CNTA4');
      addTearDown(bloc.close);
    });

    Future<void> ask(DateTime expiration) async {
      bloc.add(OptionChainRequested(expiration));
      await pumpEventQueue();
    }

    test('nada é pedido até um vencimento ser aberto', () async {
      await pumpEventQueue();
      expect(asked, isEmpty);
    });

    test('um pedido traz as duas pontas, na ordem da API', () async {
      await ask(_january);
      expect(asked.single.side, isNull);
      asked.single.answer.complete(Success(ReadingReady(_chain(_january))));
      await pumpEventQueue();
      List<String> symbols(OptionSide side) => [
        for (final row in bloc.state.rows(side)) row.symbol,
      ];
      expect(symbols(OptionSide.call), ['C19', 'C20', 'C21', 'CX']);
      expect(symbols(OptionSide.put), ['P19', 'P30']);
      // Cada ponta tem os próprios preços de exercício.
      expect(bloc.state.nearestStrike(OptionSide.call), 20);
      expect(bloc.state.nearestStrike(OptionSide.put), 19);
    });

    test('sem o preço do ativo, nenhum strike é o mais próximo', () async {
      await ask(_january);
      asked.single.answer.complete(
        Success(ReadingReady(_chain(_january, price: null))),
      );
      await pumpEventQueue();
      expect(bloc.state.nearestStrike(OptionSide.call), isNull);
    });

    test('outro vencimento cancela o anterior e ignora o atrasado', () async {
      await ask(_january);
      await ask(_february);
      expect(asked.first.read!.cancelled, isTrue);
      expect(asked.last.read!.cancelled, isFalse);
      asked.last.answer.complete(Success(ReadingReady(_chain(_february))));
      await pumpEventQueue();
      asked.first.answer.complete(Success(ReadingReady(_chain(_january))));
      await pumpEventQueue();
      expect(bloc.state.expiration, _february);
      expect(bloc.state.data!.expiration, _february);
    });

    test('a troca não deixa as séries do vencimento anterior', () async {
      await ask(_january);
      asked.single.answer.complete(Success(ReadingReady(_chain(_january))));
      await pumpEventQueue();
      await ask(_february);
      expect((bloc.state.loading, bloc.state.data), (true, null));
      expect(bloc.state.rows(OptionSide.call), isEmpty);
    });

    test('ausência e falha são estados diferentes', () async {
      await ask(_january);
      asked.last.answer.complete(
        const Success(ReadingMissing(ReadingGap.notAvailable)),
      );
      await pumpEventQueue();
      expect(bloc.state.gap, ReadingGap.notAvailable);
      expect(bloc.state.failure, isNull);
      await ask(_january);
      asked.last.answer.complete(const Err(NetworkFailure()));
      await pumpEventQueue();
      expect(bloc.state.failure, isA<NetworkFailure>());
    });

    test('fechar o painel cancela a grade', () async {
      await ask(_january);
      await bloc.close();
      expect(asked.single.read!.cancelled, isTrue);
    });
  });
}
