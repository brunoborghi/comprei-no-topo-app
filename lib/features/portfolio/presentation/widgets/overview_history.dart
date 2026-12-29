import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';

import '../../domain/entities/benchmark_history.dart';
import '../../domain/entities/management_report.dart';
import '../../domain/entities/wealth_daily.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:material_ui/material_ui.dart';

/// O que o gráfico por dia mostra, montado uma vez por série.
class OverviewDaily {
  const OverviewDaily._(this.points, this.pins, this.readout, this.note);

  factory OverviewDaily.of(WealthDailySeries series, {required bool masked}) {
    final days = series.days, contributed = series.contributed;
    final points = [
      for (final (i, day) in days.indexed)
        WealthPoint(
          label: CntFormat.dateBr(day.date),
          date: day.date,
          wealth: day.balanceBrl,
          invested: contributed?[i],
          contribution: switch (day.netFlowBrl) {
            final flow? when flow > 0 => flow,
            _ => null,
          },
          estimated: day.estimated,
        ),
    ];
    final high = WealthPoint.highWater(points);
    CntSummitPin pin(int index, String text, {bool peak = false}) =>
        CntSummitPin(
          index,
          nearTop: peak,
          spoken: text,
          label: (context) => Text(text, style: context.cntText.caption),
        );
    return OverviewDaily._(
      points,
      [
        if (high != null)
          pin(high.peak, 'Maior patrimônio do período', peak: true),
        for (final (i, day) in days.indexed)
          if (day.adjusted) pin(i, adjustedNote),
      ],
      _readout(high, days, masked: masked),
      [
        CntFormat.plural(days.length, 'dia', 'dias'),
        if (days.any((day) => day.estimated)) 'Tracejado: saldo estimado',
        if (days.any((day) => day.adjusted)) 'Pontos na linha: saldo ajustado',
        if (points.any((p) => p.contribution != null))
          'Marcas na base: aportes',
      ].join(' · '),
    );
  }

  /// O servidor diz que houve ajuste, e não qual.
  static const adjustedNote =
      'Saldo ajustado pelo fechamento ou por saldo informado';

  /// A segunda linha parte do saldo inicial, e não do valor investido.
  static const investedLabel = ('Saldo inicial e aportes', 'Aportado');
  static const gainOver = 'do saldo inicial com aportes';

  final List<WealthPoint> points;
  final List<CntSummitPin> pins;
  final CntReadout readout;

  /// A explicação das marcas, sob o gráfico.
  final String note;

  /// "Maior patrimônio do período: R$ 970 mil, em 14/10/2026. Desde então,
  /// queda de 9,0%."
  static CntReadout _readout(
    CntHighWater? high,
    List<WealthDay> days, {
    required bool masked,
  }) {
    if (high == null) {
      return const CntReadout('Sem variação para medir o maior patrimônio.');
    }
    final day = days[high.peak];
    final drop = CntFormat.percent(high.distance, decimals: 1);
    return CntReadout(
      [
        'Maior patrimônio do período',
        if (!masked) ': ${CntFormat.brlWords(high.top)}',
        ', em ${CntFormat.dateBr(day.date)}',
        if (day.estimated) ', estimado',
        high.atTop ? ', no último dia.' : '. Desde então, queda de $drop.',
      ].join(),
      strong: high.atTop ? null : drop,
    );
  }
}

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
    CurrentBalance? current,
    bool omitCurrent = false,
  }) {
    final months = WealthHistory.wallet(
      history,
      report,
      current: current,
      omitCurrent: omitCurrent,
    );
    return points(
      limit == null || months.length <= limit
          ? months
          : months.sublist(months.length - limit),
    );
  }

  static List<WealthPoint> points(Iterable<MonthBalance> months) => [
    for (final p in months)
      WealthPoint(
        label: CntFormat.monthKey(p.label),
        date: p.date,
        wealth: p.wealth,
        invested: p.invested,
        contribution: switch (p.contribution) {
          final value? when value > 0 => value,
          _ => null,
        },
      ),
  ];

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
