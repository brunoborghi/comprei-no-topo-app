import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/utils/cnt_downsample.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uma série que já cabe não muda', () {
    expect(cntDownsample(3, (i) => i * 1.0, 3), [0, 1, 2]);
    expect(cntDownsample(0, (_) => null, 10), isEmpty);
  });

  test('mantém o alvo, a ordem, as pontas, o pico e o fundo', () {
    double value(int i) => i == 2500
        ? 900
        : i == 3700
        ? -900
        : math.sin(i / 90) * 20;
    final kept = cntDownsample(5000, value, 300);
    expect(kept, hasLength(300));
    expect((kept.first, kept.last), (0, 4999));
    expect(kept, containsAll([2500, 3700]));
    for (var i = 1; i < kept.length; i++) {
      expect(kept[i], greaterThan(kept[i - 1]));
    }
  });

  test('cada lacuna continua entre os dois trechos', () {
    double? value(int i) => i >= 400 && i < 480 ? null : i % 13 * 1.0;
    final kept = cntDownsample(1000, value, 100);
    expect(kept, containsAll([0, 399, 400, 480, 999]));
    expect(kept.where((i) => value(i) == null), [400]);
    expect(kept.length, lessThanOrEqualTo(103));
  });

  test('um trecho de um ponto só não some', () {
    double? value(int i) => i == 500 || i < 100 ? 1.0 * i : null;
    expect(cntDownsample(1000, value, 20), contains(500));
  });

  test('pontos em linha reta e alvo mínimo não quebram', () {
    expect(cntDownsample(1000, (i) => 5, 2), [0, 999]);
    expect(cntDownsample(1000, (i) => 5, 3), hasLength(3));
  });
}
