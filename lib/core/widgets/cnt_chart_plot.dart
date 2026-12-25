part of 'cnt_chart_frame.dart';

/// Common geometry for the chart, labels, pointer hit testing and overlay.
/// Lines start on the first observation. Columns start half a slot in.
class CntPlotLayout {
  const CntPlotLayout(
    this.width,
    this.scale,
    this.count,
    this.start,
    this.kind, {
    this.highlight,
    this.currency = false,
  });
  final int? highlight;
  final bool currency;
  Color color(CntSeries line, int i) => highlight == null || highlight == i
      ? line.color
      : line.color.withValues(alpha: .24);
  final double width, scale;
  final int count, start;
  final CntPlotKind kind;

  double get axis {
    final widthAtScaleOne = switch (kind) {
      _ when currency => 70,
      CntPlotKind.line => 64,
      _ => 48,
    };
    return math.min(width * .34, widthAtScaleOne * scale);
  }

  double get inset => kind == CntPlotKind.line ? 9 : 2;
  double get plot => math.max(1, width - axis - inset);
  double get gap => math.min(4, plot / count * .12);
  double rod(double maximum, {int groups = 1}) =>
      math.min(maximum, plot / count * .62 / groups);
  Rect bounds(double height) => Rect.fromLTWH(
    inset,
    10 * scale,
    plot,
    math.max(1, height - 12 - 32 * scale),
  );

  double x(int i) =>
      inset +
      plot *
          (kind == CntPlotKind.line && count > 1
              ? i / (count - 1)
              : (i + .5) / count);

  int hit(double dx) {
    final fraction = ((dx - inset) / plot).clamp(0.0, 1.0);
    if (kind == CntPlotKind.line) return (fraction * (count - 1)).round();
    return math.min(count - 1, (fraction * count).floor());
  }

  Iterable<int> ticks(double labelWidth) sync* {
    if (count == 1) {
      yield 0;
      return;
    }
    // Rounding evenly spaced labels can put two adjacent months together.
    // Limit the count by the smallest whole stride that fits the text.
    final intervals = kind == CntPlotKind.line ? count - 1 : count;
    final stride =
        ((labelWidth + (width > 600 ? 42 : 18) * scale) * intervals / plot)
            .ceil();
    final slots = (1 + (count - 1) ~/ stride).clamp(2, count <= 12 ? 12 : 9);
    for (int i = 0; i < slots; i++) {
      yield (i * (count - 1) / (slots - 1)).round();
    }
  }
}

typedef _Range = ({double low, double high});

_Range _extent(CntChartFrame chart, int i) {
  final stacked = chart.kind == CntPlotKind.stacked;
  double low = double.infinity, high = double.negativeInfinity;
  for (final line in chart.series) {
    final value = line.at(i);
    if (value == null) continue;
    if (stacked) {
      if (low.isInfinite) low = high = 0;
      if (value < 0) {
        low += value;
      } else {
        high += value;
      }
    } else {
      low = math.min(low, value);
      high = math.max(high, value);
    }
  }
  return (low: low, high: high);
}

class _Scale {
  const _Scale(this.low, this.high, this.tick);
  final double low, high, tick;

  double y(double value, Rect area) =>
      area.bottom - (value - low) / (high - low) * area.height;
  double valueAt(double y, Rect area) =>
      low + (area.bottom - y) / area.height * (high - low);

  /// Compute range on the full series so zoom never changes the Y scale.
  static _Scale? forSeries(CntChartFrame chart, double height, double scale) {
    double low = double.infinity, high = double.negativeInfinity;
    for (int i = 0; i < chart.labels.length; i++) {
      final span = _extent(chart, i);
      low = math.min(low, span.low);
      high = math.max(high, span.high);
    }
    if (!low.isFinite || !high.isFinite) return null;
    if (chart.zeroBaseline || chart.kind != CntPlotKind.line) {
      low = math.min(0, low);
      high = math.max(0, high);
    }
    if (low == high) {
      final pad = low == 0 ? 1.0 : low.abs() * .1;
      if (chart.kind == CntPlotKind.line) low -= pad;
      high += pad;
    }
    final margin = (high - low) * .09;
    if (low != 0) low -= margin;
    if (high != 0) high += margin;
    final steps = ((height - 36) / (48 * scale)).round().clamp(2, 6);
    final raw = (high - low) / steps;
    if (!raw.isFinite || raw <= 0) return null;
    final power = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final tick =
        const [1, 2, 2.5, 5, 10].firstWhere((n) => n * power >= raw * .78) *
        power;
    return _Scale(low, high, tick);
  }

  Iterable<double> get ticks sync* {
    final first = (low / tick).ceil(), last = (high / tick).floor();
    for (var i = first; i <= last; i++) {
      yield i * tick;
    }
  }

  String label(double v, CntChartFrame chart) {
    if (chart.masked) return '•••';
    // Keep adjacent ticks distinct, including centavos and small variations
    // around a large balance. Exact readings never use abbreviations.
    final (divisor, suffix) = switch (v.abs()) {
      >= 1e12 => (1e12, ' tri'),
      >= 1e9 => (1e9, ' bi'),
      >= 1e6 => (1e6, ' mi'),
      >= 1e3 => (1e3, 'k'),
      _ => (1.0, ''),
    };
    final digits = (1 - (math.log(tick / divisor) / math.ln10).floor()).clamp(
      0,
      12,
    );
    final fmt = NumberFormat.decimalPattern('pt_BR')
      ..maximumFractionDigits = digits;
    return '${v < 0 ? '-' : ''}${chart.axisPrefix}${fmt.format(v.abs() / divisor)}$suffix${chart.axisSuffix}';
  }
}

Widget _plot(
  BuildContext context,
  CntChartFrame chart,
  CntPlotLayout layout,
  _Scale scale,
  Rect area,
) {
  final c = context.cnt, style = context.cntText.chartAxis;
  final start = layout.start;
  // Full tenor labels include source dates. Keep them in the inspector.
  String label(int i) => chart.labels[start + i].split(' · ').first;
  final text = TextPainter(
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  );
  // A different stride can expose wider labels. Measure only the handful
  // of ticks that would be rendered and stop when the stride is stable.
  double longest = 0;
  var indices = layout.ticks(0).toList();
  while (true) {
    for (final i in indices) {
      text.text = TextSpan(text: label(i), style: style);
      text.layout();
      longest = math.max(longest, text.width);
    }
    final next = layout.ticks(longest).toList();
    if (next.length == indices.length) break;
    indices = next;
  }
  text.dispose();
  final cell = math.min(
    longest.ceilToDouble() + 2,
    area.width / indices.length,
  );

  // Pin the final return to the right-hand scale. A missing observation
  // never borrows the preceding point's label.
  final last = chart.series[chart.primaryIndex].at(start + layout.count - 1);
  final endLabel =
      !chart.masked &&
          chart.kind == CntPlotKind.line &&
          layout.count > 1 &&
          (layout.highlight ?? chart.primaryIndex) == chart.primaryIndex &&
          layout.axis >= 60 * layout.scale &&
          chart.axisSuffix == '%' &&
          last != null
      ? chart.format(last).replaceFirst('+', '')
      : null;
  final tagY = endLabel == null || endLabel.length > 8
      ? null
      : scale.y(last!, area);

  final grid = FlGridData(
    drawVerticalLine: false,
    horizontalInterval: scale.tick,
    getDrawingHorizontalLine: (v) => FlLine(
      color: v == 0 ? c.borderStrong : c.borderSubtle,
      strokeWidth: v == 0 || c.highContrast ? 1 : .8,
      dashArray: v == 0 ? null : const [3, 4],
    ),
  );
  final border = FlBorderData(
    border: Border(
      bottom: scale.low == 0
          ? BorderSide(color: c.borderStrong)
          : BorderSide.none,
      top: scale.high == 0
          ? BorderSide(color: c.borderStrong)
          : BorderSide.none,
    ),
  );
  const titles = FlTitlesData(show: false);
  return Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned.fromRect(
        rect: area,
        child: chart.kind == CntPlotKind.line
            ? LineChart(
                LineChartData(
                  minX: layout.count == 1 ? -.5 : 0,
                  maxX: layout.count == 1 ? .5 : layout.count - 1.0,
                  minY: scale.low,
                  maxY: scale.high,
                  titlesData: titles,
                  gridData: grid,
                  borderData: border,
                  lineTouchData: const LineTouchData(enabled: false),
                  lineBarsData: [
                    for (final (i, line) in chart.series.indexed)
                      if (!line.reference)
                        _line(c, layout, line, i, chart.primaryIndex),
                  ],
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      for (final (i, line) in chart.series.indexed)
                        if (line.reference && line.at(0) != null)
                          HorizontalLine(
                            y: line.at(0)!,
                            color: layout.color(line, i),
                            dashArray: line.dash,
                            strokeWidth: 1.6,
                          ),
                    ],
                  ),
                ),
                duration: Duration.zero,
              )
            : BarChart(
                BarChartData(
                  minY: scale.low,
                  maxY: scale.high,
                  alignment: BarChartAlignment.spaceAround,
                  titlesData: titles,
                  gridData: grid,
                  borderData: border,
                  barTouchData: const BarTouchData(enabled: false),
                  barGroups: [
                    for (int i = 0; i < layout.count; i++)
                      _bars(chart, layout, i, scale, area),
                  ],
                ),
                duration: Duration.zero,
              ),
      ),
      if (tagY != null)
        Positioned(
          top: tagY - 11 * layout.scale,
          left: area.right + 12,
          right: 0,
          height: 22 * layout.scale,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.primary,
              borderRadius: CntRadius.smallCorners,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  endLabel!,
                  style: style.copyWith(
                    color: c.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      for (final v in scale.ticks)
        if (tagY == null ||
            (scale.y(v, area) - tagY).abs() >= 21 * layout.scale)
          Positioned(
            left: area.right + 9,
            top: scale.y(v, area) - 9 * layout.scale,
            width: math.max(1, layout.axis - 9),
            height: 18 * layout.scale,
            child: FittedBox(
              alignment: Alignment.centerRight,
              fit: BoxFit.scaleDown,
              child: Text(scale.label(v, chart), style: style, maxLines: 1),
            ),
          ),
      for (final i in indices)
        Positioned(
          left: (layout.x(i) - cell / 2).clamp(0.0, layout.width - cell),
          width: cell,
          top: area.bottom + 10 * layout.scale,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label(i), style: style, maxLines: 1),
          ),
        ),
    ],
  );
}

LineChartBarData _line(
  CntColors c,
  CntPlotLayout layout,
  CntSeries line,
  int seriesIndex,
  int primaryIndex,
) {
  final primary = seriesIndex == primaryIndex;
  final color = layout.color(line, seriesIndex);
  final fill = layout.highlight == null || layout.highlight == primaryIndex
      ? 1.0
      : .16;
  final spots = <FlSpot>[];
  for (var i = 0; i < layout.count; i++) {
    final v = line.at(i + layout.start);
    spots.add(v == null ? FlSpot.nullSpot : FlSpot(i.toDouble(), v));
  }
  // Keep both Bézier controls within each segment. At reversals
  // fl_chart flattens the tangent. On a continuous slope keep it
  // parallel to the trend, bounded by the shorter adjacent change.
  var tension = .32;
  var hasTurn = false;
  final smooth =
      primary && layout.count > 2 && layout.plot / (layout.count - 1) > 12;
  if (smooth) {
    for (var i = 1; i < spots.length - 1; i++) {
      final a = spots[i - 1].y - spots[i].y;
      final b = spots[i].y - spots[i + 1].y;
      if (a.isNaN || b.isNaN) continue;
      if (a == 0 || b == 0 || a.sign != b.sign) {
        hasTurn = true;
      } else {
        final limit = math.min(a.abs(), b.abs()) / (a.abs() + b.abs());
        tension = math.min(tension, limit);
      }
    }
  }
  final emphasized = (layout.highlight ?? primaryIndex) == seriesIndex;
  return LineChartBarData(
    spots: spots,
    isCurved: smooth,
    curveSmoothness: tension,
    preventCurveOverShooting: hasTurn,
    preventCurveOvershootingThreshold: 0,
    show: spots.any((p) => !p.isNull()),
    color: color,
    barWidth: emphasized ? (smooth ? 3.2 : 2.7) : 1.55,
    shadow: emphasized && layout.count < 250 && !c.highContrast
        ? Shadow(
            color: color.withValues(alpha: .24),
            blurRadius: 7,
            offset: const Offset(0, 2),
          )
        : const Shadow(color: Colors.transparent),
    isStrokeCapRound: true,
    isStrokeJoinRound: true,
    dashArray: line.dash,
    dotData: FlDotData(
      // An isolated value between gaps has no line segment.
      checkToShowDot: (spot, _) {
        if (spot.isNull()) return false;
        if (line.showPoints) return true;
        final i = spot.x.toInt();
        return (i == 0 || spots[i - 1].isNull()) &&
            (i == spots.length - 1 || spots[i + 1].isNull());
      },
      getDotPainter: (_, _, _, _) => FlDotCirclePainter(
        radius: 3,
        color: color,
        strokeWidth: 1.5,
        strokeColor: c.card,
      ),
    ),
    belowBarData: BarAreaData(
      show: primary,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0, .58, 1],
        colors: [
          CntColors.brandGradStart.withValues(alpha: .32 * fill),
          line.color.withValues(alpha: .13 * fill),
          line.color.withValues(alpha: .02 * fill),
        ],
      ),
    ),
  );
}

BarChartGroupData _bars(
  CntChartFrame chart,
  CntPlotLayout layout,
  int local,
  _Scale scale,
  Rect area,
) {
  final i = local + layout.start;
  final stacked = chart.kind == CntPlotKind.stacked;
  final dim = chart.selected != null && chart.selected != i;
  final width = stacked
      ? layout.rod(48)
      : layout.rod(32, groups: chart.series.length);
  final values = [for (final line in chart.series) line.at(i) ?? 0.0];
  final lastPositive = values.lastIndexWhere((v) => v > 0);
  final lastNegative = values.lastIndexWhere((v) => v < 0);
  double positive = 0, negative = 0;
  final rods = <BarChartRodData>[];
  for (final (j, value) in values.indexed) {
    final from = !stacked
        ? 0.0
        : value < 0
        ? negative
        : positive;
    final end = from + value;
    if (value < 0) {
      negative = end;
    } else {
      positive = end;
    }
    final outer = !stacked || j == (value < 0 ? lastNegative : lastPositive);
    final pixels = (scale.y(from, area) - scale.y(end, area)).abs();
    final radius = Radius.circular(
      outer ? math.min(pixels, math.min(width * .32, CntRadius.compact)) : 0,
    );
    final color = layout.color(chart.series[j], j);
    rods.add(
      BarChartRodData(
        fromY: from,
        toY: end,
        gradient: LinearGradient(
          begin: value < 0 ? Alignment.bottomCenter : Alignment.topCenter,
          end: value < 0 ? Alignment.topCenter : Alignment.bottomCenter,
          colors: [
            Color.lerp(
              color,
              Colors.white,
              .13,
            )!.withValues(alpha: color.a * (dim ? .38 : 1)),
            color.withValues(alpha: color.a * (dim ? .23 : .78)),
          ],
        ),
        width: width,
        borderRadius: value < 0
            ? BorderRadius.vertical(bottom: radius)
            : BorderRadius.vertical(top: radius),
      ),
    );
  }
  return BarChartGroupData(
    x: local,
    barsSpace: layout.gap,
    groupVertically: stacked,
    barRods: rods,
  );
}

class _Cursor extends CustomPainter {
  _Cursor(
    this.chart,
    this.colors,
    this.layout,
    this.scale,
    this.area,
    this.index,
    this.active,
  );
  final CntChartFrame chart;
  final CntColors colors;
  final CntPlotLayout layout;
  final _Scale scale;
  final Rect area;
  final int index;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final x = layout.x(index - layout.start);
    if (chart.kind != CntPlotKind.line) {
      if (!active) return;
      final width = math.min(88.0, area.width / layout.count * .78);
      final band = Rect.fromLTWH(x - width / 2, area.top, width, area.height);
      canvas.drawRRect(
        RRect.fromRectAndRadius(band, const Radius.circular(CntRadius.compact)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.primary.withValues(alpha: 0),
              colors.primary.withValues(alpha: .12),
            ],
          ).createShader(band),
      );
      canvas.drawCircle(
        Offset(x, area.bottom + 5),
        2.4,
        Paint()..color = colors.primary,
      );
      return;
    }

    if (active) {
      final ink = colors.textSecondary;
      final guide = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            ink.withValues(alpha: .08),
            ink.withValues(alpha: .7),
            ink.withValues(alpha: .3),
          ],
        ).createShader(area);
      canvas.drawLine(Offset(x, area.top), Offset(x, area.bottom), guide);
    }
    for (int j = chart.series.length - 1; j >= 0; j--) {
      if (layout.highlight != null && layout.highlight != j) continue;
      final series = chart.series[j];
      final value = series.at(index);
      if (value == null || series.reference) continue;
      final primary = j == chart.primaryIndex || layout.highlight == j;
      if (!primary && !active) continue;
      final center = Offset(x, scale.y(value, area));
      final radius = primary ? 4.7 : 3.2;
      if (primary) {
        canvas.drawCircle(
          center,
          11,
          Paint()..color = series.color.withValues(alpha: .18),
        );
      }
      canvas.drawCircle(center, radius + 2.2, Paint()..color = colors.card);
      canvas.drawCircle(center, radius, Paint()..color = series.color);
    }
  }

  @override
  bool shouldRepaint(_Cursor old) =>
      old.index != index ||
      old.active != active ||
      old.chart != chart ||
      old.colors != colors ||
      old.layout != layout;
}
