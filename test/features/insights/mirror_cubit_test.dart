import 'dart:async';

import 'package:comprei_no_topo_app/features/insights/domain/services/behavior_mirror.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/mirror_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/journey_fixture.dart';

void main() {
  late MirrorCubit cubit;
  late List<({bool retry, StreamController<MirrorPrices> feed})> loads;
  late int cancelled;
  setUp(() {
    cubit = MirrorCubit()..setVisible(true);
    loads = [];
    cancelled = 0;
  });
  tearDown(() => cubit.close());

  Stream<MirrorPrices> prices({bool retryFailed = false}) {
    final feed = StreamController<MirrorPrices>(onCancel: () => cancelled++);
    loads.add((retry: retryFailed, feed: feed));
    return feed.stream;
  }

  MirrorWallet wallet({
    String owner = 'a',
    bool authenticated = true,
    int? revision = 1,
    bool unavailable = false,
    int? purchases = 12,
  }) => (
    ownerId: owner,
    authenticated: authenticated,
    revision: revision,
    unavailable: unavailable,
    input: purchases == null
        ? null
        : MirrorInput(
            transactions: [
              for (var i = 0; i < purchases; i++) journeyTx('2026-03-10'),
            ],
            months: const [],
            positions: const [],
            now: journeyNow,
          ),
    prices: prices,
  );

  Future<void> answer(int i, MirrorPrices value) async {
    loads[i].feed.add(value);
    await loads[i].feed.close();
    await pumpEventQueue();
  }

  MirrorReady ready() => cubit.state as MirrorReady;
  const all = MirrorPrices(assessed: 12, nearHigh: 3);

  test('espera os preços e publica uma vez', () async {
    cubit.show(wallet());
    expect(cubit.state, const MirrorLoading());
    await answer(0, all);
    expect(ready().readings.first.count, 3);
    expect((ready().skipped, ready().failedPrices), (0, 0));
    // A mesma carteira com outra cotação não pede de novo.
    cubit.show(wallet());
    expect(loads, hasLength(1));
  });

  test('sem compras e com histórico curto, nenhum preço é pedido', () {
    cubit.show(wallet(purchases: 0));
    expect(cubit.state, const MirrorEmpty());
    cubit.show(wallet(purchases: 11));
    expect(ready().purchases, 11);
    expect(ready().readings, isEmpty);
    expect(loads, isEmpty);
  });

  test('fora da tela não pede; sair cancela e voltar retoma', () async {
    cubit
      ..setVisible(false)
      ..show(wallet());
    expect(loads, isEmpty);
    cubit
      ..setVisible(true)
      ..setVisible(false);
    await pumpEventQueue();
    expect((loads.length, cancelled), (1, 1));
    cubit.setVisible(true);
    expect(loads, hasLength(2));
    await answer(1, all);
    cubit
      ..setVisible(false)
      ..setVisible(true);
    expect(loads, hasLength(2), reason: 'já avaliado');
  });

  test('a troca de titular cancela e descarta a resposta', () async {
    cubit.show(wallet());
    final old = loads.single.feed;
    cubit.show(wallet(owner: 'b', purchases: null));
    await pumpEventQueue();
    expect(cancelled, 1);
    old.add(all);
    await pumpEventQueue();
    expect(cubit.state, const MirrorLoading());
  });

  test('a troca de titular tira da tela o que estava pronto', () async {
    cubit.show(wallet());
    await answer(0, all);
    cubit.show(wallet(owner: 'b'));
    expect(cubit.state, const MirrorLoading());
    expect(loads, hasLength(2));
    cubit.show(wallet(owner: 'b', authenticated: false));
    expect(cubit.state, const MirrorLoading());
  });

  test('uma revisão nova mantém a leitura até os preços chegarem', () async {
    cubit.show(wallet());
    await answer(0, all);
    final before = ready();
    cubit.show(wallet(revision: 2, purchases: 13));
    expect(cubit.state, before);
    await answer(1, const MirrorPrices(assessed: 13, nearHigh: 4));
    expect((ready().purchases, ready().readings.first.count), (13, 4));
  });

  test(
    'a falha de preços mantém as outras leituras e se repete só nela',
    () async {
      cubit.show(wallet());
      await answer(0, const MirrorPrices(assessed: 8, nearHigh: 2, failed: 1));
      expect((ready().skipped, ready().failedPrices), (4, 1));
      cubit.retryPrices();
      expect(ready().retrying, isTrue);
      cubit.retryPrices();
      expect(loads.skip(1).single.retry, isTrue, reason: 'um toque só');
      await answer(1, all);
      expect((ready().retrying, ready().failedPrices), (false, 0));
    },
  );

  test('sair durante a nova tentativa não a deixa presa', () async {
    cubit.show(wallet());
    await answer(0, const MirrorPrices(assessed: 8, nearHigh: 2, failed: 1));
    cubit
      ..retryPrices()
      ..setVisible(false);
    expect(ready().retrying, isFalse);
    cubit.setVisible(true);
    expect(loads, hasLength(3));
    await answer(2, all);
    expect(ready().failedPrices, 0);
  });

  test('carteira indisponível, parcial e releitura que falhou', () async {
    cubit.show(wallet(purchases: null, unavailable: true));
    expect(cubit.state, const MirrorFailure());
    cubit.show(wallet(revision: null));
    expect(cubit.state, const MirrorPartial());
    cubit.show(wallet());
    expect(cubit.state, const MirrorLoading());
    await answer(0, all);
    cubit.show(wallet(unavailable: true));
    expect((ready().stale, ready().readings.first.count), (true, 3));
    cubit.show(wallet(purchases: null, unavailable: true));
    expect((ready().stale, ready().readings.first.count), (true, 3));
  });
}
