import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:material_ui/material_ui.dart';

/// Diâmetro, traço e corpo do número de [CntProgressRing].
enum CntProgressRingSize {
  sm(CntSpace.x16, CntSpace.x1),
  md(CntSize.controlLg * 2, CntSize.progress),
  lg(CntSize.touch * 3, CntSize.progress);

  const CntProgressRingSize(this.diameter, this.stroke);
  final double diameter, stroke;

  TextStyle _text(CntTextStyles t) => switch (this) {
    sm => t.sectionTitle,
    md => t.pageTitle,
    lg => t.display,
  };
}

/// Anel de progresso com a leitura no centro, para uma grade de itens. Em linha
/// ou numa tabela, use `CntProgress`. Numa escala com faixas, `CntMeter`.
class CntProgressRing extends StatefulWidget {
  const CntProgressRing(
    this.value, {
    super.key,
    required this.text,
    required this.label,
    this.size = CntProgressRingSize.lg,
    this.masked = false,
    this.entrance = true,
  });

  /// De 0 a 1. Acima disso o anel fica cheio, e [text] traz o número real.
  final double value;

  /// No centro: "64%".
  final String text;

  /// O que se mede, para o leitor de tela: "KNCR11, Magic Number".
  final String label;
  final CntProgressRingSize size;

  /// Para a proporção que revela uma quantidade da pessoa: some com o arco e o
  /// número.
  final bool masked;

  /// Enche o anel ao aparecer. Quem usa garante uma vez por visita.
  final bool entrance;

  @override
  State<CntProgressRing> createState() => _CntProgressRingState();
}

class _CntProgressRingState extends State<CntProgressRing> {
  /// A primeira subida é lenta. As atualizações, não.
  bool _updated = false;

  @override
  void didUpdateWidget(CntProgressRing old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value || widget.masked != old.masked) {
      _updated = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, motion = CntMotion.of(context);
    final CntProgressRing(:size, :text, :label, :masked) = widget;
    final value = masked || !widget.value.isFinite
        ? 0.0
        : widget.value.clamp(0.0, 1.0);
    final style = size._text(context.cntText);
    final scaler = CntTextStyles.displayScaler(context);
    final diameter = size.diameter * scaler.scale(1);
    return Semantics(
      container: true,
      label: label,
      value: masked ? maskedValueLabel : text,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: diameter,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: widget.entrance ? 0 : value, end: value),
            duration: _updated ? motion.base : motion.deliberate,
            curve: CntMotion.standard,
            builder: (_, turn, child) => CustomPaint(
              painter: _RingPainter(
                turn,
                stroke: size.stroke,
                ink: c.primary,
                track: c.highContrast ? c.borderStrong : c.borderSubtle,
              ),
              child: child,
            ),
            child: Padding(
              padding: EdgeInsets.all(size.stroke + CntSpace.x1),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text.rich(
                    masked
                        ? maskedSpan('•', style)
                        : TextSpan(text: text, style: style),
                    maxLines: 1,
                    textScaler: scaler,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(
    this.turn, {
    required this.stroke,
    required this.ink,
    required this.track,
  });

  /// Parte da volta, de 0 a 1.
  final double turn, stroke;
  final Color ink, track;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(stroke / 2);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(ring, pen..color = track);
    if (turn > 0) {
      canvas.drawArc(
        ring,
        -math.pi / 2,
        math.pi * 2 * turn,
        false,
        pen..color = ink,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.turn != turn ||
      old.stroke != stroke ||
      old.ink != ink ||
      old.track != track;
}
