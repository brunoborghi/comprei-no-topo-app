import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum CntStepState {
  pending('a fazer'),
  current('atual'),
  done('feito');

  const CntStepState(this.spoken);

  /// Como o leitor de tela diz o estado.
  final String spoken;
}

/// Um passo de um roteiro, com o conteúdo dele em [child]. Os passos ficam
/// encostados numa coluna: a linha vertical liga cada um ao seguinte.
class CntStepHeading extends StatelessWidget {
  const CntStepHeading({
    super.key,
    required this.number,
    required this.title,
    required this.state,
    this.summary,
    this.last = false,
    this.child,
  });

  final int number;
  final String title;
  final CntStepState state;
  final String? summary;

  /// O último não tem linha até o próximo.
  final bool last;
  final Widget? child;

  static const _size = 24.0;

  // O círculo acompanha o texto ampliado, para o número caber.
  static double _circle(BuildContext context) =>
      math.max(_size, MediaQuery.textScalerOf(context).scale(_size));

  /// Onde o conteúdo do passo começa, para alinhar o que vem fora dele.
  static double indentOf(BuildContext context) =>
      _circle(context) + CntSpace.x3;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final size = _circle(context);
    final (fill, edge, ink) = switch (state) {
      CntStepState.pending => (null, c.borderControl, c.textSecondary),
      CntStepState.current => (c.primaryButtonBg, null, c.textOnPrimary),
      CntStepState.done => (
        c.positiveSoft,
        c.highContrast ? c.positive : null,
        c.positive,
      ),
    };
    return CustomPaint(
      painter: last ? null : _StepLine(c.borderFaint, size),
      child: Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : CntSpace.x6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x3,
          children: [
            ExcludeSemantics(
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: fill,
                  border: edge == null ? null : Border.all(color: edge),
                ),
                child: state == CntStepState.done
                    ? Icon(LucideIcons.check, size: CntSize.iconSm, color: ink)
                    : Text(
                        '$number',
                        style: t.labelStrong.copyWith(
                          color: ink,
                          fontFeatures: CntTheme.tabular,
                        ),
                      ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    label: 'Passo $number, ${state.spoken}. $title',
                    excludeSemantics: true,
                    child: Text(title, style: t.sectionTitle),
                  ),
                  if (summary case final summary?)
                    Padding(
                      padding: const EdgeInsets.only(top: CntSpace.x0_5),
                      child: Text(
                        summary,
                        style: t.caption.copyWith(color: c.textSecondary),
                      ),
                    ),
                  if (child case final child?)
                    Padding(
                      padding: const EdgeInsets.only(top: CntSpace.x3),
                      child: child,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepLine extends CustomPainter {
  const _StepLine(this.color, this.circle);

  final Color color;
  final double circle;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = CntSpace.x1;
    final from = circle + gap, to = size.height - gap;
    if (to <= from) return;
    canvas.drawLine(
      Offset(circle / 2, from),
      Offset(circle / 2, to),
      Paint()
        ..color = color
        ..strokeWidth = CntStroke.hairline,
    );
  }

  @override
  bool shouldRepaint(_StepLine old) =>
      old.color != color || old.circle != circle;
}
