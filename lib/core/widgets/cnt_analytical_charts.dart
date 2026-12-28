import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:fl_chart/fl_chart.dart';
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
    this.additional = const {},
  });

  final String label;
  final double personalPct;
  final double cdiPct;
  final double ipcaPct;
  final double ibovPct;
  final double ifixPct;
  final double sp500Pct;
  final Map<BenchmarkSeriesKey, double> additional;
}

/// Benchmark series keys matching `PulsoView.tsx`.
enum BenchmarkSeriesKey {
  cdi('CDI'),
  ipca('IPCA'),
  ibov('IBOV', '^BVSP', 'BRL'),
  ifix('IFIX', 'IFIX', 'BRL'),
  sp500('S&P 500', '^GSPC', 'USD'),
  nasdaq('Nasdaq Composite', '^IXIC', 'USD'),
  dow('Dow Jones', '^DJI', 'USD'),
  ftse('FTSE 100', '^FTSE', 'GBP'),
  nikkei('Nikkei 225', '^N225', 'JPY'),
  dax('DAX', '^GDAXI', 'EUR');

  const BenchmarkSeriesKey(this.label, [this.symbol, this.currency]);

  final String label;
  final String? symbol, currency;
  String get displayLabel => currency == null ? label : '$label · $currency';

  Color colorFor(CntColors c) => c.benchmarkColor(name);

  /// O traço da série no gráfico e na legenda.
  List<int> get dash => CntChartTheme.benchmarkDash[name]!;

  double extract(BenchmarkReturnPoint p) => switch (this) {
    BenchmarkSeriesKey.cdi => p.cdiPct,
    BenchmarkSeriesKey.ipca => p.ipcaPct,
    BenchmarkSeriesKey.ibov => p.ibovPct,
    BenchmarkSeriesKey.ifix => p.ifixPct,
    BenchmarkSeriesKey.sp500 => p.sp500Pct,
    _ => p.additional[this] ?? double.nan,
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

/// Evolução com lacunas nos meses sem saldo disponível.
class CntWealthEvolutionChart extends StatelessWidget {
  const CntWealthEvolutionChart({
    super.key,
    required this.data,
    required this.isMasked,
    this.height,
  });

  final List<WealthPoint> data;
  final bool isMasked;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return CntChartFrame(
      title: 'Evolução do patrimônio',
      change: CntReadingChange.neutral,
      height: height,
      labels: [for (final p in data) p.label],
      series: [
        CntSeries('Patrimônio', c.primary, (i) => data[i].wealth),
        CntSeries(
          'Valor investido',
          c.textSecondary,
          (i) => data[i].invested,
          dash: CntChartTheme.investedDash,
        ),
      ],
      missing: 'Indisponível',
      masked: isMasked,
      axisPrefix: 'R\$ ',
      format: AppFormatters.brl,
      readOnExplore: true,
    );
  }
}

/// Cumulative Return (%) vs Benchmarks (1:1 with `PulsoView.tsx` LineChart).
class CntBenchmarkReturnChart extends StatelessWidget {
  const CntBenchmarkReturnChart({
    super.key,
    required this.data,
    required this.activeBenchmarks,
    this.height,
  });

  final List<BenchmarkReturnPoint> data;
  final Set<BenchmarkSeriesKey> activeBenchmarks;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return CntChartFrame(
      title: 'Rentabilidade da carteira',
      height: height,
      labels: [for (final p in data) p.label],
      series: [
        CntSeries('Sua carteira', c.primary, (i) => data[i].personalPct),
        for (final b in BenchmarkSeriesKey.values)
          if (activeBenchmarks.contains(b) &&
              data.any((point) => b.extract(point).isFinite))
            CntSeries(
              b.displayLabel,
              b.colorFor(c),
              (i) => b.extract(data[i]),
              legendLabel: b == BenchmarkSeriesKey.nasdaq
                  ? 'Nasdaq · USD'
                  : null,
              dash: b.dash,
            ),
      ],
      zeroBaseline: true,
      axisSuffix: '%',
      format: AppFormatters.percent,
    );
  }
}

/// Interactive Thin Donut Ring (1:1 with `PulsoView.tsx` Allocation Dial).
class CntAllocationDonutChart extends StatefulWidget {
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
  State<CntAllocationDonutChart> createState() =>
      _CntAllocationDonutChartState();
}

class _CntAllocationDonutChartState extends State<CntAllocationDonutChart> {
  int? _hover;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final slices = widget.slices;
    final size = widget.size;

    final visible = [
      for (var i = 0; i < slices.length; i++)
        if (slices[i].percentage > 0 && slices[i].percentage.isFinite) i,
    ];
    if (visible.isEmpty) return cntChartEmpty(context, size);
    final selectedIndex = _hover ?? widget.selectedIndex;
    final hasValidSelection = visible.contains(selectedIndex);
    final activeSlice = hasValidSelection ? slices[selectedIndex!] : null;

    final sections = [
      for (final i in visible)
        PieChartSectionData(
          value: slices[i].percentage,
          color: hasValidSelection && selectedIndex != i
              ? slices[i].color.withValues(alpha: .42)
              : slices[i].color,
          cornerRadius: visible.length == 1 || slices[i].percentage < 3
              ? 0
              : size * .023,
          gradient: c.highContrast || (hasValidSelection && selectedIndex != i)
              ? null
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(slices[i].color, c.card, .22)!,
                    slices[i].color,
                  ],
                ),
          radius: selectedIndex == i ? size * .134 : size * .10,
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
                sectionsSpace: visible.length == 1 ? 0 : 4,
                centerSpaceRadius: size * .36,
                sections: sections,
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    final touched =
                        response?.touchedSection?.touchedSectionIndex;
                    final slice =
                        touched != null &&
                            touched >= 0 &&
                            touched < visible.length
                        ? visible[touched]
                        : null;
                    if (event is FlPointerHoverEvent ||
                        event is FlPointerExitEvent) {
                      final next = event is FlPointerExitEvent ? null : slice;
                      if (next != _hover) setState(() => _hover = next);
                    } else if (event is FlTapUpEvent) {
                      if (_hover != null) setState(() => _hover = null);
                      widget.onSliceTapped?.call(
                        slice == widget.selectedIndex ? null : slice,
                      );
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
                              : visible.length == 1
                              ? '1 classe'
                              : '${visible.length} classes',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: t.labelSemiBold.copyWith(
                            color: activeSlice?.color ?? c.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          activeSlice != null
                              ? '${activeSlice.percentage.toStringAsFixed(1).replaceAll('.', ',')}%'
                              : '100%',
                          style: t.kpiValueSm.copyWith(
                            fontSize: size * .155,
                            letterSpacing: -1,
                            fontWeight: FontWeight.w600,
                            fontFeatures: CntTheme.tabular,
                          ),
                        ),
                        const SizedBox(height: 2),
                        CntMaskedValue(
                          AppFormatters.brl(
                            activeSlice != null
                                ? activeSlice.valueBrl
                                : widget.totalBrl,
                          ),
                          placeholder: CntChartFrame.maskedAmount,
                          style: t.label,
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
          child: CntTooltip(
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
/// Apelido de [CntAssetLogo], até a migração das telas.
class CntAssetMonogram extends StatelessWidget {
  const CntAssetMonogram({
    super.key,
    required this.ticker,
    this.brandCode = '',
    this.accentColor,
    this.size = CntSize.logoMd,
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
// Bar & Stacked Bar Charts (Proventos & Meus ativos Raio-X)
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
    this.totalLabel,
    this.height,
  });

  /// Leads with the year's total until a month is chosen.
  final String? totalLabel;
  final List<MonthlyDividendBarPoint> data;
  final bool isMasked;
  final int? selectedMonthIndex;
  final ValueChanged<int?>? onMonthTapped;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return CntChartFrame(
      title: 'Proventos por mês',
      height: height,
      labels: [for (final p in data) p.monthLabel],
      kind: CntPlotKind.stacked,
      series: [
        CntSeries('Recebido', c.primary, (i) => data[i].received),
        CntSeries('Anunciado', c.info, (i) => data[i].announced),
        if (data.any((p) => p.estimated != 0))
          CntSeries(
            'Estimado',
            c.textSecondary,
            (i) => data[i].estimated,
            hatched: true,
          ),
      ],
      selected: selectedMonthIndex,
      totalLabel: totalLabel,
      onBarTap: onMonthTapped == null
          ? null
          : (i) => onMonthTapped!(selectedMonthIndex == i ? null : i),
      masked: isMasked,
      axisPrefix: 'R\$ ',
      format: AppFormatters.brl,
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
    this.height,
    this.otherLabel = 'Stocks EUA',
  });

  final List<AnnualDividendBarPoint> data;
  final bool isMasked;
  final double? height;
  final String otherLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return CntChartFrame(
      title: 'Proventos por ano e classe',
      height: height,
      labels: [for (final p in data) p.yearLabel],
      kind: CntPlotKind.stacked,
      series: [
        CntSeries(
          'Ações BR',
          c.assetClassColor('Ações BR'),
          (i) => data[i].acoesBr,
        ),
        CntSeries(
          'FIIs',
          c.assetClassColor('FIIs'),
          (i) => data[i].fiis,
          pattern: CntChartTheme.classPattern['FIIs']!,
        ),
        CntSeries(
          otherLabel,
          c.assetClassColor('Stocks EUA'),
          (i) => data[i].stocksEua,
          pattern: CntChartTheme.classPattern['Stocks EUA']!,
        ),
      ],
      masked: isMasked,
      axisPrefix: 'R\$ ',
      format: AppFormatters.brl,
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
    this.height,
  });

  final List<MonthlyDividendBarPoint> data;
  final bool isMasked;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return CntChartFrame(
      title: 'Proventos por mês, em dois períodos',
      height: height,
      labels: [for (final p in data) p.monthLabel],
      kind: CntPlotKind.columns,
      primaryIndex: 1,
      series: [
        CntSeries(previousLabel, c.textSecondary, (i) => data[i].prevYear),
        CntSeries(currentLabel, c.primary, (i) => data[i].received),
      ],
      masked: isMasked,
      axisPrefix: 'R\$ ',
      format: AppFormatters.brl,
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
    this.height,
  });

  final List<FundamentalBarItem> data;
  final String primaryLabel;
  final String? secondaryLabel;
  final String valueSuffix;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return CntChartFrame(
      title: '$primaryLabel por período',
      height: height,
      labels: [for (final p in data) p.label],
      kind: CntPlotKind.columns,
      series: [
        CntSeries(primaryLabel, c.primary, (i) => data[i].primaryValue),
        if (secondaryLabel != null)
          CntSeries(secondaryLabel!, c.positive, (i) => data[i].secondaryValue),
      ],
      axisSuffix: valueSuffix,
      format: (v) => _reading(v, valueSuffix),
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
    this.height,
  });

  final List<FocusHistoryPoint> data;
  final String unitSuffix;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return CntChartFrame(
      title: 'Expectativas do Focus',
      height: height,
      labels: [for (final p in data) p.label],
      series: [
        CntSeries('2026', c.primary, (i) => data[i].value2026),
        CntSeries('2027', c.info, (i) => data[i].value2027, dash: const [5, 4]),
        if (data.any((p) => p.value2028 != null))
          CntSeries(
            '2028',
            c.positive,
            (i) => data[i].value2028,
            dash: const [2, 3],
          ),
        if (data.any((p) => p.value2029 != null))
          CntSeries(
            '2029',
            c.warning,
            (i) => data[i].value2029,
            dash: const [9, 4],
          ),
      ],
      axisSuffix: unitSuffix,
      format: (v) => _reading(v, unitSuffix),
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
    this.height,
  });

  final List<FireChartPoint> data;
  final double fireTargetBrl;
  final bool isMasked;
  final bool showScenarios;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return CntChartFrame(
      title: 'Projeção do patrimônio',
      height: height,
      labels: [for (final p in data) p.yearLabel],
      series: [
        CntSeries('Base', c.primary, (i) => data[i].baseBrl),
        if (showScenarios) ...[
          CntSeries(
            'Otimista',
            c.positive,
            (i) => data[i].optimisticBrl,
            dash: const [7, 4],
          ),
          CntSeries(
            'Conservador',
            c.textSecondary,
            (i) => data[i].conservativeBrl,
            dash: const [3, 4],
          ),
        ],
        CntSeries(
          'Valor necessário',
          c.warning,
          (_) => fireTargetBrl,
          dash: const [9, 4],
          reference: true,
        ),
      ],
      zeroBaseline: true,
      masked: isMasked,
      axisPrefix: 'R\$ ',
      format: AppFormatters.brl,
    );
  }
}

String _reading(double value, String unit) =>
    '${value.toStringAsFixed(2).replaceAll('.', ',')}$unit';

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
    final c = context.cnt;
    return CntChartFrame(
      title: 'Curva de juros',
      height: 260,
      labels: [for (final row in data) row.label],
      series: [
        CntSeries('Pré · % a.a.', c.primary, (i) => data[i].pre),
        CntSeries(
          'IPCA+ · % a.a.',
          c.benchmarkColor('cdi'),
          (i) => data[i].real,
          dash: const [4, 3],
        ),
        CntSeries(
          'Inflação implícita',
          c.benchmarkColor('ipca'),
          (i) => data[i].implied,
          dash: const [9, 4],
        ),
      ],
      axisSuffix: '%',
      format: (v) => _reading(v, '%'),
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
    final c = context.cnt;
    return CntChartFrame(
      title: 'Fluxo de investidores',
      height: 248,
      labels: [for (final row in data) row.date],
      kind: CntPlotKind.columns,
      series: [
        CntSeries('Estrangeiros', c.primary, (i) => data[i].foreign),
        CntSeries(
          'Institucionais',
          c.benchmarkColor('cdi'),
          (i) => data[i].institutional,
        ),
        CntSeries(
          'Pessoas físicas',
          c.benchmarkColor('ipca'),
          (i) => data[i].individual,
        ),
      ],
      format: (v) => 'R\$ ${_reading(v, ' mi')}',
    );
  }
}
