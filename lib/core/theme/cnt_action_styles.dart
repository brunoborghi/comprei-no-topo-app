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
      CntActionKind.danger => c.onPrimary,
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
      if (shortcut &&
          c.isDarkPalette &&
          (states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.hovered))) {
        return c.primaryHover;
      }
      if (!filled && states.contains(WidgetState.selected)) return c.primary;
      if ((secondary || icon) && states.contains(WidgetState.hovered)) {
        return c.primary;
      }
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
        if (primary) return c.primaryButtonBg;
        if (danger) return c.negative;
        if (shortcut || states.contains(WidgetState.selected)) {
          return c.primarySoft;
        }
        return secondary ? c.card : Colors.transparent;
      }),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return Colors.transparent;
        final pressed = states.contains(WidgetState.pressed);
        if (!pressed && !states.contains(WidgetState.hovered)) {
          return Colors.transparent;
        }
        final color = filled
            ? (danger && c.isDarkPalette ? Colors.white : Colors.black)
            : c.primary;
        return color.withValues(alpha: pressed ? .13 : .065);
      }),
      side: WidgetStateProperty.resolveWith((states) {
        final enabled = !states.contains(WidgetState.disabled);
        if (enabled && states.contains(WidgetState.focused)) {
          return BorderSide(color: filled ? foreground : c.focus, width: 2);
        }
        if (!secondary) return BorderSide.none;
        if (enabled &&
            (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.selected))) {
          return BorderSide(color: c.primary);
        }
        return BorderSide(
          color: enabled || c.highContrast ? c.borderStrong : c.borderSubtle,
        );
      }),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: CntRadius.panels),
      ),
      padding: WidgetStatePropertyAll(
        icon
            ? const EdgeInsets.all(10)
            : EdgeInsets.symmetric(horizontal: horizontal, vertical: 10),
      ),
      minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
      iconSize: WidgetStatePropertyAll(icon ? 19 : 17),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
      elevation: const WidgetStatePropertyAll(0),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      animationDuration: const Duration(milliseconds: 140),
    );
  }
}
