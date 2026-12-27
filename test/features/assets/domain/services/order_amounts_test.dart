import 'package:comprei_no_topo_app/features/assets/domain/services/order_amounts.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:test/test.dart';

void main() {
  test('preço e quantidade mantêm a escala até o bruto em centavos', () {
    String gross(String q, String p) =>
        OrderAmounts.gross(q, p, CurrencyCode.brl);
    expect(gross('2,5', '12.346'), '30,86');
    expect(gross('1', '1,015'), '1,02');
    expect(gross('1', '1,005'), '1,00');
    expect(gross('1.234,50', '0,0025'), '3,09');
    expect(gross('0,00000001', '1234567,891234'), '0,01');
    expect(gross('3', '0.3349'), '1,00');
    expect(OrderAmounts.brl('1.250,505'), 1250.50);
    expect(OrderAmounts.brl('1.250'), 1250);
    expect(OrderAmounts.number('1.250'), 1.25);
    expect(OrderAmounts.brl('0,125'), 0.12);
    expect(OrderAmounts.brl('0.135'), 0.14);
    expect(OrderAmounts.gross('3', '40', CurrencyCode.usd), isEmpty);
  });
  test(
    'não converte entradas malformadas, infinitas ou com perda de precisão',
    () {
      for (final raw in [
        '',
        'NaN',
        '-1',
        '1,2,3',
        '1e5',
        'Infinity',
        '9' * 513,
        '9007199254740993',
      ]) {
        expect(OrderAmounts.number(raw), isNull, reason: raw);
      }
      expect(OrderAmounts.plain(1e-8), '0.00000001');
      expect(OrderAmounts.number(OrderAmounts.plain(1e-8)), 1e-8);
      expect(OrderAmounts.brl('9007199254740993,01'), isNull);
      expect(OrderAmounts.brl('0'), 0);
    },
  );
}
