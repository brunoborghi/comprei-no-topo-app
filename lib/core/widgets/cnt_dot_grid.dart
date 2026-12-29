import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// A malha de pontos discreta atrás de um palco ou de um gráfico grande.
class DotGridPainter extends CustomPainter {
  const DotGridPainter(this.color);
  final Color color;

  static const _step = CntSpace.x6;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPoints(
    ui.PointMode.points,
    [
      for (var y = _step / 2; y < size.height; y += _step)
        for (var x = _step / 2; x < size.width; x += _step) Offset(x, y),
    ],
    Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = CntStroke.focus,
  );

  @override
  bool shouldRepaint(DotGridPainter old) => old.color != color;
}
