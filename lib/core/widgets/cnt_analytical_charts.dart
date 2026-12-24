import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';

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
  final double? wealth;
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
    if (data.isEmpty) return _emptyPlot(context, height);

    double minY = double.infinity;
    double maxY = double.negativeInfinity;

    for (var i = 0; i < data.length; i++) {
      final p = data[i];
      minY = math.min(minY, math.min(p.wealth ?? p.invested, p.invested));
      maxY = math.max(maxY, math.max(p.wealth ?? p.invested, p.invested));
    }

    final span = (maxY - minY).abs();
    final pad = span < 1 ? math.max(maxY * 0.1, 100.0) : span * 0.14;
    final chartMinY = minY < 0 ? minY - pad : math.max(0.0, minY - pad);
    final chartMaxY = maxY + pad;

    return CntChartFrame(
      height: height,
      labels: [for (final p in data) p.label],
      read: (i) => [
        (
          label: 'Patrimônio',
          color: c.primary,
          value: isMasked
              ? 'R\$ •••'
              : data[i].wealth == null
              ? 'Indisponível'
              : AppFormatters.brl(data[i].wealth!),
        ),
        (
          label: 'Capital aplicado',
          color: c.textSecondary,
          value: isMasked ? 'R\$ •••' : AppFormatters.brl(data[i].invested),
        ),
      ],
      plot: (layout) {
        final data = layout.window(this.data);
        return SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.only(top: 10, right: 12, bottom: 4),
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: math.max(1, data.length - 1).toDouble(),
                minY: chartMinY,
                maxY: chartMaxY,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: v == 0 ? c.borderStrong : c.borderSubtle,
                    strokeWidth: v == 0 ? 1.5 : 1,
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
                      reservedSize: layout.bottom,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final idx = value.round();
                        if (idx < 0 ||
                            idx >= data.length ||
                            !layout.showLabel(idx)) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                          space: 8,
                          child: Text(
                            data[idx].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: layout.index == idx
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: layout.index == idx
                                  ? c.primary
                                  : c.textSecondary,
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
                      reservedSize: layout.axis,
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
                  touchCallback: _createLineScrubHaptic(layout.select),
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
                                color: bar.color ?? c.primary,
                                strokeWidth: 2,
                                strokeColor: c.card,
                              ),
                        ),
                      ),
                  ],
                  touchTooltipData: LineTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    maxContentWidth: math.max(72.0, layout.plot - 24),
                    getTooltipColor: (_) => c.card,
                    tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                    tooltipBorderRadius: CntRadius.smallCorners,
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
                    spots: [
                      for (final (i, p) in data.indexed)
                        p.wealth == null
                            ? FlSpot.nullSpot
                            : FlSpot(i.toDouble(), p.wealth!),
                    ],
                    isCurved: false,
                    color: c.primary,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      checkToShowDot: (spot, bar) =>
                          (spot.y.isFinite &&
                              data.where((p) => p.wealth != null).length ==
                                  1) ||
                          spot.x == layout.index ||
                          bar.spots.length == 1,
                      getDotPainter: (spot, _, bar, _) => FlDotCirclePainter(
                        radius: 3,
                        color: bar.color ?? c.primary,
                        strokeWidth: 1.5,
                        strokeColor: c.card,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          c.primary.withValues(alpha: 0.18),
                          c.primary.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                  LineChartBarData(
                    spots: [
                      for (final (i, p) in data.indexed)
                        FlSpot(i.toDouble(), p.invested),
                    ],
                    isCurved: false,
                    color: c.textSecondary,
                    barWidth: 1.5,
                    dashArray: const [4, 4],
                    dotData: FlDotData(
                      show: true,
                      checkToShowDot: (spot, bar) =>
                          spot.x == layout.index || bar.spots.length == 1,
                      getDotPainter: (spot, _, bar, _) => FlDotCirclePainter(
                        radius: 3,
                        color: bar.color ?? c.primary,
                        strokeWidth: 1.5,
                        strokeColor: c.card,
                      ),
                    ),
                  ),
                ],
              ),
              duration: Duration.zero,
            ),
          ),
        );
      },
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
    if (data.isEmpty) return _emptyPlot(context, height);

    final orderedBenchmarks = [
      for (final b in BenchmarkSeriesKey.values)
        if (activeBenchmarks.contains(b)) b,
    ];

    double minY = 0;
    double maxY = 0;

    for (var i = 0; i < data.length; i++) {
      final p = data[i];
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

    final seriesMeta = <({String label, Color color})>[
      (label: 'Sua carteira', color: c.primary),
      for (final b in orderedBenchmarks) (label: b.label, color: b.colorFor(c)),
    ];

    return CntChartFrame(
      height: height,
      labels: [for (final p in data) p.label],
      read: (i) => [
        (
          label: 'Sua carteira',
          color: c.primary,
          value: AppFormatters.percent(data[i].personalPct),
        ),
        for (final b in orderedBenchmarks)
          (
            label: b.label,
            color: b.colorFor(c),
            value: AppFormatters.percent(b.extract(data[i])),
          ),
      ],
      plot: (layout) {
        final data = layout.window(this.data);
        return SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.only(top: 10, right: 12, bottom: 4),
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: math.max(1, data.length - 1).toDouble(),
                minY: chartMinY,
                maxY: chartMaxY,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: v == 0 ? c.borderStrong : c.borderSubtle,
                    strokeWidth: v == 0 ? 1.5 : 1,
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
                      reservedSize: layout.bottom,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final idx = value.round();
                        if (idx < 0 ||
                            idx >= data.length ||
                            !layout.showLabel(idx)) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                          space: 8,
                          child: Text(
                            data[idx].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: layout.index == idx
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: layout.index == idx
                                  ? c.primary
                                  : c.textSecondary,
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
                      reservedSize: layout.axis,
                      getTitlesWidget: (value, meta) {
                        if (value == meta.min || value == meta.max) {
                          return const SizedBox.shrink();
                        }
                        final prefix = value > 0 ? '+' : '';
                        return SideTitleWidget(
                          meta: meta,
                          space: 8,
                          child: Text(
                            '$prefix${_axisNumber(value)}%',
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
                  touchCallback: _createLineScrubHaptic(layout.select),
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
                                color: bar.color ?? c.primary,
                                strokeWidth: 1.5,
                                strokeColor: c.card,
                              ),
                        ),
                      ),
                  ],
                  touchTooltipData: LineTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    maxContentWidth: math.max(72.0, layout.plot - 24),
                    getTooltipColor: (_) => c.card,
                    tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                    tooltipBorderRadius: CntRadius.smallCorners,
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
                    spots: [
                      for (final (i, p) in data.indexed)
                        FlSpot(i.toDouble(), p.personalPct),
                    ],
                    isCurved: false,
                    color: c.primary,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      checkToShowDot: (spot, bar) =>
                          spot.x == layout.index || bar.spots.length == 1,
                      getDotPainter: (spot, _, bar, _) => FlDotCirclePainter(
                        radius: 3,
                        color: bar.color ?? c.primary,
                        strokeWidth: 1.5,
                        strokeColor: c.card,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          c.primary.withValues(alpha: 0.18),
                          c.primary.withValues(alpha: 0.0),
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
                      isCurved: false,
                      color: b.colorFor(c),
                      dashArray: [4 + b.index * 2, 3],
                      barWidth: 1.75,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        checkToShowDot: (spot, bar) =>
                            spot.x == layout.index || bar.spots.length == 1,
                        getDotPainter: (spot, _, bar, _) => FlDotCirclePainter(
                          radius: 3,
                          color: bar.color ?? c.primary,
                          strokeWidth: 1.5,
                          strokeColor: c.card,
                        ),
                      ),
                    ),
                ],
              ),
              duration: Duration.zero,
            ),
          ),
        );
      },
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

    final visible = [
      for (var i = 0; i < slices.length; i++)
        if (slices[i].percentage > 0 && slices[i].percentage.isFinite) i,
    ];
    if (visible.isEmpty) return _emptyPlot(context, size);

    final sections = [
      for (final i in visible)
        PieChartSectionData(
          value: slices[i].percentage,
          color: hasValidSelection && selectedIndex != i
              ? slices[i].color.withValues(alpha: .42)
              : slices[i].color,
          radius: selectedIndex == i ? size * .158 : size * .124,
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
                    if (onSliceTapped == null) return;
                    if (event is FlTapUpEvent) {
                      final touched =
                          response?.touchedSection?.touchedSectionIndex;
                      if (touched == null ||
                          touched < 0 ||
                          touched >= visible.length) {
                        onSliceTapped!(null);
                      } else if (visible[touched] == selectedIndex) {
                        onSliceTapped!(null);
                      } else {
                        onSliceTapped!(visible[touched]);
                      }
                    }
                  },
                ),
              ),
              duration: Duration.zero,
            ),
            IgnorePointer(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: size * .18),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: size * .62,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          activeSlice != null
                              ? activeSlice.label
                              : '${visible.length} classes',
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
                              ? '${activeSlice.percentage.toStringAsFixed(1).replaceAll('.', ',')}%'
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
                            activeSlice != null
                                ? activeSlice.valueBrl
                                : totalBrl,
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
    if (values.length < 2 || values.any((v) => !v.isFinite)) {
      return SizedBox(
        width: width,
        height: height,
        child: Center(
          child: Tooltip(
            message: 'Histórico insuficiente',
            child: Text('—', style: context.cntText.label),
          ),
        ),
      );
    }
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

  // A posição pode ter retorno negativo mesmo quando a cotação recente subiu.
  List<double> get displayValues => values;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = displayValues;
    if (pts.length < 2 || pts.any((v) => !v.isFinite)) return;
    final minVal = pts.reduce(math.min);
    final maxVal = pts.reduce(math.max);
    final range = (maxVal - minVal).abs() < 1e-6 ? 1.0 : (maxVal - minVal);

    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final x = (i / (pts.length - 1)) * size.width;
      final normalized = maxVal == minVal ? 0.5 : (pts[i] - minVal) / range;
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
    canvas.drawCircle(
      Offset(
        size.width - 1.8,
        size.height -
            2 -
            (maxVal == minVal ? 0.5 : (pts.last - minVal) / range) *
                (size.height - 4),
      ),
      1.8,
      Paint()..color = color,
    );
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
    if (data.isEmpty) return _emptyPlot(context, height);
    final maxVal = data.fold<double>(
      100,
      (prev, e) => math.max(prev, e.totalStack),
    );
    final maxY = maxVal * 1.18;

    return CntChartFrame(
      height: height,
      labels: [for (final p in data) p.monthLabel],
      selected: selectedMonthIndex,
      read: (i) => [
        (
          label: 'Recebido',
          color: c.primary,
          value: isMasked ? 'R\$ •••' : AppFormatters.brl(data[i].received),
        ),
        (
          label: 'Anunciado',
          color: c.info,
          value: isMasked ? 'R\$ •••' : AppFormatters.brl(data[i].announced),
        ),
        (
          label: 'Estimado',
          color: c.warning,
          value: isMasked ? 'R\$ •••' : AppFormatters.brl(data[i].estimated),
        ),
      ],
      plot: (layout) {
        final data = layout.window(this.data);
        return SizedBox(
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
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: v == 0 ? c.borderStrong : c.borderSubtle,
                    strokeWidth: v == 0 ? 1.5 : 1,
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
                      reservedSize: layout.bottom,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 ||
                            idx >= data.length ||
                            !layout.showLabel(idx)) {
                          return const SizedBox.shrink();
                        }
                        final isSelected =
                            selectedMonthIndex == idx + layout.start;
                        return SideTitleWidget(
                          meta: meta,
                          fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                          space: 8,
                          child: Text(
                            data[idx].monthLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                      reservedSize: layout.axis,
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
                        layout.select(idx);
                        onMonthTapped?.call(
                          selectedMonthIndex == idx + layout.start
                              ? null
                              : idx + layout.start,
                        );
                      }
                    }
                  },
                  touchTooltipData: BarTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    maxContentWidth: math.max(72.0, layout.plot - 24),
                    getTooltipColor: (_) => c.elevated,
                    tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                    tooltipBorderRadius: CntRadius.smallCorners,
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
                          selectedMonthIndex != null &&
                          selectedMonthIndex != i + layout.start;
                      final alpha = dimmed ? 0.32 : 0.94;
                      final s1 = pt.received;
                      final s2 = s1 + pt.announced;
                      final s3 = s2 + pt.estimated;

                      return BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: s3,
                            width: layout.rod(44),
                            borderRadius: BorderRadius.zero,
                            rodStackItems: [
                              if (pt.received > 0)
                                BarChartRodStackItem(
                                  0,
                                  s1,
                                  c.primary.withValues(alpha: alpha),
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
        );
      },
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
    this.otherLabel = 'Stocks EUA',
  });

  final List<AnnualDividendBarPoint> data;
  final bool isMasked;
  final double height;
  final String otherLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    if (data.isEmpty) return _emptyPlot(context, height);
    final maxY =
        data.fold<double>(100, (prev, e) => math.max(prev, e.total)) * 1.18;
    final acoesColor = c.assetClassColor('Ações BR');
    final fiisColor = c.assetClassColor('FIIs');
    final euaColor = c.assetClassColor('Stocks EUA');

    return CntChartFrame(
      height: height,
      labels: [for (final p in data) p.yearLabel],
      read: (i) => [
        (
          label: 'Ações BR',
          color: acoesColor,
          value: isMasked ? 'R\$ •••' : AppFormatters.brl(data[i].acoesBr),
        ),
        (
          label: 'FIIs',
          color: fiisColor,
          value: isMasked ? 'R\$ •••' : AppFormatters.brl(data[i].fiis),
        ),
        (
          label: otherLabel,
          color: euaColor,
          value: isMasked ? 'R\$ •••' : AppFormatters.brl(data[i].stocksEua),
        ),
      ],
      plot: (layout) {
        final data = layout.window(this.data);
        return SizedBox(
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
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: v == 0 ? c.borderStrong : c.borderSubtle,
                    strokeWidth: v == 0 ? 1.5 : 1,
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
                      reservedSize: layout.bottom,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 ||
                            idx >= data.length ||
                            !layout.showLabel(idx)) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                          space: 8,
                          child: Text(
                            data[idx].yearLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                      reservedSize: layout.axis,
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
                  touchCallback: _createBarScrubHaptic(layout.select),
                  touchTooltipData: BarTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    maxContentWidth: math.max(72.0, layout.plot - 24),
                    getTooltipColor: (_) => c.elevated,
                    tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                    tooltipBorderRadius: CntRadius.smallCorners,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final pt = data[groupIndex];
                      String fmt(double v) =>
                          isMasked ? 'R\$ •••' : AppFormatters.brl(v);
                      return BarTooltipItem(
                        '${pt.yearLabel}\n'
                        'Ações BR: ${fmt(pt.acoesBr)}\n'
                        'FIIs: ${fmt(pt.fiis)}\n'
                        '$otherLabel: ${fmt(pt.stocksEua)}',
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
                          width: layout.rod(54),
                          borderRadius: BorderRadius.zero,
                          rodStackItems: [
                            BarChartRodStackItem(
                              0,
                              data[i].acoesBr,
                              acoesColor,
                            ),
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
        );
      },
    );
  }
}

/// Grouped Monthly YoY Comparison Bar Chart (`2025` vs `2026`).
class CntMonthlyComparisonBarChart extends StatelessWidget {
  final String previousLabel, currentLabel;
  const CntMonthlyComparisonBarChart({
    this.previousLabel = "Período anterior",
    this.currentLabel = "Período atual",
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
    if (data.isEmpty) return _emptyPlot(context, height);
    final maxY =
        data.fold<double>(
          100,
          (prev, e) => math.max(prev, math.max(e.received, e.prevYear)),
        ) *
        1.18;

    return CntChartFrame(
      height: height,
      labels: [for (final p in data) p.monthLabel],
      read: (i) => [
        (
          label: previousLabel,
          color: c.textSecondary,
          value: isMasked ? 'R\$ •••' : AppFormatters.brl(data[i].prevYear),
        ),
        (
          label: currentLabel,
          color: c.primary,
          value: isMasked ? 'R\$ •••' : AppFormatters.brl(data[i].received),
        ),
      ],
      plot: (layout) {
        final data = layout.window(this.data);
        return SizedBox(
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
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: v == 0 ? c.borderStrong : c.borderSubtle,
                    strokeWidth: v == 0 ? 1.5 : 1,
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
                      reservedSize: layout.bottom,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 ||
                            idx >= data.length ||
                            !layout.showLabel(idx)) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                          space: 8,
                          child: Text(
                            data[idx].monthLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: layout.index == idx
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: layout.index == idx
                                  ? c.primary
                                  : c.textSecondary,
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
                      reservedSize: layout.axis,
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
                  touchCallback: _createBarScrubHaptic(layout.select),
                  touchTooltipData: BarTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    maxContentWidth: math.max(72.0, layout.plot - 24),
                    getTooltipColor: (_) => c.elevated,
                    tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                    tooltipBorderRadius: CntRadius.smallCorners,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final pt = data[groupIndex];
                      String fmt(double v) =>
                          isMasked ? 'R\$ •••' : AppFormatters.brl(v);
                      return BarTooltipItem(
                        '${pt.monthLabel}\n$previousLabel: ${fmt(pt.prevYear)}\n$currentLabel: ${fmt(pt.received)}',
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
                      barsSpace: layout.gap,
                      barRods: [
                        BarChartRodData(
                          toY: data[i].prevYear,
                          width: layout.rod(20, groups: 2),
                          color: c.textSecondary,
                          borderRadius: BorderRadius.zero,
                        ),
                        BarChartRodData(
                          toY: data[i].received,
                          width: layout.rod(20, groups: 2),
                          color: c.primary,
                          borderRadius: BorderRadius.zero,
                        ),
                      ],
                    ),
                ],
              ),
              duration: Duration.zero,
            ),
          ),
        );
      },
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
    if (data.isEmpty) return _emptyPlot(context, height);
    final maxY =
        data.fold<double>(
          1,
          (prev, e) =>
              math.max(prev, math.max(e.primaryValue, e.secondaryValue ?? 0)),
        ) *
        1.22;

    return CntChartFrame(
      height: height,
      labels: [for (final p in data) p.label],
      read: (i) => [
        (
          label: primaryLabel,
          color: c.primary,
          value: _reading(data[i].primaryValue, valueSuffix),
        ),
        if (secondaryLabel != null)
          (
            label: secondaryLabel!,
            color: c.positive,
            value: _reading(data[i].secondaryValue, valueSuffix),
          ),
      ],
      plot: (layout) {
        final data = layout.window(this.data);
        return SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.only(top: 10, right: 8, bottom: 2),
            child: BarChart(
              BarChartData(
                minY:
                    data.fold<double>(
                      0,
                      (v, p) => math.min(
                        v,
                        math.min(p.primaryValue, p.secondaryValue ?? 0),
                      ),
                    ) *
                    1.18,
                maxY: maxY,
                alignment: BarChartAlignment.spaceAround,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: v == 0 ? c.borderStrong : c.borderSubtle,
                    strokeWidth: v == 0 ? 1.5 : 1,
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
                      reservedSize: layout.bottom,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 ||
                            idx >= data.length ||
                            !layout.showLabel(idx)) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                          space: 6,
                          child: Text(
                            data[idx].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: layout.index == idx
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: layout.index == idx
                                  ? c.primary
                                  : c.textSecondary,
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
                      reservedSize: layout.axis,
                      getTitlesWidget: (value, meta) {
                        if (value == meta.max) return const SizedBox.shrink();
                        return SideTitleWidget(
                          meta: meta,
                          space: 6,
                          child: Text(
                            '${_axisNumber(value)}$valueSuffix',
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
                  touchCallback: _createBarScrubHaptic(layout.select),
                  touchTooltipData: BarTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    maxContentWidth: math.max(72.0, layout.plot - 24),
                    getTooltipColor: (_) => c.elevated,
                    tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                    tooltipBorderRadius: CntRadius.smallCorners,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final item = data[groupIndex];
                      final lines = <String>[
                        item.label,
                        '$primaryLabel: ${item.primaryValue.toStringAsFixed(2).replaceAll('.', ',')}$valueSuffix',
                        if (item.secondaryValue != null &&
                            secondaryLabel != null)
                          '$secondaryLabel: ${item.secondaryValue!.toStringAsFixed(2).replaceAll('.', ',')}$valueSuffix',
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
                      barsSpace: layout.gap,
                      barRods: [
                        BarChartRodData(
                          toY: data[i].primaryValue,
                          width: layout.rod(
                            38,
                            groups: data[i].secondaryValue != null ? 2 : 1,
                          ),
                          color: c.primary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(5),
                          ),
                        ),
                        if (data[i].secondaryValue != null)
                          BarChartRodData(
                            toY: data[i].secondaryValue!,
                            width: layout.rod(38, groups: 2),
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
        );
      },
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
    if (data.isEmpty) return _emptyPlot(context, height);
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

    final has2028 = data.any((p) => p.value2028 != null),
        has2029 = data.any((p) => p.value2029 != null);
    return CntChartFrame(
      height: height,
      labels: [for (final p in data) p.label],
      read: (i) => [
        (
          label: '2026',
          color: c.primary,
          value: _reading(data[i].value2026, unitSuffix),
        ),
        (
          label: '2027',
          color: c.info,
          value: _reading(data[i].value2027, unitSuffix),
        ),
        if (has2028)
          (
            label: '2028',
            color: c.positive,
            value: _reading(data[i].value2028, unitSuffix),
          ),
        if (has2029)
          (
            label: '2029',
            color: c.warning,
            value: _reading(data[i].value2029, unitSuffix),
          ),
      ],
      plot: (layout) {
        final data = layout.window(this.data);
        return SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.only(top: 10, right: 12, bottom: 2),
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: math.max(1, data.length - 1).toDouble(),
                minY: minY - pad,
                maxY: maxY + pad,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: v == 0 ? c.borderStrong : c.borderSubtle,
                    strokeWidth: v == 0 ? 1.5 : 1,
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
                      reservedSize: layout.bottom,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final idx = value.round();
                        if (idx < 0 ||
                            idx >= data.length ||
                            !layout.showLabel(idx)) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                          space: 6,
                          child: Text(
                            data[idx].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: layout.index == idx
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: layout.index == idx
                                  ? c.primary
                                  : c.textSecondary,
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
                      reservedSize: layout.axis,
                      getTitlesWidget: (value, meta) {
                        if (value == meta.min || value == meta.max) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          space: 6,
                          child: Text(
                            '${value.toStringAsFixed(2).replaceAll('.', ',')}$unitSuffix',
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
                  touchCallback: _createLineScrubHaptic(layout.select),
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
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    maxContentWidth: math.max(72.0, layout.plot - 24),
                    getTooltipColor: (_) => c.card,
                    tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                    tooltipBorderRadius: CntRadius.smallCorners,
                    getTooltipItems: (spots) => spots.map((spot) {
                      final idx = spot.x.round().clamp(0, data.length - 1);
                      final year = switch (spot.barIndex) {
                        0 => '2026',
                        1 => '2027',
                        2 => has2028 ? '2028' : '2029',
                        _ => '2029',
                      };
                      final prefix = spot.barIndex == 0
                          ? '${data[idx].label}\n'
                          : '';
                      return LineTooltipItem(
                        '$prefix$year: ${spot.y.toStringAsFixed(2).replaceAll('.', ',')}$unitSuffix',
                        CntTheme.monoNum(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: spot.bar.color ?? c.textPrimary,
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
                    isCurved: false,
                    color: c.primary,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          c.primary.withValues(alpha: 0.18),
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
                    isCurved: false,
                    color: c.info,
                    barWidth: 2.0,
                    dashArray: const [5, 4],
                    dotData: FlDotData(
                      show: true,
                      checkToShowDot: (spot, bar) =>
                          spot.x == layout.index || bar.spots.length == 1,
                      getDotPainter: (spot, _, bar, _) => FlDotCirclePainter(
                        radius: 3,
                        color: bar.color ?? c.primary,
                        strokeWidth: 1.5,
                        strokeColor: c.card,
                      ),
                    ),
                  ),
                  if (data.any((p) => p.value2028 != null))
                    LineChartBarData(
                      spots: [
                        for (var i = 0; i < data.length; i++)
                          if (data[i].value2028 != null)
                            FlSpot(i.toDouble(), data[i].value2028!)
                          else
                            FlSpot.nullSpot,
                      ],
                      isCurved: false,
                      color: c.positive,
                      barWidth: 2.0,
                      dashArray: const [2, 3],
                      dotData: FlDotData(
                        show: true,
                        checkToShowDot: (spot, bar) =>
                            spot.x == layout.index || bar.spots.length == 1,
                        getDotPainter: (spot, _, bar, _) => FlDotCirclePainter(
                          radius: 3,
                          color: bar.color ?? c.primary,
                          strokeWidth: 1.5,
                          strokeColor: c.card,
                        ),
                      ),
                    ),
                  if (data.any((p) => p.value2029 != null))
                    LineChartBarData(
                      spots: [
                        for (var i = 0; i < data.length; i++)
                          if (data[i].value2029 != null)
                            FlSpot(i.toDouble(), data[i].value2029!)
                          else
                            FlSpot.nullSpot,
                      ],
                      isCurved: false,
                      color: c.warning,
                      barWidth: 2.0,
                      dashArray: const [8, 3],
                      dotData: FlDotData(
                        show: true,
                        checkToShowDot: (spot, bar) =>
                            spot.x == layout.index || bar.spots.length == 1,
                        getDotPainter: (spot, _, bar, _) => FlDotCirclePainter(
                          radius: 3,
                          color: bar.color ?? c.primary,
                          strokeWidth: 1.5,
                          strokeColor: c.card,
                        ),
                      ),
                    ),
                ],
              ),
              duration: Duration.zero,
            ),
          ),
        );
      },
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
    if (data.isEmpty) return _emptyPlot(context, height);
    final compactBrl = NumberFormat.compactCurrency(
      locale: 'pt_BR',
      symbol: 'R\$ ',
    );

    return CntChartFrame(
      height: height,
      labels: [for (final p in data) p.yearLabel],
      read: (i) => [
        (
          label: 'Base',
          color: c.primary,
          value: isMasked ? 'R\$ •••' : AppFormatters.brl(data[i].baseBrl),
        ),
        if (showScenarios)
          (
            label: 'Otimista (+2 pp)',
            color: c.positive,
            value: isMasked
                ? 'R\$ •••'
                : AppFormatters.brl(data[i].optimisticBrl),
          ),
        if (showScenarios)
          (
            label: 'Conservador (-2 pp)',
            color: c.textSecondary,
            value: isMasked
                ? 'R\$ •••'
                : AppFormatters.brl(data[i].conservativeBrl),
          ),
        (
          label: 'Meta FIRE',
          color: c.warning,
          value: isMasked ? 'R\$ •••' : AppFormatters.brl(fireTargetBrl),
        ),
      ],
      plot: (layout) {
        final data = layout.window(this.data);
        double maxY = math.max(1, fireTargetBrl * 1.1);
        for (final p in data) {
          maxY = math.max(maxY, p.baseBrl);
          if (showScenarios) {
            maxY = math.max(maxY, math.max(p.optimisticBrl, p.conservativeBrl));
          }
        }

        return SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.only(top: 12, right: 12, bottom: 4),
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: math.max(1, data.length - 1).toDouble(),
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
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: v == 0 ? c.borderStrong : c.borderSubtle,
                    strokeWidth: v == 0 ? 1.5 : 1,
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
                      reservedSize: layout.bottom,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final idx = value.round();
                        if (idx < 0 ||
                            idx >= data.length ||
                            !layout.showLabel(idx)) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                          space: 6,
                          child: Text(
                            data[idx].yearLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: layout.index == idx
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: layout.index == idx
                                  ? c.primary
                                  : c.textSecondary,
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
                      reservedSize: layout.axis,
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
                  touchCallback: _createLineScrubHaptic(layout.select),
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
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    maxContentWidth: math.max(72.0, layout.plot - 24),
                    getTooltipColor: (_) => c.card,
                    tooltipBorder: BorderSide(color: c.borderStrong, width: 1),
                    tooltipBorderRadius: CntRadius.smallCorners,
                    getTooltipItems: (spots) => spots.map((spot) {
                      final idx = spot.x.round().clamp(0, data.length - 1);
                      final label = switch (spot.barIndex) {
                        0 => 'Base',
                        1 => 'Otimista',
                        _ => 'Conservador',
                      };
                      final color = switch (spot.barIndex) {
                        0 => c.primary,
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
                    isCurved: false,
                    color: c.primary,
                    barWidth: 2.5,
                    dotData: FlDotData(
                      show: true,
                      checkToShowDot: (spot, bar) =>
                          spot.x == layout.index || bar.spots.length == 1,
                      getDotPainter: (spot, _, bar, _) => FlDotCirclePainter(
                        radius: 3,
                        color: bar.color ?? c.primary,
                        strokeWidth: 1.5,
                        strokeColor: c.card,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          c.primary.withValues(alpha: 0.18),
                          c.primary.withValues(alpha: 0.0),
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
                      isCurved: false,
                      color: c.positive,
                      barWidth: 1.75,
                      dashArray: const [5, 4],
                      dotData: FlDotData(
                        show: true,
                        checkToShowDot: (spot, bar) =>
                            spot.x == layout.index || bar.spots.length == 1,
                        getDotPainter: (spot, _, bar, _) => FlDotCirclePainter(
                          radius: 3,
                          color: bar.color ?? c.primary,
                          strokeWidth: 1.5,
                          strokeColor: c.card,
                        ),
                      ),
                    ),
                    LineChartBarData(
                      spots: [
                        for (var i = 0; i < data.length; i++)
                          FlSpot(i.toDouble(), data[i].conservativeBrl),
                      ],
                      isCurved: false,
                      color: c.textSecondary,
                      barWidth: 1.5,
                      dashArray: const [4, 4],
                      dotData: FlDotData(
                        show: true,
                        checkToShowDot: (spot, bar) =>
                            spot.x == layout.index || bar.spots.length == 1,
                        getDotPainter: (spot, _, bar, _) => FlDotCirclePainter(
                          radius: 3,
                          color: bar.color ?? c.primary,
                          strokeWidth: 1.5,
                          strokeColor: c.card,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              duration: Duration.zero,
            ),
          ),
        );
      },
    );
  }
}

/// Magnetic horizontal-only distance calculator so hovering anywhere vertically
/// inside a chart snaps the crosshair & tooltip cleanly to the nearest X column.
double _magneticXDistance(Offset touchPoint, Offset spotPixelCoordinates) =>
    (touchPoint.dx - spotPixelCoordinates.dx).abs();

/// Emits [CntHaptics.selection] only when the scrubbed X index changes.
void Function(FlTouchEvent, LineTouchResponse?) _createLineScrubHaptic(
  ValueChanged<int> select,
) {
  int? lastIdx;
  return (event, response) {
    final spots = response?.lineBarSpots;
    if (spots == null || spots.isEmpty) {
      if (event is FlPointerExitEvent || event is FlPanEndEvent) {
        lastIdx = null;
      }
      return;
    }
    final idx = spots.first.x.round();
    if (event is FlTapUpEvent) select(idx);
    if (idx != lastIdx) {
      lastIdx = idx;
      CntHaptics.selection();
    }
  };
}

void Function(FlTouchEvent, BarTouchResponse?) _createBarScrubHaptic(
  ValueChanged<int> select,
) {
  int? lastIdx;
  return (event, response) {
    final idx = response?.spot?.touchedBarGroupIndex;
    if (idx == null) {
      if (event is FlPointerExitEvent || event is FlPanEndEvent) {
        lastIdx = null;
      }
      return;
    }
    if (event is FlTapUpEvent) select(idx);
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

String _reading(double? value, String unit) => value == null
    ? 'N/D'
    : '${value.toStringAsFixed(2).replaceAll('.', ',')}$unit';
String _axisNumber(double v) => NumberFormat('#,##0.##', 'pt_BR').format(v);
Widget _emptyPlot(BuildContext context, double height) => SizedBox(
  height: height,
  child: Center(
    child: Text('Sem dados para este período', style: context.cntText.body),
  ),
);

/// Annualized spot rates by term. Labels are supplied by the market feed.
typedef CntYieldPoint = ({
  String label,
  double pre,
  double real,
  double implied,
});

class CntYieldCurveChart extends StatelessWidget {
  const CntYieldCurveChart({super.key, required this.data});
  final List<CntYieldPoint> data;
  @override
  Widget build(BuildContext context) {
    const height = 260.0;
    if (data.isEmpty) return _emptyPlot(context, height);
    final c = context.cnt;
    final series =
        <({String label, Color color, double Function(CntYieldPoint) read})>[
          (label: 'Pré · % a.a.', color: c.primary, read: (p) => p.pre),
          (
            label: 'IPCA+ · % a.a.',
            color: c.benchmarkColor('cdi'),
            read: (p) => p.real,
          ),
          (
            label: 'Inflação implícita',
            color: c.benchmarkColor('ipca'),
            read: (p) => p.implied,
          ),
        ];
    return CntChartFrame(
      height: height,
      labels: [for (final row in data) row.label],
      read: (i) => [
        for (final line in series)
          (
            label: line.label,
            color: line.color,
            value: _reading(line.read(data[i]), '%'),
          ),
      ],
      plot: (layout) {
        final data = layout.window(this.data);
        return SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.only(top: 12, right: 12),
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: math.max(1, data.length - 1).toDouble(),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: c.borderSubtle, strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: layout.axis,
                      minIncluded: false,
                      maxIncluded: false,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(
                          '${_axisNumber(value)}%',
                          style: context.cntText.chartAxis,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: layout.bottom,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final i = value.round();
                        if (i < 0 || i >= data.length || !layout.showLabel(i)) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                          child: Text(
                            data[i].label,
                            style: context.cntText.chartAxis,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineTouchData: LineTouchData(
                  distanceCalculator: _magneticXDistance,
                  touchSpotThreshold: double.infinity,
                  touchCallback: _createLineScrubHaptic(layout.select),
                  touchTooltipData: LineTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipColor: (_) => c.elevated,
                    tooltipBorderRadius: CntRadius.smallCorners,
                    getTooltipItems: (spots) => [
                      for (final spot in spots)
                        LineTooltipItem(
                          '${spot == spots.first ? '${data[spot.x.round()].label}\n' : ''}${series[spot.barIndex].label}  ${_reading(spot.y, '%')}',
                          context.cntText.labelSemiBold.copyWith(
                            color: c.textPrimary,
                          ),
                          textAlign: TextAlign.left,
                        ),
                    ],
                  ),
                ),
                lineBarsData: [
                  for (final (i, line) in series.indexed)
                    LineChartBarData(
                      spots: [
                        for (final (j, point) in data.indexed)
                          FlSpot(j.toDouble(), line.read(point)),
                      ],
                      color: line.color,
                      barWidth: i == 0 ? 2.5 : 2,
                      dashArray: i == 0 ? null : [i * 4, 3],
                      dotData: FlDotData(
                        checkToShowDot: (spot, _) => spot.x == layout.index,
                      ),
                      belowBarData: BarAreaData(
                        show: i == 0,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            c.primary.withValues(alpha: .18),
                            c.primary.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              duration: Duration.zero,
            ),
          ),
        );
      },
    );
  }
}

typedef CntFlowPoint = ({
  String date,
  double foreign,
  double institutional,
  double individual,
});

/// Signed flow amounts supplied in millions of reais.
class CntInvestorFlowChart extends StatelessWidget {
  const CntInvestorFlowChart({required this.data, super.key});
  final List<CntFlowPoint> data;
  @override
  Widget build(BuildContext context) {
    const height = 248.0;
    if (data.isEmpty) return _emptyPlot(context, height);
    final c = context.cnt;
    final lines =
        <({String label, Color color, double Function(CntFlowPoint) read})>[
          (label: 'Estrangeiros', color: c.primary, read: (p) => p.foreign),
          (
            label: 'Institucionais',
            color: c.benchmarkColor('cdi'),
            read: (p) => p.institutional,
          ),
          (
            label: 'Pessoas físicas',
            color: c.benchmarkColor('ipca'),
            read: (p) => p.individual,
          ),
        ];
    String amount(double v) => 'R\$ ${_reading(v, ' mi')}';
    final values = [
      0.0,
      for (final point in data)
        for (final line in lines) line.read(point),
    ];
    final low = values.reduce(math.min), high = values.reduce(math.max);
    return CntChartFrame(
      height: height,
      labels: [for (final row in data) row.date],
      read: (i) => [
        for (final line in lines)
          (
            label: line.label,
            color: line.color,
            value: amount(line.read(data[i])),
          ),
      ],
      plot: (layout) {
        final data = layout.window(this.data);
        return SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.only(top: 12, right: 12),
            child: BarChart(
              BarChartData(
                minY: low * 1.12,
                maxY: high == low ? 1 : high * 1.12,
                alignment: BarChartAlignment.spaceAround,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: v == 0 ? c.textSecondary : c.borderSubtle,
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: layout.axis,
                      minIncluded: false,
                      maxIncluded: false,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(
                          _axisNumber(value),
                          style: context.cntText.chartAxis,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: layout.bottom,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final i = value.round();
                        if (i < 0 ||
                            i >= data.length ||
                            !layout.showLabel(i, labelWidth: 82)) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                          child: Text(
                            data[i].date,
                            style: context.cntText.chartAxis,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchCallback: _createBarScrubHaptic(layout.select),
                  touchTooltipData: BarTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipColor: (_) => c.elevated,
                    tooltipBorderRadius: CntRadius.smallCorners,
                    getTooltipItem: (group, i, rod, j) => BarTooltipItem(
                      '${data[i].date}\n${lines[j].label}\n${amount(rod.toY)}',
                      context.cntText.labelSemiBold,
                      textAlign: TextAlign.left,
                    ),
                  ),
                ),
                barGroups: [
                  for (final (i, row) in data.indexed)
                    BarChartGroupData(
                      x: i,
                      barsSpace: layout.gap,
                      barRods: [
                        for (final line in lines)
                          BarChartRodData(
                            toY: line.read(row),
                            color: line.color,
                            width: layout.rod(18, groups: 3),
                            borderRadius: BorderRadius.zero,
                          ),
                      ],
                    ),
                ],
              ),
              duration: Duration.zero,
            ),
          ),
        );
      },
    );
  }
}
