import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_story.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_layout.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

/// A cena atrás dos painéis, na janela inteira. Provisória: a linha e um ponto
/// no lugar do caminhante. A onda 2A de `entrada-travessia` troca o pintor por
/// `CntTrekScene`.
class LandingScene extends StatelessWidget {
  const LandingScene({
    super.key,
    required this.progress,
    required this.pointer,
  });

  /// De 0, na Partida, a 6, na Chegada.
  final ValueListenable<double> progress;

  /// O mouse na largura da janela, de -1 a 1, para a paralaxe da onda 2A. Zero
  /// no toque e com movimento reduzido. A cena provisória não o usa.
  final ValueListenable<double> pointer;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt.graphite;
    return Semantics(
      image: true,
      label: CntPinChart.description,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _DraftPainter(
            progress: progress,
            phone: LandingLayout.of(context).phone,
            line: c.primary,
            ahead: fadedInk(c.chromeText, CntPinMarks.level),
          ),
        ),
      ),
    );
  }
}

class _DraftPainter extends CustomPainter {
  _DraftPainter({
    required this.progress,
    required this.phone,
    required this.line,
    required this.ahead,
  }) : super(repaint: progress);

  final ValueListenable<double> progress;
  final bool phone;
  final Color line, ahead;

  @override
  void paint(Canvas canvas, Size size) {
    final view = CntTrekView(
      width: size.width,
      height: size.height,
      phone: phone,
    );
    final x = CntTrek.position(progress.value);
    final camera = view.camera(x);
    Offset at(double x) =>
        Offset(view.worldX(x) - camera, view.y(CntPinStory.valueAt(x)));
    void trace(double from, double to, Color color) {
      final start = at(from), end = at(to);
      final path = Path()..moveTo(start.dx, start.dy);
      for (final point in CntPinStory.points) {
        if (point.dx <= from || point.dx >= to) continue;
        final p = at(point.dx);
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path..lineTo(end.dx, end.dy),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = CntPinMarks.line
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
    }

    trace(x, 1, ahead);
    trace(0, x, line);
    paintEndDot(canvas, at(x), line);
  }

  @override
  bool shouldRepaint(_DraftPainter old) =>
      old.progress != progress ||
      old.phone != phone ||
      old.line != line ||
      old.ahead != ahead;
}
