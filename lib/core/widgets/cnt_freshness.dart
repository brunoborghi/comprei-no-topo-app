import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _Freshness { live, delayed, stale, closed }

/// De quando é o dado. [detail] vai no tooltip, com a fonte e o horário exato.
class CntFreshness extends StatelessWidget {
  /// Preço do momento. A cada [revision] nova o ponto faz uma onda.
  const CntFreshness.live({
    super.key,
    this.label = 'Agora',
    this.detail,
    this.revision,
  }) : _state = _Freshness.live;

  /// "Há 3 min", "Cotação de ontem", "Fechamento de 26/12".
  const CntFreshness.delayed(this.label, {super.key, this.detail})
    : revision = null,
      _state = _Freshness.delayed;

  /// "Desatualizado desde 14:02".
  const CntFreshness.stale(String since, {super.key, this.detail})
    : label = 'Desatualizado desde $since',
      revision = null,
      _state = _Freshness.stale;

  const CntFreshness.closed({
    super.key,
    this.label = 'Mercado fechado',
    this.detail,
  }) : revision = null,
       _state = _Freshness.closed;

  final String label;
  final String? detail;
  final Object? revision;
  final _Freshness _state;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final ink = switch (_state) {
      _Freshness.live => c.textSecondary,
      _Freshness.stale => c.warning,
      _ => c.textTertiary,
    };
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: CntSpace.x1,
      children: [
        _state == _Freshness.live
            ? _LiveDot(revision)
            : Icon(LucideIcons.clock, size: CntSize.iconXs, color: ink),
        Flexible(
          child: Text(
            label,
            style: context.cntText.caption.copyWith(color: ink),
          ),
        ),
      ],
    );
    return detail == null ? row : Tooltip(message: detail, child: row);
  }
}

/// O ponto de chegada. O desenho passa às funções da marca quando elas
/// existirem, na tarefa 3.20.
class _LiveDot extends StatefulWidget {
  const _LiveDot(this.revision);
  final Object? revision;

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final _wave = AnimationController(vsync: this, value: 1);

  @override
  void didUpdateWidget(_LiveDot old) {
    super.didUpdateWidget(old);
    if (widget.revision == old.revision) return;
    final duration = CntMotion.of(context).ripple;
    if (duration == Duration.zero) return;
    _wave
      ..duration = duration
      ..forward(from: 0);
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
        painter: _LiveDotPainter(_wave, context.cnt.positive),
      ),
    ),
  );
}

class _LiveDotPainter extends CustomPainter {
  const _LiveDotPainter(this.wave, this.color) : super(repaint: wave);
  final Animation<double> wave;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const radius = CntSize.endDot / 2;
    if (wave.value < 1) {
      // A onda da marca vai a 35 px. Aqui ela para antes do texto ao lado.
      final spread = Curves.easeOutCubic.transform(wave.value);
      canvas.drawCircle(
        center,
        radius + (size.width - radius) * spread,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Color.lerp(
            color,
            color.withAlpha(0),
            .4 + .6 * wave.value,
          )!,
      );
    }
    canvas.drawCircle(center, radius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LiveDotPainter old) => old.color != color;
}
