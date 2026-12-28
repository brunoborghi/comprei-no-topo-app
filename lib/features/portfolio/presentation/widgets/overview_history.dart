import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';

import '../../domain/entities/benchmark_history.dart';
import '../../domain/entities/management_report.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';

/// Both views share the same calendar window. Only a contiguous run may be
/// drawn as a line. A missing month ends the run, never a zero-value point.
class OverviewHistory {
  static ({
    List<BenchmarkReturnPoint> points,
    Set<BenchmarkSeriesKey> available,
  })
  compare(
    ManagementWindow window,
    ReturnReport? report,
    Set<BenchmarkSeriesKey> selected, {
    BenchmarkHistory history = const {},
  }) {
    final indices = <BenchmarkSeriesKey, Map<String, double>>{
      BenchmarkSeriesKey.cdi: {
        for (final point in report?.portfolio?.points ?? const <ReturnPoint>[])
          if ((point.input.month, point.input.cdiPct)
              case (final month?, final value?) when value > -100)
            month: value,
      },
      BenchmarkSeriesKey.ipca: {
        for (final month
            in report?.management.daily?.months ?? const <ManagementMonth>[])
          if (month.ipcaPct case final value? when value > -100)
            month.month: value,
      },
    };
    if (window.daily) {
      for (final key in BenchmarkSeriesKey.values) {
        final index = history[key.symbol];
        if (index != null && index.currency == key.currency) {
          indices[key] = index.returnsPct;
        }
      }
    }
    final months = window.months;
    bool matches(BenchmarkSeriesKey key, ManagementMonth m) =>
        m.available &&
        (key.symbol == null || !m.provisional) &&
        indices[key]!.containsKey(m.month);
    final available = {
      for (final e in indices.entries)
        if (months.any((m) => matches(e.key, m))) e.key,
    };
    final active = available.intersection(selected);
    final result = <BenchmarkReturnPoint>[];
    // Use the latest continuous common interval. Never bridge a missing rate.
    var end = months.length - 1, start = 0;
    if (active.isNotEmpty) {
      bool common(int i) => active.every((b) => matches(b, months[i]));
      while (end >= 0 && !common(end)) {
        end--;
      }
      start = end;
      while (start > 0 && common(start - 1)) {
        start--;
      }
      if (end < 0) return (points: result, available: available);
    }
    var personal = 1.0;
    final factors = {for (final b in active) b: 1.0};
    for (var i = start; i <= end; i++) {
      final m = months[i];
      final rate = m.returnPct;
      if (!m.available || rate == null) break;
      personal *= 1 + rate / 100;
      final value = active.isEmpty
          ? window.accumulated[i]
          : (personal - 1) * 100;
      if (value == null || !value.isFinite) break;
      double link(BenchmarkSeriesKey b) {
        if (!active.contains(b)) return double.nan;
        final factor = factors[b]! * (1 + indices[b]![m.month]! / 100);
        factors[b] = factor;
        return (factor - 1) * 100;
      }

      result.add(
        BenchmarkReturnPoint(
          label: CntFormat.monthKey(m.month),
          personalPct: value,
          cdiPct: link(BenchmarkSeriesKey.cdi),
          ipcaPct: link(BenchmarkSeriesKey.ipca),
          ibovPct: link(BenchmarkSeriesKey.ibov),
          ifixPct: link(BenchmarkSeriesKey.ifix),
          sp500Pct: link(BenchmarkSeriesKey.sp500),
          additional: {
            for (final key in active)
              if (key.symbol != null &&
                  key != BenchmarkSeriesKey.ibov &&
                  key != BenchmarkSeriesKey.ifix &&
                  key != BenchmarkSeriesKey.sp500)
                key: link(key),
          },
        ),
      );
    }
    return (points: result, available: available);
  }

  static List<WealthPoint> balances(
    List<MonthlyWealthPointEntity> history,
    ReturnReport? report,
    int? limit, {
    ({String month, double balance, double invested})? current,
    bool omitCurrent = false,
  }) {
    // The month's external flow. A withdrawal is not a contribution.
    final flows = {
      for (final point in report?.portfolio?.points ?? const <ReturnPoint>[])
        if ((point.input.month, point.input.flow)
            case (final month?, final flow?) when flow > 0)
          month: flow,
    };
    final byMonth = {
      for (final p in history)
        p.month: WealthPoint(
          label: CntFormat.monthKey(p.label),
          wealth: p.wealthBrl,
          invested: p.investedBrl,
          contribution: flows[p.month],
        ),
    };
    for (final point in report?.portfolio?.points ?? const <ReturnPoint>[]) {
      final input = point.input;
      final month = input.month, capital = input.capital;
      if (month == null ||
          ManagementReport.monthIndex(month) == null ||
          capital == null) {
        continue;
      }
      byMonth.putIfAbsent(
        month,
        () => WealthPoint(
          label: CntFormat.monthKey(month),
          wealth: input.balance,
          invested: capital,
          contribution: flows[month],
        ),
      );
    }
    // A position without a price would draw a loss that never happened.
    if (omitCurrent && current != null) byMonth.remove(current.month);
    final keys = byMonth.keys.toList()..sort();
    // Only the provisional point may follow live quotes from the overview.
    final last = report?.management.daily?.months.lastOrNull;
    final through = report?.through;
    if (current != null &&
        current.balance.isFinite &&
        current.balance > 0 &&
        current.invested.isFinite &&
        keys.lastOrNull == current.month &&
        through != null &&
        through.startsWith('${current.month}-') &&
        last != null &&
        last.month == current.month &&
        last.provisional) {
      byMonth[current.month] = WealthPoint(
        label: byMonth[current.month]!.label,
        wealth: current.balance,
        invested: current.invested,
        contribution: flows[current.month],
      );
    }
    return keys.reversed
        .take(limit ?? keys.length)
        .map((k) => byMonth[k]!)
        .toList()
        .reversed
        .toList();
  }

  /// "5,2% abaixo do topo de R\$ 299,9 mil", over the same series as the chart.
  /// Without the amount when [masked]. Null when there is no peak to compare.
  static String? belowPeak(List<WealthPoint> points, {bool masked = false}) {
    final high = CntHighWater.of(points.length, (i) => points[i].wealth);
    if (high == null) return null;
    if (high.atTop) return 'No topo da carteira';
    final below = CntFormat.percent(
      high.below(points[high.last].wealth!),
      decimals: 1,
    );
    return masked
        ? '$below abaixo do topo'
        : '$below abaixo do topo de ${CntFormat.brlWords(high.top)}';
  }

  const OverviewHistory(this.wealth, this.returns, this.months);
  final List<WealthPoint> wealth;
  final List<BenchmarkReturnPoint> returns;
  final int months;

  String coverage({required bool performance}) {
    final labels = performance
        ? returns.map((p) => p.label)
        : wealth.map((p) => p.label);
    if (labels.length < 2) {
      return 'Histórico insuficiente para o período selecionado.';
    }
    final period = '${labels.first} – ${labels.last}';
    final base = performance
        ? 'Série legada · retorno em % no período'
        : 'Histórico mensal de patrimônio e valor investido em R\$';
    final note = labels.length < months
        ? ' · Cobertura parcial (${labels.length} de $months meses)'
        : '';
    return '$base · $period$note';
  }

  factory OverviewHistory.select(
    List<MonthlyWealthPointEntity> balances,
    List<MonthlyProfitabilityPointEntity> performance, {
    int? limit,
  }) {
    final dates = <int>{};
    int? index(String month) {
      if (!RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(month)) return null;
      final key =
          int.parse(month.substring(0, 4)) * 12 + int.parse(month.substring(5));
      dates.add(key);
      return key;
    }

    final amounts = <int, MonthlyWealthPointEntity>{};
    final rates = <int, MonthlyProfitabilityPointEntity>{};
    for (final p in balances) {
      final key = index(p.month);
      if (key != null && p.wealthBrl.isFinite && p.investedBrl.isFinite) {
        amounts[key] = p;
      }
    }
    for (final p in performance) {
      final key = index(p.month);
      if (key != null && p.portfolioTwrPct.isFinite && p.cdiTwrPct.isFinite) {
        rates[key] = p;
      }
    }
    if (dates.isEmpty) return const OverviewHistory([], [], 0);
    final keys = dates.toList()..sort();
    final end = keys.last;
    final months = limit ?? (end - keys.first + 1);
    List<T> latest<T extends Object>(Map<int, T> values) {
      final result = <T>[];
      for (var month = end; month > end - months; month--) {
        final value = values[month];
        if (value != null) {
          result.add(value);
        } else if (result.isNotEmpty) {
          break;
        }
      }
      return result.reversed.toList();
    }

    final wealth = [
      for (final p in latest(amounts))
        WealthPoint(
          label: CntFormat.monthKey(p.label),
          wealth: p.wealthBrl,
          invested: p.investedBrl,
        ),
    ];
    final points = latest(rates);
    final returns = <BenchmarkReturnPoint>[];
    if (points.isNotEmpty) {
      final first = points.first;
      // A legacy point is the cumulative return at month-end. The denominator
      // for a shorter window is the previous close, never the first close shown.
      final start = index(first.month)!;
      final previous = rates[start - 1];
      double rebase(double value, double? base) =>
          base == null ? value : ((100 + value) / (100 + base) - 1) * 100;
      final atOrigin = start == keys.first;
      if ((atOrigin || previous != null) &&
          (previous?.portfolioTwrPct ?? 0) > -100 &&
          (previous?.cdiTwrPct ?? 0) > -100 &&
          first.portfolioTwrPct > -100 &&
          first.cdiTwrPct > -100) {
        for (final p in points) {
          returns.add(
            BenchmarkReturnPoint(
              label: CntFormat.monthKey(p.label),
              personalPct: rebase(p.portfolioTwrPct, previous?.portfolioTwrPct),
              cdiPct: rebase(p.cdiTwrPct, previous?.cdiTwrPct),
              ipcaPct: double.nan,
              ibovPct: double.nan,
              ifixPct: double.nan,
              sp500Pct: double.nan,
            ),
          );
        }
      }
    }
    return OverviewHistory(wealth, returns, months);
  }
}
