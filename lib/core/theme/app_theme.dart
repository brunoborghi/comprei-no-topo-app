import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Nomes anteriores das medidas da moldura, sobre `CntSize` e `CntBreakpoint`.
final class AppLayoutTokens {
  const AppLayoutTokens._();

  static const double mobileMaxWidth = 767;
  static const double tabletMinWidth = 768;
  static const double tabletMaxWidth = 1199;
  static const double desktopMinWidth = 1200;
  static const double wideDesktopMinWidth = 1441;

  static const double sidebarWidth = CntSize.sidebar;
  static const double sidebarCollapsedWidth = CntSize.sidebarRail;
  static const double headerHeightDesktop = CntSize.header;
  static const double headerHeightMobile = CntSize.headerMobile;
  static const double mobileBottomBarHeight = CntSize.bottomBar;
  static const double touchTargetMin = CntSize.touch;

  static const double drawerMinWidth = CntSize.drawerMin;
  static const double drawerMaxWidth = CntSize.drawerMax;
  static const double drawerFraction = 0.5;

  /// Wide reports may request extra room, keeping part of the source visible.
  static double drawerWidth(
    double viewport, {
    double minimum = drawerMinWidth,
  }) {
    final preferred = (viewport * drawerFraction).clamp(
      drawerMinWidth,
      drawerMaxWidth,
    );
    return (minimum > preferred ? minimum : preferred)
        .clamp(
          0.0,
          (viewport - sidebarCollapsedWidth).clamp(0.0, drawerMaxWidth),
        )
        .toDouble();
  }

  static const double radiusSm = CntRadius.control;
  static const double radiusMd = CntRadius.panel;
  static const double radiusLg = CntRadius.card;
  static const double radiusXl = CntRadius.overlay;
  static const double radiusModal = CntRadius.overlay;
  static const double radiusBottomSheet = CntRadius.overlay;

  static const double spacingUnit = 4;
}

/// Delegates directly to [CntTheme] (`Grafite Sóbrio` default & `Claro`).
final class AppTheme {
  const AppTheme._();

  static ThemeData dark({bool highContrast = false}) =>
      CntTheme.dark(highContrast: highContrast);
  static ThemeData light({bool highContrast = false}) =>
      CntTheme.light(highContrast: highContrast);
}
