import 'package:comprei_no_topo_app/features/insights/presentation/copy/thesis_copy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('o peso do ativo é dito só quando se conhece', () {
    expect(EarningsCopy.weight(8), 'Pesa 8% da sua carteira.');
    expect(EarningsCopy.weight(12.84), 'Pesa 12,8% da sua carteira.');
    expect(EarningsCopy.weight(.05), 'Pesa 0,1% da sua carteira.');
    expect(EarningsCopy.weight(.01), 'Pesa menos de 0,1% da sua carteira.');
    for (final unknown in [null, 0.0, -1.0, double.nan, double.infinity]) {
      expect(EarningsCopy.weight(unknown), isNull);
    }
  });
}
