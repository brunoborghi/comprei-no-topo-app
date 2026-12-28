part of 'direcao_cume.dart';

String _shortMoney(double value) =>
    '${CntFormat.decimal(value / 1000, decimals: 0)} mil';

/// `ago 26`
String _monthYear(DateTime date) {
  final [month, year] = CntFormat.month(date).split('/');
  return '$month ${year.substring(2)}';
}

/// A série já preparada para o desenho: valores, datas e o nível do topo.
class _Summit {
  _Summit(List<WealthPoint> points)
    : values = [for (final p in points) p.wealth!],
      invested = [for (final p in points) p.invested!],
      dates = [for (final p in points) _monthEnd(p.label)] {
    for (var i = 1; i < values.length; i++) {
      if (values[i] >= values[peak]) peak = i;
    }
  }

  final List<double> values, invested;
  final List<DateTime> dates;
  int peak = 0;

  static DateTime _monthEnd(String key) {
    final [year, month] = key.split('-').map(int.parse).toList();
    return DateTime.utc(year, month + 1, 0);
  }

  double get top => values[peak];
  bool get atTop => peak == values.length - 1;
  bool get hasTop => values.length >= 3 && values.toSet().length > 1;
  double below(int i) => (1 - values[i] / top) * 100;

  /// A frase de assinatura.md 1.2.
  String reading({required bool masked}) {
    if (!hasTop) return 'Ainda sem histórico para medir o topo.';
    if (atTop) return 'No topo desde ${_monthYear(dates[peak])}.';
    final gap = CntFormat.percent(below(values.length - 1), decimals: 1);
    final days = dates.last.difference(dates[peak]).inDays;
    return masked
        ? '$gap abaixo do topo, há $days dias.'
        : '$gap abaixo do topo de ${CntFormat.brlWords(top)}, há $days dias.';
  }
}

/// Patrimônio com nível do topo, distância hachurada e ponto de chegada.
class _SummitChart extends StatefulWidget {
  const _SummitChart({required this.summit, required this.height});

  final _Summit summit;
  final double height;

  @override
  State<_SummitChart> createState() => _SummitChartState();
}

class _SummitChartState extends State<_SummitChart> {
  final _cursor = ValueNotifier<int?>(null);

  @override
  void didUpdateWidget(_SummitChart old) {
    super.didUpdateWidget(old);
    if (old.summit != widget.summit) _cursor.value = null;
  }

  @override
  void dispose() {
    _cursor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = _CumeScope.of(context);
    final c = scope.colors;
    final t = scope.text;
    final s = widget.summit;
    final scaler = MediaQuery.textScalerOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ValueListenableBuilder(
          valueListenable: _cursor,
          builder: (_, at, _) {
            final i = at ?? s.values.length - 1;
            final gain = s.values[i] - s.invested[i];
            final side = gain < 0 ? 'abaixo' : 'acima';
            return Text(
              scope.masked
                  ? at == null
                        ? 'Patrimônio $side do investido'
                        : _monthYear(s.dates[i])
                  : at == null
                  ? '${CntFormat.brlWords(gain.abs())} $side do investido'
                  : '${_monthYear(s.dates[i])} · ${CntFormat.brl(s.values[i])}'
                        '${s.hasTop && i > s.peak ? ' · ${CntFormat.percent(s.below(i), decimals: 1)} abaixo do topo' : ''}',
              style: t.label,
            );
          },
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: widget.height * (scaler.scale(1) > 1.5 ? 1.2 : 1),
          child: LayoutBuilder(
            builder: (_, box) {
              final plot = _Plot(s, box.biggest, t.axis, scaler);
              void follow(Offset at) => _cursor.value = plot.indexAt(at.dx);
              void leave() => _cursor.value = null;
              return Semantics(
                container: true,
                image: true,
                label:
                    'Evolução do patrimônio de ${_monthYear(s.dates.first)} a '
                    '${_monthYear(s.dates.last)}. '
                    '${s.reading(masked: scope.masked)}',
                child: MouseRegion(
                  onHover: (e) => follow(e.localPosition),
                  onExit: (_) => leave(),
                  child: GestureDetector(
                    onTapDown: (e) => follow(e.localPosition),
                    onHorizontalDragUpdate: (e) => follow(e.localPosition),
                    onHorizontalDragEnd: (_) => leave(),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        RepaintBoundary(
                          child: CustomPaint(
                            painter: _SummitPainter(
                              plot,
                              c,
                              t,
                              masked: scope.masked,
                            ),
                          ),
                        ),
                        RepaintBoundary(
                          child: CustomPaint(
                            painter: _CursorPainter(plot, c, t, _cursor),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            _LegendMark('Patrimônio', _MarkKind.line),
            _LegendMark('Total investido', _MarkKind.dashed),
            if (s.hasTop && !s.atTop)
              _LegendMark('Distância do topo', _MarkKind.hatch),
          ],
        ),
      ],
    );
  }
}

/// Medidas compartilhadas pelo desenho e pelo cursor.
class _Plot {
  _Plot(this.summit, this.size, this.axis, this.scaler) {
    final all = [...summit.values, ...summit.invested];
    final low = all.reduce(math.min), high = all.reduce(math.max);
    final span = math.max(high - low, 1.0);
    lo = low - span * .08;
    hi = high + span * .08;
    // Largura do rótulo mais longo, medida na escala de texto em uso.
    final sample = _paragraph(_shortMoney(high), axis, scaler);
    area = Rect.fromLTRB(
      0,
      scaler.scale(26) + 6,
      size.width - sample.width * 1.15 - 12,
      size.height - scaler.scale(14) - 8,
    );
    sample.dispose();
  }

  final _Summit summit;
  final Size size;
  final TextStyle axis;
  final TextScaler scaler;
  late final Rect area;
  late final double lo, hi;

  double x(int i) =>
      area.left + i / math.max(summit.values.length - 1, 1) * (area.width - 8);
  double y(double v) => area.bottom - (v - lo) / (hi - lo) * area.height;
  int indexAt(double dx) => (dx / (area.width - 8) * (summit.values.length - 1))
      .round()
      .clamp(0, summit.values.length - 1);

  /// De três a cinco marcas em números redondos.
  List<double> get marks {
    final raw = (hi - lo) / (size.width < 420 ? 3 : 4);
    final unit = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final step = [
      1.0,
      2.0,
      2.5,
      5.0,
      10.0,
    ].map((m) => m * unit).firstWhere((s) => s >= raw * .8);
    return [
      for (var v = (lo / step).ceil() * step; v <= hi; v += step)
        if (area.bottom - y(v) >= 6) v,
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is _Plot &&
      other.summit == summit &&
      other.size == size &&
      other.axis == axis &&
      other.scaler == scaler;

  @override
  int get hashCode => Object.hash(summit, size, axis, scaler);
}

TextPainter _paragraph(String text, TextStyle style, TextScaler scaler) =>
    TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();

Path _dashed(Path source, double on, double off) {
  final out = Path();
  for (final metric in source.computeMetrics()) {
    for (var d = 0.0; d < metric.length; d += on + off) {
      out.addPath(
        metric.extractPath(d, math.min(d + on, metric.length)),
        Offset.zero,
      );
    }
  }
  return out;
}

/// Linhas a 45 graus, passo de 5 px, recortadas pela forma.
void _hatch(Canvas canvas, Path shape, Color color) {
  final box = shape.getBounds();
  final line = Paint()
    ..color = color.withValues(alpha: .5)
    ..strokeWidth = 1.2;
  canvas.save();
  canvas.clipPath(shape);
  for (var x = box.left - box.height; x < box.right; x += 5) {
    canvas.drawLine(
      Offset(x, box.bottom),
      Offset(x + box.height, box.top),
      line,
    );
  }
  canvas.restore();
}

class _SummitPainter extends CustomPainter {
  _SummitPainter(this.plot, this.c, this.t, {required this.masked});

  final _Plot plot;
  final _CumeColors c;
  final CntTextStyles t;
  final bool masked;

  void _text(
    Canvas canvas,
    String text,
    TextStyle style,
    Offset Function(Size) at,
  ) {
    final painter = _paragraph(text, style, plot.scaler);
    painter.paint(canvas, at(painter.size));
    painter.dispose();
  }

  Path _line(List<double> values) {
    final path = Path()..moveTo(plot.x(0), plot.y(values.first));
    for (var i = 1; i < values.length; i++) {
      path.lineTo(plot.x(i), plot.y(values[i]));
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = plot.summit;
    final area = plot.area;
    final last = s.values.length - 1;
    final end = Offset(plot.x(last), plot.y(s.values.last));
    final investedY = plot.y(s.invested.last);
    final gap = plot.scaler.scale(14);

    final grid = Paint()
      ..color = c.borderFaint
      ..strokeWidth = 1;
    for (final mark in plot.marks) {
      final y = plot.y(mark);
      canvas.drawLine(Offset(area.left, y), Offset(area.right, y), grid);
      // O rótulo do fim da série vale mais que o do eixo no mesmo lugar.
      if (masked || (y - end.dy).abs() < gap || (y - investedY).abs() < gap) {
        continue;
      }
      _text(
        canvas,
        _shortMoney(mark),
        t.axis,
        (label) => Offset(size.width - label.width, y - label.height / 2),
      );
    }
    _months(canvas, size);

    final line = _line(s.values);
    canvas.drawPath(
      Path.from(line)
        ..lineTo(end.dx, area.bottom)
        ..lineTo(area.left, area.bottom)
        ..close(),
      Paint()
        ..shader = ui.Gradient.linear(area.topCenter, area.bottomCenter, [
          c.primary.withValues(alpha: c.areaTop),
          c.primary.withValues(alpha: 0),
        ]),
    );

    if (s.hasTop) _top(canvas, size);

    canvas.drawPath(
      _dashed(_line(s.invested), 6, 4),
      Paint()
        ..color = c.textTertiary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = c.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(end, 6.5, Paint()..color = c.card);
    canvas.drawCircle(end, 4.5, Paint()..color = c.primary);

    if (masked) return;
    final strong = t.axis.copyWith(fontWeight: FontWeight.w600);
    _text(
      canvas,
      _shortMoney(s.values.last),
      strong.copyWith(color: c.primary),
      (label) => Offset(size.width - label.width, end.dy - label.height / 2),
    );
    _text(canvas, _shortMoney(s.invested.last), strong, (label) {
      final below = math.max(investedY, end.dy + gap);
      return Offset(size.width - label.width, below - label.height / 2);
    });
  }

  void _top(Canvas canvas, Size size) {
    final s = plot.summit;
    final area = plot.area;
    final peak = Offset(plot.x(s.peak), plot.y(s.top));
    if (!s.atTop) {
      final gap = Path()..moveTo(peak.dx, peak.dy);
      for (var i = s.peak + 1; i < s.values.length; i++) {
        gap.lineTo(plot.x(i), plot.y(s.values[i]));
      }
      gap
        ..lineTo(plot.x(s.values.length - 1), peak.dy)
        ..close();
      _hatch(canvas, gap, c.negative);
    }
    final level = Paint()
      ..color = c.topLevel
      ..strokeWidth = 1;
    for (var x = peak.dx + 10; x < area.right; x += 9) {
      canvas.drawLine(
        Offset(x, peak.dy),
        Offset(math.min(x + 4, area.right), peak.dy),
        level,
      );
    }
    final painter = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(text: s.atTop ? 'NOVO TOPO' : 'TOPO', style: t.overline),
          TextSpan(
            text:
                '  ${masked ? '' : '${CntFormat.brlWords(s.top)} · '}'
                '${_monthYear(s.dates[s.peak])}',
            style: t.caption.copyWith(color: c.textSecondary),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
      textScaler: plot.scaler,
      maxLines: 1,
    )..layout();
    painter.paint(
      canvas,
      Offset(
        math.max(0, area.right - painter.width),
        peak.dy - painter.height - 5,
      ),
    );
    painter.dispose();
  }

  /// Primeiro e último sempre presentes; o ano só quando muda.
  void _months(Canvas canvas, Size size) {
    final dates = plot.summit.dates;
    final last = dates.length - 1;
    final room = plot.scaler.scale(plot.size.width < 420 ? 52 : 64);
    final every = math.max(
      1,
      (room / (plot.x(last) / math.max(last, 1))).ceil(),
    );
    int? year;
    for (var i = 0; i <= last; i++) {
      final isLast = i == last;
      if (!isLast && (i % every != 0 || plot.x(last) - plot.x(i) < room)) {
        continue;
      }
      final date = dates[i];
      final text = date.year == year
          ? CntFormat.month(date).split('/').first
          : _monthYear(date);
      year = date.year;
      _text(canvas, text, t.axis, (label) {
        final x = plot.x(i) - label.width / 2;
        return Offset(
          x.clamp(0.0, math.max(0.0, size.width - label.width)),
          size.height - label.height,
        );
      });
    }
  }

  @override
  bool shouldRepaint(_SummitPainter old) =>
      plot != old.plot || c != old.c || t != old.t || masked != old.masked;
}

class _CursorPainter extends CustomPainter {
  _CursorPainter(this.plot, this.c, this.t, this.cursor)
    : super(repaint: cursor);

  final _Plot plot;
  final _CumeColors c;
  final CntTextStyles t;
  final ValueNotifier<int?> cursor;

  @override
  void paint(Canvas canvas, Size size) {
    final i = cursor.value;
    if (i == null) return;
    final area = plot.area;
    final x = plot.x(i);
    canvas.drawLine(
      Offset(x, area.top),
      Offset(x, area.bottom),
      Paint()..color = c.textPrimary.withValues(alpha: .22),
    );
    for (final (value, color) in [
      (plot.summit.values[i], c.primary),
      (plot.summit.invested[i], c.textTertiary),
    ]) {
      final at = Offset(x, plot.y(value));
      canvas.drawCircle(at, 6.5, Paint()..color = color.withValues(alpha: .28));
      canvas.drawCircle(at, 3.5, Paint()..color = c.textPrimary);
    }
    // A data fica presa ao eixo.
    final label = _paragraph(
      _monthYear(plot.summit.dates[i]),
      t.axis.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
      plot.scaler,
    );
    final double left = (x - label.width / 2 - 6).clamp(
      0.0,
      math.max(0.0, size.width - label.width - 12),
    );
    final box = Rect.fromLTWH(
      left,
      size.height - label.height - 4,
      label.width + 12,
      label.height + 4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(4)),
      Paint()..color = c.elevated,
    );
    label.paint(canvas, box.topLeft + const Offset(6, 2));
    label.dispose();
  }

  @override
  bool shouldRepaint(_CursorPainter old) =>
      plot != old.plot || c != old.c || t != old.t || cursor != old.cursor;
}

enum _MarkKind { line, dashed, hatch }

class _LegendMark extends StatelessWidget {
  const _LegendMark(this.label, this.kind);

  final String label;
  final _MarkKind kind;

  @override
  Widget build(BuildContext context) {
    final scope = _CumeScope.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(14, 10),
          painter: _MarkPainter(kind, scope.colors),
        ),
        const SizedBox(width: 6),
        Flexible(child: Text(label, style: scope.text.caption)),
      ],
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.kind, this.c);

  final _MarkKind kind;
  final _CumeColors c;

  @override
  void paint(Canvas canvas, Size size) {
    if (kind == _MarkKind.hatch) {
      _hatch(canvas, Path()..addRect(Offset.zero & size), c.negative);
      return;
    }
    final line = Path()
      ..moveTo(0, size.height / 2)
      ..lineTo(size.width, size.height / 2);
    final main = kind == _MarkKind.line;
    canvas.drawPath(
      main ? line : _dashed(line, 6, 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = main ? 2 : 1.5
        ..color = main ? c.primary : c.textTertiary,
    );
  }

  @override
  bool shouldRepaint(_MarkPainter old) => kind != old.kind || c != old.c;
}
