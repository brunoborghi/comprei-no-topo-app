import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_trail_reading.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';

/// A trilha da renda: a média dos proventos recebidos em 12 meses diante de cada
/// degrau. Função pura, sem projeção.
final class IncomeTrail {
  IncomeTrail(JourneyInput input) : _now = input.now {
    for (final point in input.incomeMonths) {
      final index = ManagementReport.monthIndex(point.month);
      if (index == null || index > _current || !point.total.isFinite) continue;
      _months[index] = (_months[index] ?? 0) + point.total;
      if (point.total > 0) _first = math.min(_first ?? index, index);
    }
  }

  static const _window = 12;

  /// Bem menos que um centavo: absorve a soma em ponto flutuante.
  static const _slack = 1e-6;

  final DateTime _now;
  final _months = <int, double>{};
  int? _first;

  int get _current => _now.year * 12 + _now.month - 1;

  /// A média dos 12 meses que terminam em [index]. Divide sempre por 12: com
  /// menos história, a leitura é a mais conservadora.
  double _average(int index) {
    var sum = 0.0;
    for (var i = index - _window + 1; i <= index; i++) {
      sum += _months[i] ?? 0;
    }
    return sum / _window;
  }

  double get averageBrl => _average(_current);

  static bool _covers(double average, IncomeStep step) =>
      average + _slack >= step.monthlyBrl;

  /// Fim do primeiro mês em que a renda média cobriu [step]. O mês corrente
  /// ainda não terminou: vale hoje.
  DateTime? coveredAt(IncomeStep step) {
    final first = _first;
    if (first == null) return null;
    for (var i = first; i <= _current; i++) {
      if (!_covers(_average(i), step)) continue;
      final end = DateTime.utc(i ~/ 12, i % 12 + 2, 0);
      return end.isAfter(_now) ? _now : end;
    }
    return null;
  }

  /// [steps] em ordem crescente de valor, como em [IncomeStep.trail].
  IncomeTrailReading read(List<IncomeStep> steps) {
    final average = averageBrl;
    final last = steps.lastIndexWhere((step) => _covers(average, step));
    return IncomeTrailReading(
      averageBrl: average,
      hasIncome: _first != null,
      lastCovered: last,
      climb: climb(
        average,
        from: last < 0 ? 0 : steps[last].monthlyBrl,
        to: steps.elementAtOrNull(last + 1)?.monthlyBrl,
      ),
      steps: List.unmodifiable([
        for (final (i, step) in steps.indexed)
          _reading(
            step,
            average,
            height(
              step.monthlyBrl,
              least: steps.first.monthlyBrl,
              most: steps.last.monthlyBrl,
            ),
            covered: i <= last,
          ),
      ]),
    );
  }

  IncomeStepReading _reading(
    IncomeStep step,
    double average,
    double height, {
    required bool covered,
  }) {
    final since = coveredAt(step);
    return IncomeStepReading(
      step: step,
      status: covered
          ? IncomeStepStatus.covered
          : since == null
          ? IncomeStepStatus.ongoing
          : IncomeStepStatus.lapsed,
      percent: covered
          ? 100
          : (average / step.monthlyBrl * 100 + _slack).floor().clamp(0, 99),
      coveredAt: since,
      height: height,
    );
  }

  /// Quanto da subida de [from] a [to] a renda já fez. Sem [to], não há subida.
  static double climb(double average, {required double from, double? to}) =>
      to == null || to <= from
      ? 0
      : ((average - from) / (to - from)).clamp(0.0, 1.0);

  /// A posição de [value] entre [least] e [most], em logaritmo. Com um valor só,
  /// o patamar fica no alto.
  static double height(
    double value, {
    required double least,
    required double most,
  }) => most <= least
      ? 1
      : (math.log(value / least) / math.log(most / least)).clamp(0.0, 1.0);
}
