import 'package:comprei_no_topo_app/core/theme/app_semantic_colors.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Legacy Typography helper aligned to Onda 1 (`IBM Plex Sans` + `tabularFigures()`).
///
/// ZERO `GoogleFonts.*()` calls at runtime — reuses the cached `CntTheme.sansFontFamily`.
final class AppTypography {
  const AppTypography._();

  static const List<FontFeature> tabularFeatures = CntTheme.tabular;

  static TextTheme buildTextTheme(AppSemanticColors colors) {
    final sans = CntTheme.sansFontFamily;
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: sans,
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 1.12,
        letterSpacing: -1.08,
        color: colors.textPrimary,
        fontFeatures: tabularFeatures,
      ),
      headlineSmall: TextStyle(
        fontFamily: sans,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.27,
        letterSpacing: -0.33,
        color: colors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: sans,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: colors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: sans,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: colors.textPrimary,
      ),
      bodySmall: TextStyle(
        fontFamily: sans,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: colors.textSecondary,
      ),
      labelMedium: TextStyle(
        fontFamily: sans,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: colors.textSecondary,
      ),
      labelSmall: TextStyle(
        fontFamily: sans,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: colors.textSecondary,
      ),
    );
  }

  /// Tabular numeric style (`IBM Plex Sans` + `FontFeature.tabularFigures()`).
  /// Never calls `GoogleFonts.*()` inside `build()`.
  static TextStyle mono({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: CntTheme.sansFontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: tabularFeatures,
    );
  }
}
