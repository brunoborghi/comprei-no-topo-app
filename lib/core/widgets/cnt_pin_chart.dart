import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_story.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

/// The story behind the name, told once: the price climbs, the purchase is
/// pinned at the very top, it falls, and with time it passes the old top.
///
/// It is an illustration for the graphite brand panel. It carries no axis, ticker
/// or figure, and never stands for anyone's real position.
class CntPinChart extends StatefulWidget {
  const CntPinChart({
    super.key,
    this.reveal,
    this.revealDuration,
    this.pinLabel = 'Você comprou aqui',
    this.interactive = true,
    this.endInset = 28,
  });

  /// Timeline owned by the caller. Without it the chart draws itself.
  final Animation<double>? reveal;

  /// Sem valor, `CntMotion.story`.
  final Duration? revealDuration;
  final String pinLabel;

  /// Follow the pointer along the line and name the moment under it.
  final bool interactive;

  /// Room kept after the last point, so its mark is not cut by the edge.
  final double endInset;

  static const description =
      'Ilustração: o preço sobe, a compra é marcada no topo, o preço cai e '
      'depois supera o topo anterior.';

  /// Where the line ends inside a chart of [size].
  static Offset endPoint(Size size, {double endInset = 28}) =>
      CntPinStory.place(CntPinStory.points.last, size, endInset);

  @override
  State<CntPinChart> createState() => _CntPinChartState();
}

class _CntPinChartState extends State<CntPinChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _own = AnimationController(
    vsync: this,
    duration: widget.revealDuration ?? CntMotion.regular.story,
  );
  final ValueNotifier<double?> _scrub = ValueNotifier<double?>(null);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.reveal != null) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _own.value = 1;
    } else if (_own.status == AnimationStatus.dismissed) {
      _own.forward();
    }
  }

  @override
  void dispose() {
    _own.dispose();
    _scrub.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt.graphite;
    // O desenho tem a mesma medida em toda largura, e o texto também.
    final label = CntTheme.textStylesFor(
      context.cnt,
      isMobile: false,
    ).caption.copyWith(color: c.chromeText, height: 1);
    final chart = RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _PinChartPainter(
          reveal: widget.reveal ?? _own,
          scrub: _scrub,
          endInset: widget.endInset,
          pinLabel: widget.pinLabel,
          labelStyle: label,
          textScaler: MediaQuery.textScalerOf(context),
          line: c.highContrast ? c.chromeText : CntColors.dark.primary,
          // The brand panel is graphite in both themes, so the dark-theme loss
          // tone is the one that reads on it.
          pin: CntColors.dark.pin,
          guide: c.chromeText,
          tagFill: c.chromeElevated,
          tagBorder: c.highContrast ? c.chromeText : c.chromeBorder,
        ),
      ),
    );
    return Semantics(
      image: true,
      label: CntPinChart.description,
      child: !widget.interactive
          ? IgnorePointer(child: chart)
          : MouseRegion(
              onHover: (event) => _scrub.value = event.localPosition.dx,
              onExit: (_) => _scrub.value = null,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (event) => _scrub.value = event.localPosition.dx,
                onPointerMove: (event) => _scrub.value = event.localPosition.dx,
                child: chart,
              ),
            ),
    );
  }
}

class _PinChartPainter extends CustomPainter {
  _PinChartPainter({
    required this.reveal,
    required this.scrub,
    required this.endInset,
    required this.pinLabel,
    required this.labelStyle,
    required this.textScaler,
    required this.line,
    required this.pin,
    required this.guide,
    required this.tagFill,
    required this.tagBorder,
  }) : super(repaint: Listenable.merge([reveal, scrub]));

  final Animation<double> reveal;
  final ValueListenable<double?> scrub;
  final double endInset;
  final String pinLabel;
  final TextStyle labelStyle;
  final TextScaler textScaler;
  final Color line, pin, guide, tagFill, tagBorder;

  static double _span(double v, double from, double to) =>
      ((v - from) / (to - from)).clamp(0.0, 1.0);

  void _tag(
    Canvas canvas,
    Size size,
    String text,
    Offset anchor, {
    double opacity = 1,
    bool centered = false,
  }) {
    if (opacity <= 0) return;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: labelStyle.copyWith(color: fadedInk(labelStyle.color!, opacity)),
      ),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    final box = Size(painter.width + 18, painter.height + 12);
    var left = centered ? anchor.dx - box.width / 2 : anchor.dx + 12;
    // Flip to the other side of the mark instead of leaving the chart.
    if (!centered && left + box.width > size.width - 4) {
      left = anchor.dx - 12 - box.width;
    }
    left = left.clamp(4.0, math.max(4.0, size.width - box.width - 4));
    final top = math.max(0.0, anchor.dy - box.height - 12);
    final rect = RRect.fromRectAndRadius(
      Offset(left, top) & box,
      CntRadius.tags.topLeft,
    );
    canvas.drawRRect(rect, Paint()..color = fadedInk(tagFill, opacity));
    canvas.drawRRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = fadedInk(tagBorder, opacity),
    );
    painter.paint(canvas, Offset(left + 9, top + 6));
    painter.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= endInset || size.height <= CntPinStory.padTop + 24) {
      return;
    }
    final v = reveal.value;
    Offset at(Offset point) => CntPinStory.place(point, size, endInset);
    final peak = at(CntPinStory.peak);
    final drawn = CntPinStory.drawn(v);

    // Time, without dates: a few quiet vertical rules.
    final rule = Paint()
      ..color = fadedInk(guide, CntPinMarks.rule * _span(v, 0, .2))
      ..strokeWidth = CntStroke.hairline;
    for (var i = 1; i <= 5; i++) {
      final x = (size.width - endInset) * i / 6;
      canvas.drawLine(
        Offset(x, CntPinStory.padTop - 8),
        Offset(x, size.height),
        rule,
      );
    }

    final points = CntPinStory.points;
    final last = (drawn * (points.length - 1)).clamp(0.0, points.length - 1.0);
    final whole = last.floor();
    final path = Path()..moveTo(at(points.first).dx, at(points.first).dy);
    for (var i = 1; i <= whole; i++) {
      final p = at(points[i]);
      path.lineTo(p.dx, p.dy);
    }
    var head = at(points[whole]);
    if (whole < points.length - 1) {
      head = at(Offset.lerp(points[whole], points[whole + 1], last - whole)!);
      path.lineTo(head.dx, head.dy);
    }

    if (drawn > 0) {
      canvas.drawPath(
        Path.from(path)
          ..lineTo(head.dx, size.height)
          ..lineTo(0, size.height)
          ..close(),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, CntPinStory.padTop),
            Offset(0, size.height),
            [fadedInk(line, CntOpacity.areaTop), fadedInk(line, 0)],
          ),
      );
    }

    // The level of the old top, so the eye sees the line pass it later.
    final marked = _span(v, CntPinStory.climbEnd, CntPinStory.climbEnd + .08);
    if (marked > 0) {
      paintTopLevel(
        canvas,
        peak.translate(10, 0),
        ui.lerpDouble(peak.dx, size.width, marked)!,
        fadedInk(guide, CntPinMarks.level * marked),
      );
    }

    if (drawn > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = CntPinMarks.line
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = line,
      );
    }

    // The pin drops onto the top while the line holds its breath.
    if (marked > 0) {
      final dot = paintPin(canvas, peak, pin, opacity: marked, landing: marked);
      _tag(
        canvas,
        size,
        pinLabel,
        dot,
        opacity: _span(v, CntPinStory.climbEnd + .04, CntPinStory.fallStart),
      );
    }

    if (v >= CntPinStory.lineEnd) {
      final end = at(points.last);
      paintRipple(canvas, end, line, _span(v, CntPinStory.lineEnd, 1));
      paintEndDot(canvas, end, line);
    }

    final pointer = scrub.value;
    if (pointer == null || v < 1) return;
    final x = (pointer / (size.width - endInset)).clamp(0.0, 1.0);
    final mark = at(Offset(x, CntPinStory.valueAt(x)));
    canvas.drawLine(
      Offset(mark.dx, CntPinStory.padTop - 8),
      Offset(mark.dx, size.height),
      Paint()
        ..color = fadedInk(guide, .22)
        ..strokeWidth = CntStroke.hairline,
    );
    canvas.drawCircle(mark, 6.5, Paint()..color = fadedInk(line, .28));
    canvas.drawCircle(mark, 3.5, Paint()..color = guide);
    _tag(canvas, size, CntPinStory.moment(x), mark, centered: true);
  }

  @override
  bool shouldRepaint(_PinChartPainter old) =>
      reveal != old.reveal ||
      scrub != old.scrub ||
      endInset != old.endInset ||
      pinLabel != old.pinLabel ||
      labelStyle != old.labelStyle ||
      textScaler != old.textScaler ||
      line != old.line ||
      pin != old.pin ||
      guide != old.guide ||
      tagFill != old.tagFill ||
      tagBorder != old.tagBorder;
}
