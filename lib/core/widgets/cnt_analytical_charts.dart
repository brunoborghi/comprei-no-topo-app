import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Data point for [CntWealthEvolutionChart].
class WealthPoint {
  const WealthPoint({
    required this.label,
    required this.wealth,
    required this.invested,
  });

  final String label;
  final double wealth;
  final double invested;
}

/// Data point for [CntBenchmarkReturnChart] (cumulative % returns).
class BenchmarkReturnPoint {
  const BenchmarkReturnPoint({
    required this.label,
    required this.personalPct,
    required this.cdiPct,
    required this.ipcaPct,
    required this.ibovPct,
    required this.ifixPct,
    required this.sp500Pct,
  });

  final String label;
  final double personalPct;
  final double cdiPct;
  final double ipcaPct;
  final double ibovPct;
  final double ifixPct;
  final double sp500Pct;
}

/// Benchmark series keys matching `PulsoView.tsx`.
enum BenchmarkSeriesKey {
  cdi('CDI', CntColors.benchmarkCdi),
  ipca('IPCA', CntColors.benchmarkIpca),
  ibov('IBOV', CntColors.benchmarkIbov),
  ifix('IFIX', CntColors.benchmarkIfix),
  sp500('S&P 500', CntColors.benchmarkSp500);

  const BenchmarkSeriesKey(this.label, this.color);

  final String label;
  final Color color;

  Color colorFor(CntColors c) => c.benchmarkColor(name);

  double extract(BenchmarkReturnPoint p) => switch (this) {
    BenchmarkSeriesKey.cdi => p.cdiPct,
    BenchmarkSeriesKey.ipca => p.ipcaPct,
    BenchmarkSeriesKey.ibov => p.ibovPct,
    BenchmarkSeriesKey.ifix => p.ifixPct,
    BenchmarkSeriesKey.sp500 => p.sp500Pct,
  };
}

/// Slice for [CntAllocationDonutChart].
class AllocationSlice {
  const AllocationSlice({
    required this.label,
    required this.valueBrl,
    required this.percentage,
    required this.color,
  });

  final String label;
  final double valueBrl;
  final double percentage;
  final Color color;
}

/// Wealth Evolution SplineArea Chart (1:1 with `PulsoView.tsx` AreaChart).
///
/// Implemented over `fl_chart` with the exact same public API as the Syncfusion
/// reference so it builds cleanly on Flutter 3.47+ / Dart 3.14 Web & Mobile.
class CntWealthEvolutionChart extends StatelessWidget {
  const CntWealthEvolutionChart({
    super.key,
    required this.data,
    required this.isMasked,
    this.height = 250,
  });

  final List<WealthPoint> data;
  final bool isMasked;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    if (data.isEmpty) {
      return SizedBox(height: height);
    }

    final wealthSpots = <FlSpot>[];
    final investedSpots = <FlSpot>[];
    double minY = double.infinity;
    double maxY = double.negativeInfinity;

    for (var i = 0; i < data.length; i++) {
      final p = data[i];
      wealthSpots.add(FlSpot(i.toDouble(), p.wealth));
      investedSpots.add(FlSpot(i.toDouble(), p.invested));
      minY = math.min(minY, math.min(p.wealth, p.invested));
      maxY = math.max(maxY, math.max(p.wealth, p.invested));
    }

    final span = (maxY - minY).abs();
    final pad = span < 1 ? math.max(maxY * 0.1, 100.0) : span * 0.14;
    final chartMinY = math.max(0.0, minY - pad);
    final chartMaxY = maxY + pad;
    final xStep = math.max(1, (data.length / 6).ceil());

    return RepaintBoundary(
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, right: 12, bottom: 4),
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: math.max(0, data.length - 1).toDouble(),
              minY: chartMinY,
              maxY: chartMaxY,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: c.borderSubtle,
                  strokeWidth: 1,
                  dashArray: const [3, 3],
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 26,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final idx = value.round();
                      if (idx < 0 || idx >= data.length) {
                        return const SizedBox.shrink();
                      }
                      final isEdge = idx == 0 || idx == data.length - 1;
                      final tooCloseToEnd =
                          !isEdge && (data.length - 1 - idx) < xStep;
                      if ((!isEdge && idx % xStep != 0) || tooCloseToEnd) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        space: 8,
                        child: Text(
                          data[idx].label,
                          style: TextStyle(
                            fontSize: 11,
                            color: c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 66,
                    getTitlesWidget: (value, meta) {
                      if (value == meta.min || value == meta.max) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        space: 8,
                        child: Text(
                          isMasked ? '•••' : _formatAxisBrl(value),
                          style: TextStyle(
                            fontSize: 11,
                            color: c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineTouchData: LineTouchData(
                handleBuiltInTouches: true,
                touchSpotThreshold: double.infinity,
                distanceCalculator: _magneticXDistance,
                touchCallback: _createLineScrubHaptic(),
                getTouchedSpotIndicator: (barData, spotIndexes) => [
                  for (final _ in spotIndexes)
                    TouchedSpotIndicatorData(
                      FlLine(
                        color: c.borderStrong,
                        strokeWidth: 1,
                        dashArray: const [4, 4],
                      ),
                      FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, bar, index) =>
                            FlDotCirclePainter(
                              radius: 4.5,
                              color: bar.color ?? CntColors.chartPortfolioLine,
                              strokeWidth: 2,
                              strokeColor: c.card,
                            ),
                      ),
                    ),
                ],
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => c.card,
                  tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                  tooltipBorderRadius: BorderRadius.circular(10),
                  tooltipPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      final idx = spot.x.round().clamp(0, data.length - 1);
                      final isWealth = spot.barIndex == 0;
                      final prefix = isWealth ? '${data[idx].label}\n' : '';
                      final seriesName = isWealth ? 'Patrimônio' : 'Aplicado';
                      final formatted = isMasked
                          ? 'R\$ •••••'
                          : AppFormatters.brl(spot.y);
                      return LineTooltipItem(
                        '$prefix$seriesName: $formatted',
                        CntTheme.monoNum(
                          fontSize: 12,
                          fontWeight: isWealth
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: isWealth ? c.textPrimary : c.textSecondary,
                        ),
                        textAlign: TextAlign.left,
                      );
                    }).toList();
                  },
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: wealthSpots,
                  isCurved: true,
                  curveSmoothness: 0.25,
                  color: CntColors.chartPortfolioLine,
                  barWidth: 2.5,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        CntColors.chartPortfolioFill.withValues(alpha: 0.32),
                        CntColors.chartPortfolioFill.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
                LineChartBarData(
                  spots: investedSpots,
                  isCurved: true,
                  curveSmoothness: 0.25,
                  color: c.textSecondary.withValues(alpha: 0.65),
                  barWidth: 1.5,
                  dashArray: const [4, 4],
                  dotData: const FlDotData(show: false),
                ),
              ],
            ),
            duration: Duration.zero,
          ),
        ),
      ),
    );
  }
}

/// Cumulative Return (%) vs Benchmarks Spline Chart (1:1 with `PulsoView.tsx` LineChart).
class CntBenchmarkReturnChart extends StatelessWidget {
  const CntBenchmarkReturnChart({
    super.key,
    required this.data,
    required this.activeBenchmarks,
    this.height = 250,
  });

  final List<BenchmarkReturnPoint> data;
  final Set<BenchmarkSeriesKey> activeBenchmarks;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    if (data.isEmpty) {
      return SizedBox(height: height);
    }

    final orderedBenchmarks = [
      for (final b in BenchmarkSeriesKey.values)
        if (activeBenchmarks.contains(b)) b,
    ];

    double minY = 0;
    double maxY = 0;
    final personalSpots = <FlSpot>[];

    for (var i = 0; i < data.length; i++) {
      final p = data[i];
      personalSpots.add(FlSpot(i.toDouble(), p.personalPct));
      minY = math.min(minY, p.personalPct);
      maxY = math.max(maxY, p.personalPct);
      for (final b in orderedBenchmarks) {
        final v = b.extract(p);
        minY = math.min(minY, v);
        maxY = math.max(maxY, v);
      }
    }

    final span = (maxY - minY).abs();
    final pad = span < 1 ? 2.0 : span * 0.16;
    final chartMinY = minY - pad;
    final chartMaxY = maxY + pad;
    final xStep = math.max(1, (data.length / 6).ceil());

    final seriesMeta = <({String label, Color color})>[
      (label: 'Sua carteira', color: c.primary),
      for (final b in orderedBenchmarks) (label: b.label, color: b.colorFor(c)),
    ];

    return RepaintBoundary(
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, right: 12, bottom: 4),
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: math.max(0, data.length - 1).toDouble(),
              minY: chartMinY,
              maxY: chartMaxY,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: c.borderSubtle,
                  strokeWidth: 1,
                  dashArray: const [3, 3],
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 26,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final idx = value.round();
                      if (idx < 0 || idx >= data.length) {
                        return const SizedBox.shrink();
                      }
                      final isEdge = idx == 0 || idx == data.length - 1;
                      final tooCloseToEnd =
                          !isEdge && (data.length - 1 - idx) < xStep;
                      if ((!isEdge && idx % xStep != 0) || tooCloseToEnd) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        space: 8,
                        child: Text(
                          data[idx].label,
                          style: TextStyle(
                            fontSize: 11,
                            color: c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 48,
                    getTitlesWidget: (value, meta) {
                      if (value == meta.min || value == meta.max) {
                        return const SizedBox.shrink();
                      }
                      final prefix = value > 0 ? '+' : '';
                      return SideTitleWidget(
                        meta: meta,
                        space: 8,
                        child: Text(
                          '$prefix${value.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 11,
                            color: c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineTouchData: LineTouchData(
                handleBuiltInTouches: true,
                touchSpotThreshold: double.infinity,
                distanceCalculator: _magneticXDistance,
                touchCallback: _createLineScrubHaptic(),
                getTouchedSpotIndicator: (barData, spotIndexes) => [
                  for (final _ in spotIndexes)
                    TouchedSpotIndicatorData(
                      FlLine(
                        color: c.borderStrong,
                        strokeWidth: 1,
                        dashArray: const [4, 4],
                      ),
                      FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, bar, index) =>
                            FlDotCirclePainter(
                              radius: 4,
                              color: bar.color ?? CntColors.chartPortfolioLine,
                              strokeWidth: 1.5,
                              strokeColor: c.card,
                            ),
                      ),
                    ),
                ],
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => c.card,
                  tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                  tooltipBorderRadius: BorderRadius.circular(10),
                  tooltipPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      final idx = spot.x.round().clamp(0, data.length - 1);
                      final meta = spot.barIndex < seriesMeta.length
                          ? seriesMeta[spot.barIndex]
                          : (label: 'Série', color: c.textPrimary);
                      final prefix = spot.barIndex == 0
                          ? '${data[idx].label}\n'
                          : '';
                      return LineTooltipItem(
                        '$prefix${meta.label}: ${AppFormatters.percent(spot.y)}',
                        CntTheme.monoNum(
                          fontSize: 12,
                          fontWeight: spot.barIndex == 0
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: meta.color,
                        ),
                        textAlign: TextAlign.left,
                      );
                    }).toList();
                  },
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: personalSpots,
                  isCurved: true,
                  curveSmoothness: 0.25,
                  color: CntColors.chartPortfolioLine,
                  barWidth: 2.5,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        CntColors.chartPortfolioFill.withValues(alpha: 0.32),
                        CntColors.chartPortfolioFill.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
                for (final b in orderedBenchmarks)
                  LineChartBarData(
                    spots: [
                      for (var i = 0; i < data.length; i++)
                        FlSpot(i.toDouble(), b.extract(data[i])),
                    ],
                    isCurved: true,
                    curveSmoothness: 0.25,
                    color: b.color,
                    barWidth: 1.75,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                  ),
              ],
            ),
            duration: Duration.zero,
          ),
        ),
      ),
    );
  }
}

/// Interactive Thin Donut Ring (1:1 with `PulsoView.tsx` Allocation Dial).
class CntAllocationDonutChart extends StatelessWidget {
  const CntAllocationDonutChart({
    super.key,
    required this.slices,
    required this.totalBrl,
    this.selectedIndex,
    this.onSliceTapped,
    this.size = 204,
  });

  final List<AllocationSlice> slices;
  final double totalBrl;
  final int? selectedIndex;
  final ValueChanged<int?>? onSliceTapped;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final hasValidSelection =
        selectedIndex != null &&
        selectedIndex! >= 0 &&
        selectedIndex! < slices.length;
    final activeSlice = hasValidSelection ? slices[selectedIndex!] : null;

    final hasData = slices.any((s) => s.percentage > 0);
    final sections = hasData
        ? [
            for (var i = 0; i < slices.length; i++)
              PieChartSectionData(
                value: slices[i].percentage > 0 ? slices[i].percentage : 0.01,
                color: slices[i].color,
                radius: selectedIndex == i ? 22 : 16,
                showTitle: false,
              ),
          ]
        : [
            PieChartSectionData(
              value: 100,
              color: c.elevated,
              radius: 16,
              showTitle: false,
            ),
          ];

    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            PieChart(
              PieChartData(
                startDegreeOffset: -90,
                sectionsSpace: 2,
                centerSpaceRadius: size * 0.34,
                sections: sections,
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    if (onSliceTapped == null || !hasData) return;
                    if (event is FlTapUpEvent) {
                      final touched =
                          response?.touchedSection?.touchedSectionIndex;
                      if (touched == null || touched < 0) {
                        onSliceTapped!(null);
                      } else if (touched == selectedIndex) {
                        onSliceTapped!(null);
                      } else {
                        onSliceTapped!(touched);
                      }
                    }
                  },
                ),
              ),
              duration: Duration.zero,
            ),
            IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      activeSlice != null
                          ? activeSlice.label
                          : '${slices.length} classes',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: c.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      activeSlice != null
                          ? '${activeSlice.percentage.toStringAsFixed(1)}%'
                          : '100%',
                      style: CntTheme.monoNum(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    CntMaskedValue(
                      AppFormatters.brl(
                        activeSlice != null ? activeSlice.valueBrl : totalBrl,
                      ),
                      placeholder: 'R\$ •••',
                      style: CntTheme.monoNum(
                        fontSize: 11,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Micro sparkline matching `CntSparkline` in `DesignSystem.tsx`.
class CntMicroSparkline extends StatelessWidget {
  const CntMicroSparkline({
    super.key,
    required this.values,
    this.positive = true,
    this.width = 56,
    this.height = 20,
  });

  final List<double> values;
  final bool positive;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: CntMicroSparklinePainter(
          values: values,
          color: positive ? c.positive : c.negative,
          positive: positive,
        ),
      ),
    );
  }
}

class CntMicroSparklinePainter extends CustomPainter {
  CntMicroSparklinePainter({
    required this.values,
    required this.color,
    this.positive = true,
  });

  final List<double> values;
  final Color color;
  final bool positive;

  static const _upFallback = <double>[1.0, 1.02, 0.99, 1.04, 1.03, 1.06];
  static const _downFallback = <double>[1.06, 1.03, 1.04, 0.99, 1.02, 1.0];

  /// Series actually painted: empty history follows the profitability sign,
  /// and a real path is mirrored when its slope disagrees with that sign.
  List<double> get displayValues {
    final source = values.length >= 2
        ? values
        : (positive ? _upFallback : _downFallback);
    if (source.length < 2) return source;
    final rising = source.last >= source.first;
    if (rising == positive) return source;
    final minVal = source.reduce(math.min);
    final maxVal = source.reduce(math.max);
    final mid = (minVal + maxVal) / 2;
    return [for (final value in source) mid - (value - mid)];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final pts = displayValues;
    final minVal = pts.reduce(math.min);
    final maxVal = pts.reduce(math.max);
    final range = (maxVal - minVal).abs() < 1e-6 ? 1.0 : (maxVal - minVal);

    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final x = (i / (pts.length - 1)) * size.width;
      final normalized = (pts[i] - minVal) / range;
      final y = size.height - 2 - (normalized * (size.height - 4));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.28), color.withValues(alpha: 0.0)],
        ).createShader(Offset.zero & size)
        ..style = PaintingStyle.fill,
    );

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CntMicroSparklinePainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.color != color ||
        oldDelegate.positive != positive;
  }
}

/// Asset Logo / Monogram Badge matching `CntAssetLogo` in `DesignSystem.tsx`.
/// Delegates to [CntAssetLogo] to display real company logos via `/api/market/logo/:ticker`
/// with automatic session caching and zero-flash styled monogram fallback.
class CntAssetMonogram extends StatelessWidget {
  const CntAssetMonogram({
    super.key,
    required this.ticker,
    this.brandCode = '',
    this.accentColor,
    this.size = 34,
  });

  final String ticker;
  final String brandCode;
  final Color? accentColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CntAssetLogo(
      ticker: ticker,
      brandCode: brandCode,
      accentColor: accentColor,
      size: size,
    );
  }
}

// ---------------------------------------------------------------------------
// Bar & Stacked Bar Charts (Proventos & Meus Ativos Raio-X)
// ---------------------------------------------------------------------------

/// Monthly stacked dividend point for [CntStackedDividendsChart].
class MonthlyDividendBarPoint {
  const MonthlyDividendBarPoint({
    required this.monthLabel,
    required this.received,
    required this.announced,
    required this.estimated,
    this.prevYear = 0,
  });

  final String monthLabel;
  final double received;
  final double announced;
  final double estimated;
  final double prevYear;

  double get totalStack => received + announced + estimated;
}

/// Clickable 12-month stacked dividend bar chart (1:1 with `FluxoRendaView.tsx`).
class CntStackedDividendsChart extends StatelessWidget {
  const CntStackedDividendsChart({
    super.key,
    required this.data,
    required this.isMasked,
    this.selectedMonthIndex,
    this.onMonthTapped,
    this.height = 250,
  });

  final List<MonthlyDividendBarPoint> data;
  final bool isMasked;
  final int? selectedMonthIndex;
  final ValueChanged<int?>? onMonthTapped;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    if (data.isEmpty) return SizedBox(height: height);

    final maxVal = data.fold<double>(
      100,
      (prev, e) => math.max(prev, e.totalStack),
    );
    final maxY = maxVal * 1.18;
    final screenW = MediaQuery.sizeOf(context).width;
    final rodWidth = screenW >= 1200 ? 38.0 : (screenW >= 768 ? 28.0 : 18.0);

    return RepaintBoundary(
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, right: 8, bottom: 2),
          child: BarChart(
            BarChartData(
              maxY: maxY,
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: c.borderSubtle,
                  strokeWidth: 1,
                  dashArray: const [3, 4],
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 26,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= data.length) {
                        return const SizedBox.shrink();
                      }
                      final isSelected = selectedMonthIndex == idx;
                      return SideTitleWidget(
                        meta: meta,
                        space: 8,
                        child: Text(
                          data[idx].monthLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected ? c.primary : c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 56,
                    getTitlesWidget: (value, meta) {
                      if (value == meta.max) return const SizedBox.shrink();
                      return SideTitleWidget(
                        meta: meta,
                        space: 8,
                        child: Text(
                          isMasked ? '••' : _formatAxisBrl(value),
                          style: TextStyle(
                            fontSize: 11,
                            color: c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                handleBuiltInTouches: true,
                touchCallback: (event, response) {
                  if (event is FlTapUpEvent) {
                    final idx = response?.spot?.touchedBarGroupIndex;
                    if (idx != null && idx >= 0 && idx < data.length) {
                      CntHaptics.selection();
                      onMonthTapped?.call(
                        selectedMonthIndex == idx ? null : idx,
                      );
                    }
                  }
                },
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => c.elevated,
                  tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                  tooltipBorderRadius: BorderRadius.circular(10),
                  tooltipPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final pt = data[groupIndex];
                    String fmt(double v) =>
                        isMasked ? 'R\$ •••' : AppFormatters.brl(v);
                    final lines = <String>[
                      pt.monthLabel,
                      if (pt.received > 0) 'Recebido: ${fmt(pt.received)}',
                      if (pt.announced > 0) 'Anunciado: ${fmt(pt.announced)}',
                      if (pt.estimated > 0) 'Estimado: ${fmt(pt.estimated)}',
                    ];
                    return BarTooltipItem(
                      lines.join('\n'),
                      CntTheme.monoNum(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                      textAlign: TextAlign.left,
                    );
                  },
                ),
              ),
              barGroups: [
                for (var i = 0; i < data.length; i++)
                  () {
                    final pt = data[i];
                    final dimmed =
                        selectedMonthIndex != null && selectedMonthIndex != i;
                    final alpha = dimmed ? 0.32 : 0.94;
                    final s1 = pt.received;
                    final s2 = s1 + pt.announced;
                    final s3 = s2 + pt.estimated;

                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: s3,
                          width: rodWidth,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                          rodStackItems: [
                            if (pt.received > 0)
                              BarChartRodStackItem(
                                0,
                                s1,
                                CntColors.chartPortfolioFill.withValues(
                                  alpha: alpha,
                                ),
                              ),
                            if (pt.announced > 0)
                              BarChartRodStackItem(
                                s1,
                                s2,
                                c.info.withValues(alpha: alpha),
                              ),
                            if (pt.estimated > 0)
                              BarChartRodStackItem(
                                s2,
                                s3,
                                c.warning.withValues(alpha: alpha),
                              ),
                          ],
                        ),
                      ],
                    );
                  }(),
              ],
            ),
            duration: Duration.zero,
          ),
        ),
      ),
    );
  }
}

/// Annual dividend point by class for [CntAnnualDividendsChart].
class AnnualDividendBarPoint {
  const AnnualDividendBarPoint({
    required this.yearLabel,
    required this.acoesBr,
    required this.fiis,
    required this.stocksEua,
  });

  final String yearLabel;
  final double acoesBr;
  final double fiis;
  final double stocksEua;

  double get total => acoesBr + fiis + stocksEua;
}

/// 4-Year Stacked Dividends Chart by Asset Class (1:1 with `FluxoRendaView.tsx`).
class CntAnnualDividendsChart extends StatelessWidget {
  const CntAnnualDividendsChart({
    super.key,
    required this.data,
    required this.isMasked,
    this.height = 250,
  });

  final List<AnnualDividendBarPoint> data;
  final bool isMasked;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    if (data.isEmpty) return SizedBox(height: height);

    final maxY =
        data.fold<double>(100, (prev, e) => math.max(prev, e.total)) * 1.18;
    final acoesColor = c.assetClassColor('Ações BR');
    final fiisColor = c.assetClassColor('FIIs');
    final euaColor = c.assetClassColor('Stocks EUA');

    return RepaintBoundary(
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, right: 8, bottom: 2),
          child: BarChart(
            BarChartData(
              maxY: maxY,
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: c.borderSubtle,
                  strokeWidth: 1,
                  dashArray: const [3, 4],
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 26,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= data.length) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        space: 8,
                        child: Text(
                          data[idx].yearLabel,
                          style: TextStyle(
                            fontSize: 12,
                            color: c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 56,
                    getTitlesWidget: (value, meta) {
                      if (value == meta.max) return const SizedBox.shrink();
                      return SideTitleWidget(
                        meta: meta,
                        space: 8,
                        child: Text(
                          isMasked ? '••' : _formatAxisBrl(value),
                          style: TextStyle(
                            fontSize: 11,
                            color: c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                handleBuiltInTouches: true,
                touchCallback: _createBarScrubHaptic(),
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => c.elevated,
                  tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                  tooltipBorderRadius: BorderRadius.circular(10),
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final pt = data[groupIndex];
                    String fmt(double v) =>
                        isMasked ? 'R\$ •••' : AppFormatters.brl(v);
                    return BarTooltipItem(
                      '${pt.yearLabel}\n'
                      'Ações BR: ${fmt(pt.acoesBr)}\n'
                      'FIIs: ${fmt(pt.fiis)}\n'
                      'Stocks EUA: ${fmt(pt.stocksEua)}',
                      CntTheme.monoNum(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                      textAlign: TextAlign.left,
                    );
                  },
                ),
              ),
              barGroups: [
                for (var i = 0; i < data.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: data[i].total,
                        width: 38,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                        rodStackItems: [
                          BarChartRodStackItem(0, data[i].acoesBr, acoesColor),
                          BarChartRodStackItem(
                            data[i].acoesBr,
                            data[i].acoesBr + data[i].fiis,
                            fiisColor,
                          ),
                          BarChartRodStackItem(
                            data[i].acoesBr + data[i].fiis,
                            data[i].total,
                            euaColor,
                          ),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
            duration: Duration.zero,
          ),
        ),
      ),
    );
  }
}

/// Grouped Monthly YoY Comparison Bar Chart (`2025` vs `2026`).
class CntMonthlyComparisonBarChart extends StatelessWidget {
  const CntMonthlyComparisonBarChart({
    super.key,
    required this.data,
    required this.isMasked,
    this.height = 250,
  });

  final List<MonthlyDividendBarPoint> data;
  final bool isMasked;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    if (data.isEmpty) return SizedBox(height: height);

    final maxY =
        data.fold<double>(
          100,
          (prev, e) => math.max(prev, math.max(e.received, e.prevYear)),
        ) *
        1.18;

    return RepaintBoundary(
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, right: 8, bottom: 2),
          child: BarChart(
            BarChartData(
              maxY: maxY,
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: c.borderSubtle,
                  strokeWidth: 1,
                  dashArray: const [3, 4],
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 26,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= data.length) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        space: 8,
                        child: Text(
                          data[idx].monthLabel,
                          style: TextStyle(
                            fontSize: 11,
                            color: c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 56,
                    getTitlesWidget: (value, meta) {
                      if (value == meta.max) return const SizedBox.shrink();
                      return SideTitleWidget(
                        meta: meta,
                        space: 8,
                        child: Text(
                          isMasked ? '••' : _formatAxisBrl(value),
                          style: TextStyle(
                            fontSize: 11,
                            color: c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                handleBuiltInTouches: true,
                touchCallback: _createBarScrubHaptic(),
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => c.elevated,
                  tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                  tooltipBorderRadius: BorderRadius.circular(10),
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final pt = data[groupIndex];
                    String fmt(double v) =>
                        isMasked ? 'R\$ •••' : AppFormatters.brl(v);
                    return BarTooltipItem(
                      '${pt.monthLabel}\n2025: ${fmt(pt.prevYear)}\n2026: ${fmt(pt.received)}',
                      CntTheme.monoNum(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                      textAlign: TextAlign.left,
                    );
                  },
                ),
              ),
              barGroups: [
                for (var i = 0; i < data.length; i++)
                  BarChartGroupData(
                    x: i,
                    barsSpace: 4,
                    barRods: [
                      BarChartRodData(
                        toY: data[i].prevYear,
                        width: 10,
                        color: c.textSecondary.withValues(alpha: 0.45),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                      BarChartRodData(
                        toY: data[i].received,
                        width: 10,
                        color: CntColors.chartPortfolioFill,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            duration: Duration.zero,
          ),
        ),
      ),
    );
  }
}

/// Bar item for [CntFundamentalsBarChart] (DRE 5y / DPA 5y in Raio-X).
class FundamentalBarItem {
  const FundamentalBarItem({
    required this.label,
    required this.primaryValue,
    this.secondaryValue,
  });

  final String label;
  final double primaryValue;
  final double? secondaryValue;
}

/// Fundamentals Bar Chart for Raio-X (DRE 5 Anos / DPA 5 Anos).
class CntFundamentalsBarChart extends StatelessWidget {
  const CntFundamentalsBarChart({
    super.key,
    required this.data,
    required this.primaryLabel,
    this.secondaryLabel,
    this.valueSuffix = '',
    this.height = 190,
  });

  final List<FundamentalBarItem> data;
  final String primaryLabel;
  final String? secondaryLabel;
  final String valueSuffix;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    if (data.isEmpty) return SizedBox(height: height);

    final maxY =
        data.fold<double>(
          1,
          (prev, e) =>
              math.max(prev, math.max(e.primaryValue, e.secondaryValue ?? 0)),
        ) *
        1.22;

    return RepaintBoundary(
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, right: 8, bottom: 2),
          child: BarChart(
            BarChartData(
              maxY: maxY,
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: c.borderSubtle,
                  strokeWidth: 1,
                  dashArray: const [3, 4],
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 24,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= data.length) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        space: 6,
                        child: Text(
                          data[idx].label,
                          style: TextStyle(
                            fontSize: 11,
                            color: c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 44,
                    getTitlesWidget: (value, meta) {
                      if (value == meta.max) return const SizedBox.shrink();
                      return SideTitleWidget(
                        meta: meta,
                        space: 6,
                        child: Text(
                          '${value.toStringAsFixed(value >= 10 ? 0 : 1)}$valueSuffix',
                          style: TextStyle(
                            fontSize: 10,
                            color: c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                handleBuiltInTouches: true,
                touchCallback: _createBarScrubHaptic(),
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => c.elevated,
                  tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                  tooltipBorderRadius: BorderRadius.circular(10),
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final item = data[groupIndex];
                    final lines = <String>[
                      item.label,
                      '$primaryLabel: ${item.primaryValue.toStringAsFixed(2)}$valueSuffix',
                      if (item.secondaryValue != null && secondaryLabel != null)
                        '$secondaryLabel: ${item.secondaryValue!.toStringAsFixed(2)}$valueSuffix',
                    ];
                    return BarTooltipItem(
                      lines.join('\n'),
                      CntTheme.monoNum(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                      textAlign: TextAlign.left,
                    );
                  },
                ),
              ),
              barGroups: [
                for (var i = 0; i < data.length; i++)
                  BarChartGroupData(
                    x: i,
                    barsSpace: 5,
                    barRods: [
                      BarChartRodData(
                        toY: data[i].primaryValue,
                        width: data[i].secondaryValue != null ? 14 : 24,
                        color: c.primary,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(5),
                        ),
                      ),
                      if (data[i].secondaryValue != null)
                        BarChartRodData(
                          toY: data[i].secondaryValue!,
                          width: 14,
                          color: c.positive,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(5),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
            duration: Duration.zero,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Focus BCB Curve & FIRE Projection Charts
// ---------------------------------------------------------------------------

/// Point for [CntFocusHistoryChart] (Focus BCB weekly expectations).
class FocusHistoryPoint {
  const FocusHistoryPoint({
    required this.label,
    required this.value2026,
    required this.value2027,
    this.value2028,
    this.value2029,
  });

  final String label;
  final double value2026;
  final double value2027;
  final double? value2028;
  final double? value2029;
}

/// Focus BCB Expectations Line Chart (1:1 with `NoticiasFocusView.tsx`).
class CntFocusHistoryChart extends StatelessWidget {
  const CntFocusHistoryChart({
    super.key,
    required this.data,
    required this.unitSuffix,
    this.height = 230,
  });

  final List<FocusHistoryPoint> data;
  final String unitSuffix;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    if (data.isEmpty) return SizedBox(height: height);

    double minY = double.infinity;
    double maxY = double.negativeInfinity;
    for (final p in data) {
      minY = math.min(minY, math.min(p.value2026, p.value2027));
      maxY = math.max(maxY, math.max(p.value2026, p.value2027));
      if (p.value2028 != null) {
        minY = math.min(minY, p.value2028!);
        maxY = math.max(maxY, p.value2028!);
      }
      if (p.value2029 != null) {
        minY = math.min(minY, p.value2029!);
        maxY = math.max(maxY, p.value2029!);
      }
    }
    final span = (maxY - minY).abs();
    final pad = span < 0.2 ? 0.5 : span * 0.2;

    return RepaintBoundary(
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, right: 12, bottom: 2),
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: math.max(0, data.length - 1).toDouble(),
              minY: minY - pad,
              maxY: maxY + pad,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: c.borderSubtle,
                  strokeWidth: 1,
                  dashArray: const [3, 4],
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 24,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final idx = value.round();
                      if (idx < 0 || idx >= data.length) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        space: 6,
                        child: Text(
                          data[idx].label,
                          style: TextStyle(
                            fontSize: 10,
                            color: c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 48,
                    getTitlesWidget: (value, meta) {
                      if (value == meta.min || value == meta.max) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        space: 6,
                        child: Text(
                          '${value.toStringAsFixed(2)}$unitSuffix',
                          style: TextStyle(
                            fontSize: 10,
                            color: c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineTouchData: LineTouchData(
                handleBuiltInTouches: true,
                touchSpotThreshold: double.infinity,
                distanceCalculator: _magneticXDistance,
                touchCallback: _createLineScrubHaptic(),
                getTouchedSpotIndicator: (barData, spotIndexes) => [
                  for (final _ in spotIndexes)
                    TouchedSpotIndicatorData(
                      FlLine(
                        color: c.borderStrong,
                        strokeWidth: 1,
                        dashArray: const [4, 4],
                      ),
                      FlDotData(
                        show: true,
                        getDotPainter: (spot, pct, bar, idx) =>
                            FlDotCirclePainter(
                              radius: 4,
                              color: bar.color ?? c.primary,
                              strokeWidth: 2,
                              strokeColor: c.card,
                            ),
                      ),
                    ),
                ],
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => c.card,
                  tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                  tooltipBorderRadius: BorderRadius.circular(10),
                  getTooltipItems: (spots) => spots.map((spot) {
                    final idx = spot.x.round().clamp(0, data.length - 1);
                    final year = switch (spot.barIndex) {
                      0 => '2026',
                      1 => '2027',
                      2 => data[idx].value2028 != null ? '2028' : '2029',
                      _ => '2029',
                    };
                    final prefix = spot.barIndex == 0 ? '${data[idx].label}\n' : '';
                    return LineTooltipItem(
                      '$prefix$year: ${spot.y.toStringAsFixed(2)}$unitSuffix',
                      CntTheme.monoNum(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: spot.barIndex == 0 ? c.primary : c.info,
                      ),
                      textAlign: TextAlign.left,
                    );
                  }).toList(),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    for (var i = 0; i < data.length; i++)
                      FlSpot(i.toDouble(), data[i].value2026),
                  ],
                  isCurved: true,
                  color: c.primary,
                  barWidth: 2.5,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        c.primary.withValues(alpha: 0.28),
                        c.primary.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
                LineChartBarData(
                  spots: [
                    for (var i = 0; i < data.length; i++)
                      FlSpot(i.toDouble(), data[i].value2027),
                  ],
                  isCurved: true,
                  color: c.info,
                  barWidth: 2.0,
                  dashArray: const [5, 4],
                  dotData: const FlDotData(show: false),
                ),
                if (data.any((p) => p.value2028 != null))
                  LineChartBarData(
                    spots: [
                      for (var i = 0; i < data.length; i++)
                        if (data[i].value2028 != null)
                          FlSpot(i.toDouble(), data[i].value2028!),
                    ],
                    isCurved: true,
                    color: c.positive,
                    barWidth: 2.0,
                    dashArray: const [2, 3],
                    dotData: const FlDotData(show: false),
                  ),
                if (data.any((p) => p.value2029 != null))
                  LineChartBarData(
                    spots: [
                      for (var i = 0; i < data.length; i++)
                        if (data[i].value2029 != null)
                          FlSpot(i.toDouble(), data[i].value2029!),
                    ],
                    isCurved: true,
                    color: c.warning,
                    barWidth: 2.0,
                    dashArray: const [8, 3],
                    dotData: const FlDotData(show: false),
                  ),
              ],
            ),
            duration: Duration.zero,
          ),
        ),
      ),
    );
  }
}

/// Point for [CntFireProjectionChart].
class FireChartPoint {
  const FireChartPoint({
    required this.yearLabel,
    required this.baseBrl,
    required this.conservativeBrl,
    required this.optimisticBrl,
  });

  final String yearLabel;
  final double baseBrl;
  final double conservativeBrl;
  final double optimisticBrl;
}

/// Multi-Scenario FIRE Projection Area/Line Chart (1:1 with `FireSimulatorView.tsx`).
class CntFireProjectionChart extends StatelessWidget {
  const CntFireProjectionChart({
    super.key,
    required this.data,
    required this.fireTargetBrl,
    required this.isMasked,
    required this.showScenarios,
    this.height = 280,
  });

  final List<FireChartPoint> data;
  final double fireTargetBrl;
  final bool isMasked;
  final bool showScenarios;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    if (data.isEmpty) return SizedBox(height: height);

    final compactBrl = NumberFormat.compactCurrency(
      locale: 'pt_BR',
      symbol: 'R\$ ',
    );

    double maxY = fireTargetBrl * 1.1;
    for (final p in data) {
      maxY = math.max(maxY, p.baseBrl);
      if (showScenarios) {
        maxY = math.max(maxY, p.optimisticBrl);
      }
    }
    final xStep = math.max(1, (data.length / 6).ceil());

    return RepaintBoundary(
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.only(top: 12, right: 12, bottom: 4),
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: math.max(0, data.length - 1).toDouble(),
              minY: 0,
              maxY: maxY * 1.08,
              borderData: FlBorderData(show: false),
              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  HorizontalLine(
                    y: fireTargetBrl,
                    color: c.warning.withValues(alpha: 0.75),
                    strokeWidth: 1.5,
                    dashArray: const [6, 4],
                    label: HorizontalLineLabel(
                      show: true,
                      alignment: Alignment.topLeft,
                      padding: const EdgeInsets.only(left: 8, bottom: 4),
                      style: CntTheme.monoNum(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: c.warning,
                      ),
                      labelResolver: (_) => isMasked
                          ? 'Meta FIRE: R\$ •••'
                          : 'Meta FIRE: ${_formatAxisBrl(fireTargetBrl)}',
                    ),
                  ),
                ],
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: c.borderSubtle,
                  strokeWidth: 1,
                  dashArray: const [3, 4],
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 26,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final idx = value.round();
                      if (idx < 0 || idx >= data.length) {
                        return const SizedBox.shrink();
                      }
                      final isEdge = idx == 0 || idx == data.length - 1;
                      final tooCloseToEnd =
                          !isEdge && (data.length - 1 - idx) < xStep;
                      if ((!isEdge && idx % xStep != 0) || tooCloseToEnd) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        space: 6,
                        child: Text(
                          data[idx].yearLabel,
                          style: TextStyle(
                            fontSize: 10,
                            color: c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 66,
                    getTitlesWidget: (value, meta) {
                      if (value == meta.max) return const SizedBox.shrink();
                      return SideTitleWidget(
                        meta: meta,
                        space: 6,
                        child: Text(
                          isMasked ? '•••' : _formatAxisBrl(value),
                          style: TextStyle(
                            fontSize: 10,
                            color: c.textSecondary,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineTouchData: LineTouchData(
                handleBuiltInTouches: true,
                touchSpotThreshold: double.infinity,
                distanceCalculator: _magneticXDistance,
                touchCallback: _createLineScrubHaptic(),
                getTouchedSpotIndicator: (barData, spotIndexes) => [
                  for (final _ in spotIndexes)
                    TouchedSpotIndicatorData(
                      FlLine(
                        color: c.borderStrong,
                        strokeWidth: 1,
                        dashArray: const [4, 4],
                      ),
                      FlDotData(
                        show: true,
                        getDotPainter: (spot, pct, bar, idx) =>
                            FlDotCirclePainter(
                              radius: 4,
                              color: bar.color ?? c.primary,
                              strokeWidth: 2,
                              strokeColor: c.card,
                            ),
                      ),
                    ),
                ],
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => c.card,
                  tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                  tooltipBorderRadius: BorderRadius.circular(10),
                  getTooltipItems: (spots) => spots.map((spot) {
                    final idx = spot.x.round().clamp(0, data.length - 1);
                    final label = switch (spot.barIndex) {
                      0 => 'Base',
                      1 => 'Otimista',
                      _ => 'Conservador',
                    };
                    final color = switch (spot.barIndex) {
                      0 => CntColors.chartPortfolioLine,
                      1 => c.positive,
                      _ => c.textSecondary,
                    };
                    final prefix = spot.barIndex == 0
                        ? '${data[idx].yearLabel}\n'
                        : '';
                    return LineTooltipItem(
                      '$prefix$label: ${isMasked ? 'R\$ •••' : compactBrl.format(spot.y)}',
                      CntTheme.monoNum(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                      textAlign: TextAlign.left,
                    );
                  }).toList(),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    for (var i = 0; i < data.length; i++)
                      FlSpot(i.toDouble(), data[i].baseBrl),
                  ],
                  isCurved: true,
                  color: CntColors.chartPortfolioLine,
                  barWidth: 2.5,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        CntColors.chartPortfolioFill.withValues(alpha: 0.28),
                        CntColors.chartPortfolioFill.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
                if (showScenarios) ...[
                  LineChartBarData(
                    spots: [
                      for (var i = 0; i < data.length; i++)
                        FlSpot(i.toDouble(), data[i].optimisticBrl),
                    ],
                    isCurved: true,
                    color: c.positive,
                    barWidth: 1.75,
                    dashArray: const [5, 4],
                    dotData: const FlDotData(show: false),
                  ),
                  LineChartBarData(
                    spots: [
                      for (var i = 0; i < data.length; i++)
                        FlSpot(i.toDouble(), data[i].conservativeBrl),
                    ],
                    isCurved: true,
                    color: c.textSecondary.withValues(alpha: 0.7),
                    barWidth: 1.5,
                    dashArray: const [4, 4],
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ],
            ),
            duration: Duration.zero,
          ),
        ),
      ),
    );
  }
}

/// Magnetic horizontal-only distance calculator so hovering anywhere vertically
/// inside a chart snaps the crosshair & tooltip cleanly to the nearest X column.
double _magneticXDistance(Offset touchPoint, Offset spotPixelCoordinates) =>
    (touchPoint.dx - spotPixelCoordinates.dx).abs();

/// Emits [CntHaptics.selection] only when the scrubbed X index changes.
void Function(FlTouchEvent, LineTouchResponse?) _createLineScrubHaptic() {
  int? lastIdx;
  return (event, response) {
    final spots = response?.lineBarSpots;
    if (spots == null || spots.isEmpty) {
      if (event is FlPointerExitEvent || event is FlPanEndEvent) {
        lastIdx = null;
      }
      return;
    }
    final idx = spots.first.spotIndex;
    if (idx != lastIdx) {
      lastIdx = idx;
      CntHaptics.selection();
    }
  };
}

void Function(FlTouchEvent, BarTouchResponse?) _createBarScrubHaptic() {
  int? lastIdx;
  return (event, response) {
    final idx = response?.spot?.touchedBarGroupIndex;
    if (idx == null) {
      if (event is FlPointerExitEvent || event is FlPanEndEvent) {
        lastIdx = null;
      }
      return;
    }
    if (idx != lastIdx) {
      lastIdx = idx;
      CntHaptics.selection();
    }
  };
}

/// Formats Y-axis BRL ticks strictly on ONE line (`R$ 100k`, `R$ 1,2M`, `R$ 400`).
String _formatAxisBrl(double v) {
  final abs = v.abs();
  final sign = v < 0 ? '-' : '';
  if (abs >= 1000000) {
    final m = abs / 1000000;
    final str = m >= 10
        ? m.toStringAsFixed(0)
        : m.toStringAsFixed(1).replaceAll('.', ',');
    return '${sign}R\$ ${str}M';
  }
  if (abs >= 1000) {
    final k = abs / 1000;
    final str = k >= 10
        ? k.toStringAsFixed(0)
        : k.toStringAsFixed(1).replaceAll('.', ',');
    return '${sign}R\$ ${str}k';
  }
  return '${sign}R\$ ${abs.toStringAsFixed(0)}';
}
