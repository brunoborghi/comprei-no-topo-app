import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Partes somam 1 e ignoram negativo e não finito', () {
    expect(sharesOf([3, 1, -5, double.nan]), [.75, .25, 0, 0]);
    expect(sharesOf([0, 0]), [0, 0]);
  });

  test('Os trechos preenchem a barra, com vão e tamanho mínimo', () {
    final spans = partSpans([.5, 0, .4995, .0005], width: 104, gap: 2, min: 2);
    expect(spans[1], isNull);
    expect(spans.last!.$2, closeTo(104, 1e-9));
    expect(spans.last!.$2 - spans.last!.$1, closeTo(2, 1e-9));
    expect(spans[2]!.$1 - spans[0]!.$2, closeTo(2, 1e-9));
    // Metas que somam 80% deixam o fim vazio. Acima de 100% cabem na barra.
    expect(partSpans([.5, .3], width: 100).last!.$2, closeTo(80, 1e-9));
    expect(partSpans([.9, .6], width: 100).last!.$2, closeTo(100, 1e-9));
    expect(partSpans([], width: 100), isEmpty);
    expect(partSpans([.5, .5], width: 0, gap: 2, min: 2).first, (0.0, 0.0));
  });

  test('Ordem das classes, com as desconhecidas no fim', () {
    expect(inKeyOrder(['z', 'b', 'y', 'a'], (v) => v, ['a', 'b']), [
      'a',
      'b',
      'z',
      'y',
    ]);
  });

  test('Desvio, margem e alcance', () {
    expect(signedPoints(5.84), '+5,8 p.p.');
    expect(signedPoints(-7), '−7,0 p.p.');
    expect(signedPoints(-.01), '0,0 p.p.');
    expect(shortPercent(18.02), '18%');
    expect(shortPercent(18.4), '18,4%');
    expect(withinTolerance(-2.04, 2), isTrue);
    expect(withinTolerance(2.06, 2), isFalse);
    expect(driftReach([1, -9], 2), 9);
    expect(driftReach([1], 2), 4);
    expect(driftReach([0], 0), greaterThan(0));
  });

  test('Lugar na escala e faixa', () {
    expect(scalePosition(15, 10, 20), .5);
    expect(scalePosition(99, 10, 20), 1);
    expect(scalePosition(10, 10, 10), .5);
    const ends = [40.0, 70.0, 100.0];
    expect([-5.0, 39.9, 40.0, 100.0, 140.0].map((v) => bandAt(v, ends)), [
      0,
      0,
      1,
      2,
      2,
    ]);
  });

  test('Distância do máximo em frase', () {
    expect(distanceToMax(88, 100, 'topo'), 'a 12% do topo');
    expect(distanceToMax(100, 100, 'topo'), 'no topo');
    expect(distanceToMax(105.5, 100, 'teto'), '5,5% acima do teto');
    expect(distanceToMax(1, 0, 'topo'), isNull);
  });

  test('Meses em frase', () {
    expect(
      monthsSentence({12, 3, 6, 9}, {}),
      'Paga em março, junho, setembro e dezembro',
    );
    expect(
      monthsSentence({3}, {3, 9, 13}),
      'Paga em março. Previsto para setembro',
    );
    expect(monthsSentence({}, {}), 'Sem pagamento no ano');
    expect(monthStep(10, 9), 1);
    expect(monthStep(10, 25), 3);
    expect(monthStep(1, 25), 12);
  });
}
