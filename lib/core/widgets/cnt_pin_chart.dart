import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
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
    this.revealDuration = const Duration(milliseconds: 2600),
    this.pinLabel = 'Você comprou aqui',
    this.interactive = true,
    this.endInset = 28,
  });

  /// Timeline owned by the caller. Without it the chart draws itself.
  final Animation<double>? reveal;
  final Duration revealDuration;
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
      _Story.place(_Story.points.last, size, endInset);

  @override
  State<CntPinChart> createState() => _CntPinChartState();
}

class _CntPinChartState extends State<CntPinChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _own = AnimationController(
    vsync: this,
    duration: widget.revealDuration,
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
    final t = context.cntText;
    final label = t.micro.copyWith(
      color: c.chromeText,
      fontSize: 12,
      height: 1,
    );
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

/// The fixed series and the beats of its telling.
abstract final class _Story {
  static const peakX = .34, troughX = .56;
  static const _low = .13, _high = .97;
  static const padTop = 44.0, padBottom = 10.0;

  // Beats of the reveal: climb, hold at the top, fall, recover, settle.
  static const climbEnd = .28, fallStart = .40, fallEnd = .58, lineEnd = .90;

  static final List<Offset> points = [
    for (var i = 0; i <= 140; i++) Offset(i / 140, _value(i / 140)),
  ];
  static final Offset peak = points[(peakX * 140).round()];

  static double _value(double x) {
    final double base;
    if (x <= peakX) {
      // Slow at first, then steeper and steeper.
      final t = x / peakX;
      base = .20 + .54 * t * t * (.55 + .45 * t);
    } else if (x <= troughX) {
      final t = (x - peakX) / (troughX - peakX);
      base = .74 - .40 * (1 - (1 - t) * (1 - t));
    } else {
      final t = (x - troughX) / (1 - troughX);
      base = .34 + .58 * t * t * (3 - 2 * t);
    }
    // Market noise, silenced at the top so the pin sits on the true high.
    final calm =
        math.min(1.0, (x - peakX).abs() / .05) * math.min(1.0, (1 - x) / .04);
    return base +
        calm *
            (.022 * math.sin(x * 61 + 1.3) +
                .014 * math.sin(x * 137 + .4) +
                .010 * math.sin(x * 23));
  }

  static Offset place(Offset point, Size size, double endInset) => Offset(
    point.dx * math.max(size.width - endInset, 0),
    padTop +
        (1 - (point.dy - _low) / (_high - _low)) *
            math.max(size.height - padTop - padBottom, 0),
  );

  static double valueAt(double x) {
    final at = x.clamp(0.0, 1.0) * (points.length - 1);
    final i = at.floor().clamp(0, points.length - 2);
    return ui.lerpDouble(points[i].dy, points[i + 1].dy, at - i)!;
  }

  /// How far along the series the line has been drawn at [v] of the reveal.
  static double drawn(double v) {
    if (v <= climbEnd) return peakX * Curves.easeIn.transform(v / climbEnd);
    if (v <= fallStart) return peakX;
    if (v <= fallEnd) {
      return ui.lerpDouble(
        peakX,
        troughX,
        Curves.easeInOut.transform((v - fallStart) / (fallEnd - fallStart)),
      )!;
    }
    if (v >= lineEnd) return 1;
    return ui.lerpDouble(
      troughX,
      1,
      Curves.easeOutCubic.transform((v - fallEnd) / (lineEnd - fallEnd)),
    )!;
  }

  static String moment(double x) => switch (x) {
    < .26 => 'Euforia',
    < .40 => 'Topo',
    < .62 => 'Arrependimento',
    < .86 => 'Paciência',
    _ => 'Novo topo',
  };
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
        style: labelStyle.copyWith(
          color: labelStyle.color!.withValues(alpha: opacity),
        ),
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
      const Radius.circular(CntRadius.compact),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = tagFill.withValues(alpha: tagFill.a * opacity),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = tagBorder.withValues(alpha: tagBorder.a * opacity),
    );
    painter.paint(canvas, Offset(left + 9, top + 6));
    painter.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= endInset || size.height <= _Story.padTop + 24) return;
    final v = reveal.value;
    Offset at(Offset point) => _Story.place(point, size, endInset);
    final peak = at(_Story.peak);
    final drawn = _Story.drawn(v);

    // Time, without dates: a few quiet vertical rules.
    final rule = Paint()
      ..color = guide.withValues(alpha: .05 * _span(v, 0, .2))
      ..strokeWidth = 1;
    for (var i = 1; i <= 5; i++) {
      final x = (size.width - endInset) * i / 6;
      canvas.drawLine(
        Offset(x, _Story.padTop - 8),
        Offset(x, size.height),
        rule,
      );
    }

    final points = _Story.points;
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
            Offset(0, _Story.padTop),
            Offset(0, size.height),
            [line.withValues(alpha: .20), line.withValues(alpha: 0)],
          ),
      );
    }

    // The level of the old top, so the eye sees the line pass it later.
    final marked = _span(v, _Story.climbEnd, _Story.climbEnd + .08);
    if (marked > 0) {
      final level = Paint()
        ..color = guide.withValues(alpha: .24 * marked)
        ..strokeWidth = 1;
      final until = ui.lerpDouble(peak.dx, size.width, marked)!;
      for (var x = peak.dx + 10; x < until; x += 9) {
        canvas.drawLine(
          Offset(x, peak.dy),
          Offset(math.min(x + 4, until), peak.dy),
          level,
        );
      }
    }

    if (drawn > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = line,
      );
    }

    // The pin drops onto the top while the line holds its breath.
    if (marked > 0) {
      final fall = Curves.easeOutBack.transform(marked);
      final dot = peak.translate(0, -22 * (1 - fall));
      canvas.drawCircle(
        dot,
        11,
        Paint()..color = pin.withValues(alpha: .18 * marked),
      );
      canvas.drawCircle(dot, 5, Paint()..color = pin.withValues(alpha: marked));
      _tag(
        canvas,
        size,
        pinLabel,
        dot,
        opacity: _span(v, _Story.climbEnd + .04, _Story.fallStart),
      );
    }

    if (v >= _Story.lineEnd) {
      final end = at(points.last);
      final ripple = _span(v, _Story.lineEnd, 1);
      if (ripple < 1) {
        canvas.drawCircle(
          end,
          5 + 30 * Curves.easeOutCubic.transform(ripple),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = line.withValues(alpha: .6 * (1 - ripple)),
        );
      }
      canvas.drawCircle(end, 4.5, Paint()..color = line);
    }

    final pointer = scrub.value;
    if (pointer == null || v < 1) return;
    final x = (pointer / (size.width - endInset)).clamp(0.0, 1.0);
    final mark = at(Offset(x, _Story.valueAt(x)));
    canvas.drawLine(
      Offset(mark.dx, _Story.padTop - 8),
      Offset(mark.dx, size.height),
      Paint()
        ..color = guide.withValues(alpha: .22)
        ..strokeWidth = 1,
    );
    canvas.drawCircle(mark, 6.5, Paint()..color = line.withValues(alpha: .28));
    canvas.drawCircle(mark, 3.5, Paint()..color = guide);
    _tag(canvas, size, _Story.moment(x), mark, centered: true);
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
