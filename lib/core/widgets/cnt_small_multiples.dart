import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_business_years.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_items.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_readout_text.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// Seis medidas da empresa em dez anos, em quadros com a mesma escala de tempo e
/// cada um com a própria escala de valor. O cursor é um só. Dado público: nada
/// some com os valores ocultos.
class CntSmallMultiples extends StatelessWidget {
  const CntSmallMultiples({
    super.key,
    required this.years,
    this.currency = CntCurrency.brl,
    this.freshness,
    this.loading = false,
  });

  /// Exercícios fechados, em qualquer ordem. Valem os dez mais recentes.
  final List<CntBusinessYear> years;
  final CntCurrency currency;

  /// Um `CntFreshness`, no rodapé.
  final Widget? freshness;

  /// Primeira carga. Os nomes já aparecem.
  final bool loading;

  @override
  Widget build(BuildContext context) => CntPending(
    loading: loading,
    label: 'Carregando demonstrativos',
    placeholder: _Grid(
      builder: (context, measure, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x2,
        children: [
          Text(measure.label, style: context.cntText.label),
          const Expanded(child: CntShapedSkeleton.columns()),
        ],
      ),
    ),
    child: _Multiples(this),
  );
}

/// Seis quadros por linha, três, dois ou um, pela largura. Quatro e cinco
/// deixariam a segunda linha pela metade.
class _Grid extends StatelessWidget {
  const _Grid({required this.builder});
  final Widget Function(
    BuildContext context,
    CntBusinessMeasure measure,
    bool stacked,
  )
  builder;

  static const _height = 120.0, _gap = CntSpace.x6;

  /// Largura de um quadro para o valor e o crescimento caberem lado a lado.
  static const _least = 208.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
      int fit(int columns) =>
          box.maxWidth >= _least * scale * columns + _gap * (columns - 1)
          ? columns
          : 0;
      final columns = [
        6,
        3,
        2,
      ].map(fit).firstWhere((n) => n > 0, orElse: () => 1);
      final stacked = columns == 1 && box.maxWidth < _least * scale;
      final t = context.cntText;
      final header = _headerHeight(t, 1);
      // Só o texto cresce com a escala: o desenho mantém a altura.
      final height =
          _height - header + _headerHeight(t, scale, stacked: stacked);
      const measures = CntBusinessMeasure.values;
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: CntSpace.x5,
        children: [
          for (var row = 0; row < measures.length; row += columns)
            SizedBox(
              height: height,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap,
                children: [
                  for (final measure in measures.skip(row).take(columns))
                    Expanded(child: builder(context, measure, stacked)),
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// Uma casa em todos os quadros: a dívida em milhões fica ao lado da receita em
/// bilhões.
CntMoneyParts _amount(double value) =>
    CntFormat.moneyParts(value, compact: true, compactDecimals: 1);

double _line(TextStyle style, double scale) =>
    (style.fontSize! * style.height! * scale).ceilToDouble();

double _headerHeight(CntTextStyles t, double scale, {bool stacked = false}) =>
    _line(t.label, scale) +
    _line(t.kpiSm, scale) +
    (stacked ? _line(t.labelStrong, scale) : 0) +
    CntSpace.x2;

class _Multiples extends StatefulWidget {
  const _Multiples(this.chart);
  final CntSmallMultiples chart;

  @override
  State<_Multiples> createState() => _MultiplesState();
}

class _MultiplesState extends State<_Multiples> {
  /// O ano sob o cursor, em posição na janela. Só os pintores e a leitura de
  /// tela escutam: mover o ponteiro não reconstrói quadro nenhum.
  final _year = ValueNotifier<int?>(null);

  @override
  void didUpdateWidget(_Multiples old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.chart.years, widget.chart.years)) _year.value = null;
  }

  @override
  void dispose() {
    _year.dispose();
    super.dispose();
  }

  String _text(CntBusinessMeasure measure, double? value) {
    if (value == null) return CntFormat.missing;
    if (measure.isRate) return CntFormat.percent(value, decimals: 1);
    final parts = _amount(value);
    return '${parts.sign}${widget.chart.currency.symbol}'
        '${CntFormat.thinSpace}${parts.whole}${parts.cents}'
        '${parts.unit.isEmpty ? '' : '\u00A0${parts.unit}'}';
  }

  String _describe(CntBusinessYear year) => [
    '${year.year}',
    for (final measure in CntBusinessMeasure.values)
      if (measure.of(year) case final value?)
        '${measure.label} ${measure.isRate ? CntFormat.percent(value, decimals: 1) : CntFormat.moneySpoken(value, currency: widget.chart.currency)}',
  ].join(', ').replaceAll(CntFormat.minus, 'menos ');

  /// O que os quadros mostram ao lado do valor. A margem muda em pontos.
  String _growth(List<CntBusinessYear> window) {
    final rates = [
      for (final measure in CntBusinessMeasure.values)
        if (!measure.isRate)
          if (recentGrowth([for (final year in window) measure.of(year)]) case (
            pct: final pct?,
            years: final years,
          ))
            '${measure.label} ${CntFormat.percent(pct, decimals: 1)} em '
                '${CntFormat.plural(years, 'ano', 'anos')}',
    ].join(', ').replaceAll(CntFormat.minus, 'menos ');
    final points = [
      for (final measure in CntBusinessMeasure.values)
        if (measure.isRate)
          if (recentChange([for (final year in window) measure.of(year)]) case (
            points: final points?,
            years: final years,
          ))
            '${measure.label}: '
                '${CntFormat.decimal(points, decimals: 1)} pontos percentuais '
                'em ${CntFormat.plural(years, 'ano', 'anos')}',
    ].join(', ').replaceAll(CntFormat.minus, 'menos ');
    return [
      if (rates.isNotEmpty) ' Crescimento ao ano: $rates.',
      if (points.isNotEmpty) ' $points.',
    ].join();
  }

  @override
  Widget build(BuildContext context) {
    final window = businessWindow(widget.chart.years);
    final readout = businessReadout(window);
    if (window.isEmpty) return CntReadoutText(readout!);
    final span = window.length == 1
        ? '${window.last.year}'
        : '${window.first.year} a ${window.last.year}';
    final grid = _Grid(
      builder: (context, measure, stacked) => _Frame(
        measure: measure,
        window: window,
        currency: widget.chart.currency,
        year: _year,
        stacked: stacked,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        if (readout != null) ?CntReadoutText.optional(context, readout),
        CntChartData(
          columns: [
            'Ano',
            for (final measure in CntBusinessMeasure.values) measure.label,
          ],
          rows: [
            for (final year in window.reversed)
              (
                '${year.year}',
                [
                  for (final measure in CntBusinessMeasure.values)
                    _text(measure, measure.of(year)),
                ],
              ),
          ],
          child: TapRegion(
            onTapOutside: (_) => _year.value = null,
            child: ValueListenableBuilder(
              valueListenable: _year,
              child: grid,
              builder: (context, active, child) => CntChartItems(
                summary:
                    'Resultados da empresa, $span.'
                    '${readout == null ? '' : ' ${readout.spoken}'}'
                    '${_growth(window)}',
                count: window.length,
                describe: (i) => _describe(window[i]),
                initial: window.length - 1,
                active: active,
                onActive: (i) => _year.value = i,
                child: child!,
              ),
            ),
          ),
        ),
        Text(
          'De $span. Crescimento composto em até 5 anos, e margem em p.p.',
          style: context.cntText.caption.copyWith(
            color: context.cnt.textSecondary,
          ),
        ),
        ?widget.chart.freshness,
      ],
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({
    required this.measure,
    required this.window,
    required this.currency,
    required this.year,
    required this.stacked,
  });

  final CntBusinessMeasure measure;
  final List<CntBusinessYear> window;
  final CntCurrency currency;
  final ValueNotifier<int?> year;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final values = [for (final year in window) measure.of(year)];
    final name = Text(
      measure.label,
      style: t.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (values.every((value) => value == null)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CntSpace.x1,
        children: [
          name,
          Text('Indisponível', style: t.label.copyWith(color: c.textTertiary)),
        ],
      );
    }
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final growth = recentGrowth(values), change = recentChange(values);
    final delta = Align(
      alignment: stacked ? Alignment.centerLeft : Alignment.centerRight,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: measure.isRate
            ? CntDelta.points(
                change.points,
                period: change.points == null
                    ? null
                    : 'em ${CntFormat.plural(change.years, 'ano', 'anos')}',
              )
            : CntDelta(
                growth.pct,
                decimals: 1,
                // Dever mais não é ganho.
                neutral: measure == CntBusinessMeasure.netDebt,
                period: growth.pct == null
                    ? null
                    : growth.years == 5
                    ? 'ao ano'
                    : 'ao ano em ${CntFormat.plural(growth.years, 'ano', 'anos')}',
              ),
      ),
    );
    final ink = ChartInk(context);
    final value = SizedBox.expand(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ValuePainter(
            year,
            measure: measure,
            window: window,
            currency: currency,
            style: t.kpiSm,
            quiet: c.textSecondary,
            ink: ink,
          ),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        void at(Offset point) =>
            year.value = (point.dx / box.maxWidth * window.length)
                .floor()
                .clamp(0, window.length - 1);
        return MouseRegion(
          onHover: (event) => at(event.localPosition),
          onExit: (_) => year.value = null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (event) => at(event.localPosition),
            onHorizontalDragStart: (event) => at(event.localPosition),
            onHorizontalDragUpdate: (event) => at(event.localPosition),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: _line(t.label, scale),
                  child: Row(
                    spacing: CntSpace.x2,
                    children: [
                      Expanded(child: name),
                      SizedBox(
                        width: chartTextWidth(context, '0000', t.caption),
                        height: _line(t.label, scale),
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: _YearPainter(
                              year,
                              window: window,
                              style: t.caption.copyWith(color: c.textPrimary),
                              ink: ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: _line(t.kpiSm, scale),
                  child: stacked
                      ? value
                      : Row(
                          spacing: CntSpace.x2,
                          children: [
                            Expanded(child: value),
                            Expanded(child: delta),
                          ],
                        ),
                ),
                if (stacked)
                  SizedBox(height: _line(t.labelStrong, scale), child: delta),
                const SizedBox(height: CntSpace.x2),
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      RepaintBoundary(
                        child: CustomPaint(
                          painter: _FramePainter(
                            values: values,
                            line: measure.isRate,
                            last: c.primary,
                            other: measure.isRate ? c.primary : c.borderStrong,
                            // Dívida negativa é caixa, e não perda.
                            below: measure == CntBusinessMeasure.netDebt
                                ? c.textSecondary
                                : c.negative,
                            zero: context.cntChart.zeroLine,
                          ),
                        ),
                      ),
                      RepaintBoundary(
                        child: CustomPaint(
                          painter: _CursorPainter(
                            year,
                            count: window.length,
                            color: c.textPrimary,
                            band: context.cntChart.readBand,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// O valor do ano sob o cursor ou, em repouso, o último conhecido.
class _ValuePainter extends CustomPainter {
  const _ValuePainter(
    this.year, {
    required this.measure,
    required this.window,
    required this.currency,
    required this.style,
    required this.quiet,
    required this.ink,
  }) : super(repaint: year);

  final ValueNotifier<int?> year;
  final CntBusinessMeasure measure;
  final List<CntBusinessYear> window;
  final CntCurrency currency;
  final TextStyle style;
  final Color quiet;
  final ChartInk ink;

  @override
  void paint(Canvas canvas, Size size) {
    final at = year.value;
    final value = at == null
        ? window.map(measure.of).lastWhere((value) => value != null)
        : at < window.length
        ? measure.of(window[at])
        : null;
    final small = style.atSize(style.fontSize! * .62).copyWith(color: quiet);
    final unit = style.atSize(style.fontSize! * .85).copyWith(color: quiet);
    final TextSpan text;
    if (value == null) {
      text = TextSpan(
        text: CntFormat.missing,
        style: style.copyWith(color: quiet),
      );
    } else if (measure.isRate) {
      text = TextSpan(
        text: CntFormat.percent(value, decimals: 1),
        style: style,
      );
    } else {
      final parts = _amount(value);
      text = TextSpan(
        style: style,
        children: [
          TextSpan(text: parts.sign),
          TextSpan(text: currency.symbol, style: small),
          TextSpan(text: '${CntFormat.thinSpace}${parts.whole}${parts.cents}'),
          if (parts.unit.isNotEmpty)
            TextSpan(text: '\u00A0${parts.unit}', style: unit),
        ],
      );
    }
    ink.number(canvas, text, Offset.zero & size, at: Alignment.centerLeft);
  }

  @override
  bool shouldRepaint(_ValuePainter old) =>
      old.measure != measure ||
      old.window != window ||
      old.currency != currency ||
      old.style != style ||
      old.quiet != quiet ||
      old.ink != ink;
}

class _YearPainter extends CustomPainter {
  const _YearPainter(
    this.year, {
    required this.window,
    required this.style,
    required this.ink,
  }) : super(repaint: year);

  final ValueNotifier<int?> year;
  final List<CntBusinessYear> window;
  final TextStyle style;
  final ChartInk ink;

  @override
  void paint(Canvas canvas, Size size) {
    final at = year.value;
    if (at == null || at >= window.length) return;
    ink.number(
      canvas,
      TextSpan(text: '${window[at].year}', style: style),
      Offset.zero & size,
      at: Alignment.centerRight,
    );
  }

  @override
  bool shouldRepaint(_YearPainter old) =>
      old.window != window || old.style != style || old.ink != ink;
}

class _FramePainter extends CustomPainter {
  const _FramePainter({
    required this.values,
    required this.line,
    required this.last,
    required this.other,
    required this.below,
    required this.zero,
  });

  final List<double?> values;

  /// Taxa em linha. Dinheiro em barra.
  final bool line;
  final Color last, other, below, zero;

  @override
  void paint(Canvas canvas, Size size) {
    final known = values.nonNulls;
    final low = known.fold(0.0, math.min), high = known.fold(0.0, math.max);
    // O ponto do fim e o traço cabem inteiros.
    final inset = line ? CntChartTheme.cursorDot : 0.0;
    final room = size.height - inset * 2;
    double y(double value) => high == low
        ? size.height - inset
        : inset + (high - value) / (high - low) * room;
    final slot = size.width / values.length;
    final end = values.lastIndexWhere((value) => value != null);
    if (line) {
      final path = Path();
      final stroke = Paint()
        ..color = other
        ..style = PaintingStyle.stroke
        ..strokeWidth = CntChartTheme.lineSecondary
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (final (i, value) in values.indexed) {
        if (value == null) continue;
        final at = Offset((i + .5) * slot, y(value));
        final before = i > 0 && values[i - 1] != null;
        final after = i < values.length - 1 && values[i + 1] != null;
        before ? path.lineTo(at.dx, at.dy) : path.moveTo(at.dx, at.dy);
        // Um ano entre duas lacunas não faz linha.
        if (i == end || (!before && !after)) {
          canvas.drawCircle(
            at,
            i == end ? CntChartTheme.cursorDot : CntStroke.focus,
            Paint()..color = last,
          );
        }
      }
      canvas.drawPath(path, stroke);
    } else {
      final width = math.min(
        CntChartTheme.barMaxWidth,
        slot * (1 - CntChartTheme.barGapRatio),
      );
      for (final (i, value) in values.indexed) {
        if (value == null) continue;
        final level = y(0);
        // Valor pequeno ainda se vê, sem trocar de lado.
        final length = math.max((y(value) - level).abs(), CntStroke.focus);
        final box = Rect.fromLTWH(
          (i + .5) * slot - width / 2,
          value < 0 ? level : level - length,
          width,
          length,
        );
        final round = CntRadius.tags.topLeft;
        canvas.drawRRect(
          value < 0
              ? RRect.fromRectAndCorners(
                  box,
                  bottomLeft: round,
                  bottomRight: round,
                )
              : RRect.fromRectAndCorners(box, topLeft: round, topRight: round),
          Paint()
            ..color = value < 0
                ? below
                : i == end
                ? last
                : other,
        );
      }
    }
    canvas.drawLine(
      Offset(0, y(0)),
      Offset(size.width, y(0)),
      Paint()
        ..color = zero
        ..strokeWidth = CntStroke.hairline,
    );
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      !listEquals(old.values, values) ||
      old.line != line ||
      old.last != last ||
      old.other != other ||
      old.below != below ||
      old.zero != zero;
}

/// O ano marcado: a faixa e um traço na base.
class _CursorPainter extends CustomPainter {
  const _CursorPainter(
    this.year, {
    required this.count,
    required this.color,
    required this.band,
  }) : super(repaint: year);

  final ValueNotifier<int?> year;
  final int count;
  final Color color, band;

  @override
  void paint(Canvas canvas, Size size) {
    final at = year.value;
    if (at == null || at >= count) return;
    final slot = size.width / count;
    final area = Rect.fromLTWH(at * slot, 0, slot, size.height);
    canvas
      ..drawRect(area, Paint()..color = band)
      ..drawRect(
        Rect.fromLTRB(
          area.left,
          area.bottom - CntStroke.focus,
          area.right,
          area.bottom,
        ),
        Paint()..color = color,
      );
  }

  @override
  bool shouldRepaint(_CursorPainter old) =>
      old.count != count || old.color != color || old.band != band;
}
