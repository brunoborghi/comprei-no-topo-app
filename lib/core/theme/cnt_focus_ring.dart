import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Quanto o realce de [target] pode crescer além da própria caixa: [bleed], ou
/// menos quando um recorte ou a borda de um card está mais perto. Chame só na
/// pintura, com o layout pronto.
EdgeInsets cntBleedRoom(RenderObject? target, EdgeInsets bleed) {
  if (bleed == EdgeInsets.zero || target is! RenderBox) return bleed;
  var room = bleed;
  RenderObject child = target;
  while (true) {
    final parent = child.parent;
    if (parent == null) break;
    final edge =
        parent.describeApproximatePaintClip(child) ??
        switch (parent) {
          RenderDecoratedBox(
            decoration: final ShapeDecoration card,
            :final size,
          ) =>
            card.padding
                .resolve(TextDirection.ltr)
                .deflateRect(Offset.zero & size),
          _ => null,
        };
    if (edge != null) {
      final box = MatrixUtils.transformRect(
        target.getTransformTo(parent),
        Offset.zero & target.size,
      );
      double fit(double want, double free) => free.clamp(0, want).toDouble();
      room = EdgeInsets.fromLTRB(
        fit(room.left, box.left - edge.left),
        fit(room.top, box.top - edge.top),
        fit(room.right, edge.right - box.right),
        fit(room.bottom, edge.bottom - box.bottom),
      );
      if (room == EdgeInsets.zero) break;
    }
    child = parent;
  }
  return room;
}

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
    this.bleed = EdgeInsets.zero,
  });

  final bool focused, inset;
  final Widget child;

  /// O mesmo de `CntPressable.bleed`: o anel contorna a caixa do realce.
  final EdgeInsets bleed;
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
            bleed: widget.bleed,
            target: context,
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
    this.bleed = EdgeInsets.zero,
    this.target,
  });

  final Color color;
  final BorderRadius borderRadius;
  final bool inset;
  final EdgeInsets bleed;

  /// De quem é o anel, para medir o espaço livre em volta.
  final BuildContext? target;

  @override
  void paint(Canvas canvas, Size size) => _paintRing(
    canvas,
    cntBleedRoom(
      target?.findRenderObject(),
      bleed,
    ).inflateRect(Offset.zero & size),
    borderRadius,
    color,
    inset: inset,
  );

  @override
  bool shouldRepaint(CntFocusRingPainter old) =>
      old.color != color ||
      old.borderRadius != borderRadius ||
      old.inset != inset ||
      old.bleed != bleed;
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
