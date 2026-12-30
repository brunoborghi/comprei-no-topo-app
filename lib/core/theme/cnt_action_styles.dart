part of 'cnt_theme.dart';

/// Papel de uma ação. Vale para `CntButton`, `CntIconButton` e para os botões
/// do Material que as telas ainda usam.
enum CntActionKind {
  primary,
  secondary,

  /// Sem fundo, em `primary`.
  text,

  /// Sem fundo, em `textSecondary`.
  quiet,
  icon,

  iconOutlined,

  /// Ícone sobre `elevated`.
  iconFilled,

  /// Ícone sobre o violeta cheio.
  iconPrimary,

  /// Ícone sobre `primarySoft`.
  shortcut,
  danger,
  dangerGhost,
}

/// Altura visual: 32, 40 e 48. Só com ícone, a maior tem 44. Na densidade
/// compacta, [md] tem 36.
enum CntControlSize { sm, md, lg }

abstract final class CntActionStyles {
  /// [tight] tira a margem invisível que leva o alvo a 44 px. Só para ações
  /// dentro de um campo, que já é um alvo.
  static ButtonStyle of(
    BuildContext context,
    CntActionKind kind, {
    CntControlSize size = CntControlSize.md,
    bool selected = false,
    bool tight = false,
  }) => _style(
    context.cnt,
    context.cntText,
    kind,
    compact: context.cntDensity.compact,
    size: size,
    chosen: selected,
    tight: tight,
    motion: CntMotion.of(context),
  );

  /// O Material só tem alvo de 48. Um ponto a menos de densidade o leva a 44 e
  /// tira os mesmos 4 px da altura e do preenchimento, repostos aqui.
  static const _density = VisualDensity(horizontal: -1, vertical: -1);
  static const _densityGap = CntSpace.x1;

  static ButtonStyle _style(
    CntColors c,
    CntTextStyles t,
    CntActionKind kind, {
    bool compact = false,
    CntControlSize size = CntControlSize.md,
    bool chosen = false,
    bool tight = false,
    CntMotion motion = CntMotion.regular,
  }) {
    final primary =
        kind == CntActionKind.primary || kind == CntActionKind.iconPrimary;
    final danger = kind == CntActionKind.danger;
    final filled = primary || danger;
    final secondary = kind == CntActionKind.secondary;
    final outlined = secondary || kind == CntActionKind.iconOutlined;
    final icon = switch (kind) {
      CntActionKind.icon ||
      CntActionKind.iconOutlined ||
      CntActionKind.iconFilled ||
      CntActionKind.iconPrimary ||
      CntActionKind.shortcut => true,
      _ => false,
    };
    final foreground = switch (kind) {
      CntActionKind.primary ||
      CntActionKind.iconPrimary ||
      CntActionKind.danger => c.textOnPrimary,
      CntActionKind.secondary => c.textPrimary,
      CntActionKind.text || CntActionKind.shortcut => c.primary,
      CntActionKind.quiet ||
      CntActionKind.icon ||
      CntActionKind.iconOutlined ||
      CntActionKind.iconFilled => c.textSecondary,
      CntActionKind.dangerGhost => c.negative,
    };
    final height = switch (size) {
      CntControlSize.sm => CntSize.controlSm,
      CntControlSize.md => CntDensity(compact: compact).controlHeight,
      CntControlSize.lg => icon ? CntSize.touch : CntSize.controlLg,
    };
    final (horizontal, vertical) = switch (size) {
      CntControlSize.sm => (CntSpace.x3, CntSpace.x1_5),
      CntControlSize.md => (CntSpace.x4, compact ? CntSpace.x1_5 : CntSpace.x2),
      CntControlSize.lg => (CntSpace.x5, CntSpace.x3),
    };
    bool selected(Set<WidgetState> states) =>
        !filled &&
        (chosen ||
            kind == CntActionKind.shortcut ||
            states.contains(WidgetState.selected));
    // Resultado de esmaecer o botão inteiro sobre um card.
    Color faded(Color color) => filled
        ? Color.lerp(c.card, color, CntOpacity.disabled)!
        : color.withValues(alpha: color.a * CntOpacity.disabled);
    final ink = WidgetStateProperty.resolveWith((states) {
      final color = selected(states) ? c.primary : foreground;
      return states.contains(WidgetState.disabled) ? faded(color) : color;
    });

    return ButtonStyle(
      textStyle: WidgetStatePropertyAll(
        size == CntControlSize.sm ? t.labelStrong : t.bodyStrong,
      ),
      foregroundColor: ink,
      iconColor: ink,
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        final disabled = states.contains(WidgetState.disabled);
        if (filled) {
          final (rest, hover, pressed) = primary
              ? (
                  c.primaryButtonBg,
                  c.primaryButtonHover,
                  c.primaryButtonPressed,
                )
              : (c.dangerButtonBg, c.dangerButtonHover, c.dangerButtonPressed);
          if (disabled) return faded(rest);
          if (states.contains(WidgetState.pressed)) return pressed;
          return states.contains(WidgetState.hovered) ? hover : rest;
        }
        final Color color;
        if (selected(states)) {
          color = c.primarySoft;
        } else if (kind == CntActionKind.iconFilled) {
          color = c.elevated;
        } else {
          return Colors.transparent;
        }
        return disabled ? faded(color) : color;
      }),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        // O botão cheio troca de cor. Os demais recebem o véu.
        if (filled || states.contains(WidgetState.disabled)) {
          return Colors.transparent;
        }
        if (states.contains(WidgetState.pressed)) return c.pressed;
        return states.contains(WidgetState.hovered)
            ? c.hover
            : Colors.transparent;
      }),
      side: WidgetStateProperty.resolveWith((states) {
        final Color color;
        if (selected(states)) {
          if (!c.highContrast) return BorderSide.none;
          color = c.primary;
        } else if (outlined) {
          color = c.borderControl;
        } else {
          return BorderSide.none;
        }
        return BorderSide(
          color: states.contains(WidgetState.disabled) ? faded(color) : color,
        );
      }),
      shape: WidgetStateProperty.resolveWith(
        (states) => CntFocusBorder(
          borderRadius: CntRadius.controls,
          ring:
              states.contains(WidgetState.focused) &&
                  !states.contains(WidgetState.disabled)
              ? c.focus
              : null,
        ),
      ),
      backgroundBuilder: primary && c.isDarkPalette
          ? (context, states, child) => CustomPaint(
              painter: states.contains(WidgetState.disabled)
                  ? null
                  : const _TopLight(),
              child: child,
            )
          : null,
      padding: WidgetStatePropertyAll(
        icon
            ? EdgeInsets.zero
            : EdgeInsets.symmetric(
                horizontal: horizontal,
                vertical: vertical + _densityGap,
              ),
      ),
      minimumSize: WidgetStatePropertyAll(Size.square(height + _densityGap)),
      iconSize: WidgetStatePropertyAll(
        !icon
            ? CntSize.iconSm
            : switch (size) {
                CntControlSize.sm => CntSize.iconSm,
                CntControlSize.md => CntSize.iconMd,
                CntControlSize.lg => CntSize.iconLg,
              },
      ),
      tapTargetSize: tight
          ? MaterialTapTargetSize.shrinkWrap
          : MaterialTapTargetSize.padded,
      visualDensity: _density,
      elevation: const WidgetStatePropertyAll(0),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      animationDuration: motion.instant,
    );
  }
}

/// Realce interno de 1 px no topo do botão principal, só no escuro. O Flutter
/// não tem sombra interna.
class _TopLight extends CustomPainter {
  const _TopLight();

  @override
  void paint(Canvas canvas, Size size) {
    const reach = CntRadius.control;
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, 0, size.width, reach))
      ..drawRSuperellipse(
        CntRadius.controls
            .toRSuperellipse(Offset.zero & size)
            .deflate(CntStroke.hairline / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = CntStroke.hairline
          ..shader = ui.Gradient.linear(Offset.zero, const Offset(0, reach), [
            Colors.white.withValues(alpha: .14),
            Colors.white.withValues(alpha: 0),
          ]),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_TopLight old) => false;
}
