import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// The fixed series and the beats of its telling.
abstract final class CntPinStory {
  static const peakX = .34, troughX = .56;

  /// As sete paradas da entrada, na série: Partida, Euforia, Topo,
  /// Arrependimento, Paciência, Novo topo e Chegada.
  static const stops = [.03, .17, peakX, troughX, .73, .93, .985];

  /// Faixa de valores que ocupa a altura do desenho.
  static const low = .13, high = .97;
  static const padTop = 44.0, padBottom = 10.0;

  // Beats of the reveal: climb, hold at the top, fall, recover, settle.
  static const climbEnd = .28, fallStart = .40, fallEnd = .58, lineEnd = .90;

  static final List<Offset> points = [
    for (var i = 0; i <= 140; i++) Offset(i / 140, _value(i / 140)),
  ];
  static final int peakIndex = (peakX * 140).round();
  static final Offset peak = points[peakIndex];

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

  /// Os cinco momentos da história: onde cada um começa na série, o nome e a
  /// frase do cursor. O topo não tem frase: o alfinete já fala por ele.
  static const moments = <({double from, String name, String? line})>[
    (from: 0, name: 'Euforia', line: 'Todo mundo está comprando'),
    (from: .26, name: 'Topo', line: null),
    (from: .40, name: 'Arrependimento', line: 'Dá vontade de vender tudo'),
    (from: .62, name: 'Paciência', line: 'Quem ficou seguiu aportando'),
    (from: .86, name: 'Novo topo', line: 'O topo antigo ficou para trás'),
  ];

  /// O momento em [x] da série.
  static int momentAt(double x) {
    for (var i = moments.length - 1; i > 0; i--) {
      if (x >= moments[i].from) return i;
    }
    return 0;
  }

  /// Onde o momento [index] termina na série.
  static double momentEnd(int index) =>
      index + 1 < moments.length ? moments[index + 1].from : 1;

  static String moment(double x) => moments[momentAt(x)].name;

  /// Em que ponto da revelação a linha chega a [x] da série.
  static double reached(double x) {
    var from = 0.0, to = 1.0;
    for (var i = 0; i < 24; i++) {
      final mid = (from + to) / 2;
      if (drawn(mid) < x) {
        from = mid;
      } else {
        to = mid;
      }
    }
    return to;
  }

  /// Onde a linha volta a passar pelo topo antigo: o fim do vale.
  static final double recross = () {
    final from = (troughX * (points.length - 1)).round();
    for (var i = from; i < points.length; i++) {
      if (points[i].dy < peak.dy) continue;
      final before = points[i - 1];
      final t = (peak.dy - before.dy) / (points[i].dy - before.dy);
      return ui.lerpDouble(before.dx, points[i].dx, t)!;
    }
    return 1.0;
  }();
}
