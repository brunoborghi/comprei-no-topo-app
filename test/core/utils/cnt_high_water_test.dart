import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CntHighWater? of(List<double?> values) =>
      CntHighWater.of(values.length, (i) => values[i]);

  test('máximo no meio: posição, valor e distância', () {
    final high = of([100, 200, 150])!;
    expect((high.peak, high.top, high.last), (1, 200, 2));
    expect(high.atTop, isFalse);
    expect(high.below(150), 25);
  });

  test('máximo no último ponto', () {
    final high = of([100, 150, 200])!;
    expect(high.atTop, isTrue);
    expect(high.below(200), 0);
  });

  test('máximo no primeiro ponto e empate', () {
    expect(of([200, 150, 100])!.peak, 0);
    expect(of([200, 150, 200])!.atTop, isTrue);
  });

  test('série plana, curta ou sem valor positivo não tem topo', () {
    expect(of([5, 5, 5, 5]), isNull);
    expect(of([1, 2]), isNull);
    expect(of([]), isNull);
    expect(of([-3, -2, -1]), isNull);
  });

  test('lacuna não conta como ponto nem como último valor', () {
    expect(of([1, null, 2]), isNull);
    final high = of([1, null, 3, 2, null, double.nan])!;
    expect((high.peak, high.last), (2, 3));
    expect(of([1, 2, 3, null])!.atTop, isTrue);
  });
}
