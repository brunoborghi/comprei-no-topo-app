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
    if (states.contains(WidgetState.pressed)) return c.pressed;
    if (states.contains(WidgetState.hovered)) return c.hover;
    return null;
  }

  SnackBarThemeData get snackBar => SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    elevation: 0,
    backgroundColor: CntElevation.raised.surface(c),
    contentTextStyle: t.body,
    actionTextColor: c.primary,
    closeIconColor: c.textSecondary,
    shape: CntElevation.raised.shape(c, CntRadius.panels),
    insetPadding: const EdgeInsets.all(CntSpace.x4),
  );

  TooltipThemeData get tooltip => TooltipThemeData(
    constraints: const BoxConstraints(maxWidth: 280, minHeight: 32),
    margin: const EdgeInsets.symmetric(horizontal: 12),
    padding: const EdgeInsets.symmetric(
      horizontal: CntSpace.x3,
      vertical: CntSpace.x2,
    ),
    // Do centro do controle: passa da borda de um botão de 40.
    verticalOffset: CntSpace.x6,
    preferBelow: false,
    waitDuration: CntMotion.tooltipWait,
    // Também ao focar pelo teclado, em todo controle com tooltip.
    showOnFocus: true,
    showDuration: const Duration(seconds: 4),
    decoration: CntElevation.raised.decoration(c, CntRadius.controls),
    textStyle: t.caption.copyWith(color: c.textPrimary),
  );

  ScrollbarThemeData get scrollbar => ScrollbarThemeData(
    radius: const Radius.circular(CntRadius.tag),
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
      if (s.contains(WidgetState.selected)) return c.textOnPrimary;
      return c.textPrimary;
    });
    final shape = WidgetStateProperty.resolveWith<OutlinedBorder>(
      (s) => CntFocusBorder(
        borderRadius: CntRadius.controls,
        ring: s.contains(WidgetState.focused) ? c.focus : null,
        // Os dias encostam uns nos outros.
        inset: true,
      ),
    );
    // O foco já tem o anel.
    final veil = WidgetStateProperty.resolveWith(
      (s) => _overlay(s.difference({WidgetState.focused})),
    );
    return DatePickerThemeData(
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: CntElevation.floating.surface(c),
      shape: CntElevation.floating.shape(c, CntRadius.dialogs),
      dividerColor: c.borderSubtle,
      headerBackgroundColor: c.elevated,
      headerForegroundColor: c.textPrimary,
      headerHeadlineStyle: t.kpiSm,
      headerHelpStyle: t.labelStrong,
      toggleButtonTextStyle: t.sectionTitle,
      subHeaderForegroundColor: c.textPrimary,
      rangeSelectionBackgroundColor: c.primarySoft,
      weekdayStyle: t.labelStrong,
      dayStyle: t.bodyStrong.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      dayForegroundColor: foreground,
      dayBackgroundColor: background,
      dayShape: shape,
      dayOverlayColor: veil,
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
      yearOverlayColor: veil,
      yearShape: shape,
      yearStyle: t.bodyStrong,
      cancelButtonStyle: CntActionStyles._style(c, t, CntActionKind.quiet),
      confirmButtonStyle: CntActionStyles._style(c, t, CntActionKind.primary),
    );
  }
}
