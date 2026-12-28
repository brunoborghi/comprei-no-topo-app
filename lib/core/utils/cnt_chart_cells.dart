import 'dart:math' as math;
import 'dart:ui';

import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';

/// Passo de uma escala de cor de [steps] passos, em faixas iguais de zero a
/// [max]. Nulo sem valor.
int? intensityStep(double? value, double max, int steps) =>
    value == null || !value.isFinite || value <= 0 || max <= 0
    ? null
    : (value / max * steps).ceil().clamp(1, steps) - 1;

/// Passo de uma escala divergente: o do meio é zero e as pontas são ±[range].
int divergingStep(double value, double range, int steps) {
  final middle = (steps - 1) / 2;
  if (!value.isFinite || range <= 0) return middle.round();
  return (middle + value / range * middle).round().clamp(0, steps - 1);
}

enum CellMove { left, right, up, down }

/// A célula vizinha de [from] num sentido: a mais próxima entre as que começam
/// depois dela, com preferência pelas da mesma linha ou coluna. Nula na borda.
int? neighborCell(List<Rect> cells, int from, CellMove move) {
  final origin = cells[from];
  int? best;
  var least = double.infinity;
  for (final (i, cell) in cells.indexed) {
    if (i == from || cell.isEmpty) continue;
    final (ahead, aside) = switch (move) {
      CellMove.left => (
        origin.left - cell.right,
        _apart(origin.top, origin.bottom, cell.top, cell.bottom),
      ),
      CellMove.right => (
        cell.left - origin.right,
        _apart(origin.top, origin.bottom, cell.top, cell.bottom),
      ),
      CellMove.up => (
        origin.top - cell.bottom,
        _apart(origin.left, origin.right, cell.left, cell.right),
      ),
      CellMove.down => (
        cell.top - origin.bottom,
        _apart(origin.left, origin.right, cell.left, cell.right),
      ),
    };
    if (ahead < -.5) continue;
    // Entre vizinhas do mesmo lado, vence a de centro mais alinhado.
    final horizontal = move == CellMove.left || move == CellMove.right;
    final drift = horizontal
        ? (cell.center.dy - origin.center.dy).abs()
        : (cell.center.dx - origin.center.dx).abs();
    final cost = math.max(0, ahead) + aside * 4 + drift * .01;
    if (cost < least) {
      least = cost;
      best = i;
    }
  }
  return best;
}

/// Distância entre dois intervalos. Zero quando se cruzam.
double _apart(double a0, double a1, double b0, double b1) =>
    math.max(0, math.max(b0 - a1, a0 - b1));

/// O par em palavras: "FIIs e Ações BR andam juntos na maior parte do tempo
/// (0,72)".
String correlationSentence(String a, String b, double? value) {
  if (value == null || !value.isFinite) {
    return 'Ainda não há meses em comum para comparar $a e $b';
  }
  // O limite vale para o número mostrado: 0,70 é sempre a mesma frase.
  final shown = (value * 100).round();
  final reading = shown > 70
      ? 'andam juntos na maior parte do tempo'
      : shown >= 30
      ? 'têm alguma relação'
      : shown >= -30
      ? 'são independentes'
      : 'andam em sentidos opostos';
  return '$a e $b $reading (${CntFormat.decimal(value)})';
}

/// Pares do triângulo inferior, sem a diagonal, linha por linha.
List<(int row, int column)> correlationPairs(int count) => [
  for (var row = 1; row < count; row++)
    for (var column = 0; column < row; column++) (row, column),
];

/// Posições de [pairs], da maior correlação para a menor. Sem valor, no fim.
List<int> rankedPairs(
  List<(int, int)> pairs,
  double? Function(int row, int column) value,
) {
  double at(int i) {
    final v = value(pairs[i].$1, pairs[i].$2);
    return v == null || !v.isFinite ? double.negativeInfinity : v;
  }

  return [for (var i = 0; i < pairs.length; i++) i]..sort((a, b) {
    final order = at(b).compareTo(at(a));
    return order != 0 ? order : a.compareTo(b);
  });
}

/// Começo e fim de cada barra em cascata. Valor nulo é um total: vai de zero ao
/// acumulado.
List<({double from, double to})> waterfallSpans(List<double?> values) {
  var running = 0.0;
  return [
    for (final value in values)
      if (value == null)
        (from: 0.0, to: running)
      else
        (from: running, to: running += value),
  ];
}
