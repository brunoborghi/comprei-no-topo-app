part of 'cnt_theme.dart';

/// The same interaction states apply to standard Flutter buttons and
/// contextual actions in sheets, tables and dialogs.
enum CntActionKind { primary, secondary, text, quiet, icon, shortcut, danger }

abstract final class CntActionStyles {
  static ButtonStyle of(BuildContext context, CntActionKind kind) => _style(
    context.cnt,
    context.cntText,
    kind,
    compact: context.cntDensity.compact,
  );

  static ButtonStyle _style(
    CntColors c,
    CntTextStyles t,
    CntActionKind kind, {
    bool compact = false,
  }) {
    final primary = kind == CntActionKind.primary;
    final danger = kind == CntActionKind.danger;
    final filled = primary || danger;
    final secondary = kind == CntActionKind.secondary;
    final shortcut = kind == CntActionKind.shortcut;
    final icon = kind == CntActionKind.icon || shortcut;
    final foreground = switch (kind) {
      CntActionKind.primary => c.primaryButtonFg,
      CntActionKind.danger => c.textOnPrimary,
      CntActionKind.secondary => c.textPrimary,
      CntActionKind.text || CntActionKind.shortcut => c.primary,
      CntActionKind.quiet || CntActionKind.icon => c.textSecondary,
    };
    final horizontal = switch (kind) {
      CntActionKind.primary || CntActionKind.danger => compact ? 14.0 : 18.0,
      CntActionKind.secondary => compact ? 12.0 : 15.0,
      _ => 10.0,
    };
    Color ink(Set<WidgetState> states) {
      if (states.contains(WidgetState.disabled)) {
        return icon || kind == CntActionKind.quiet
            ? c.textSecondary.withValues(alpha: c.highContrast ? .75 : .55)
            : c.textSecondary;
      }
      if (!filled && states.contains(WidgetState.selected)) return c.primary;
      return foreground;
    }

    return ButtonStyle(
      textStyle: WidgetStatePropertyAll(
        t.bodySemiBold.copyWith(
          fontSize: 14,
          letterSpacing: -.1,
          height: 1.3,
          fontFeatures: CntTheme.tabular,
        ),
      ),
      foregroundColor: WidgetStateProperty.resolveWith(ink),
      iconColor: WidgetStateProperty.resolveWith((states) {
        if (secondary && !states.contains(WidgetState.disabled)) {
          return c.primary;
        }
        return ink(states);
      }),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          if (filled) {
            return Color.alphaBlend(
              c.textSecondary.withValues(alpha: .14),
              c.card,
            );
          }
          return Colors.transparent;
        }
        final pressed = states.contains(WidgetState.pressed);
        final hovered = states.contains(WidgetState.hovered);
        if (primary) {
          return pressed
              ? c.primaryButtonPressed
              : hovered
              ? c.primaryButtonHover
              : c.primaryButtonBg;
        }
        if (danger) {
          return pressed
              ? c.dangerButtonPressed
              : hovered
              ? c.dangerButtonHover
              : c.dangerButtonBg;
        }
        if (shortcut || states.contains(WidgetState.selected)) {
          return c.primarySoft;
        }
        return secondary ? c.card : Colors.transparent;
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
        if (!secondary) return BorderSide.none;
        final enabled = !states.contains(WidgetState.disabled);
        if (enabled && states.contains(WidgetState.selected)) {
          return BorderSide(color: c.primary);
        }
        return BorderSide(
          color: enabled || c.highContrast ? c.borderStrong : c.borderSubtle,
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
      padding: WidgetStatePropertyAll(
        icon
            ? const EdgeInsets.all(10)
            : EdgeInsets.symmetric(horizontal: horizontal, vertical: 10),
      ),
      minimumSize: const WidgetStatePropertyAll(Size.square(CntSize.touch)),
      iconSize: WidgetStatePropertyAll(icon ? 19 : 17),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
      elevation: const WidgetStatePropertyAll(0),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      animationDuration: CntMotion.regular.fast,
    );
  }
}
