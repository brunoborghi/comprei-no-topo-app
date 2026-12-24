import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_targets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('aporte com separadores brasileiros ou decimal do teclado', () {
    expect(parseContribution('1.050,32'), 1050.32);
    expect(parseContribution('10.50'), 10.5);
    expect(parseContribution('0'), 0);
    for (final value in ['', '1,2,3', '1.1.1', '-5', '1,345', '9' * 310]) {
      expect(parseContribution(value), isNull);
    }
  });

  test('normalização e rateio fecham o total sem incluir classes zeradas', () {
    for (var n = 1; n <= AssetClass.values.length; n++) {
      final weights = {for (final key in AssetClass.values.take(n)) key: 1.0};
      for (final units in [100, 1, 10001, 0]) {
        final result = distributeUnits(weights, units);
        expect(result.values.reduce((a, b) => a + b), units);
        expect(result.values.skip(n), everyElement(0));
        expect(result.values.first, (units / n).ceil());
      }
    }
    expect(distributeUnits({}, 100).values, everyElement(0));
  });
}
