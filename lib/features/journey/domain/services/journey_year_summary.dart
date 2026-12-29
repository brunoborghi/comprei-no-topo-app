import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_year.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_engine.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';

/// Os números de [year], só com o que a carteira já trouxe. Com [topsKnown], as
/// velas já chegaram e os marcos de topos em [pins] estão completos.
JourneyYear summarizeYear(
  JourneyInput input,
  List<JourneyPin> pins,
  int year, {
  bool topsKnown = false,
}) {
  final now = input.now;
  final open = year == now.year;

  // Aportes. Sem nenhuma entrada em toda a história, a origem não as informa.
  final flows = [
    for (final point in input.balances)
      if (_monthOf(point.month, year) case final month?)
        (month: month, value: point.contribution ?? 0),
  ];
  final informed =
      flows.isNotEmpty &&
      input.balances.any((point) => (point.contribution ?? 0) > 0);
  final contributions = flows.where((flow) => flow.value > 0);

  // Compras.
  final bought = <String, int>{};
  var purchases = 0;
  for (final (day, tx) in input.settled) {
    if (day.year != year || tx.type != TransactionType.compra) continue;
    purchases++;
    final ticker = (tx.ticker ?? '').trim().toUpperCase();
    if (ticker.isNotEmpty) bought[ticker] = (bought[ticker] ?? 0) + 1;
  }
  final mostBought = _largest(bought);

  // Proventos.
  final income = List<double?>.filled(12, null);
  for (final point in input.incomeMonths) {
    final month = _monthOf(point.month, year);
    if (month == null || !point.total.isFinite || point.total <= 0) continue;
    if (open && month > now.month) continue;
    income[month - 1] = (income[month - 1] ?? 0) + point.total;
  }
  final total = income.fold(0.0, (sum, value) => sum + (value ?? 0));
  int? best;
  for (final (i, value) in income.indexed) {
    if (value != null && (best == null || value > income[best - 1]!)) {
      best = i + 1;
    }
  }
  final paid = <String, double>{};
  var paidTotal = 0.0;
  if (input.hasIncomeEntriesOf(year)) {
    for (final entry in input.received) {
      if (entry.day.year != year) continue;
      paidTotal += entry.totalBrl;
      if (entry.ticker.isEmpty) continue;
      paid[entry.ticker] = (paid[entry.ticker] ?? 0) + entry.totalBrl;
    }
  }
  final payer = paidTotal > 0 ? _largest(paid) : null;

  // Topos.
  final known = JourneyEngine.balances(input.balances)
      .where((point) => point.index ~/ 12 <= year);
  final last = known.where((point) => point.index ~/ 12 == year).lastOrNull;
  final highest = known.isEmpty
      ? null
      : known.reduce((a, b) => b.wealth > a.wealth ? b : a);
  final wealth = List<double?>.filled(12, null);
  final summits = <int>{};
  for (final point in known.where((point) => point.index ~/ 12 == year)) {
    wealth[point.index % 12] = point.wealth;
    if (point.summit) summits.add(point.index % 12 + 1);
  }

  final overcome = [
    if (topsKnown)
      for (final pin in pins)
        if (pin.kind == JourneyKind.topOvercome && pin.date.year == year) pin,
  ];

  final start = pins.where((pin) => pin.kind == JourneyKind.start).firstOrNull;
  final end = open ? now : DateTime.utc(year, 12, 31);
  return JourneyYear(
    year: year,
    open: open,
    monthsElapsed: open
        ? now.month
        : year < now.year
        ? 12
        : 0,
    contributionMonths: informed
        ? Set.unmodifiable({for (final flow in contributions) flow.month})
        : null,
    contributionsBrl: informed
        ? contributions.fold<double>(0, (sum, flow) => sum + flow.value)
        : null,
    purchases: purchases,
    mostBought: mostBought == null
        ? null
        : (ticker: mostBought.key, purchases: mostBought.value),
    incomeBrl: total > 0 ? total : null,
    incomeByMonth: List.unmodifiable(income),
    incomeGrowthPct: total > 0 ? _incomeGrowth(input, year, total) : null,
    bestIncomeMonth: best,
    topPayer: payer?.key,
    topPayerSharePct: payer == null ? null : payer.value / paidTotal * 100,
    summitMonths: Set.unmodifiable(summits),
    fromSummitPct: last == null || highest == null || highest.wealth <= 0
        ? null
        : (1 - last.wealth / highest.wealth) * 100,
    summitMonth: last == null || highest!.index ~/ 12 != year
        ? null
        : highest.index % 12 + 1,
    wealthByMonth: List.unmodifiable(wealth),
    investingYears: start == null
        ? 0
        : JourneyEngine.monthsBetween(start.date, end) ~/ 12,
    pins: List.unmodifiable(pins.where((pin) => pin.date.year == year)),
    topsOvercome: topsKnown ? overcome.length : null,
    longestCrossing: overcome.isEmpty
        ? null
        : overcome.reduce((a, b) => (b.count ?? 0) > (a.count ?? 0) ? b : a),
  );
}

/// Contra o ano anterior. Um ano aberto é comparado até o mesmo dia, como em
/// Proventos: meio ano contra um inteiro pareceria queda.
double? _incomeGrowth(JourneyInput input, int year, double total) {
  final now = input.now;
  final double current, previous;
  if (year == now.year) {
    if (!input.hasIncomeEntriesOf(year - 1)) return null;
    double until(int year) => input.received
        .where(
          (entry) =>
              entry.day.year == year &&
              (entry.day.month < now.month ||
                  entry.day.month == now.month && entry.day.day <= now.day),
        )
        .fold(0, (sum, entry) => sum + entry.totalBrl);
    current = until(year);
    previous = until(year - 1);
  } else {
    current = total;
    previous = input.incomeMonths
        .where((point) => _monthOf(point.month, year - 1) != null)
        .fold(0, (sum, point) => sum + point.total);
  }
  if (current <= 0 || previous <= 0) return null;
  final growth = (current / previous - 1) * 100;
  return growth.isFinite ? growth : null;
}

/// O mês de 1 a 12 de `AAAA-MM`, quando é de [year].
int? _monthOf(String month, int year) {
  final index = ManagementReport.monthIndex(month);
  return index == null || index ~/ 12 != year ? null : index % 12 + 1;
}

/// A maior soma. No empate, a ordem alfabética.
MapEntry<String, T>? _largest<T extends num>(Map<String, T> totals) {
  MapEntry<String, T>? best;
  for (final entry in totals.entries) {
    if (best == null ||
        entry.value > best.value ||
        entry.value == best.value && entry.key.compareTo(best.key) < 0) {
      best = entry;
    }
  }
  return best;
}
