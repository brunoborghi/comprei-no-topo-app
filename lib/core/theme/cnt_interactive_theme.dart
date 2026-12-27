part of 'cnt_theme.dart';

/// Interaction colors for transient surfaces, native selectors and calendars.
/// Built once for each cached theme, including the high-contrast variants.
class _CntInteractiveTheme {
  const _CntInteractiveTheme(this.c, this.t);

  final CntColors c;
  final CntTextStyles t;

  Color? _overlay(Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return null;
    if (states.contains(WidgetState.focused)) {
      return c.focus.withValues(alpha: c.highContrast ? .34 : .20);
    }
    if (states.contains(WidgetState.pressed)) return c.primarySoft;
    if (states.contains(WidgetState.hovered)) {
      return c.primary.withValues(alpha: .09);
    }
    return null;
  }

  Color _choice(Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return c.borderStrong;
    if (states.contains(WidgetState.error)) return c.negative;
    if (states.contains(WidgetState.selected)) return c.primaryButtonBg;
    return states.contains(WidgetState.focused) ? c.focus : c.textSecondary;
  }

  CheckboxThemeData get checkbox => CheckboxThemeData(
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(4)),
    ),
    fillColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? _choice(s) : Colors.transparent,
    ),
    checkColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.error) ? c.onPrimary : c.primaryButtonFg,
    ),
    side: WidgetStateBorderSide.resolveWith((s) {
      if (s.contains(WidgetState.focused) &&
          !s.contains(WidgetState.disabled)) {
        return BorderSide(
          width: 2,
          color: s.contains(WidgetState.error) ? c.negative : c.focus,
        );
      }
      return s.contains(WidgetState.selected)
          ? BorderSide.none
          : BorderSide(color: _choice(s), width: 1.5);
    }),
    overlayColor: WidgetStateProperty.resolveWith(_overlay),
  );

  RadioThemeData get radio => RadioThemeData(
    fillColor: WidgetStateProperty.resolveWith(_choice),
    overlayColor: WidgetStateProperty.resolveWith(_overlay),
  );

  SwitchThemeData get switches => SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((s) {
      if (s.contains(WidgetState.disabled)) {
        return s.contains(WidgetState.selected) ? c.card : c.borderStrong;
      }
      return s.contains(WidgetState.selected)
          ? c.primaryButtonFg
          : c.textSecondary;
    }),
    trackColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? _choice(s) : c.fieldWell,
    ),
    trackOutlineColor: WidgetStateProperty.resolveWith((s) {
      if (s.contains(WidgetState.disabled)) return c.borderSubtle;
      if (s.contains(WidgetState.focused)) return c.focus;
      if (s.contains(WidgetState.selected)) return Colors.transparent;
      return c.textSecondary;
    }),
    trackOutlineWidth: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.focused) ? 2 : 1.2,
    ),
    overlayColor: WidgetStateProperty.resolveWith(_overlay),
  );

  SnackBarThemeData get snackBar => SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    elevation: 0,
    backgroundColor: c.elevated,
    contentTextStyle: t.body.copyWith(height: 1.4, fontSize: 14),
    actionTextColor: c.primary,
    closeIconColor: c.textSecondary,
    shape: RoundedRectangleBorder(
      borderRadius: CntRadius.cards,
      side: BorderSide(color: c.highContrast ? c.textPrimary : c.borderStrong),
    ),
  );

  TooltipThemeData get tooltip => TooltipThemeData(
    constraints: const BoxConstraints(maxWidth: 324, minHeight: 32),
    margin: const EdgeInsets.symmetric(horizontal: 12),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    verticalOffset: 18,
    preferBelow: false,
    waitDuration: const Duration(milliseconds: 380),
    showDuration: const Duration(seconds: 4),
    decoration: BoxDecoration(
      color: c.chromeElevated,
      borderRadius: CntRadius.controls,
      border: Border.all(
        color: c.highContrast
            ? c.chromeText
            : c.chromeMuted.withValues(alpha: .4),
      ),
    ),
    textStyle: t.label.copyWith(
      fontSize: 13,
      height: 1.35,
      color: c.chromeText,
    ),
  );

  ScrollbarThemeData get scrollbar => ScrollbarThemeData(
    radius: const Radius.circular(CntRadius.compact),
    thickness: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.hovered) || s.contains(WidgetState.dragged)
          ? 9
          : 6,
    ),
    thumbColor: WidgetStateProperty.resolveWith((s) {
      if (s.contains(WidgetState.dragged)) return c.primary;
      if (s.contains(WidgetState.hovered) || c.highContrast) {
        return c.textSecondary;
      }
      return c.textSecondary.withValues(alpha: .46);
    }),
    trackColor: WidgetStatePropertyAll(c.primarySoft),
    trackBorderColor: const WidgetStatePropertyAll(Colors.transparent),
  );

  DatePickerThemeData get calendar {
    final background = WidgetStateProperty.resolveWith<Color?>(
      (s) => s.contains(WidgetState.selected) ? c.primaryButtonBg : null,
    );
    final foreground = WidgetStateProperty.resolveWith<Color>((s) {
      if (s.contains(WidgetState.disabled)) {
        return c.textSecondary.withValues(alpha: c.highContrast ? .85 : .58);
      }
      if (s.contains(WidgetState.selected)) return c.primaryButtonFg;
      return c.textPrimary;
    });
    final shape = WidgetStateProperty.resolveWith<OutlinedBorder>(
      (s) => RoundedRectangleBorder(
        borderRadius: CntRadius.panels,
        side: s.contains(WidgetState.focused)
            ? BorderSide(color: c.focus, width: 2)
            : BorderSide.none,
      ),
    );
    return DatePickerThemeData(
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: CntRadius.dialogs,
        side: BorderSide(color: c.borderStrong),
      ),
      dividerColor: c.borderSubtle,
      headerBackgroundColor: c.elevated,
      headerForegroundColor: c.textPrimary,
      headerHeadlineStyle: t.kpiValueSm,
      headerHelpStyle: t.labelSemiBold,
      weekdayStyle: t.labelSemiBold,
      dayStyle: t.tableValue.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      dayForegroundColor: foreground,
      dayBackgroundColor: background,
      dayShape: shape,
      dayOverlayColor: WidgetStateProperty.resolveWith(_overlay),
      todayBackgroundColor: background,
      todayForegroundColor: WidgetStateProperty.resolveWith(
        (s) =>
            s.contains(WidgetState.disabled) || s.contains(WidgetState.selected)
            ? foreground.resolve(s)
            : c.primary,
      ),
      todayBorder: BorderSide(color: c.primary, width: 1.5),
      yearForegroundColor: foreground,
      yearBackgroundColor: background,
      yearOverlayColor: WidgetStateProperty.resolveWith(_overlay),
      yearShape: shape,
      yearStyle: t.tableValue,
      cancelButtonStyle: CntActionStyles._style(c, t, CntActionKind.quiet),
      confirmButtonStyle: CntActionStyles._style(c, t, CntActionKind.primary),
    );
  }
}
