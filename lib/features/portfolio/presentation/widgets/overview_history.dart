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
    Map<String, dynamic>? report,
    Set<BenchmarkSeriesKey> selected, {
    BenchmarkHistory history = const {},
  }) {
    Map<String, double> rates(dynamic branch, String list, String field) {
      final rows = branch is Map ? branch[list] : null;
      final result = <String, double>{};
      if (rows is List) {
        for (final row in rows.whereType<Map>()) {
          final item = list == 'points' ? row['input'] : row;
          if (item is! Map) continue;
          final month = item['month'], value = item[field];
          if (month is String &&
              value is num &&
              value.isFinite &&
              value > -100) {
            result[month] = value.toDouble();
          }
        }
      }
      return result;
    }

    final indices = {
      BenchmarkSeriesKey.cdi: rates(report?['portfolio'], 'points', 'cdiPct'),
      BenchmarkSeriesKey.ipca: rates(report?['dailyTwr'], 'months', 'ipcaPct'),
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
          label: m.month,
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
    Map<String, dynamic>? report,
    int? limit, {
    ({String month, double balance, double invested})? current,
  }) {
    final byMonth = {
      for (final p in history)
        p.month: WealthPoint(
          label: p.label,
          wealth: p.wealthBrl,
          invested: p.investedBrl,
        ),
    };
    final portfolio = report?['portfolio'];
    final rows = portfolio is Map ? portfolio['points'] : null;
    if (rows is List) {
      for (final row in rows.whereType<Map>()) {
        final input = row['input'];
        if (input is! Map) continue;
        final month = input['month'],
            capital = input['capital'],
            balance = input['balance'];
        if (month is! String ||
            !RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(month) ||
            capital is! num ||
            !capital.isFinite) {
          continue;
        }
        byMonth.putIfAbsent(
          month,
          () => WealthPoint(
            label: month,
            wealth: balance is num && balance.isFinite
                ? balance.toDouble()
                : null,
            invested: capital.toDouble(),
          ),
        );
      }
    }
    final keys = byMonth.keys.toList()..sort();
    // Only the provisional point may follow live quotes from the overview.
    final daily = report?['dailyTwr'];
    final months = daily is Map ? daily['months'] : null;
    final last = months is List && months.isNotEmpty ? months.last : null;
    final through = report?['through'];
    if (current != null &&
        current.balance.isFinite &&
        current.balance > 0 &&
        current.invested.isFinite &&
        keys.lastOrNull == current.month &&
        through is String &&
        through.startsWith('${current.month}-') &&
        last is Map &&
        last['month'] == current.month &&
        last['provisional'] == true) {
      byMonth[current.month] = WealthPoint(
        label: byMonth[current.month]!.label,
        wealth: current.balance,
        invested: current.invested,
      );
    }
    return keys.reversed
        .take(limit ?? keys.length)
        .map((k) => byMonth[k]!)
        .toList()
        .reversed
        .toList();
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
        : 'Histórico mensal de patrimônio e capital aplicado em R\$';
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
          label: p.label,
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
              label: p.label,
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
