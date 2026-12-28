import 'dart:math' as math;
import 'dart:ui' show ClipOp;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_return_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_items.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_readout_text.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// Uma classe ou um ativo em [CntRiskReturnScatter]. Tudo em porcento.
@immutable
class CntRiskPoint {
  const CntRiskPoint({
    required this.label,
    required this.volatilityPct,
    required this.returnPct,
    required this.weightPct,
    required this.months,
    this.color,
  });

  final String label;
  final double? volatilityPct, returnPct;
  final double weightPct;

  /// Meses usados na conta. Com menos de 12, fica fora do desenho.
  final int months;

  /// Padrão: a cor da classe [label].
  final Color? color;
}

/// A carteira ou um índice, para comparar.
@immutable
class CntRiskReference {
  const CntRiskReference(
    this.label, {
    required this.volatilityPct,
    required this.returnPct,
  });

  final String label;
  final double? volatilityPct, returnPct;
}

/// O risco que corro está sendo pago? Oscilação na horizontal, rentabilidade na
/// vertical e peso no tamanho. Acima da linha tracejada, o risco foi mais bem
/// pago que o da carteira. Não há dinheiro: nada some com os valores ocultos.
class CntRiskReturnScatter extends StatefulWidget {
  const CntRiskReturnScatter({
    super.key,
    required this.classes,
    this.assets = const [],
    required this.portfolio,
    this.benchmarks = const [],
    this.title = 'Risco e retorno',
    this.volatilityLabel = 'Oscilação em 12 meses',
    this.loading = false,
  });

  final List<CntRiskPoint> classes;

  /// Com eles, um controle troca entre classe e ativo.
  final List<CntRiskPoint> assets;
  final CntRiskReference portfolio;

  /// CDI e Ibovespa.
  final List<CntRiskReference> benchmarks;

  /// Para o leitor de tela.
  final String title;

  /// O eixo horizontal. A oscilação do servidor é anual e pode usar mais de 12
  /// meses de histórico.
  final String volatilityLabel;
  final bool loading;

  static const monthsNeeded = 12;

  @override
  State<CntRiskReturnScatter> createState() => _CntRiskReturnScatterState();
}

/// O que se percorre: as bolhas, da mais pesada à mais leve, a carteira e os
/// índices.
typedef _Mark = ({
  String label,
  double x,
  double y,
  double? weight,
  double radius,
  Color color,
  _Kind kind,
});

enum _Kind { bubble, portfolio, benchmark }

class _CntRiskReturnScatterState extends State<CntRiskReturnScatter> {
  /// O ponteiro escolhe a marca mais próxima dentro deste raio.
  static const _reach = 24.0;
  static const _diamond = 6.0;

  bool _byAsset = false;
  int? _active;

  void _activate(int? i) {
    if (i != _active) setState(() => _active = i);
  }

  @override
  void didUpdateWidget(CntRiskReturnScatter old) {
    super.didUpdateWidget(old);
    if (widget.assets.isEmpty) _byAsset = false;
    if (!identical(old.classes, widget.classes) ||
        !identical(old.assets, widget.assets)) {
      _active = null;
    }
  }

  static bool _finite(double? value) => value?.isFinite ?? false;

  @override
  Widget build(BuildContext context) => CntPending(
    loading: widget.loading,
    label: 'Carregando ${widget.title}',
    placeholder: CntShapedSkeleton.grid(
      columns: 4,
      rows: 3,
      height: CntChartTheme.heightMedium,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: _content(context),
    ),
  );

  List<Widget> _content(BuildContext context) {
    final c = context.cnt;
    final points = [...(_byAsset ? widget.assets : widget.classes)]
      ..sort((a, b) => b.weightPct.compareTo(a.weightPct));
    final long = points
        .where((p) => p.months >= CntRiskReturnScatter.monthsNeeded)
        .toList();
    final measured = long
        .where((p) => _finite(p.volatilityPct) && _finite(p.returnPct))
        .toList();
    final portfolio = widget.portfolio;
    final readout = _readout(points, long, measured);
    final tabs = widget.assets.isEmpty
        ? null
        : Align(
            alignment: AlignmentDirectional.centerStart,
            child: CntChartTabs<bool>(
              selected: _byAsset,
              items: const [
                (id: false, label: 'Por classe'),
                (id: true, label: 'Por ativo'),
              ],
              onChanged: (v) => setState(() {
                _byAsset = v;
                _active = null;
              }),
            ),
          );
    if (measured.length < 2) return [CntReadoutText(readout), ?tabs];

    final top = measured.first.weightPct;
    final marks = <_Mark>[
      for (final p in measured)
        (
          label: p.label,
          x: p.volatilityPct!,
          y: p.returnPct!,
          weight: p.weightPct,
          radius: bubbleRadius(p.weightPct, top),
          color: p.color ?? c.assetClassColor(p.label),
          kind: _Kind.bubble,
        ),
      for (final (r, kind) in [
        (portfolio, _Kind.portfolio),
        for (final b in widget.benchmarks) (b, _Kind.benchmark),
      ])
        if (_finite(r.volatilityPct) && _finite(r.returnPct))
          (
            label: r.label,
            x: r.volatilityPct!,
            y: r.returnPct!,
            weight: null,
            radius: kind == _Kind.portfolio
                ? CntSize.endDot / 2 + CntPinMarks.outline
                : _diamond,
            color: kind == _Kind.portfolio
                ? c.primary
                : c.benchmarkColor(r.label),
            kind: kind,
          ),
    ];
    final active = _active != null && _active! < marks.length ? _active : null;
    final rest = marks.indexWhere((m) => m.kind == _Kind.portfolio);
    final out = points.length - measured.length;
    final (one, many) = _byAsset ? ('ativo', 'ativos') : ('classe', 'classes');
    final note = context.cntText.caption.copyWith(color: c.textSecondary);
    return [
      CntReadoutText(readout),
      ?tabs,
      CntChartData(
        columns: [
          _byAsset ? 'Ativo' : 'Classe',
          'Oscilação',
          'Rentabilidade',
          'Peso',
        ],
        rows: [
          for (final m in marks)
            (
              m.label,
              [
                CntFormat.percent(m.x, decimals: 1),
                CntFormat.percent(m.y, decimals: 1, showPlusSign: true),
                m.weight == null ? CntFormat.missing : shortPercent(m.weight!),
              ],
            ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x3,
          children: [
            _reading(context, marks[active ?? math.max(0, rest)]),
            CntChartItems(
              summary: '${widget.title}. ${readout.spoken}',
              count: marks.length,
              initial: math.max(0, rest),
              describe: (i) => _describe(marks[i]),
              active: active,
              onActive: _activate,
              child: LayoutBuilder(
                builder: (context, box) =>
                    _plot(context, box.maxWidth, marks, active),
              ),
            ),
            Wrap(
              spacing: CntSpace.x4,
              runSpacing: CntSpace.x1,
              children: [
                Text('O tamanho é o peso na carteira', style: note),
                if (rest >= 0)
                  Text(
                    'Acima da linha tracejada, o risco foi mais bem pago que o '
                    'da carteira',
                    style: note,
                  ),
                if (out > 0)
                  Text(
                    '${CntFormat.plural(out, one, many)} fora do gráfico, com '
                    'menos de ${CntRiskReturnScatter.monthsNeeded} meses de '
                    'dados',
                    style: note,
                  ),
              ],
            ),
          ],
        ),
      ),
    ];
  }

  CntReadout _readout(
    List<CntRiskPoint> points,
    List<CntRiskPoint> long,
    List<CntRiskPoint> measured,
  ) {
    if (measured.length >= 2) {
      final lead = measured.first;
      return riskReturnReadout(
        name: lead.label,
        returnPct: lead.returnPct,
        volatilityPct: lead.volatilityPct,
        portfolioReturnPct: widget.portfolio.returnPct,
        portfolioVolatilityPct: widget.portfolio.volatilityPct,
        months: lead.months,
      );
    }
    // O gráfico começa quando a segunda completa os 12 meses.
    if (points.length >= 2 && long.length < 2) {
      final months = [for (final p in points) p.months]
        ..sort((a, b) => b.compareTo(a));
      return riskReturnReadout(
        name: '',
        returnPct: null,
        volatilityPct: null,
        portfolioReturnPct: null,
        portfolioVolatilityPct: null,
        months: months[1],
      );
    }
    return CntReadout(
      points.length < 2
          ? 'É preciso ter ${_byAsset ? 'dois ativos' : 'duas classes'} para '
                'comparar.'
          : 'Sem dados para comparar o risco.',
    );
  }

  static String _describe(_Mark m) => [
    m.label,
    'oscilação de ${CntFormat.percent(m.x, decimals: 1)}',
    'rentabilidade de '
        '${CntFormat.percent(m.y, decimals: 1).replaceAll(CntFormat.minus, 'menos ')}',
    if (m.weight case final weight?) '${shortPercent(weight)} da carteira',
  ].join(', ');

  Widget _reading(BuildContext context, _Mark m) {
    final t = context.cntText;
    return ChartCellReading(
      name: m.weight == null
          ? m.label
          : '${m.label} · ${shortPercent(m.weight!)} da carteira',
      value: [CntDelta(m.y, decimals: 1, style: t.kpiSm)],
      detail: [
        Text(
          'Oscilação de ${CntFormat.percent(m.x, decimals: 1)}',
          style: t.caption.copyWith(color: context.cnt.textSecondary),
        ),
      ],
    );
  }

  Widget _plot(
    BuildContext context,
    double width,
    List<_Mark> marks,
    int? active,
  ) {
    if (width < 1) return const SizedBox.shrink();
    final c = context.cnt, t = context.cntText, theme = context.cntChart;
    final ink = ChartInk(context);
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final compact = width < CntChartTheme.mediumWidth;
    final axis = t.axis.copyWith(color: c.textSecondary);
    final line = ink.measure(TextSpan(text: '0%', style: axis)).height;
    final xs = roundTicks(0, marks.map((m) => m.x).reduce(math.max), count: 5);
    final ys = roundTicks(
      marks.map((m) => m.y).reduce(math.min),
      marks.map((m) => m.y).reduce(math.max),
      count: compact ? 3 : 5,
    );
    String tick(double v) =>
        CntFormat.percent(v, decimals: v == v.roundToDouble() ? 0 : 1);
    final side = compact
        ? 0.0
        : ys
                  .map(
                    (v) =>
                        ink.measure(TextSpan(text: tick(v), style: axis)).width,
                  )
                  .reduce(math.max) +
              CntChartTheme.axisGap;
    // Os textos dos eixos crescem com a escala; o desenho não encolhe por isso.
    final size = Size(
      width,
      CntChartTheme.heightFor(width, scale) + 4 * (line - line / scale),
    );
    final area = Rect.fromLTRB(
      0,
      line + CntSpace.x2,
      width - side,
      size.height - 2 * line - CntSpace.x2,
    );
    // Onde acabam os números do eixo, que no celular ficam sobre o desenho.
    final numbers = compact
        ? ys
              .map(
                (v) => ink.measure(TextSpan(text: tick(v), style: axis)).width,
              )
              .reduce(math.max)
        : 0.0;
    // As marcas do eixo ficam dentro, para a maior bolha não sair do desenho.
    final inner = Rect.fromLTRB(
      area.left + (compact ? CntSpace.x8 * scale : CntSpace.x4),
      area.top + CntSpace.x4,
      area.right - CntSpace.x4,
      area.bottom - CntSpace.x3,
    );
    final perX = (xs.last - xs.first) / inner.width;
    final perY = (ys.last - ys.first) / inner.height;
    Offset at(double x, double y) => Offset(
      inner.left + (x - xs.first) / perX,
      inner.bottom - (y - ys.first) / perY,
    );
    final spots = [for (final m in marks) at(m.x, m.y)];

    int? near(Offset point) {
      int? best;
      var least = _reach;
      for (final (i, spot) in spots.indexed) {
        final distance = (spot - point).distance;
        if (distance <= least) {
          least = distance;
          best = i;
        }
      }
      return best;
    }

    // A carteira e os índices primeiro: são a referência da leitura.
    final order = [
      for (final (i, m) in marks.indexed)
        if (m.kind != _Kind.bubble) i,
      for (final (i, m) in marks.indexed)
        if (m.kind == _Kind.bubble) i,
    ];
    TextSpan name(int i) => TextSpan(
      text: marks[i].label,
      style: t.caption.copyWith(
        color: i == active ? c.textPrimary : c.textSecondary,
      ),
    );
    final placed = placeLabels([
      for (final i in order)
        (at: spots[i], radius: marks[i].radius, size: ink.measure(name(i))),
    ], Rect.fromLTRB(numbers, area.top, area.right, area.bottom));
    final labels = {for (final (n, i) in order.indexed) i: ?placed[n]};
    double part(int i) => active == null || active == i ? 1 : CntOpacity.dimmed;
    final portfolio = marks.indexWhere((m) => m.kind == _Kind.portfolio);

    return MouseRegion(
      onHover: (event) => _activate(near(event.localPosition)),
      onExit: (_) => _activate(null),
      child: GestureDetector(
        key: const ValueKey('risk-return-plot'),
        behavior: HitTestBehavior.opaque,
        onTapUp: (event) => _activate(near(event.localPosition)),
        child: SizedBox.fromSize(
          size: size,
          child: RepaintBoundary(
            child: Stack(
              children: [
                Positioned.fromRect(
                  rect: area,
                  child: ScatterChart(
                    duration: Duration.zero,
                    ScatterChartData(
                      minX: xs.first - (inner.left - area.left) * perX,
                      maxX: xs.last + (area.right - inner.right) * perX,
                      minY: ys.first - (area.bottom - inner.bottom) * perY,
                      maxY: ys.last + (inner.top - area.top) * perY,
                      borderData: FlBorderData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      gridData: const FlGridData(show: false),
                      scatterTouchData: ScatterTouchData(enabled: false),
                      scatterSpots: [
                        // A menor por cima, para não sumir atrás da maior.
                        for (final (i, m) in marks.indexed)
                          if (m.kind == _Kind.bubble)
                            ScatterSpot(
                              m.x,
                              m.y,
                              renderPriority: i,
                              dotPainter: FlDotCirclePainter(
                                radius: m.radius,
                                color: CntChartTheme.fade(
                                  m.color,
                                  CntOpacity.dimmed * part(i),
                                ),
                                strokeColor: CntChartTheme.fade(
                                  m.color,
                                  part(i),
                                ),
                                strokeWidth: i == active
                                    ? CntStroke.focus
                                    : CntChartTheme.lineSecondary,
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ScatterPainter((canvas) {
                      void rule(Offset from, Offset to, Color color) =>
                          canvas.drawLine(
                            from,
                            to,
                            Paint()
                              ..color = color
                              ..strokeWidth = CntStroke.hairline,
                          );
                      // As linhas param antes dos nomes: não os riscam.
                      canvas.save();
                      for (final box in labels.values) {
                        canvas.clipRect(box, clipOp: ClipOp.difference);
                      }
                      for (final v in ys) {
                        final y = at(0, v).dy;
                        rule(
                          Offset(area.left, y),
                          Offset(area.right, y),
                          v == 0 ? theme.zeroLine : theme.grid,
                        );
                      }
                      canvas.restore();
                      for (final v in ys) {
                        final y = at(0, v).dy;
                        ink.label(
                          canvas,
                          TextSpan(text: tick(v), style: axis),
                          compact
                              ? Rect.fromLTWH(0, y - line, width, line)
                              : Rect.fromLTWH(
                                  area.right,
                                  y - line / 2,
                                  side,
                                  line,
                                ),
                          at: compact
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                        );
                      }
                      for (final v in xs) {
                        final text = TextSpan(text: tick(v), style: axis);
                        final wide = ink.measure(text).width;
                        // A última marca encosta na borda, sem sair dela.
                        final left = math.min(
                          at(v, 0).dx - wide / 2,
                          width - wide,
                        );
                        ink.label(
                          canvas,
                          text,
                          Rect.fromLTWH(left, area.bottom, wide + 1, line),
                        );
                      }
                      ink
                        ..label(
                          canvas,
                          TextSpan(
                            text: 'Rentabilidade em 12 meses',
                            style: axis,
                          ),
                          Rect.fromLTWH(0, 0, width, line),
                          at: compact
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                        )
                        ..label(
                          canvas,
                          TextSpan(text: widget.volatilityLabel, style: axis),
                          Rect.fromLTWH(
                            0,
                            size.height - line,
                            area.right,
                            line,
                          ),
                          at: Alignment.centerRight,
                        );
                      if (portfolio >= 0) {
                        final from = at(0, 0), to = spots[portfolio];
                        final way = to - from, length = way.distance;
                        for (final (a, b) in dashSpans(
                          length,
                          CntChartTheme.investedDash,
                        )) {
                          rule(
                            from + way * (a / length),
                            from + way * (b / length),
                            c.textTertiary,
                          );
                        }
                      }
                      for (final (i, m) in marks.indexed) {
                        final color = CntChartTheme.fade(m.color, part(i));
                        switch (m.kind) {
                          case _Kind.bubble:
                            break;
                          case _Kind.portfolio:
                            paintEndDot(
                              canvas,
                              spots[i],
                              color,
                              surface: theme.surface,
                            );
                          case _Kind.benchmark:
                            canvas.drawPath(
                              Path()..addPolygon([
                                spots[i].translate(0, -_diamond),
                                spots[i].translate(_diamond, 0),
                                spots[i].translate(0, _diamond),
                                spots[i].translate(-_diamond, 0),
                              ], true),
                              Paint()..color = color,
                            );
                        }
                      }
                      for (final MapEntry(key: i, value: box)
                          in labels.entries) {
                        ink.label(canvas, name(i), box.inflate(1));
                      }
                    }, [marks, active, size, ink, c, widget.volatilityLabel]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScatterPainter extends CustomPainter {
  const _ScatterPainter(this.draw, this.inputs);
  final void Function(Canvas canvas) draw;
  final List<Object?> inputs;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas);

  @override
  bool shouldRepaint(_ScatterPainter old) {
    final a = [...inputs]..removeAt(0), b = [...old.inputs]..removeAt(0);
    return !listEquals(a, b) ||
        !listEquals(
          inputs.first! as List<_Mark>,
          old.inputs.first! as List<_Mark>,
        );
  }
}
