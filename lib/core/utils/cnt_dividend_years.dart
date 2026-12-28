import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:equatable/equatable.dart';

/// Proventos de um ano, por ação ou cota.
final class CntDividendYear extends Equatable {
  const CntDividendYear(
    this.year,
    this.paid, {
    this.expected,
    this.open = false,
  });

  final int year;

  /// Nulo quando a fonte não tem o ano. Zero é um ano sem provento.
  final double? paid;

  /// O que ainda falta pagar no ano corrente.
  final double? expected;

  /// O ano corrente. Não entra no crescimento.
  final bool open;

  double get received => _valid(paid) ?? 0;
  double get pending => _valid(expected) ?? 0;
  bool get known => _valid(paid) != null || pending > 0;
  double get total => received + pending;

  static double? _valid(double? value) =>
      value != null && value.isFinite && value >= 0 ? value : null;

  @override
  List<Object?> get props => [year, paid, expected, open];
}

/// Os [count] anos mais recentes, seguidos. O que falta no meio entra vazio.
List<CntDividendYear> dividendYears(
  Iterable<CntDividendYear> years, {
  int count = 5,
}) {
  final byYear = {for (final year in years) year.year: year};
  final known = [
    for (final year in byYear.values)
      if (year.known) year.year,
  ]..sort();
  if (known.isEmpty) return const [];
  final last = known.last;
  return [
    for (
      var year = known.firstWhere((year) => year > last - count);
      year <= last;
      year++
    )
      byYear[year] ?? CntDividendYear(year, null),
  ];
}

/// O crescimento composto por ano da frase de [dividendYearsReadout].
({double? pct, int years}) dividendGrowth(Iterable<CntDividendYear> years) {
  final closed = _closedTotals(years).skipWhile((v) => v == null || v <= 0);
  final span = closed.length - 1;
  return (
    pct: span < 1 ? null : annualGrowth(closed.first, closed.last, span),
    years: span,
  );
}

List<double?> _closedTotals(Iterable<CntDividendYear> years) => [
  for (final year in dividendYears(years.where((y) => !y.open), count: 6))
    year.known ? year.total : null,
];

/// A frase do crescimento, só com anos fechados: até cinco intervalos.
CntReadout dividendYearsReadout(
  Iterable<CntDividendYear> years, {
  String unit = 'ação',
}) => dividendLadderReadout(_closedTotals(years), unit: unit);

/// Parte de [earnings] que virou [dividends], em porcento, os dois por ação.
/// Nula com prejuízo ou sem um dos dois.
double? payoutPct(double? dividends, double? earnings) =>
    dividends != null &&
        earnings != null &&
        dividends.isFinite &&
        earnings.isFinite &&
        dividends >= 0 &&
        earnings > 0
    ? dividends / earnings * 100
    : null;
