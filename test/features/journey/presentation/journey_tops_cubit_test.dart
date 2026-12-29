import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_crossing_frame.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/load_journey_candles.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_tops_cubit.dart';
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

  JourneyTopsCubit build() => JourneyTopsCubit(const BuildJourney(), load);
  // Do comprado mais recentemente: WEGE3, PETR4, ITSA4.
  final full = journeyInput(
    transactions: [
      topsBuy('2025-07-10'),
      topsBuy('2025-07-10', ticker: 'PETR4'),
      topsBuy('2025-07-08', ticker: 'ITSA4', price: 100),
    ],
    balances: journeyBalances('2026-01', [1, 2, 3, 4, null, 6]),
  );
  JourneyTopsReading reading({
    JourneyInput? input,
    String owner = 'a',
    bool authenticated = true,
    int? revision = 1,
  }) => (
    ownerId: owner,
    authenticated: authenticated,
    revision: revision,
    input: input,
    assets: [
      for (final ticker in ['WEGE3', 'PETR4', 'ITSA4']) topsAsset(ticker),
    ],
  );
  Matcher evaluating(int done) =>
      isA<JourneyTopsEvaluating>().having((s) => s.done, 'done', done);
  Matcher evaluated({int failed = 0}) =>
      isA<JourneyTopsEvaluated>().having((s) => s.failed, 'failed', failed);
  JourneyTopsContent content(JourneyTopsCubit cubit) =>
      (cubit.state as JourneyTopsLoaded).content;

  test('fora da tela, não pede velas', () async {
    final cubit = build()..show(reading(input: full));
    await pumpEventQueue();
    expect(cubit.state, const JourneyTopsWaiting());
    expect(market.requests, isEmpty);
    await cubit.close();
  });

  blocTest<JourneyTopsCubit, JourneyTopsState>(
    'progresso, uma falha e a nova tentativa só do que falhou',
    build: build,
    act: (cubit) async {
      cubit
        ..setVisible(true)
        ..show(reading(input: full));
      await pumpEventQueue();
      // A ordem no mesmo dia é a do ticker: PETR4, WEGE3 e depois ITSA4.
      expect(market.symbols, ['PETR4', 'WEGE3', 'ITSA4']);
      market.succeed(0, crossingCloses);
      await pumpEventQueue();
      market.succeed(1, overcomeCloses);
      await pumpEventQueue();
      market.fail(2);
      await pumpEventQueue();
      cubit.retryFailed();
      await pumpEventQueue();
      expect(market.symbols.skip(3), ['ITSA4']);
      market.succeed(3);
      await pumpEventQueue();
    },
    expect: () => [
      const JourneyTopsWaiting(),
      evaluating(0),
      evaluating(1),
      evaluating(2),
      evaluated(failed: 1),
      evaluating(2),
      evaluated(),
    ],
    verify: (cubit) {
      final tops = content(cubit).tops;
      final peak = tops.crossing.single, done = tops.overcome.single;
      expect((peak.ticker, peak.status), ('PETR4', CntCrossingStatus.crossing));
      expect(peak.changePct, closeTo(-11.4, 1e-9));
      expect((done.ticker, done.days), ('WEGE3', 429));
      expect(done.paidLabel, 'R\$\u00a0100,00');
      expect(tops.notEvaluated, 1, reason: 'ITSA4 sem velas da época');
      final line = content(cubit).line;
      expect(line.points, hasLength(6));
      expect(line.points[4].wealth, isNull);
      expect(line.points.first.label, 'jan/2026');
      const voice = CntVoiceCopy();
      expect(
        [for (final mark in line.marks) mark.title(voice)],
        containsAllInOrder([
          'Posição mantida em queda de 25%',
          'Topo superado em 14 meses',
        ]),
      );
      expect(
        line.marks.map((mark) => mark.detail),
        containsAll([
          'WEGE3 · 6,2% acima do preço pago',
          'WEGE3 · 429 dias do pico à recuperação',
        ]),
      );
      expect(content(cubit).view.years.last.longestCrossing, (
        ticker: 'WEGE3',
        days: 429,
        from: DateTime.utc(2025, 7, 10),
        to: DateTime.utc(2026, 9, 12),
      ));
    },
  );

  test('uma resposta sem novidade mantém o mesmo conteúdo', () async {
    final cubit = build()
      ..setVisible(true)
      ..show(reading(input: full));
    await pumpEventQueue();
    final first = content(cubit);
    market.succeed(0);
    await pumpEventQueue();
    expect(cubit.state, evaluating(1));
    expect(content(cubit), same(first));
    await cubit.close();
  });

  test('segunda visita e reavaliação', () async {
    final cubit = build()
      ..setVisible(true)
      ..show(reading(input: full));
    await pumpEventQueue();
    for (var i = 0; i < 3; i++) {
      market.succeed(i, overcomeCloses);
    }
    await pumpEventQueue();
    cubit
      ..setVisible(false)
      ..setVisible(true)
      ..show(reading(input: full));
    await pumpEventQueue();
    expect(market.requests, hasLength(3));
    // Outra instância, na mesma sessão.
    final other = build()
      ..setVisible(true)
      ..show(reading(input: full));
    await pumpEventQueue();
    expect(other.state, evaluated());
    expect(market.requests, hasLength(3));
    cubit
      ..reevaluate()
      ..reevaluate();
    await pumpEventQueue();
    expect(market.requests, hasLength(6));
    expect(content(cubit).tops.overcome, isNotEmpty);
    await cubit.close();
    await other.close();
  });

  test(
    'fora da tela, uma revisão nova deixa o conteúdo desatualizado',
    () async {
      final cubit = build()
        ..setVisible(true)
        ..show(reading(input: full));
      await pumpEventQueue();
      expect(cubit.current, isTrue);
      cubit
        ..setVisible(false)
        ..show(reading(input: full, revision: 2));
      await pumpEventQueue();
      expect(cubit.state, isA<JourneyTopsLoaded>());
      expect(cubit.current, isFalse);
      cubit.setVisible(true);
      await pumpEventQueue();
      expect(cubit.current, isTrue);
      await cubit.close();
    },
  );

  test('sair da tela cancela, e voltar retoma', () async {
    final cubit = build()
      ..setVisible(true)
      ..show(reading(input: full));
    await pumpEventQueue();
    market.succeed(0);
    await pumpEventQueue();
    cubit.setVisible(false);
    expect(market.requests[1].read.cancelled, isTrue);
    cubit.setVisible(true);
    await pumpEventQueue();
    expect(market.symbols.skip(3), ['WEGE3', 'ITSA4']);
    await cubit.close();
    expect(market.requests.last.read.cancelled, isTrue);
  });

  for (final lateFirst in [true, false]) {
    test('conta A, saída durante a leitura, conta B; resposta de A '
        '${lateFirst ? 'antes' : 'depois'}', () async {
      final cubit = build()
        ..setVisible(true)
        ..show(reading(input: full));
      await pumpEventQueue();
      generation++;
      cubit.show(reading(owner: '', authenticated: false, revision: null));
      expect(cubit.state, const JourneyTopsWaiting());
      expect(market.requests.every((r) => r.read.cancelled), isTrue);
      generation++;
      final only = journeyInput(transactions: [topsBuy('2025-07-10')]);
      cubit.show(reading(input: only, owner: 'b'));
      await pumpEventQueue();
      expect(market.requests, hasLength(4));
      Future<void> a() async {
        for (var i = 0; i < 3; i++) {
          market.succeed(i, overcomeCloses);
        }
        await pumpEventQueue();
      }

      if (lateFirst) {
        await a();
        expect(cubit.state, evaluating(0));
      }
      market.succeed(3, crossingCloses);
      await pumpEventQueue();
      if (!lateFirst) await a();
      expect(cubit.state, evaluated());
      expect(content(cubit).tops.overcome, isEmpty);
      expect(content(cubit).tops.crossing.single.ticker, 'WEGE3');
      await cubit.close();
    });
  }

  test('leitura incompleta espera', () async {
    final cubit = build()
      ..setVisible(true)
      ..show(reading(input: journeyInput(complete: false), revision: null));
    await pumpEventQueue();
    expect(cubit.state, const JourneyTopsWaiting());
    expect(market.requests, isEmpty);
    await cubit.close();
  });

  test('a cotação muda o saldo, e não as velas', () async {
    final cubit = build()
      ..setVisible(true)
      ..show(reading(input: full));
    await pumpEventQueue();
    for (var i = 0; i < 3; i++) {
      market.succeed(i);
    }
    await pumpEventQueue();
    cubit.show(
      reading(
        input: journeyInput(
          transactions: full.transactions,
          balances: journeyBalances('2026-01', [1, 2, 3, 4, null, 9]),
        ),
      ),
    );
    await pumpEventQueue();
    expect(content(cubit).line.points.last.wealth, 9);
    expect(market.requests, hasLength(3));
    await cubit.close();
  });
}
