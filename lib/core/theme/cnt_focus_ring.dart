import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Desenho único do foco: anel de 2 px, afastado 2 px do controle, com o raio
/// do controle mais 2. Com [inset], o anel fica dentro da área, para alvos que
/// encostam na borda de um recorte.
void _paintRing(
  Canvas canvas,
  Rect rect,
  BorderRadius radius,
  Color color, {
  bool inset = false,
}) {
  const half = CntStroke.focus / 2;
  final by = inset ? -half : CntStroke.focusOffset + half;
  final pen = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = CntStroke.focus
    ..color = color;
  if (CntShape.isSmooth(radius)) {
    canvas.drawRSuperellipse(radius.toRSuperellipse(rect).inflate(by), pen);
  } else {
    canvas.drawRRect(radius.toRRect(rect).inflate(by), pen);
  }
}

/// Anel de foco em volta de [child]. Não ocupa espaço e só aparece quando a
/// navegação é por teclado.
class CntFocusRing extends StatefulWidget {
  const CntFocusRing({
    super.key,
    required this.focused,
    required this.child,
    this.borderRadius = CntRadius.controls,
    this.color,
    this.inset = false,
  });

  final bool focused, inset;
  final Widget child;
  final BorderRadius borderRadius;

  /// Padrão: `focus`. Sobre a moldura, use `focusOnChrome`.
  final Color? color;

  @override
  State<CntFocusRing> createState() => _CntFocusRingState();
}

class _CntFocusRingState extends State<CntFocusRing> {
  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onMode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onMode);
    super.dispose();
  }

  void _onMode(FocusHighlightMode mode) {
    if (widget.focused && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    // Lido aqui, e não guardado: conectar um mouse muda o modo sem avisar.
    foregroundPainter:
        widget.focused &&
            FocusManager.instance.highlightMode ==
                FocusHighlightMode.traditional
        ? CntFocusRingPainter(
            color: widget.color ?? context.cnt.focus,
            borderRadius: widget.borderRadius,
            inset: widget.inset,
          )
        : null,
    child: widget.child,
  );
}

class CntFocusRingPainter extends CustomPainter {
  const CntFocusRingPainter({
    required this.color,
    required this.borderRadius,
    this.inset = false,
  });

  final Color color;
  final BorderRadius borderRadius;
  final bool inset;

  @override
  void paint(Canvas canvas, Size size) =>
      _paintRing(canvas, Offset.zero & size, borderRadius, color, inset: inset);

  @override
  bool shouldRepaint(CntFocusRingPainter old) =>
      old.color != color ||
      old.borderRadius != borderRadius ||
      old.inset != inset;
}

/// O mesmo anel na forma dos botões do Material, que não aceitam um widget em
/// volta. A borda do controle não muda com o foco.
class CntFocusBorder extends RoundedSuperellipseBorder {
  const CntFocusBorder({
    super.side,
    super.borderRadius,
    this.ring,
    this.inset = false,
  });

  /// Cor do anel. Nulo quando o controle não tem foco.
  final Color? ring;

  /// Anel por dentro, para controles encostados uns nos outros.
  final bool inset;

  @override
  CntFocusBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
  }) => CntFocusBorder(
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
    ring: ring,
    inset: inset,
  );

  static CntFocusBorder _mix(
    RoundedSuperellipseBorder a,
    RoundedSuperellipseBorder b,
    double t,
  ) => CntFocusBorder(
    side: BorderSide.lerp(a.side, b.side, t),
    borderRadius: BorderRadiusGeometry.lerp(a.borderRadius, b.borderRadius, t)!,
    ring: Color.lerp(
      a is CntFocusBorder ? a.ring : null,
      b is CntFocusBorder ? b.ring : null,
      t,
    ),
    inset: b is CntFocusBorder ? b.inset : a is CntFocusBorder && a.inset,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is RoundedSuperellipseBorder ? _mix(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is RoundedSuperellipseBorder ? _mix(this, b, t) : super.lerpTo(b, t);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    super.paint(canvas, rect, textDirection: textDirection);
    if (ring case final color?) {
      _paintRing(
        canvas,
        rect,
        borderRadius.resolve(textDirection),
        color,
        inset: inset,
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is CntFocusBorder &&
      other.side == side &&
      other.borderRadius == borderRadius &&
      other.ring == ring &&
      other.inset == inset;

  @override
  int get hashCode => Object.hash(side, borderRadius, ring, inset);
}
