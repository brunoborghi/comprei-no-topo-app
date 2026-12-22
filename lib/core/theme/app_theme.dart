import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Layout breakpoints and tokens aligned 1:1 with `VISUAL_BLUEPRINT.md` and `Shell.tsx`.
final class AppLayoutTokens {
  const AppLayoutTokens._();

  static const double mobileMaxWidth = 767;
  static const double tabletMinWidth = 768;
  static const double tabletMaxWidth = 1199;
  static const double desktopMinWidth = 1200;
  static const double wideDesktopMinWidth = 1441;

  static const double sidebarWidth = 252;
  static const double sidebarCollapsedWidth = 76;
  static const double headerHeightDesktop = 64;
  static const double headerHeightMobile = 56;
  static const double mobileBottomBarHeight = 64;
  static const double touchTargetMin = 44;

  static const double radiusSm = 8;
  static const double radiusMd = 10;
  static const double radiusLg = 14;
  static const double radiusXl = 18;
  static const double radiusModal = 20;
  static const double radiusBottomSheet = 24;

  static const double spacingUnit = 4;
}

/// Delegates directly to [CntTheme] (`Grafite Sóbrio` default & `Papel Quente`).
final class AppTheme {
  const AppTheme._();

  static ThemeData dark({bool highContrast = false}) =>
      CntTheme.dark(highContrast: highContrast);
  static ThemeData light({bool highContrast = false}) =>
      CntTheme.light(highContrast: highContrast);
}
