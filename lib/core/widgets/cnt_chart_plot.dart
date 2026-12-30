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
    this.labels = 0,
  });
  final int? highlight;
  final bool currency;
  Color color(CntSeries line, int i) => highlight == null || highlight == i
      ? line.color
      : CntChartTheme.fade(line.color, CntOpacity.dimmed);
  final double width, scale;
  final int count, start;
  final CntPlotKind kind;

  /// Largura dos rótulos no fim das séries, quando existem.
  final double labels;

  CntPlotLayout withLabels(double labels) => CntPlotLayout(
    width,
    scale,
    count,
    start,
    kind,
    highlight: highlight,
    currency: currency,
    labels: labels,
  );

  /// Numa área estreita as marcas do eixo ficam sobre o desenho.
  bool get axisInside => width < CntChartTheme.mediumWidth;

  double get axis {
    if (axisInside) return 0;
    final widthAtScaleOne = switch (kind) {
      _ when currency => 72,
      CntPlotKind.line => 64,
      _ => 48,
    };
    return math.max(labels, math.min(width * .34, widthAtScaleOne * scale));
  }

  double get inset => kind == CntPlotKind.line ? 9 : 2;
  double get plot => math.max(1, width - math.max(axis, inset) - inset);
  double get gap => math.min(CntChartTheme.stackGap, plot / count * .12);
  double rod(double maximum, {int groups = 1}) => math.min(
    maximum,
    plot / count * (1 - CntChartTheme.barGapRatio) / groups,
  );
  Rect bounds(double height) => Rect.fromLTWH(
    inset,
    10 * scale,
    plot,
    math.max(1, height - 12 - 32 * scale),
  );

  /// A altura total que deu origem a [area], em [bounds].
  double heightOf(Rect area) => area.height + 12 + 32 * scale;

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

  /// Compute range on the full series so zoom never changes the Y scale.
  static _Scale? forSeries(
    CntChartFrame chart,
    CntPlotLayout layout,
    double height,
  ) {
    double low = double.infinity, high = double.negativeInfinity;
    for (int i = 0; i < chart.labels.length; i++) {
      final span = _extent(chart, i);
      low = math.min(low, span.low);
      high = math.max(high, span.high);
    }
    if (low.isFinite) {
      for (final mark in chart.marks) {
        if (mark is CntZoneMark) {
          low = math.min(low, mark.low);
          high = math.max(high, mark.high);
        }
      }
    }
    if (!low.isFinite || !high.isFinite) return null;
    final fromZero = chart.zeroBaseline || chart.kind != CntPlotKind.line;
    if (fromZero) {
      low = math.min(0, low);
      high = math.max(0, high);
    }
    if (low == high) {
      final pad = low == 0 ? 1.0 : low.abs() * .1;
      if (chart.kind == CntPlotKind.line) low -= pad;
      high += pad;
    }
    final range = high - low;
    final margin = range * CntChartTheme.scaleMargin;
    if (!fromZero || low != 0) low -= margin;
    if (!fromZero || high != 0) high += margin;
    // Os rótulos acima do maior valor usam também o respiro sobre a área.
    final area = layout.bounds(height);
    final need = _headroom(chart, layout.scale) - area.top;
    final room = area.height - need;
    if (need > 0 && room > area.height / 2) {
      high = math.max(high, low + (range + margin) * area.height / room);
    }
    final most = math.min(
      layout.axisInside
          ? 3
          : layout.width < CntChartTheme.wideWidth
          ? 4
          : 5,
      math.max(2, layout.bounds(height).height ~/ (24 * layout.scale)),
    );
    final raw = (high - low) / most;
    if (!raw.isFinite || raw <= 0) return null;
    // O menor intervalo redondo que não passa do número de marcas.
    final power = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final tick = const [1, 2, 2.5, 5, 10, 20, 25, 50]
        .map((n) => n * power)
        .firstWhere(
          (n) => (high / n).floor() - (low / n).ceil() < most,
          orElse: () => power * 100,
        );
    return _Scale(low, high, tick);
  }

  /// Marcas do eixo. A primeira nunca fica colada na base, a não ser o zero.
  Iterable<double> ticks(Rect area) sync* {
    final first = (low / tick).ceil(), last = (high / tick).floor();
    for (var i = first; i <= last; i++) {
      final value = i * tick;
      if (i != 0 && area.bottom - y(value, area) < CntSpace.x3) continue;
      yield value;
    }
  }

  String label(double v, CntChartFrame chart) {
    // Keep adjacent ticks distinct, including centavos and small variations
    // around a large balance. Exact readings never use abbreviations.
    final (divisor, suffix) = switch (v.abs()) {
      >= 1e12 => (1e12, ' tri'),
      >= 1e9 => (1e9, ' bi'),
      >= 1e6 => (1e6, ' mi'),
      >= 1e3 => (1e3, ' mil'),
      _ => (1.0, ''),
    };
    final digits = (1 - (math.log(tick / divisor) / math.ln10).floor()).clamp(
      0,
      12,
    );
    final fmt = NumberFormat.decimalPattern('pt_BR')
      ..maximumFractionDigits = digits;
    final prefix = chart.axisPrefix.replaceFirst(
      RegExp(r'\s$'),
      CntFormat.thinSpace,
    );
    return '${v < 0 ? CntFormat.minus : ''}$prefix'
        '${fmt.format(v.abs() / divisor)}$suffix${chart.axisSuffix}';
  }
}

typedef _EndLabel = ({int series, String text, double value});

/// Nome curto e valor no fim de cada linha. Sem espaço para o nome, só o valor.
/// Numa área estreita não há rótulo: a legenda fica embaixo.
class _EndLabels {
  const _EndLabels(this.items, this.width, {required this.named});

  /// Do fim da linha até o texto. Cabe o ponto de chegada.
  static const inset = CntSpace.x3;

  final List<_EndLabel> items;
  final double width;
  final bool named;

  static TextStyle style(BuildContext context) => context.cntText.caption
      .copyWith(fontWeight: FontWeight.w600, height: 1.1);

  static _EndLabels? of(
    BuildContext context,
    CntChartFrame chart,
    double width,
    double height,
    int last,
  ) {
    if (chart.kind != CntPlotKind.line ||
        chart.labels.length < 2 ||
        width < CntChartTheme.mediumWidth) {
      return null;
    }
    final many = chart.series.length > 1;
    // A missing observation never borrows the preceding point's label.
    final ends = [
      for (final (i, line) in chart.series.indexed)
        if (line.form != CntSeriesForm.band)
          if (line.at(last) case final v?) (series: i, value: v),
    ];
    // A faixa não tem rótulo no fim: a legenda precisa continuar à vista.
    final all = chart.series.every((s) => s.form != CntSeriesForm.band);
    final scaler = MediaQuery.textScalerOf(context);
    final gap = scaler.scale(CntChartTheme.endLabelGap);
    if (ends.isEmpty || ends.length * gap > height * .75) return null;
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    );
    _EndLabels? fit(double share, String Function(CntSeries, double) text) {
      final items = [
        for (final (:series, :value) in ends)
          (
            series: series,
            value: value,
            text: text(chart.series[series], value),
          ),
      ];
      var widest = 0.0;
      for (final item in items) {
        painter
          ..text = TextSpan(text: item.text, style: style(context))
          ..layout();
        widest = math.max(widest, painter.width);
      }
      final total = widest.ceilToDouble() + inset + 1;
      return total > width * share
          ? null
          : _EndLabels(items, total, named: all && share == .3);
    }

    final wide = width >= CntChartTheme.wideWidth;
    final labels =
        (many && wide
            ? fit(
                .3,
                (line, v) => chart.masked
                    ? line.shortLabel
                    : '${line.shortLabel} ${chart._short(v)}',
              )
            : null) ??
        // A referência leva o nome: "Meta R$ 1,2 mi".
        (chart.masked
            ? null
            : (all || width < CntChartTheme.mediumWidth
                      ? null
                      : fit(
                          .3,
                          (line, v) => line.reference
                              ? '${line.shortLabel} ${chart._short(v)}'
                              : chart._short(v),
                        )) ??
                  fit(.25, (_, v) => chart._short(v)));
    painter.dispose();
    return labels;
  }

  Iterable<({int series, String text, double y, double point})> place(
    _Scale scale,
    Rect area,
    double textScale,
  ) {
    final points = [for (final item in items) scale.y(item.value, area)];
    final placed = spreadLabels(
      points,
      gap: CntChartTheme.endLabelGap * textScale,
      min: area.top,
      max: area.bottom,
    );
    return [
      for (final (i, item) in items.indexed)
        (series: item.series, text: item.text, y: placed[i], point: points[i]),
    ];
  }
}

typedef _DateMark = ({int index, String text, Rect rect});

/// Datas do eixo e o lugar de cada uma. O cursor usa os mesmos retângulos para
/// apagar as que ficariam embaixo da etiqueta dele.
List<_DateMark> _dates(
  BuildContext context,
  CntChartFrame chart,
  CntPlotLayout layout,
  Rect area,
) {
  final style = context.cntText.axis;
  final start = layout.start;
  // Full tenor labels include source dates. Keep them in the inspector.
  List<String> dates(List<int> indices) => axisLabels(
    indices.map((i) => chart.labels[start + i].split(' · ').first),
  );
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
    for (final label in dates(indices)) {
      text
        ..text = TextSpan(text: label, style: style)
        ..layout();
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
  // O período corrente tem sempre o rótulo. Os vizinhos cedem o lugar.
  if (chart.currentIndex case final current?
      when current >= start &&
          current < start + layout.count &&
          !indices.contains(current - start)) {
    final at = layout.x(current - start);
    indices = [
      for (final i in indices)
        if ((layout.x(i) - at).abs() >= cell + CntSpace.x1) i,
      current - start,
    ]..sort();
  }
  return [
    for (final (at, label) in dates(indices).indexed)
      (
        index: start + indices[at],
        text: label,
        rect: Rect.fromLTWH(
          (layout.x(indices[at]) - cell / 2).clamp(0.0, layout.width - cell),
          area.bottom + 10 * layout.scale,
          cell,
          style.fontSize! * layout.scale * (style.height ?? 1.3),
        ),
      ),
  ];
}

Widget _plot(
  BuildContext context,
  CntChartFrame chart,
  CntPlotLayout layout,
  _Scale scale,
  Rect area,
  int? focus,
  Animation<double> reveal,
  _EndLabels? labels,
  List<_DateMark> dates,
) {
  final c = context.cnt, theme = context.cntChart;
  final ends = labels?.place(scale, area, layout.scale).toList() ?? const [];
  final ticks = scale.ticks(area).toList();
  final single = chart.labels.length == 1;
  final low = switch (chart.series[chart.primaryIndex].at(0)) {
    final v? when single => scale.y(v, area) > area.center.dy + 1,
    _ => false,
  };
  const titles = FlTitlesData(show: false);
  final lineKind = chart.kind == CntPlotKind.line;
  final lines = lineKind
      ? _lines(theme, chart, layout)
      : const <LineChartBarData>[];
  final Widget marks = chart.kind == CntPlotKind.line
      ? LineChart(
          LineChartData(
            minX: layout.count == 1 ? -.5 : 0,
            maxX: layout.count == 1 ? .5 : layout.count - 1.0,
            minY: scale.low,
            maxY: scale.high,
            titlesData: titles,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            lineTouchData: const LineTouchData(enabled: false),
            lineBarsData: lines,
            extraLinesData: ExtraLinesData(
              horizontalLines: [
                for (final (i, line) in chart.series.indexed)
                  if (line.reference && line.at(0) != null)
                    HorizontalLine(
                      y: line.at(0)!,
                      color: layout.color(line, i),
                      dashArray: line.dash,
                      strokeWidth: CntChartTheme.lineSecondary,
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
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            barTouchData: const BarTouchData(enabled: false),
            barGroups: [
              for (int i = 0; i < layout.count; i++)
                BarChartGroupData(
                  x: i,
                  barsSpace: layout.gap,
                  groupVertically: chart.kind == CntPlotKind.stacked,
                  barRods: [
                    for (final bar in _bars(chart, layout, i, scale, area))
                      BarChartRodData(
                        fromY: bar.from,
                        toY: bar.to,
                        width: bar.rect.width,
                        borderRadius: bar.radius,
                        // O previsto é pintado por cima, com hachura.
                        color: chart.series[bar.series].hatched
                            ? Colors.transparent
                            : CntChartTheme.fade(
                                _barColor(chart, layout, bar.series, i, focus),
                                chart.series[bar.series].fill,
                              ),
                        borderSide: chart.series[bar.series].fill < 1
                            ? BorderSide(
                                color: _barColor(
                                  chart,
                                  layout,
                                  bar.series,
                                  i,
                                  focus,
                                ),
                              )
                            : BorderSide.none,
                      ),
                  ],
                ),
            ],
          ),
          duration: Duration.zero,
        );
  return Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(
        child: CustomPaint(
          painter: _Grid(
            area: area,
            color: theme.grid,
            zeroColor: theme.zeroLine,
            lines: [
              for (final v in ticks)
                if (v != 0) scale.y(v, area),
            ],
            zero: scale.low <= 0 && scale.high >= 0 ? scale.y(0, area) : null,
          ),
        ),
      ),
      Positioned.fill(
        child: ClipPath(
          clipper: _Reveal(reveal, layout, scale, area),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (lineKind)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _Marks(
                      chart,
                      layout,
                      scale,
                      area,
                      theme,
                      c,
                      lines,
                    ),
                  ),
                ),
              Positioned.fromRect(rect: area, child: marks),
              Positioned.fill(
                child: CustomPaint(
                  painter: chart.kind == CntPlotKind.line
                      ? _LineEnds(chart, layout, scale, area, theme, ends)
                      : _BarMarks(
                          chart,
                          layout,
                          scale,
                          area,
                          theme,
                          focus,
                          caption: context.cntText.caption.copyWith(
                            color: c.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                          scaler: MediaQuery.textScalerOf(context),
                          patterns: c.highContrast,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
      if (chart.marks.isNotEmpty) ...[
        Positioned.fill(
          child: CustomPaint(
            painter: _MarksAbove(chart, layout, scale, area, theme, c),
          ),
        ),
        ..._markLabels(context, chart, layout, scale, area),
        if (chart.marks.any((mark) => mark is CntPinMark))
          Positioned.fill(
            child: CustomPaint(
              painter: _Pins(chart, layout, scale, area, c, reveal),
            ),
          ),
      ],
      if (chart.growth case final growth?)
        for (var i = 0; i < layout.count; i++)
          ?_growth(context, chart, layout, scale, area, i, growth),
      if (single && chart.kind == CntPlotKind.line)
        Positioned(
          left: area.left,
          width: area.width,
          // Do lado oposto ao ponto, para não cobri-lo.
          top: low ? area.top + CntSpace.x4 : null,
          bottom: low
              ? null
              : layout.heightOf(area) - area.bottom + CntSpace.x4,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: CntChartTheme.fade(
                  theme.surface,
                  CntChartTheme.axisBacking,
                ),
                borderRadius: CntRadius.tags,
              ),
              child: Text(
                chart.onePointMessage,
                textAlign: TextAlign.center,
                style: context.cntText.caption.copyWith(color: c.textSecondary),
              ),
            ),
          ),
        ),
      if (!chart.masked)
        for (final v in ticks)
          if (_tickFits(chart, layout, scale, area, v, ends))
            _axisMark(context, chart, layout, scale, area, v, labels),
      for (final date in dates)
        Positioned(
          left: date.rect.left,
          width: date.rect.width,
          top: date.rect.top,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              date.text,
              style: date.index == chart.currentIndex
                  ? context.cntText.axis.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w600,
                    )
                  : context.cntText.axis,
              maxLines: 1,
            ),
          ),
        ),
    ],
  );
}

/// O número do eixo cede lugar ao rótulo do fim da linha, ao da média e ao do
/// começo.
bool _tickFits(
  CntChartFrame chart,
  CntPlotLayout layout,
  _Scale scale,
  Rect area,
  double tick,
  List<({int series, String text, double y, double point})> ends,
) {
  final y = scale.y(tick, area);
  final gap = CntChartTheme.endLabelGap * layout.scale;
  return ends.every((end) => (y - end.y).abs() >= gap) &&
      chart.marks.every(
        (mark) => switch (mark) {
          CntLevelMark(:final value) when !layout.axisInside =>
            (y - scale.y(value, area)).abs() >= gap,
          CntStartMark() when layout.axisInside => y - area.top >= gap * 2,
          _ => true,
        },
      );
}

/// O crescimento sobre o período anterior, acima do valor da barra.
Widget? _growth(
  BuildContext context,
  CntChartFrame chart,
  CntPlotLayout layout,
  _Scale scale,
  Rect area,
  int local,
  double? Function(int index) growth,
) {
  final change = growth(local + layout.start);
  final slot = layout.plot / layout.count;
  if (change == null || slot < CntSize.touch * layout.scale) return null;
  final top = scale.y(_extent(chart, local + layout.start).high, area);
  final value = chart.masked || !_valuesAlways(chart, layout)
      ? 0
      : CntSpace.x4 * layout.scale;
  return Positioned(
    left: layout.x(local) - slot / 2,
    width: slot,
    bottom: layout.heightOf(area) - top + value + CntSpace.x1,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: CntDelta(
        change,
        variant: CntDeltaVariant.inline,
        decimals: 1,
        style: context.cntText.caption.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
  );
}

Widget _axisMark(
  BuildContext context,
  CntChartFrame chart,
  CntPlotLayout layout,
  _Scale scale,
  Rect area,
  double value,
  _EndLabels? labels,
) {
  final y = scale.y(value, area);
  final text = Text(
    scale.label(value, chart),
    style: context.cntText.axis,
    maxLines: 1,
  );
  if (layout.axisInside) {
    // Sobre a linha da grade e no começo do período: na direita, cobriria o
    // valor mais recente. O zero é a própria base e dispensa o número.
    if (value == 0 && area.bottom - y < CntSpace.x3) {
      return const SizedBox.shrink();
    }
    return Positioned(
      left: layout.inset,
      bottom: layout.heightOf(area) - y + 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: CntChartTheme.fade(
            context.cntChart.surface,
            CntChartTheme.axisBacking,
          ),
          borderRadius: CntRadius.tags,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: CntSpace.x0_5),
          child: text,
        ),
      ),
    );
  }
  final left = labels == null ? CntChartTheme.axisGap : _EndLabels.inset;
  return Positioned(
    left: area.right + left,
    top: y - 9 * layout.scale,
    width: math.max(1, layout.axis - left),
    height: 18 * layout.scale,
    child: FittedBox(
      alignment: labels == null ? Alignment.centerRight : Alignment.centerLeft,
      fit: BoxFit.scaleDown,
      child: text,
    ),
  );
}

List<LineChartBarData> _lines(
  CntChartTheme theme,
  CntChartFrame chart,
  CntPlotLayout layout,
) {
  final partial = switch (chart.partialFrom) {
    final from? when from > layout.start => math.min(
      from - layout.start,
      layout.count,
    ),
    _ => null,
  };
  final stretches = switch (chart.estimated) {
    final estimated? when partial == null => _stretches(estimated, layout),
    _ => null,
  };
  final lead = chart.series[chart.primaryIndex];
  // O degradê da área vale para a linha inteira. Por trecho, ele recomeçaria a
  // cada emenda.
  LineChartBarData bare(LineChartBarData bar) =>
      stretches == null ? bar : bar.copyWith(belowBarData: BarAreaData());
  // Tests and callers find each series by position: the partial stretch of the
  // main line, and every estimated one after the first, go last.
  return [
    for (final (i, line) in chart.series.indexed)
      if (!line.reference && line.form != CntSeriesForm.band)
        if (i != chart.primaryIndex)
          _line(theme, layout, line, i, chart.primaryIndex)
        else
          bare(
            _line(
              theme,
              layout,
              line,
              i,
              i,
              until: partial ?? stretches?.first.until,
              dash: (stretches?.first.dashed ?? false)
                  ? CntChartTheme.investedDash
                  : null,
            ),
          ),
    if (stretches != null) ...[
      _line(
        theme,
        layout,
        lead,
        chart.primaryIndex,
        chart.primaryIndex,
      ).copyWith(
        color: Colors.transparent,
        shadow: const Shadow(color: Colors.transparent),
        dotData: const FlDotData(show: false),
      ),
      for (final part in stretches.skip(1))
        bare(
          _line(
            theme,
            layout,
            lead,
            chart.primaryIndex,
            chart.primaryIndex,
            from: part.from,
            until: part.until,
            dash: part.dashed ? CntChartTheme.investedDash : null,
          ),
        ),
    ],
    if (partial != null && partial < layout.count)
      _line(
        theme,
        layout,
        chart.series[chart.primaryIndex],
        chart.primaryIndex,
        chart.primaryIndex,
        from: partial - 1,
        dash: CntChartTheme.investedDash,
      ),
  ];
}

typedef _Stretch = ({int from, int until, bool dashed});

/// A linha principal em trechos medidos e estimados, na ordem. Vizinhos dividem
/// o ponto da emenda.
List<_Stretch> _stretches(
  bool Function(int index) estimated,
  CntPlotLayout layout,
) {
  final last = layout.count - 1;
  bool dashed(int i) =>
      estimated(layout.start + i - 1) || estimated(layout.start + i);
  final parts = <_Stretch>[];
  var from = 0;
  for (var i = 1; i <= last; i++) {
    if (i < last && dashed(i) == dashed(i + 1)) continue;
    parts.add((from: from, until: i + 1, dashed: dashed(i)));
    from = i;
  }
  return parts.isEmpty
      ? [(from: 0, until: layout.count, dashed: false)]
      : parts;
}

LineChartBarData _line(
  CntChartTheme theme,
  CntPlotLayout layout,
  CntSeries line,
  int seriesIndex,
  int primaryIndex, {
  int from = 0,
  int? until,
  List<int>? dash,
}) {
  final primary = seriesIndex == primaryIndex;
  final color = layout.color(line, seriesIndex);
  final end = until ?? layout.count;
  double? at(int i) => line.at(from + i + layout.start);
  final length = end - from;
  final kept = length > CntChartTheme.maxPoints
      ? cntDownsample(length, at, math.max(2, layout.plot.floor()))
      : [for (var i = 0; i < length; i++) i];
  final spots = [
    for (final i in kept)
      switch (at(i)) {
        final v? => FlSpot((from + i).toDouble(), v),
        _ => FlSpot.nullSpot,
      },
  ];
  // An isolated value between gaps has no line segment.
  final alone = {
    for (var i = 0; i < spots.length; i++)
      if (!spots[i].isNull() &&
          (i == 0 || spots[i - 1].isNull()) &&
          (i == spots.length - 1 || spots[i + 1].isNull()))
        spots[i].x,
  };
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
  // Pontos encostados viram uma corda.
  final roomy =
      layout.count == 1 ||
      layout.plot / (layout.count - 1) >= CntChartTheme.cursorDot * 3;
  final emphasized = (layout.highlight ?? primaryIndex) == seriesIndex;
  final dashes = dash ?? line.dash;
  // O desfoque é caro no Flutter Web.
  final glow = emphasized && theme.glow > 0 && !(kIsWeb && layout.count > 200);
  return LineChartBarData(
    spots: spots,
    isCurved: smooth,
    curveSmoothness: tension,
    preventCurveOverShooting: hasTurn,
    preventCurveOvershootingThreshold: 0,
    show: spots.any((p) => !p.isNull()),
    color: color,
    barWidth: emphasized
        ? CntChartTheme.linePrimary
        : CntChartTheme.lineSecondary,
    shadow: glow
        ? Shadow(
            color: CntChartTheme.fade(color, theme.glow),
            blurRadius: CntChartTheme.glowBlur,
          )
        : const Shadow(color: Colors.transparent),
    // A ponta redonda fecharia os vãos curtos do tracejado.
    isStrokeCapRound: dashes == null,
    isStrokeJoinRound: true,
    dashArray: dashes,
    dotData: FlDotData(
      checkToShowDot: (spot, _) =>
          !spot.isNull() &&
          (line.showPoints && roomy || alone.contains(spot.x)),
      getDotPainter: (_, _, _, _) => FlDotCirclePainter(
        radius: 3,
        color: color,
        strokeWidth: CntStroke.emphasis,
        strokeColor: theme.surface,
      ),
    ),
    belowBarData: BarAreaData(
      show: primary,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          CntChartTheme.fade(color, theme.areaTop),
          CntChartTheme.fade(color, 0),
        ],
      ),
    ),
  );
}

typedef _Bar = ({
  int series,
  double from,
  double to,
  Rect rect,
  BorderRadius radius,
});

Color _barColor(
  CntChartFrame chart,
  CntPlotLayout layout,
  int series,
  int local,
  int? focus,
) {
  final color = layout.color(chart.series[series], series);
  final dim = focus != null && focus != local + layout.start;
  // Uma série apagada não se apaga de novo.
  return dim && color.a == chart.series[series].color.a
      ? CntChartTheme.fade(color, CntOpacity.dimmed)
      : color;
}

/// Barras de uma categoria, no eixo e em pixels. A ordem é a das séries.
List<_Bar> _bars(
  CntChartFrame chart,
  CntPlotLayout layout,
  int local,
  _Scale scale,
  Rect area,
) {
  final i = local + layout.start;
  final stacked = chart.kind == CntPlotKind.stacked;
  final groups = stacked ? 1 : math.max(1, chart._bars);
  final width = layout.rod(chart.barMaxWidth, groups: groups);
  final left =
      layout.x(local) - (width * groups + layout.gap * (groups - 1)) / 2;
  final columns = [
    for (final (j, line) in chart.series.indexed)
      if (line.form == CntSeriesForm.auto) j,
  ];
  final values = [for (final j in columns) chart.series[j].at(i) ?? 0.0];
  final lastPositive = values.lastIndexWhere((v) => v > 0);
  final lastNegative = values.lastIndexWhere((v) => v < 0);
  final perPixel = (scale.high - scale.low) / area.height;
  double positive = 0, negative = 0;
  final bars = <_Bar>[];
  for (final (j, value) in values.indexed) {
    var from = !stacked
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
    // O vão entre partes sai da parte de fora, que não muda de topo.
    if (from != 0 && value.abs() / perPixel > CntChartTheme.stackGap * 2) {
      from += CntChartTheme.stackGap * perPixel * value.sign;
    }
    final outer = !stacked || j == (value < 0 ? lastNegative : lastPositive);
    final top = scale.y(math.max(from, end), area);
    final bottom = scale.y(math.min(from, end), area);
    final radius = CntRadius.all(
      outer
          ? math.min(bottom - top, math.min(width / 2, CntChartTheme.barRadius))
          : 0,
    ).topLeft;
    final x = stacked ? left : left + j * (width + layout.gap);
    bars.add((
      series: columns[j],
      from: from,
      to: end,
      rect: Rect.fromLTRB(x, top, x + width, bottom),
      radius: value < 0
          ? BorderRadius.vertical(bottom: radius)
          : BorderRadius.vertical(top: radius),
    ));
  }
  return bars;
}

/// Linhas horizontais cheias e a linha do zero.
class _Grid extends CustomPainter {
  const _Grid({
    required this.area,
    required this.color,
    required this.zeroColor,
    required this.lines,
    this.zero,
  });
  final Rect area;
  final Color color, zeroColor;
  final List<double> lines;
  final double? zero;

  @override
  void paint(Canvas canvas, Size size) {
    void line(double y, Color color) {
      // No meio do pixel, para a linha de 1 px não borrar.
      final at = y.floorToDouble() + .5;
      canvas.drawLine(
        Offset(area.left, at),
        Offset(area.right, at),
        Paint()
          ..color = color
          ..strokeWidth = CntStroke.hairline,
      );
    }

    for (final y in lines) {
      line(y, color);
    }
    if (zero case final y?) line(y, zeroColor);
  }

  @override
  bool shouldRepaint(_Grid old) =>
      old.area != area ||
      old.color != color ||
      old.zeroColor != zeroColor ||
      old.zero != zero ||
      !listEquals(old.lines, lines);
}

/// Quanto a marca [index] de [count] já cresceu, de 0 a 1, quando a entrada está
/// em [t]. As marcas crescem da base, uma depois da outra.
double chartMarkGrowth(double t, int index, int count) {
  // Atraso entre vizinhas e o máximo somado, em partes da entrada.
  final delay = 12 / CntMotion.regular.deliberate.inMilliseconds;
  const limit = .5;
  final step = count < 2 ? 0.0 : math.min(delay, limit / (count - 1));
  final span = 1 - step * (count - 1);
  return CntMotion.enter.transform(((t - step * index) / span).clamp(0.0, 1.0));
}

/// Entrada única: a linha se revela da esquerda para a direita e as barras
/// crescem da base, uma depois da outra.
class _Reveal extends CustomClipper<Path> {
  _Reveal(this.animation, this.layout, this.scale, this.area)
    : super(reclip: animation);
  final Animation<double> animation;
  final CntPlotLayout layout;
  final _Scale scale;
  final Rect area;

  @override
  Path getClip(Size size) {
    final t = animation.value;
    final path = Path();
    final whole = (Offset.zero & size).inflate(CntSpace.x16);
    if (t >= 1) return path..addRect(whole);
    if (layout.kind == CntPlotKind.line) {
      final right =
          area.left + (size.width - area.left) * CntMotion.enter.transform(t);
      return path
        ..addRect(Rect.fromLTRB(whole.left, whole.top, right, whole.bottom));
    }
    final base = scale.y(0, area);
    final slot = area.width / layout.count;
    for (var i = 0; i < layout.count; i++) {
      final grown = chartMarkGrowth(t, i, layout.count);
      path.addRect(
        Rect.fromLTRB(
          area.left + slot * i,
          base - (base - area.top) * grown,
          area.left + slot * (i + 1),
          base + (area.bottom - base) * grown,
        ),
      );
    }
    return path;
  }

  @override
  bool shouldReclip(_Reveal old) =>
      old.layout != layout || old.scale != scale || old.area != area;
}

/// Ponto de chegada da série principal e o traço até os rótulos afastados.
class _LineEnds extends CustomPainter {
  const _LineEnds(
    this.chart,
    this.layout,
    this.scale,
    this.area,
    this.theme,
    this.labels,
  );
  final CntChartFrame chart;
  final CntPlotLayout layout;
  final _Scale scale;
  final Rect area;
  final CntChartTheme theme;
  final List<({int series, String text, double y, double point})> labels;

  @override
  void paint(Canvas canvas, Size size) {
    for (final label in labels) {
      if ((label.y - label.point).abs() < 1) continue;
      final color = layout.color(chart.series[label.series], label.series);
      canvas.drawLine(
        Offset(area.right, label.point),
        Offset(area.right + _EndLabels.inset - CntSpace.x0_5, label.y),
        Paint()
          ..color = CntChartTheme.fade(color, CntOpacity.hatch)
          ..strokeWidth = CntStroke.hairline,
      );
    }
    if (chart.marks.any((mark) => mark is CntArrivalMark)) return;
    final last = layout.count - 1;
    // Na janela ampliada, a linha pode não terminar ali.
    if (layout.start + last != chart.labels.length - 1) return;
    final line = chart.series[chart.primaryIndex];
    final value = line.at(layout.start + last);
    if (value == null || line.reference) return;
    paintEndDot(
      canvas,
      Offset(layout.x(last), scale.y(value, area)),
      layout.color(line, chart.primaryIndex),
      surface: theme.surface,
    );
  }

  @override
  bool shouldRepaint(_LineEnds old) => true;
}

/// Hachura do previsto, a série em linha, o valor sobre cada barra e, no alto
/// contraste, o padrão de cada série.
class _BarMarks extends CustomPainter {
  const _BarMarks(
    this.chart,
    this.layout,
    this.scale,
    this.area,
    this.theme,
    this.focus, {
    required this.caption,
    required this.scaler,
    required this.patterns,
  });
  final CntChartFrame chart;
  final CntPlotLayout layout;
  final _Scale scale;
  final Rect area;
  final CntChartTheme theme;
  final int? focus;
  final TextStyle caption;
  final TextScaler scaler;
  final bool patterns;

  @override
  void paint(Canvas canvas, Size size) {
    bool marked(CntSeries line) =>
        line.hatched || patterns && line.pattern != CntAreaPattern.solid;
    final values = !chart.masked && _valuesAlways(chart, layout);
    for (final (j, line) in chart.series.indexed) {
      if (line.form == CntSeriesForm.line) _points(canvas, j);
    }
    if (!values && chart.missingMark == null && !chart.series.any(marked)) {
      return;
    }
    for (var i = 0; i < layout.count; i++) {
      if (values) {
        for (final bar in _barValues(chart, layout, i, scale, area)) {
          _paintBarValue(
            canvas,
            chart._short(bar.value),
            caption,
            scaler,
            area,
            bar,
          );
        }
      }
      for (final bar in _bars(chart, layout, i, scale, area)) {
        final line = chart.series[bar.series];
        if (chart.missingMark case final missing?
            when line.at(i + layout.start) == null) {
          _missing(canvas, bar.rect, missing);
          continue;
        }
        if (!marked(line)) continue;
        final color = _barColor(chart, layout, bar.series, i, focus);
        final shape = bar.radius.toRRect(bar.rect);
        line.hatched
            ? paintHatch(canvas, shape, color)
            : paintAreaPattern(
                canvas,
                shape,
                line.pattern,
                theme.inkOn(line.color),
              );
      }
    }
  }

  /// Traço curto na base e o texto acima dele.
  void _missing(Canvas canvas, Rect bar, String text) {
    final y = scale.y(0, area);
    canvas.drawLine(
      Offset(bar.left, y - 1),
      Offset(bar.right, y - 1),
      Paint()
        ..color = theme.zeroLine
        ..strokeWidth = CntStroke.focus,
    );
    _paintBarValue(
      canvas,
      text,
      caption.copyWith(fontWeight: FontWeight.w500),
      scaler,
      area,
      (
        at: Offset(bar.center.dx, y),
        value: 0,
        below: false,
        room: bar.width + layout.gap,
      ),
    );
  }

  /// Uma lacuna interrompe a linha.
  void _points(Canvas canvas, int series) {
    final line = chart.series[series];
    final color = layout.color(line, series);
    final stroke = Paint()
      ..color = color
      ..strokeWidth = CntChartTheme.linePrimary
      ..strokeCap = StrokeCap.round;
    Offset? at(int i) => switch (line.at(i + layout.start)) {
      final v? => Offset(layout.x(i), scale.y(v, area)),
      null => null,
    };
    for (var i = 1; i < layout.count; i++) {
      if ((at(i - 1), at(i)) case (final from?, final to?)) {
        canvas.drawLine(from, to, stroke);
      }
    }
    for (var i = 0; i < layout.count; i++) {
      if (at(i) case final point?) {
        canvas
          ..drawCircle(
            point,
            CntChartTheme.cursorDot + CntStroke.emphasis,
            Paint()..color = theme.surface,
          )
          ..drawCircle(point, CntChartTheme.cursorDot, Paint()..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(_BarMarks old) => true;
}

/// Cursor, com a data presa ao eixo, e o trecho medido a partir de [from].
class _Cursor extends CustomPainter {
  _Cursor({
    required this.chart,
    required this.colors,
    required this.theme,
    required this.axis,
    required this.value,
    required this.scaler,
    required this.layout,
    required this.scale,
    required this.area,
    required this.index,
    required this.dates,
    this.from,
  });
  final List<_DateMark> dates;
  final CntChartFrame chart;
  final CntColors colors;
  final CntChartTheme theme;
  final TextStyle axis, value;
  final TextScaler scaler;
  final CntPlotLayout layout;
  final _Scale scale;
  final Rect area;
  final int index;
  final int? from;

  @override
  void paint(Canvas canvas, Size size) {
    if (from case final start?) {
      final a = layout.x(start - layout.start).clamp(area.left, area.right);
      final b = layout.x(index - layout.start).clamp(area.left, area.right);
      canvas.drawRect(
        Rect.fromLTRB(a, area.top, b, area.bottom),
        Paint()..color = theme.readBand,
      );
      _mark(canvas, size, start);
    }
    _mark(canvas, size, index);
  }

  void _mark(Canvas canvas, Size size, int at) {
    final local = at - layout.start;
    // Medido antes de ampliar: a ponta pode estar fora da janela.
    if (local < 0 || local >= layout.count) return;
    final x = layout.x(local);
    if (chart.kind == CntPlotKind.line) {
      canvas.drawLine(
        Offset(x, area.top),
        Offset(x, area.bottom),
        Paint()
          ..color = theme.cursor
          ..strokeWidth = CntStroke.hairline,
      );
      for (int j = chart.series.length - 1; j >= 0; j--) {
        if (layout.highlight != null && layout.highlight != j) continue;
        final series = chart.series[j];
        final value = series.at(at);
        if (value == null ||
            series.reference ||
            series.form == CntSeriesForm.band) {
          continue;
        }
        paintCursorDot(
          canvas,
          Offset(x, scale.y(value, area)),
          series.color,
          theme.surface,
        );
      }
    } else {
      final width = math.min(
        area.width / layout.count,
        layout.rod(
                  chart.barMaxWidth,
                  groups: chart.kind == CntPlotKind.stacked ? 1 : chart._bars,
                ) *
                (chart.kind == CntPlotKind.stacked ? 1 : chart._bars) +
            CntSpace.x1,
      );
      canvas.drawRRect(
        CntRadius.pills.toRRect(
          Rect.fromLTWH(
            x - width / 2,
            area.bottom + CntSpace.x0_5,
            width,
            CntStroke.focus,
          ),
        ),
        Paint()..color = colors.primary,
      );
      _value(canvas, local);
    }
    _date(canvas, size, x, chart.labels[at].split(' · ').first);
  }

  /// O valor da barra em foco, quando as barras não têm todas o seu. Num grupo,
  /// só o da série principal: os outros estão na legenda.
  void _value(Canvas canvas, int local) {
    if (chart.masked || _valuesAlways(chart, layout)) return;
    final values = _barValues(chart, layout, local, scale, area);
    if (values.isEmpty) return;
    final lead = chart.kind == CntPlotKind.stacked
        ? null
        : chart.series[layout.highlight ?? chart.primaryIndex].at(
            local + layout.start,
          );
    final bar = values.firstWhere(
      (bar) => bar.value == lead,
      orElse: () => values.first,
    );
    _paintBarValue(
      canvas,
      chart._short(bar.value),
      value,
      scaler,
      area,
      bar,
      backed: theme.surface,
    );
  }

  void _date(Canvas canvas, Size size, double x, String label) {
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: axis.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final width = text.width + CntSpace.x3, height = text.height + CntSpace.x1;
    final box = Rect.fromLTWH(
      (x - width / 2).clamp(0, math.max(0, size.width - width)),
      area.bottom + 10 * layout.scale - CntSpace.x0_5,
      width,
      height,
    );
    for (final date in dates) {
      if (date.rect.overlaps(box.inflate(CntSpace.x1))) {
        canvas.drawRect(date.rect.inflate(1), Paint()..color = theme.surface);
      }
    }
    final shape = CntRadius.tags.toRRect(box);
    canvas
      ..drawRRect(shape, Paint()..color = colors.overlay)
      ..drawRRect(
        shape.deflate(CntStroke.hairline / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = CntStroke.hairline
          ..color = colors.borderStrong,
      );
    text
      ..paint(canvas, box.topLeft + const Offset(CntSpace.x1_5, CntSpace.x0_5))
      ..dispose();
  }

  @override
  bool shouldRepaint(_Cursor old) =>
      old.index != index ||
      old.from != from ||
      old.chart != chart ||
      old.colors != colors ||
      old.layout != layout;
}
