import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Medidas da gramática do alfinete que só valem para a marca.
abstract final class CntPinMarks {
  /// Traço da linha na ilustração.
  static const line = 2.4;

  /// De onde o alfinete cai.
  static const drop = 22.0;

  /// A onda do ponto de chegada, em raio.
  static const rippleStart = 5.0, rippleEnd = 35.0;

  /// Contorno do ponto de chegada, na cor da superfície.
  static const outline = 2.0;

  /// Nível do topo e réguas da ilustração, sobre a tinta do texto.
  static const level = .24, rule = .05;

  /// Do maior valor até o começo do nível tracejado.
  static const levelInset = 10.0;
}

/// Alfinete de compra em [at]. [landing] vai de 0, no alto, a 1, pousado.
/// Devolve onde o ponto foi desenhado.
Offset paintPin(
  Canvas canvas,
  Offset at,
  Color color, {
  double opacity = 1,
  double landing = 1,
}) {
  final dot = at.translate(
    0,
    -CntPinMarks.drop * (1 - Curves.easeOutBack.transform(landing)),
  );
  canvas
    ..drawCircle(
      dot,
      CntSize.pinHalo / 2,
      Paint()..color = fadedInk(color, CntOpacity.glow * opacity),
    )
    ..drawCircle(
      dot,
      CntSize.pin / 2,
      Paint()..color = fadedInk(color, opacity),
    );
  return dot;
}

/// Ponto de chegada. O contorno na cor da [surface] separa o ponto da linha
/// num gráfico. A ilustração não tem contorno.
void paintEndDot(Canvas canvas, Offset at, Color color, {Color? surface}) {
  if (surface != null) {
    canvas.drawCircle(
      at,
      CntSize.endDot / 2 + CntPinMarks.outline,
      Paint()..color = surface,
    );
  }
  canvas.drawCircle(at, CntSize.endDot / 2, Paint()..color = color);
}

/// A onda única do ponto de chegada, em [t] de 0 a 1. [reach] encurta a onda
/// onde há texto ao lado.
void paintRipple(
  Canvas canvas,
  Offset at,
  Color color,
  double t, {
  double reach = CntPinMarks.rippleEnd,
}) {
  if (t >= 1) return;
  canvas.drawCircle(
    at,
    CntPinMarks.rippleStart +
        (reach - CntPinMarks.rippleStart) * Curves.easeOutCubic.transform(t),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = CntStroke.emphasis
      ..color = fadedInk(color, .6 * (1 - CntMotion.exit.transform(t))),
  );
}

/// Nível do topo, tracejado, de [from] até [until] na horizontal.
void paintTopLevel(Canvas canvas, Offset from, double until, Color color) {
  final paint = Paint()
    ..color = color
    ..strokeWidth = CntStroke.hairline;
  for (var x = from.dx; x < until; x += 9) {
    canvas.drawLine(
      Offset(x, from.dy),
      Offset(math.min(x + 4, until), from.dy),
      paint,
    );
  }
}

/// Marca uma compra fora de um gráfico, como na legenda dele. Cai no lugar ao
/// aparecer. Card, menu, título e navegação não levam alfinete.
class CntPin extends StatelessWidget {
  const CntPin({super.key, this.nearTop = true});

  /// Compra perto da máxima. As demais usam a cor do texto.
  final bool nearTop;

  @override
  Widget build(BuildContext context) {
    final color = nearTop ? context.cnt.pin : context.cnt.textPrimary;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: TweenAnimationBuilder(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: CntMotion.of(context).base,
          builder: (_, landing, _) => CustomPaint(
            size: const Size.square(CntSize.pinHalo),
            painter: _PinPainter(color, landing),
          ),
        ),
      ),
    );
  }
}

class _PinPainter extends CustomPainter {
  const _PinPainter(this.color, this.landing);
  final Color color;
  final double landing;

  @override
  void paint(Canvas canvas, Size size) => paintPin(
    canvas,
    size.center(Offset.zero),
    color,
    // A queda tem a curva dela, em [paintPin].
    opacity: CntMotion.enter.transform(landing),
    landing: landing,
  );

  @override
  bool shouldRepaint(_PinPainter old) =>
      old.color != color || old.landing != landing;
}

/// Fim da série principal, chegada da projeção ou preço do momento. A cada
/// [revision] nova, ou em [CntEndDotState.ripple], faz uma onda.
class CntEndDot extends StatefulWidget {
  const CntEndDot({
    super.key,
    this.color,
    this.surface,
    this.revision,
    this.reach = CntPinMarks.rippleEnd,
  });

  /// A cor da série. Sem ela, a da marca.
  final Color? color;

  /// Cor do contorno, onde o ponto fica sobre uma linha.
  final Color? surface;
  final Object? revision;
  final double reach;

  @override
  State<CntEndDot> createState() => CntEndDotState();
}

class CntEndDotState extends State<CntEndDot>
    with SingleTickerProviderStateMixin {
  late final _wave = AnimationController(vsync: this, value: 1);

  void ripple() {
    final duration = CntMotion.of(context).ripple;
    if (duration == Duration.zero) return;
    _wave
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  void didUpdateWidget(CntEndDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.revision != oldWidget.revision) ripple();
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: const Size.square(CntSize.iconXs),
        painter: _EndDotPainter(
          _wave,
          widget.color ?? context.cnt.primary,
          widget.surface,
          widget.reach,
        ),
      ),
    ),
  );
}

class _EndDotPainter extends CustomPainter {
  const _EndDotPainter(this.wave, this.color, this.surface, this.reach)
    : super(repaint: wave);
  final Animation<double> wave;
  final Color color;
  final Color? surface;
  final double reach;

  @override
  void paint(Canvas canvas, Size size) {
    final at = size.center(Offset.zero);
    paintRipple(canvas, at, color, wave.value, reach: reach);
    paintEndDot(canvas, at, color, surface: surface);
  }

  @override
  bool shouldRepaint(_EndDotPainter old) =>
      old.color != color || old.surface != surface || old.reach != reach;
}
