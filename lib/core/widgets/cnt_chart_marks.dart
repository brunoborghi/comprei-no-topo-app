import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Previsto e estimado: linhas a 45° sobre a cor da série a 16%. A espessura e
/// o passo não mudam com o tamanho da forma.
void paintHatch(
  Canvas canvas,
  RRect shape,
  Color color, {
  double step = CntChartTheme.hatchStep,
}) {
  if (shape.isEmpty) return;
  final line = Paint()
    ..color = CntChartTheme.fade(color, CntOpacity.hatch)
    ..strokeWidth = CntChartTheme.hatchStroke;
  canvas
    ..drawRRect(
      shape,
      Paint()..color = CntChartTheme.fade(color, CntChartTheme.hatchFill),
    )
    ..save()
    ..clipRRect(shape);
  _diagonals(canvas, shape.outerRect, line, step);
  canvas.restore();
}

/// Só as linhas, dentro de uma forma livre, como o vão até o topo.
void paintHatchLines(Canvas canvas, Path shape, Color color) {
  canvas
    ..save()
    ..clipPath(shape);
  _diagonals(
    canvas,
    shape.getBounds(),
    Paint()
      ..color = color
      ..strokeWidth = CntChartTheme.hatchStroke,
    CntChartTheme.hatchStep,
  );
  canvas.restore();
}

/// Linhas a 45° em todo o retângulo. Começam na origem, e não na forma, para as
/// de barras vizinhas ficarem alinhadas.
void _diagonals(
  Canvas canvas,
  Rect area,
  Paint line,
  double step, {
  bool down = false,
}) {
  final height = area.height;
  final from = ((area.left - height) / step).floor() * step;
  for (var x = from; x < area.right; x += step) {
    canvas.drawLine(
      Offset(x, down ? area.top : area.bottom),
      Offset(x + height, down ? area.bottom : area.top),
      line,
    );
  }
}

/// Segundo sinal de uma parte já pintada com a cor cheia. [ink] é a tinta que
/// contrasta com ela, por `CntChartTheme.inkOn`.
void paintAreaPattern(
  Canvas canvas,
  RRect shape,
  CntAreaPattern pattern,
  Color ink,
) {
  if (pattern == CntAreaPattern.solid || shape.isEmpty) return;
  const step = CntChartTheme.hatchStep;
  final area = shape.outerRect;
  final mark = Paint()
    ..color = CntChartTheme.fade(ink, CntOpacity.hatch)
    ..strokeWidth = CntChartTheme.hatchStroke;
  double first(double edge) => (edge / step).ceil() * step;
  void rows() {
    for (var y = first(area.top); y < area.bottom; y += step) {
      canvas.drawLine(Offset(area.left, y), Offset(area.right, y), mark);
    }
  }

  void columns() {
    for (var x = first(area.left); x < area.right; x += step) {
      canvas.drawLine(Offset(x, area.top), Offset(x, area.bottom), mark);
    }
  }

  canvas
    ..save()
    ..clipRRect(shape);
  switch (pattern) {
    case CntAreaPattern.solid:
      break;
    case CntAreaPattern.diagonal:
      _diagonals(canvas, area, mark, step);
    case CntAreaPattern.antiDiagonal:
      _diagonals(canvas, area, mark, step, down: true);
    case CntAreaPattern.horizontal:
      rows();
    case CntAreaPattern.vertical:
      columns();
    case CntAreaPattern.crossed:
      rows();
      columns();
    case CntAreaPattern.diamond:
      _diagonals(canvas, area, mark, step);
      _diagonals(canvas, area, mark, step, down: true);
    case CntAreaPattern.dots:
      for (var y = first(area.top); y < area.bottom; y += step) {
        for (var x = first(area.left); x < area.right; x += step) {
          canvas.drawCircle(Offset(x, y), CntChartTheme.hatchStroke, mark);
        }
      }
    case CntAreaPattern.checker:
      const cell = step - 1;
      for (
        var row = (area.top / cell).floor();
        row * cell < area.bottom;
        row++
      ) {
        for (
          var column = (area.left / cell).floor();
          column * cell < area.right;
          column++
        ) {
          if ((row + column).isEven) {
            canvas.drawRect(
              Offset(column * cell, row * cell) & const Size.square(cell),
              mark,
            );
          }
        }
      }
  }
  canvas.restore();
}

/// Trechos cheios de um tracejado de [length] px: pares de início e fim.
Iterable<(double, double)> dashSpans(double length, List<int>? dash) sync* {
  if (dash == null || dash.isEmpty) {
    yield (0, length);
    return;
  }
  var x = 0.0;
  for (var i = 0; x < length; i++) {
    final part = math.max(1, dash[i % dash.length]).toDouble();
    if (i.isEven) yield (x, math.min(x + part, length));
    x += part;
  }
}

/// Afasta posições a menos de [gap] umas das outras, mudando o mínimo e sem
/// sair de [min] a [max]. Devolve na mesma ordem de [wanted].
List<double> spreadLabels(
  List<double> wanted, {
  required double gap,
  required double min,
  required double max,
}) {
  final order = [for (var i = 0; i < wanted.length; i++) i]
    ..sort((a, b) => wanted[a].compareTo(wanted[b]));
  final placed = [
    for (final i in order) wanted[i].clamp(min, math.max(min, max)),
  ];
  for (var i = 1; i < placed.length; i++) {
    placed[i] = math.max(placed[i], placed[i - 1] + gap);
  }
  if (placed.isNotEmpty && placed.last > max) {
    placed[placed.length - 1] = max;
    for (var i = placed.length - 2; i >= 0; i--) {
      placed[i] = math.min(placed[i], placed[i + 1] - gap);
    }
  }
  final out = List.filled(wanted.length, 0.0);
  for (final (at, i) in order.indexed) {
    out[i] = placed[at].toDouble();
  }
  return out;
}

/// Ponto do cursor sobre uma série, com o halo na cor dela.
void paintCursorDot(Canvas canvas, Offset at, Color color, Color surface) {
  canvas
    ..drawCircle(at, CntChartTheme.cursorHalo, Paint()..color = surface)
    ..drawCircle(
      at,
      CntChartTheme.cursorHalo,
      Paint()..color = CntChartTheme.fade(color, CntChartTheme.haloFill),
    )
    ..drawCircle(at, CntChartTheme.cursorDot, Paint()..color = color);
}
