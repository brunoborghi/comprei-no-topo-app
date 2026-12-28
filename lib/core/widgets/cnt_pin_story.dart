import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// The fixed series and the beats of its telling.
abstract final class CntPinStory {
  static const peakX = .34, troughX = .56;

  /// Faixa de valores que ocupa a altura do desenho.
  static const low = .13, high = .97;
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
        (1 - (point.dy - low) / (high - low)) *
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
