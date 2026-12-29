import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/income_snowball.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/journey_fixture.dart';
import '../../../support/journey_income_fixture.dart';

void main() {
  const magic = MagicNumberService(), snowball = IncomeSnowball(magic);

  test('40 cotas de um Magic Number de 100 são 40%', () {
    final item = snowball
        .read(
          journeyInput(
            income: [
              journeyIncome('2025-01-10', 60),
              journeyIncome('2026-12-10', 40),
              journeyIncome('2026-12-20', 999, status: 'A Receber'),
              journeyIncome('2026-12-10', 999, ticker: 'KNCR11'),
            ],
          ),
          assets: [incomeAsset('MXRF11', quantity: 40)],
        )
        .single;
    expect((item.magicUnits, item.magicPct, item.reached), (100, 40, false));
    // 100 recebidos em toda a história sobre 400 de saldo.
    expect(item.incomePct, closeTo(25, 1e-9));
  });

  test('é o Magic Number do serviço que Independência usa', () {
    final input = journeyInput();
    for (final dy in [3.7, 8.0, 11.9, 13.33]) {
      final asset = incomeAsset('MXRF11', quantity: 37, dy: dy);
      final item = snowball.read(input, assets: [asset]).single;
      expect(item.magicUnits, magic.magicUnits(asset, input.transactions));
      expect(
        item.magicPct / 100,
        asset.quantity / magic.magicUnits(asset, input.transactions),
      );
    }
  });

  test('ordem pelo percentual, com o real acima de 100', () {
    final items = snowball.read(
      journeyInput(),
      assets: [
        incomeAsset('B', quantity: 10),
        incomeAsset('C', quantity: 150),
        incomeAsset('A', quantity: 10),
      ],
    );
    expect([for (final i in items) i.ticker], ['C', 'A', 'B']);
    expect((items.first.magicPct, items.first.reached), (150, true));
  });

  test('fora: inelegível, sem rendimento conhecido e sem saldo', () {
    expect(
      snowball.read(
        journeyInput(),
        assets: [
          incomeAsset('A', dy: null),
          incomeAsset('B', dy: null, totalDividends: 10),
          incomeAsset('C', balance: 0),
        ],
      ),
      isEmpty,
    );
  });

  test('com a lista cortada, vale o total da API', () {
    final item = snowball
        .read(
          journeyInput(
            income: [journeyIncome('2026-12-10', 40)],
            incomeEntriesSince: DateTime.utc(2024),
          ),
          assets: [incomeAsset('MXRF11', quantity: 40)],
          incomeByTicker: {'mxrf11': 200},
        )
        .single;
    expect(item.incomePct, closeTo(50, 1e-9));
  });
}
