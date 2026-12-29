import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_view.dart';
import 'package:material_ui/material_ui.dart';

/// O próximo degrau da renda, para a página de Proventos. Só percentual: não
/// muda com os valores ocultos.
class JourneyNextStepCard extends StatelessWidget {
  const JourneyNextStepCard(this.step, {super.key, required this.onTap});

  final JourneyNextStep step;

  /// Abre a aba Renda da Travessia.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    return CntCardSurface(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x1_5,
        children: [
          Text('Próximo degrau', style: t.label),
          Text(
            '${step.percent}%',
            textScaler: CntTextStyles.displayScaler(context),
            style: t.posterSm,
          ),
          Text(
            CntVoice.of(context).nextIncomeStep(step.missing, step.label),
            style: t.body,
          ),
          const SizedBox(height: CntSpace.x1),
          RepaintBoundary(
            child: CustomPaint(
              size: const Size.fromHeight(CntSize.endDot),
              painter: _StepLinePainter(
                step.percent / 100,
                ink: c.primary,
                track: c.highContrast ? c.borderStrong : c.borderSubtle,
                here: c.textPrimary,
                surface: c.card,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A linha até o degrau, com o ponto atual cheio e o do degrau vazado.
class _StepLinePainter extends CustomPainter {
  const _StepLinePainter(
    this.value, {
    required this.ink,
    required this.track,
    required this.here,
    required this.surface,
  });

  /// De 0 a 1.
  final double value;
  final Color ink, track, here, surface;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = CntSize.endDot / 2;
    final y = size.height / 2;
    final from = Offset(radius, y), to = Offset(size.width - radius, y);
    final at = Offset.lerp(from, to, value.clamp(0.0, 1.0))!;
    final pen = Paint()..strokeWidth = CntStroke.focus;
    canvas
      ..drawLine(from, to, pen..color = track)
      ..drawLine(from, at, pen..color = ink)
      ..drawCircle(to, radius, Paint()..color = surface)
      ..drawCircle(
        to,
        radius - CntStroke.focus / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = CntStroke.focus
          ..color = ink,
      );
    paintEndDot(canvas, at, here, surface: surface);
  }

  @override
  bool shouldRepaint(_StepLinePainter old) =>
      old.value != value ||
      old.ink != ink ||
      old.track != track ||
      old.here != here ||
      old.surface != surface;
}
