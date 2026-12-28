import 'dart:ui';

import 'package:comprei_no_topo_app/core/utils/cnt_chart_cells.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('intensidade em faixas iguais, sem passo para zero', () {
    expect(intensityStep(.01, 70, 7), 0);
    expect(intensityStep(10, 70, 7), 0);
    expect(intensityStep(10.1, 70, 7), 1);
    expect(intensityStep(70, 70, 7), 6);
    expect(intensityStep(900, 70, 7), 6);
    for (final value in [null, 0.0, -3.0, double.nan]) {
      expect(intensityStep(value, 70, 7), isNull);
    }
    expect(intensityStep(1, 0, 7), isNull);
  });

  test('divergente: zero no meio e as pontas simétricas', () {
    expect(divergingStep(0, 1, 7), 3);
    expect(divergingStep(-1, 1, 7), 0);
    expect(divergingStep(1, 1, 7), 6);
    expect(divergingStep(9, 3, 7), 6);
    expect(divergingStep(double.nan, 3, 7), 3);
    for (final v in [.2, .4, .72, .9]) {
      expect(divergingStep(v, 1, 7) + divergingStep(-v, 1, 7), 6);
    }
  });

  test('a frase segue o número mostrado', () {
    String read(double? v) => correlationSentence('FIIs', 'Ações BR', v);
    expect(
      read(.72),
      'FIIs e Ações BR andam juntos na maior parte do tempo (0,72)',
    );
    expect(read(.704), 'FIIs e Ações BR têm alguma relação (0,70)');
    expect(read(.3), contains('têm alguma relação'));
    expect(read(.29), contains('são independentes'));
    expect(read(-.3), 'FIIs e Ações BR são independentes (−0,30)');
    expect(read(-.31), contains('andam em sentidos opostos'));
    expect(read(null), startsWith('Ainda não há meses em comum'));
  });

  test('pares do triângulo inferior e a ordem da lista', () {
    final pairs = correlationPairs(3);
    expect(pairs, [(1, 0), (2, 0), (2, 1)]);
    const values = {(1, 0): -.5, (2, 1): .8};
    expect(rankedPairs(pairs, (a, b) => values[(a, b)]), [2, 0, 1]);
    expect(correlationPairs(1), isEmpty);
  });

  test('cada barra da cascata começa onde a anterior terminou', () {
    expect(waterfallSpans([100, 30, -50, null, -100, null]), [
      (from: 0.0, to: 100.0),
      (from: 100.0, to: 130.0),
      (from: 130.0, to: 80.0),
      (from: 0.0, to: 80.0),
      (from: 80.0, to: -20.0),
      (from: 0.0, to: -20.0),
    ]);
  });

  test('as setas andam na grade e param na borda', () {
    final cells = [
      for (var row = 0; row < 3; row++)
        for (var column = 0; column < 3; column++)
          Rect.fromLTWH(column * 12, row * 12, 10, 10),
    ];
    expect(neighborCell(cells, 4, CellMove.left), 3);
    expect(neighborCell(cells, 4, CellMove.right), 5);
    expect(neighborCell(cells, 4, CellMove.up), 1);
    expect(neighborCell(cells, 4, CellMove.down), 7);
    expect(neighborCell(cells, 0, CellMove.left), isNull);
    expect(neighborCell(cells, 8, CellMove.down), isNull);
  });
}
