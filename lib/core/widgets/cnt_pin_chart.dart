import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_story.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

/// The story behind the name, told once: the price climbs, the purchase is
/// pinned at the very top, it falls, and with time it passes the old top.
/// It is drawn with the marks of the app's own charts: the dashed level of the
/// old top, labelled, and the hatched valley under it.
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
    this.endInset = defaultEndInset,
    this.moments = false,
    this.scrub,
  });

  static const defaultEndInset = 28.0;

  /// Timeline owned by the caller. Without it the chart draws itself.
  final Animation<double>? reveal;

  /// Sem valor, `CntMotion.story`.
  final Duration? revealDuration;
  final String pinLabel;

  /// Follow the pointer along the line and name the moment under it.
  final bool interactive;

  /// Room kept after the last point, so its mark is not cut by the edge.
  final double endInset;

  /// Rule the time by the five moments of the story, light the one under the
  /// cursor and say its line. The caller names them under the chart.
  final bool moments;

  /// Where the cursor is, from 0 to 1 of the series. Give one to follow the
  /// cursor from outside, or to move it.
  final ValueNotifier<double?>? scrub;

  static const description =
      'Ilustração: o preço sobe, a compra é marcada no topo, o preço cai e '
      'depois supera o topo anterior.';

  /// Where the line ends inside a chart of [size].
  static Offset endPoint(Size size, {double endInset = defaultEndInset}) =>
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
  final ValueNotifier<double?> _ownScrub = ValueNotifier<double?>(null);

  ValueNotifier<double?> get _scrub => widget.scrub ?? _ownScrub;

  void _point(Offset local) {
    final width = (context.size?.width ?? 0) - widget.endInset;
    if (width > 0) _scrub.value = (local.dx / width).clamp(0.0, 1.0);
  }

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
    _ownScrub.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt.graphite;
    // O desenho tem a mesma medida em toda largura, e o texto também.
    final styles = CntTheme.textStylesFor(context.cnt, isMobile: false);
    final label = styles.caption.copyWith(color: c.chromeText, height: 1);
    final chart = RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _PinChartPainter(
          reveal: widget.reveal ?? _own,
          scrub: _scrub,
          endInset: widget.endInset,
          pinLabel: widget.pinLabel,
          moments: widget.moments,
          labelStyle: label,
          levelStyle: styles.overline.copyWith(color: c.chromeMuted, height: 1),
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
              onHover: (event) => _point(event.localPosition),
              onExit: (_) => _scrub.value = null,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (event) => _point(event.localPosition),
                onPointerMove: (event) => _point(event.localPosition),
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
    required this.moments,
    required this.labelStyle,
    required this.levelStyle,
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
  final bool moments;
  final TextStyle labelStyle, levelStyle;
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

    final story = size.width - endInset;
    final pointer = v < 1 ? null : scrub.value;
    final ruled = Offset(0, CntPinStory.padTop - 8);

    // Time, without dates: a few quiet vertical rules. With the moments they
    // stand where one ends and the next begins.
    final rule = Paint()
      ..color = fadedInk(guide, CntPinMarks.rule * _span(v, 0, .2))
      ..strokeWidth = CntStroke.hairline;
    if (moments && pointer != null) {
      final now = CntPinStory.momentAt(pointer);
      final last = now == CntPinStory.moments.length - 1;
      canvas.drawRect(
        Rect.fromLTRB(
          CntPinStory.moments[now].from * story,
          ruled.dy,
          last ? size.width : CntPinStory.momentEnd(now) * story,
          size.height,
        ),
        Paint()..color = fadedInk(guide, CntPinMarks.rule),
      );
    }
    for (var i = 1; i <= (moments ? CntPinStory.moments.length - 1 : 5); i++) {
      final x = story * (moments ? CntPinStory.moments[i].from : i / 6);
      canvas.drawLine(Offset(x, ruled.dy), Offset(x, size.height), rule);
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
      // Past the last point there is no line: the area fades out before it
      // instead of ending in a wall.
      final end = at(points.last).dx, fade = endInset * 3;
      final soft = head.dx > end - fade;
      if (soft) canvas.saveLayer(Offset.zero & size, Paint());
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
      if (soft) {
        canvas
          ..drawRect(
            Rect.fromLTRB(end - fade, 0, size.width, size.height),
            Paint()
              ..blendMode = BlendMode.dstIn
              ..shader = ui.Gradient.linear(
                Offset(end - fade, 0),
                Offset(end, 0),
                [guide, fadedInk(guide, 0)],
              ),
          )
          ..restore();
      }
    }

    // The valley under the old top, hatched as far as the line has gone.
    if (drawn > CntPinStory.peakX) {
      final until = math.min(drawn, CntPinStory.recross);
      final valley = Path()..moveTo(peak.dx, peak.dy);
      for (var i = CntPinStory.peakIndex + 1; points[i].dx < until; i++) {
        final p = at(points[i]);
        valley.lineTo(p.dx, p.dy);
      }
      final end = at(Offset(until, CntPinStory.valueAt(until)));
      paintHatchLines(
        canvas,
        valley
          ..lineTo(end.dx, end.dy)
          ..lineTo(end.dx, peak.dy)
          ..close(),
        fadedInk(pin, CntOpacity.hatch),
      );
    }

    // The level of the old top, so the eye sees the line pass it later.
    final marked = _span(v, CntPinStory.climbEnd, CntPinStory.climbEnd + .08);
    if (marked > 0) {
      final name = TextPainter(
        text: TextSpan(
          text: 'TOPO',
          style: levelStyle.copyWith(
            color: fadedInk(
              levelStyle.color!,
              _span(v, CntPinStory.climbEnd + .08, CntPinStory.fallStart),
            ),
          ),
        ),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      // Under the level and past the valley, where nothing else is drawn.
      if (story - name.width > at(Offset(CntPinStory.recross, 0)).dx) {
        name.paint(canvas, Offset(story - name.width, peak.dy + 7));
      }
      name.dispose();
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

    if (pointer == null) return;
    final x = pointer.clamp(0.0, 1.0);
    final mark = at(Offset(x, CntPinStory.valueAt(x)));
    canvas.drawLine(
      Offset(mark.dx, ruled.dy),
      Offset(mark.dx, size.height),
      Paint()
        ..color = fadedInk(guide, .22)
        ..strokeWidth = CntStroke.hairline,
    );
    canvas.drawCircle(mark, 6.5, Paint()..color = fadedInk(line, .28));
    canvas.drawCircle(mark, 3.5, Paint()..color = guide);
    final said = moments
        ? CntPinStory.moments[CntPinStory.momentAt(x)].line
        : CntPinStory.moment(x);
    if (said != null) _tag(canvas, size, said, mark, centered: true);
  }

  @override
  bool shouldRepaint(_PinChartPainter old) =>
      reveal != old.reveal ||
      scrub != old.scrub ||
      endInset != old.endInset ||
      pinLabel != old.pinLabel ||
      moments != old.moments ||
      labelStyle != old.labelStyle ||
      levelStyle != old.levelStyle ||
      textScaler != old.textScaler ||
      line != old.line ||
      pin != old.pin ||
      guide != old.guide ||
      tagFill != old.tagFill ||
      tagBorder != old.tagBorder;
}
