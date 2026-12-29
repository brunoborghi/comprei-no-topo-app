import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:equatable/equatable.dart';

/// Fechamentos de meses seguidos que cumprem uma condição.
final class ClosingRun extends Equatable {
  const ClosingRun(this.closings);

  /// Nunca vazio.
  final List<MonthClosing> closings;

  String get start => closings.first.month;
  int get length => closings.length;

  /// Quando os [count] primeiros meses ficaram fechados. Um mês anterior pode
  /// ter sido fechado depois: vale a última data. Nulo se falta alguma.
  DateTime? completedAt(int count) {
    DateTime? last;
    for (final closing in closings.take(count)) {
      final date = closing.closedAt;
      if (date == null) return null;
      if (last == null || date.isAfter(last)) last = date;
    }
    return last;
  }

  @override
  List<Object?> get props => [closings];
}

bool closingAny(MonthClosing _) => true;
bool closingBalanced(MonthClosing closing) => closing.record.balanced == true;
bool closingTaxClear(MonthClosing closing) =>
    closing.record.tax?.clear ?? false;

/// As sequências dos fechamentos em que [test] vale, da mais antiga à mais
/// recente. Um mês não fechado, ou sem o dado, interrompe.
List<ClosingRun> closingRuns(
  Iterable<MonthClosing> closings,
  bool Function(MonthClosing closing) test,
) {
  final sorted = [
    for (final closing in closings)
      if (ClosingMonths.index(closing.month) case final index?
          when test(closing))
        (index, closing),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  final runs = <ClosingRun>[];
  var run = <MonthClosing>[];
  int? last;
  for (final (index, closing) in sorted) {
    if (last != null && index != last + 1) {
      runs.add(ClosingRun(List.unmodifiable(run)));
      run = [];
    }
    run.add(closing);
    last = index;
  }
  if (run.isNotEmpty) runs.add(ClosingRun(List.unmodifiable(run)));
  return List.unmodifiable(runs);
}

/// A sequência de hoje. Um mês que ainda pode ser fechado não a encerra.
ClosingRun? currentClosingRun(
  List<MonthClosing> closings,
  bool Function(MonthClosing closing) test,
  DateTime now,
) {
  final last = closingRuns(closings, test).lastOrNull;
  if (last == null) return null;
  final closed = {for (final closing in closings) closing.month};
  final latest = ClosingMonths.latest(now);
  for (
    var i = ClosingMonths.index(last.closings.last.month)! + 1;
    i <= latest;
    i++
  ) {
    final month = ClosingMonths.key(i);
    if (closed.contains(month) || !ClosingMonths.allows(month, now)) {
      return null;
    }
  }
  return last;
}
