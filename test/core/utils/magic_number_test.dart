import 'package:comprei_no_topo_app/core/utils/magic_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cotas para comprar mais uma por mês, para cima', () {
    for (final (yield, units) in [
      (12.0, 100),
      (6.0, 200),
      (7.0, 172),
      (8.7, 138),
      (10.8, 112),
      (1200.0, 1),
      (2400.0, 1),
    ]) {
      expect(magicNumber(yield), units, reason: '$yield%');
    }
    for (final yield in [
      null,
      0.0,
      -3.0,
      double.nan,
      double.infinity,
      5e-324,
    ]) {
      expect(magicNumber(yield), isNull, reason: '$yield');
    }
  });

  test('provento médio por mês', () {
    expect(monthlyIncomePerUnit(160, 9), closeTo(1.2, 1e-9));
    expect(monthlyIncomePerUnit(null, 9), isNull);
    expect(monthlyIncomePerUnit(0, 9), isNull);
    expect(monthlyIncomePerUnit(160, 0), isNull);
  });

  test('dá o mesmo que preço ÷ provento mensal, com o rendimento exato', () {
    const price = 160.0, paid = 13.2;
    expect(magicNumber(paid / price * 100), (price / (paid / 12)).ceil());
    // Arredondado pela fonte, o rendimento muda o resultado.
    expect(magicNumber(8.3), 145);
    expect((price / (paid / 12)).ceil(), 146);
  });
}
