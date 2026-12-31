part of 'cnt_theme.dart';

/// Interaction colors for transient surfaces and native selectors.
/// Built once for each cached theme, including the high-contrast variants.
class _CntInteractiveTheme {
  const _CntInteractiveTheme(this.c, this.t);

  final CntColors c;
  final CntTextStyles t;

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
}
