import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_story.dart';
import 'package:material_ui/material_ui.dart';

/// Trecho da história contado pela arte, do começo ao fim da série.
enum CntPinScene {
  /// A linha começa a subir. Vazio de primeiro uso.
  inicio(0, .30),

  /// Alfinete no topo, queda e fim tracejado. Falha.
  queda(.18, .56),

  /// O vale, com o topo acima. Nada encontrado, sem conexão ou em espera.
  paciencia(.40, .80),

  /// A linha passa do topo. Sucesso e conclusão.
  novoTopo(.50, 1);

  const CntPinScene(this.from, this.to);
  final double from, to;
}

enum CntPinArtSize {
  inline(96, 48),
  section(160, 80),
  page(240, 120);

  const CntPinArtSize(this.width, this.height);
  final double width, height;
}

/// Um recorte da ilustração de `CntPinChart`, para vazio, falha e destaque. Não
/// tem eixo, código nem número, e nunca fica atrás de dado. Um por região.
class CntPinArt extends StatelessWidget {
  const CntPinArt(
    this.scene, {
    super.key,
    this.size = CntPinArtSize.section,
    this.ripple,
  });

  final CntPinScene scene;
  final CntPinArtSize size;

  /// A onda do ponto de chegada, só em `CntMoment`. Sem ela a arte é estática.
  final Animation<double>? ripple;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size(size.width, size.height),
          painter: _PinArtPainter(
            scene: scene,
            line: c.highContrast ? c.textPrimary : c.primary,
            pin: c.pin,
            guide: c.textPrimary,
            level: c.topLevel,
            ripple: ripple,
          ),
        ),
      ),
    );
  }
}

class _PinArtPainter extends CustomPainter {
  _PinArtPainter({
    required this.scene,
    required this.line,
    required this.pin,
    required this.guide,
    required this.level,
    required this.ripple,
  }) : super(repaint: ripple);

  final CntPinScene scene;
  final Color line, pin, guide, level;
  final Animation<double>? ripple;

  static const _steps = 80;

  @override
  void paint(Canvas canvas, Size size) {
    final CntPinScene(:from, :to) = scene;
    // Folga para o halo no alto e para o ponto de chegada à direita.
    final top = size.height / 4, width = size.width * 7 / 8;
    Offset at(double x) {
      final value =
          (CntPinStory.valueAt(x) - CntPinStory.low) /
          (CntPinStory.high - CntPinStory.low);
      return Offset(
        (x - from) / (to - from) * width,
        top + (1 - value) * (size.height * .94 - top),
      );
    }

    final rule = Paint()
      ..color = fadedInk(guide, CntPinMarks.rule)
      ..strokeWidth = CntStroke.hairline;
    for (var i = 1; i <= 3; i++) {
      final x = width * i / 4;
      canvas.drawLine(Offset(x, top * .75), Offset(x, size.height), rule);
    }

    final broken = scene == CntPinScene.queda;
    final path = Path()..moveTo(at(from).dx, at(from).dy);
    for (var i = 1; i <= _steps; i++) {
      final p = at(ui.lerpDouble(from, to, i / _steps)!);
      path.lineTo(p.dx, p.dy);
    }
    final trace = path.computeMetrics().single;
    // Na queda, os últimos 22% do traço ficam em aberto.
    final solid = trace.length * (broken ? .78 : 1);
    final drawn = trace.extractPath(0, solid);
    final head = trace.getTangentForOffset(solid)!.position;
    canvas.drawPath(
      Path.from(drawn)
        ..lineTo(head.dx, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, top), Offset(0, size.height), [
          fadedInk(line, CntOpacity.areaTop),
          fadedInk(line, 0),
        ]),
    );

    final peak = at(CntPinStory.peakX);
    if (to > CntPinStory.peakX) {
      paintTopLevel(
        canvas,
        Offset(peak.dx < 0 ? 0 : peak.dx + CntSize.pin, peak.dy),
        size.width,
        level,
      );
    }
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = CntPinMarks.line
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = line;
    canvas.drawPath(drawn, stroke);
    if (broken) {
      stroke.color = fadedInk(line, CntOpacity.hatch);
      for (var d = solid + 6; d < trace.length; d += 9) {
        canvas.drawPath(trace.extractPath(d, d + 3), stroke);
      }
      paintPin(canvas, peak, pin);
      return;
    }
    if (ripple case final wave? when wave.value > 0 && wave.value < 1) {
      paintRipple(canvas, at(to), line, wave.value);
    }
    paintEndDot(canvas, at(to), line);
  }

  @override
  bool shouldRepaint(_PinArtPainter old) =>
      scene != old.scene ||
      line != old.line ||
      pin != old.pin ||
      guide != old.guide ||
      level != old.level ||
      ripple != old.ripple;
}
