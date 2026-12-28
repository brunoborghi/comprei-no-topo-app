import 'dart:math' as math;

/// Reduz uma série longa ao que cabe na tela, por maior triângulo em três
/// baldes (LTTB): de cada balde fica o ponto que mais muda o desenho, então
/// picos e fundos não somem.
///
/// Devolve os índices mantidos, em ordem. Cada lacuna conserva um índice, para
/// a linha continuar interrompida ali. O primeiro e o último valor de cada
/// trecho sempre ficam.
List<int> cntDownsample(
  int length,
  double? Function(int index) valueAt,
  int target,
) {
  if (length <= target) return [for (var i = 0; i < length; i++) i];
  final values = [for (var i = 0; i < length; i++) valueAt(i)];
  final kept = <int>[];
  var start = 0;
  while (start < length) {
    final gap = values[start] == null;
    var end = start + 1;
    while (end < length && (values[end] == null) == gap) {
      end++;
    }
    if (gap) {
      kept.add(start);
    } else {
      final share = (target * (end - start) / length).round();
      _run(values, start, end, math.max(2, share), kept);
    }
    start = end;
  }
  return kept;
}

void _run(List<double?> values, int start, int end, int target, List<int> out) {
  final count = end - start;
  if (count <= target) {
    for (var i = start; i < end; i++) {
      out.add(i);
    }
    return;
  }
  out.add(start);
  final size = target > 2 ? (count - 2) / (target - 2) : 0.0;
  int edge(int bucket) =>
      math.min(end - 1, start + 1 + (bucket * size).floor());
  var last = start;
  for (var bucket = 0; bucket < target - 2; bucket++) {
    final from = edge(bucket), until = edge(bucket + 1);
    // O balde seguinte entra pela média. No último, é o ponto final.
    final next = math.min(until, end - 1);
    final nextEnd = bucket == target - 3 ? end : edge(bucket + 2);
    var x = 0.0, y = 0.0;
    for (var i = next; i < nextEnd; i++) {
      x += i;
      y += values[i]!;
    }
    x /= nextEnd - next;
    y /= nextEnd - next;
    var best = from, area = -1.0;
    for (var i = from; i < until; i++) {
      final triangle =
          ((last - x) * (values[i]! - values[last]!) -
                  (last - i) * (y - values[last]!))
              .abs();
      if (triangle > area) {
        area = triangle;
        best = i;
      }
    }
    out.add(best);
    last = best;
  }
  out.add(end - 1);
}
