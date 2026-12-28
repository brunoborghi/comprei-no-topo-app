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

  group('datas e fases', () {
    CntHighWater? dated(List<double?> values) => CntHighWater.of(
      values.length,
      (i) => values[i],
      date: (i) => DateTime(2026, i + 2, 0),
    );

    test('série plana', () => expect(dated([5, 5, 5]), isNull));

    test('máximo no último ponto', () {
      final high = dated([100, 90, 110, 120])!;
      expect((high.distance, high.days), (0, 0));
      expect(high.worst, closeTo(10, .001));
      // O topo se renova desde março, e não só em abril.
      expect(high.since, DateTime(2026, 3, 31));
    });

    test('máximo no primeiro ponto', () {
      final high = dated([200, 100, 150])!;
      expect((high.distance, high.worst), (25, 50));
      expect(high.since, DateTime(2026, 1, 31));
      // De 31 de janeiro a 31 de março.
      expect(high.days, 59);
    });

    test('série com lacuna', () {
      final high = dated([100, null, 200, 150, null])!;
      expect((high.last, high.days), (3, 30));
      expect(high.phases[1], isNull);
      expect(high.phases[4], isNull);
    });

    test('um ponto', () => expect(dated([100]), isNull));

    test('sem datas, não conta dias', () {
      final high = of([100, 200, 150])!;
      expect((high.days, high.since), (null, null));
    });

    test('as cinco fases', () {
      const p = CntSummitPhase.values;
      final [newTop, euphoria, top, regret, patience] = p;
      expect(of([10, 12, 11, 11, 12.5, 13, 14, 13, 20, 19])!.phases, [
        top,
        top,
        regret,
        patience,
        top,
        top,
        euphoria,
        regret,
        newTop,
        regret,
      ]);
    });

    test('a lacuna encerra a sequência da euforia', () {
      const top = CntSummitPhase.top;
      expect(of([1, 2, 3, null, 4, 5, 6])!.phases, [
        top,
        top,
        top,
        null,
        top,
        top,
        CntSummitPhase.newTop,
      ]);
    });
  });
}
