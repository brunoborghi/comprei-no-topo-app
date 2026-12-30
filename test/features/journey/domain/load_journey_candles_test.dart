import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_tops.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/load_journey_candles.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/journey_fixture.dart';
import '../../../support/journey_tops_fixture.dart';

void main() {
  late HeldMarket market;
  late LoadJourneyCandles load;
  var generation = 1;
  setUp(() {
    generation = 1;
    market = HeldMarket();
    load = LoadJourneyCandles(
      LoadMarketCandles(market),
      generation: () => generation,
    );
  });

  // T00 é o comprado mais recentemente.
  Stream<JourneyEvaluation> run(
    int tickers, {
    String owner = 'a',
    int revision = 1,
    JourneyReload reload = JourneyReload.missing,
  }) => load(
    journeyInput(
      transactions: [
        for (var i = 0; i < tickers; i++)
          topsBuy(
            DateTime.utc(2026, 6, 30 - i).toIso8601String().substring(0, 10),
            ticker: 'T${'$i'.padLeft(2, '0')}',
          ),
      ],
    ),
    ownerId: owner,
    revision: revision,
    assets: const [],
    reload: reload,
  );

  Future<void> answerAll({int from = 0}) async {
    for (var i = from; i < market.requests.length; i++) {
      market.succeed(i);
      await pumpEventQueue();
    }
  }

  test('no máximo 40 ativos e três em voo', () async {
    final seen = <JourneyEvaluation>[];
    final sub = run(43).listen(seen.add);
    await pumpEventQueue();
    expect(market.symbols, ['T00', 'T01', 'T02']);
    expect((seen.single.done, seen.single.total), (0, 40));
    market.succeed(1);
    await pumpEventQueue();
    expect(market.symbols, ['T00', 'T01', 'T02', 'T03']);
    expect(seen.last.done, 1);
    expect(seen.last.notEvaluated, 0, reason: 'só no fim');
    market.succeed(0);
    for (var i = 2; i < 40; i++) {
      await pumpEventQueue();
      final waiting = market.requests.where((r) => !r.answer.isCompleted);
      expect(waiting.length, lessThanOrEqualTo(3));
      market.succeed(i);
    }
    await pumpEventQueue();
    expect(market.requests, hasLength(40));
    expect(seen.last.finished, isTrue);
    // 40 sem velas da época e três além do limite.
    expect(seen.last.notEvaluated, 43);
    await sub.cancel();
  });

  test('a segunda visita não pede nada', () async {
    final first = run(3).toList();
    await pumpEventQueue();
    await answerAll();
    final evaluation = (await first).last;
    expect(await run(3).toList(), [evaluation]);
    expect(market.requests, hasLength(3));
  });

  group('compras em travessia, sem pedir preço', () {
    final input = journeyInput(
      transactions: [
        topsBuy('2025-07-10'),
        topsBuy('2025-07-10', ticker: 'VALE3'),
      ],
    );
    // Sem posição, a compra está encerrada e não em travessia.
    final assets = [topsAsset('WEGE3'), topsAsset('VALE3')];
    int? count({int revision = 1, String owner = 'a'}) => load.crossings(
      ownerId: owner,
      revision: revision,
      input: () => input,
      assets: assets,
    );
    Future<void> evaluate(void Function(int i) answer) async {
      final done = load(
        input,
        ownerId: 'a',
        revision: 1,
        assets: assets,
      ).toList();
      await pumpEventQueue();
      expect(count(), isNull, reason: 'ainda sem resposta');
      answer(0);
      await pumpEventQueue();
      expect(count(), isNull, reason: 'falta um ativo');
      answer(1);
      await done;
    }

    test('nula antes da Travessia, e depois a contagem', () async {
      expect(count(), isNull);
      expect(market.requests, isEmpty);
      await evaluate(
        (i) => market.succeed(i, i == 0 ? crossingCloses : overcomeCloses),
      );
      expect(count(), 1);
      expect(market.requests, hasLength(2));
      expect(count(revision: 2), isNull);
      expect(count(owner: 'b'), isNull);
      generation++;
      expect(count(), isNull);
    });

    test('nula se um ativo falhou', () async {
      await evaluate(
        (i) => i == 0 ? market.succeed(i, crossingCloses) : market.fail(i),
      );
      expect(count(), isNull);
    });
  });

  test('outra revisão, outro titular ou outra entrada pedem de novo', () async {
    for (final (i, start) in <Stream<JourneyEvaluation> Function()>[
      () => run(1),
      () => run(1, revision: 2),
      () => run(1, owner: 'b'),
      () {
        generation++;
        return run(1, owner: 'b');
      },
    ].indexed) {
      final done = start().toList();
      await pumpEventQueue();
      expect(market.requests, hasLength(i + 1));
      market.succeed(i);
      await done;
    }
  });

  test('cancelar encerra o que está em voo e volta só no que falta', () async {
    final seen = <JourneyEvaluation>[];
    final sub = run(5).listen(seen.add);
    await pumpEventQueue();
    market.succeed(0);
    await pumpEventQueue();
    await sub.cancel();
    expect(market.requests.skip(1).every((r) => r.read.cancelled), isTrue);
    final before = seen.length;
    for (var i = 1; i < 4; i++) {
      market.succeed(i);
    }
    await pumpEventQueue();
    expect(seen, hasLength(before));
    expect(market.requests, hasLength(4), reason: 'a fila parou');
    final again = run(5).toList();
    await pumpEventQueue();
    expect(market.symbols.skip(4), ['T01', 'T02', 'T03']);
    await answerAll(from: 4);
    expect((await again).last.finished, isTrue);
  });

  test('a falha de um não derruba os outros, e só ele é repetido', () async {
    final first = run(3).toList();
    await pumpEventQueue();
    market
      ..succeed(0)
      ..fail(1)
      ..succeed(2);
    final evaluation = (await first).last;
    expect(evaluation.failed, {'T01'});
    expect(evaluation.tops, hasLength(2));
    expect(evaluation.finished, isTrue);
    // Voltar à página não repete sozinho.
    expect((await run(3).toList()).single.failed, {'T01'});
    final retry = run(3, reload: JourneyReload.failed).toList();
    await pumpEventQueue();
    expect(market.symbols.skip(3), ['T01']);
    market.succeed(3);
    expect((await retry).last.failed, isEmpty);
  });

  test('reavaliar pede todos e mantém o que já havia', () async {
    final first = run(2).toList();
    await pumpEventQueue();
    await answerAll();
    await first;
    final again = run(2, reload: JourneyReload.all).toList();
    await pumpEventQueue();
    expect(market.requests, hasLength(4));
    market.fail(2);
    await pumpEventQueue();
    await answerAll(from: 3);
    final evaluations = await again;
    expect(evaluations.first.done, 0);
    expect(evaluations.every((e) => e.tops.length == 2), isTrue);
    expect(evaluations.last.failed, {'T00'});
  });

  test('a resposta de uma sessão encerrada é descartada', () async {
    final seen = run(2).toList();
    await pumpEventQueue();
    generation++;
    market.succeed(0);
    await pumpEventQueue();
    expect(market.requests[1].read.cancelled, isTrue);
    market.fail(1);
    expect((await seen).map((e) => e.done), [0]);
  });

  test('velas de outro ativo contam como falha', () async {
    final done = run(1).toList();
    await pumpEventQueue();
    market.requests.single.answer.complete(
      Success(topsSeries('OUTRO3', overcomeCloses)),
    );
    expect((await done).last.failed, {'T00'});
  });
}
