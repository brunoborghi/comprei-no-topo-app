/// Fase de um ponto em relação ao topo da série até ali. A ordem é a de
/// precedência: um ponto que cabe em mais de uma fica com a primeira.
enum CntSummitPhase {
  /// O maior valor de toda a série.
  newTop('Novo topo'),

  /// Terceira renovação seguida do máximo, ou mais.
  euphoria('Euforia'),

  /// Era o máximo e foi superado depois.
  top('Topo'),

  /// Abaixo do máximo e caindo.
  regret('Arrependimento'),

  /// Abaixo do máximo e subindo ou parado.
  patience('Paciência');

  const CntSummitPhase(this.label);
  final String label;
}

/// O maior valor de uma série e a distância até ele.
class CntHighWater {
  const CntHighWater._({
    required this.peak,
    required this.top,
    required this.last,
    required this.value,
    required this.atTop,
    required this.distance,
    required this.worst,
    required this.days,
    required this.since,
    required this.date,
    required this.phases,
  });

  /// Nulo com menos de três valores conhecidos, com a série plana e quando o
  /// maior valor não é positivo: nesses casos não há topo a medir. [date] diz
  /// quando cada ponto ocorreu, para contar o tempo desde o topo.
  static CntHighWater? of(
    int count,
    double? Function(int index) value, {
    DateTime? Function(int index)? date,
  }) {
    final phases = List<CntSummitPhase?>.filled(count, null);
    int? peak, previous;
    var known = 0, renewals = 0, run = 0;
    double top = 0, low = double.infinity, worst = 0, lastValue = 0;
    for (var i = 0; i < count; i++) {
      final v = value(i);
      if (v == null || !v.isFinite) continue;
      known++;
      if (v < low) low = v;
      // A sequência de renovações é de pontos vizinhos: a lacuna a encerra.
      renewals = peak != null && v > top && previous == i - 1
          ? renewals + 1
          : 0;
      // Empate: vale o mais recente.
      if (peak == null || v >= top) {
        if (peak == null || peak != previous) run = i;
        peak = i;
        top = v;
        phases[i] = renewals >= 3
            ? CntSummitPhase.euphoria
            : CntSummitPhase.top;
      } else {
        if (top > 0) worst = _max(worst, (1 - v / top) * 100);
        phases[i] = v < lastValue
            ? CntSummitPhase.regret
            : CntSummitPhase.patience;
      }
      previous = i;
      lastValue = v;
    }
    if (peak == null || known < 3 || low == top || top <= 0) return null;
    phases[peak] = CntSummitPhase.newTop;
    final last = previous!, atTop = peak == last;
    final from = date?.call(peak), to = date?.call(last);
    return CntHighWater._(
      peak: peak,
      top: top,
      last: last,
      value: lastValue,
      atTop: atTop,
      distance: (1 - lastValue / top) * 100,
      worst: worst,
      // Em UTC, o horário de verão não encurta um dia.
      days: from == null || to == null
          ? null
          : _day(to).difference(_day(from)).inDays,
      since: atTop ? date?.call(run) : from,
      date: from,
      phases: List.unmodifiable(phases),
    );
  }

  static double _max(double a, double b) => a > b ? a : b;
  static DateTime _day(DateTime at) => DateTime.utc(at.year, at.month, at.day);

  /// Posição do maior valor.
  final int peak;
  final double top;

  /// Posição do último valor conhecido.
  final int last;

  /// O último valor conhecido.
  final double value;
  final bool atTop;

  /// Quanto o último valor está abaixo do topo, e quanto a série já esteve
  /// abaixo do topo de cada momento. Em porcento do topo.
  final double distance, worst;

  /// Dias entre o topo e o último valor. Nulo sem datas.
  final int? days;

  /// No topo, o começo da sequência de máximos até o último valor. Fora dele,
  /// a data do topo. Nulo sem datas.
  final DateTime? since;

  /// Quando o topo ocorreu.
  final DateTime? date;

  /// Uma por ponto. Nula na lacuna.
  final List<CntSummitPhase?> phases;

  /// Quanto [value] está abaixo do topo, em porcento do topo.
  double below(double value) => (1 - value / top) * 100;
}
