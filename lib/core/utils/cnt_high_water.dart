/// O maior valor de uma série e a distância até ele.
class CntHighWater {
  const CntHighWater._({
    required this.peak,
    required this.top,
    required this.last,
    required this.atTop,
  });

  /// Nulo com menos de três valores conhecidos, com a série plana e quando o
  /// maior valor não é positivo: nesses casos não há topo a medir.
  static CntHighWater? of(int count, double? Function(int index) value) {
    int? peak;
    var last = 0, known = 0;
    double top = 0, low = double.infinity;
    for (var i = 0; i < count; i++) {
      final v = value(i);
      if (v == null || !v.isFinite) continue;
      known++;
      last = i;
      if (v < low) low = v;
      // Empate: vale o mais recente.
      if (peak == null || v >= top) {
        peak = i;
        top = v;
      }
    }
    if (peak == null || known < 3 || low == top || top <= 0) return null;
    return CntHighWater._(
      peak: peak,
      top: top,
      last: last,
      atTop: peak == last,
    );
  }

  /// Posição do maior valor.
  final int peak;
  final double top;

  /// Posição do último valor conhecido.
  final int last;
  final bool atTop;

  /// Quanto [value] está abaixo do topo, em porcento do topo.
  double below(double value) => (1 - value / top) * 100;
}
