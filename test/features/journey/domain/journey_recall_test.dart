import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_memory.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_recall.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/journey_fixture.dart';
import '../../../support/journey_tops_fixture.dart';

void main() {
  // Hoje é 28/12/2026.
  JourneyPin pin(DateTime date, {String id = 'marco'}) =>
      JourneyPin(id: id, kind: JourneyKind.anniversary, date: date, count: 1);
  JourneyMemory? pick({
    List<JourneyPin> pins = const [],
    List<PortfolioTransactionEntity> transactions = const [],
    List<PortfolioAssetEntity>? assets,
    Set<String> seen = const {},
    bool complete = true,
  }) => JourneyRecall.pick(
    journeyInput(transactions: transactions, complete: complete),
    pins: pins,
    assets: assets ?? [topsAsset('WEGE3', price: 131)],
    seen: seen,
  );
  final yearAgo = topsBuy('2025-12-28', id: 'tx1');

  test('compra de um ano com ganho', () {
    final memory = pick(transactions: [yearAgo])! as PurchaseMemory;
    expect((memory.ticker, memory.years), ('WEGE3', 1));
    expect(memory.gainPct, closeTo(31, 1e-9));
    expect(memory.id, 'bought/tx1/1');
  });

  test('compra que hoje perde, ou empata, não entra', () {
    for (final price in [99.0, 100.0, 100.01]) {
      expect(
        pick(
          transactions: [yearAgo],
          assets: [topsAsset('WEGE3', price: price)],
        ),
        isNull,
      );
    }
  });

  test('folga de três dias para cada lado, em qualquer ano', () {
    for (final (date, years) in [
      ('2025-12-25', 1),
      ('2025-12-31', 1),
      ('2024-01-01', null),
      ('2023-12-31', 3),
      ('2025-12-24', null),
      ('2026-01-01', null),
      ('2026-12-27', null),
    ]) {
      final memory = pick(transactions: [topsBuy(date)]) as PurchaseMemory?;
      expect(memory?.years, years, reason: date);
    }
  });

  test('a folga atravessa a virada do ano', () {
    final memory = JourneyRecall.pick(
      journeyInput(
        transactions: [topsBuy('2025-01-02')],
        now: DateTime.utc(2026, 12, 30),
      ),
      pins: const [],
      assets: [topsAsset('WEGE3', price: 131)],
      seen: const {},
    );
    expect((memory! as PurchaseMemory).years, 2);
  });

  test('o preço pago é ajustado por desdobramento', () {
    final split = PortfolioTransactionEntity(
      id: 's',
      ownerId: 'uid',
      date: '2026-05-01',
      group: TransactionGroup.eventoCorporativo,
      type: TransactionType.desdobramento,
      ticker: 'WEGE3',
      assetClass: AssetClass.acoesBr,
      eventFactor: 2,
      totalBrl: 0,
      feesBrl: 0,
      status: '',
      notes: '',
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );
    final memory = pick(
      transactions: [topsBuy('2025-12-28', price: 200), split],
    );
    expect((memory! as PurchaseMemory).gainPct, closeTo(31, 1e-9));
  });

  test('outra moeda, posição vendida ou curva própria não entram', () {
    for (final asset in [
      topsAsset('WEGE3', price: 131, currency: CurrencyCode.usd),
      topsAsset('WEGE3', price: 131, quantity: 0),
      topsAsset('WEGE3', price: 131, customProductId: 'x'),
      topsAsset('WEGE3', price: 131, assetClass: AssetClass.tesouro),
    ]) {
      expect(pick(transactions: [yearAgo], assets: [asset]), isNull);
    }
  });

  test('compras do mesmo dia são uma lembrança, com o menor ganho', () {
    final both = [yearAgo, topsBuy('2025-12-28', price: 110, id: 'tx2')];
    final memory = pick(transactions: both)! as PurchaseMemory;
    expect(memory.gainPct, closeTo((131 / 110 - 1) * 100, 1e-9));
    expect(pick(transactions: both, seen: {memory.id}), isNull);
    expect(
      pick(
        transactions: [
          yearAgo,
          topsBuy('2025-12-28', price: 140, id: 'tx2'),
        ],
      ),
      isNull,
      reason: 'uma delas ainda perde',
    );
  });

  test('o marco recente vem antes, por até sete dias', () {
    JourneyMemory? of(DateTime date) =>
        pick(pins: [pin(date)], transactions: [yearAgo]);
    expect(of(DateTime.utc(2026, 12, 21)), isA<PinMemory>());
    expect(of(DateTime.utc(2026, 12, 20)), isA<PurchaseMemory>());
    expect(of(DateTime.utc(2026, 12, 31)), isA<PurchaseMemory>());
  });

  test('dispensada não volta', () {
    final pins = [
      pin(DateTime.utc(2026, 12, 23), id: 'a'),
      pin(DateTime.utc(2026, 12, 26), id: 'b'),
    ];
    expect(pick(pins: pins)?.id, 'b');
    expect(pick(pins: pins, seen: {'b'})?.id, 'a');
    expect(
      pick(pins: pins, transactions: [yearAgo], seen: {'a', 'b'}),
      isA<PurchaseMemory>(),
    );
    expect(pick(transactions: [yearAgo], seen: {'bought/tx1/1'}), isNull);
  });

  test('sem a história inteira, nada', () {
    expect(pick(transactions: [yearAgo], complete: false), isNull);
  });
}
