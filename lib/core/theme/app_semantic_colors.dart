import 'package:material_ui/material_ui.dart';

/// Design tokens mapped 1:1 from `openspec/contracts/design-tokens.json` (v2.3.0).
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.canvas,
    required this.bg,
    required this.surface,
    required this.card,
    required this.elevated,
    required this.sidebar,
    required this.sidebarElevated,
    required this.sidebarText,
    required this.sidebarMuted,
    required this.sidebarBorder,
    required this.primary,
    required this.primaryHover,
    required this.primarySoft,
    required this.onPrimary,
    required this.accent,
    required this.info,
    required this.infoSoft,
    required this.positive,
    required this.positiveSoft,
    required this.negative,
    required this.negativeSoft,
    required this.warning,
    required this.warningSoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderSubtle,
    required this.borderStrong,
    required this.heat0,
    required this.heat1,
    required this.heat2,
    required this.heat3,
    required this.heat4,
    required this.heat5,
    required this.heat1Text,
    required this.heat2Text,
    required this.heat3Text,
    required this.heat4Text,
    required this.heat5Text,
  });

  final Color canvas;
  final Color bg;
  final Color surface;
  final Color card;
  final Color elevated;
  final Color sidebar;
  final Color sidebarElevated;
  final Color sidebarText;
  final Color sidebarMuted;
  final Color sidebarBorder;
  final Color primary;
  final Color primaryHover;
  final Color primarySoft;
  final Color onPrimary;
  final Color accent;
  final Color info;
  final Color infoSoft;
  final Color positive;
  final Color positiveSoft;
  final Color negative;
  final Color negativeSoft;
  final Color warning;
  final Color warningSoft;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderSubtle;
  final Color borderStrong;

  // Heatmap levels 0..5
  final Color heat0;
  final Color heat1;
  final Color heat2;
  final Color heat3;
  final Color heat4;
  final Color heat5;
  final Color heat1Text;
  final Color heat2Text;
  final Color heat3Text;
  final Color heat4Text;
  final Color heat5Text;

  /// Obsidian Escuro (Default)
  static const AppSemanticColors dark = AppSemanticColors(
    canvas: Color(0xFF120E20),
    bg: Color(0xFF120E20),
    surface: Color(0xFF161126),
    card: Color(0xFF1B152E),
    elevated: Color(0xFF241C3B),
    sidebar: Color(0xFF0E0B1A),
    sidebarElevated: Color(0xFF1B152E),
    sidebarText: Color(0xFFF7F5FF),
    sidebarMuted: Color(0xFF9E94BC),
    sidebarBorder: Color(0x0FFFFFFF), // rgba(255, 255, 255, 0.06)
    primary: Color(0xFF9D7BFF),
    primaryHover: Color(0xFFAE90FF),
    primarySoft: Color(0x249D7BFF), // rgba(157, 123, 255, 0.14)
    onPrimary: Color(0xFF120E20),
    accent: Color(0xFFC4B5FD),
    info: Color(0xFF38BDF8),
    infoSoft: Color(0x2138BDF8), // rgba(56, 189, 248, 0.13)
    positive: Color(0xFF34D399),
    positiveSoft: Color(0x1F34D399), // rgba(52, 211, 153, 0.12)
    negative: Color(0xFFFB7185),
    negativeSoft: Color(0x1FFB7185), // rgba(251, 113, 133, 0.12)
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0x1FFBBF24), // rgba(251, 191, 36, 0.12)
    textPrimary: Color(0xFFF7F5FF),
    textSecondary: Color(0xFFA99FC4),
    borderSubtle: Color(0x12FFFFFF), // rgba(255, 255, 255, 0.07)
    borderStrong: Color(0x2EFFFFFF), // rgba(255, 255, 255, 0.18)
    heat0: Color(0xFF171227),
    heat1: Color(0xFF2A2042),
    heat2: Color(0xFF3E2D66),
    heat3: Color(0xFF5D409B),
    heat4: Color(0xFF7E55CE),
    heat5: Color(0xFFB294FF),
    heat1Text: Color(0xFFF7F5FF),
    heat2Text: Color(0xFFF7F5FF),
    heat3Text: Color(0xFFF7F5FF),
    heat4Text: Color(0xFFFFFFFF),
    heat5Text: Color(0xFF120E20),
  );

  /// Editorial Claro
  static const AppSemanticColors light = AppSemanticColors(
    canvas: Color(0xFFF6F5FA),
    bg: Color(0xFFF6F5FA),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    elevated: Color(0xFFF2EFFA),
    sidebar: Color(0xFF141024),
    sidebarElevated: Color(0xFF211A36),
    sidebarText: Color(0xFFF7F5FF),
    sidebarMuted: Color(0xFFA99FC4),
    sidebarBorder: Color(0x12FFFFFF), // rgba(255, 255, 255, 0.07)
    primary: Color(0xFF6335C9),
    primaryHover: Color(0xFF5328B5),
    primarySoft: Color(0x176335C9), // rgba(99, 53, 201, 0.09)
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFF5933A6),
    info: Color(0xFF0369A1),
    infoSoft: Color(0x170369A1), // rgba(3, 105, 161, 0.09)
    positive: Color(0xFF047857),
    positiveSoft: Color(0x17047857), // rgba(4, 120, 87, 0.09)
    negative: Color(0xFFBE123C),
    negativeSoft: Color(0x17BE123C), // rgba(190, 18, 60, 0.09)
    warning: Color(0xFFB45309),
    warningSoft: Color(0x1AB45309), // rgba(180, 83, 9, 0.10)
    textPrimary: Color(0xFF141024),
    textSecondary: Color(0xFF5B5570),
    borderSubtle: Color(0x14141024), // rgba(20, 16, 36, 0.08)
    borderStrong: Color(0x2E141024), // rgba(20, 16, 36, 0.18)
    heat0: Color(0xFFF5F3FA),
    heat1: Color(0xFFECE4FC),
    heat2: Color(0xFFDACAFB),
    heat3: Color(0xFFB99CF5),
    heat4: Color(0xFF8E63DE),
    heat5: Color(0xFF6335C9),
    heat1Text: Color(0xFF141024),
    heat2Text: Color(0xFF141024),
    heat3Text: Color(0xFF141024),
    heat4Text: Color(0xFFFFFFFF),
    heat5Text: Color(0xFFFFFFFF),
  );

  @override
  AppSemanticColors copyWith({
    Color? canvas,
    Color? bg,
    Color? surface,
    Color? card,
    Color? elevated,
    Color? sidebar,
    Color? sidebarElevated,
    Color? sidebarText,
    Color? sidebarMuted,
    Color? sidebarBorder,
    Color? primary,
    Color? primaryHover,
    Color? primarySoft,
    Color? onPrimary,
    Color? accent,
    Color? info,
    Color? infoSoft,
    Color? positive,
    Color? positiveSoft,
    Color? negative,
    Color? negativeSoft,
    Color? warning,
    Color? warningSoft,
    Color? textPrimary,
    Color? textSecondary,
    Color? borderSubtle,
    Color? borderStrong,
    Color? heat0,
    Color? heat1,
    Color? heat2,
    Color? heat3,
    Color? heat4,
    Color? heat5,
    Color? heat1Text,
    Color? heat2Text,
    Color? heat3Text,
    Color? heat4Text,
    Color? heat5Text,
  }) {
    return AppSemanticColors(
      canvas: canvas ?? this.canvas,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      elevated: elevated ?? this.elevated,
      sidebar: sidebar ?? this.sidebar,
      sidebarElevated: sidebarElevated ?? this.sidebarElevated,
      sidebarText: sidebarText ?? this.sidebarText,
      sidebarMuted: sidebarMuted ?? this.sidebarMuted,
      sidebarBorder: sidebarBorder ?? this.sidebarBorder,
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      primarySoft: primarySoft ?? this.primarySoft,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      info: info ?? this.info,
      infoSoft: infoSoft ?? this.infoSoft,
      positive: positive ?? this.positive,
      positiveSoft: positiveSoft ?? this.positiveSoft,
      negative: negative ?? this.negative,
      negativeSoft: negativeSoft ?? this.negativeSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      heat0: heat0 ?? this.heat0,
      heat1: heat1 ?? this.heat1,
      heat2: heat2 ?? this.heat2,
      heat3: heat3 ?? this.heat3,
      heat4: heat4 ?? this.heat4,
      heat5: heat5 ?? this.heat5,
      heat1Text: heat1Text ?? this.heat1Text,
      heat2Text: heat2Text ?? this.heat2Text,
      heat3Text: heat3Text ?? this.heat3Text,
      heat4Text: heat4Text ?? this.heat4Text,
      heat5Text: heat5Text ?? this.heat5Text,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      sidebar: Color.lerp(sidebar, other.sidebar, t)!,
      sidebarElevated: Color.lerp(sidebarElevated, other.sidebarElevated, t)!,
      sidebarText: Color.lerp(sidebarText, other.sidebarText, t)!,
      sidebarMuted: Color.lerp(sidebarMuted, other.sidebarMuted, t)!,
      sidebarBorder: Color.lerp(sidebarBorder, other.sidebarBorder, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoSoft: Color.lerp(infoSoft, other.infoSoft, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      positiveSoft: Color.lerp(positiveSoft, other.positiveSoft, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      negativeSoft: Color.lerp(negativeSoft, other.negativeSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      heat0: Color.lerp(heat0, other.heat0, t)!,
      heat1: Color.lerp(heat1, other.heat1, t)!,
      heat2: Color.lerp(heat2, other.heat2, t)!,
      heat3: Color.lerp(heat3, other.heat3, t)!,
      heat4: Color.lerp(heat4, other.heat4, t)!,
      heat5: Color.lerp(heat5, other.heat5, t)!,
      heat1Text: Color.lerp(heat1Text, other.heat1Text, t)!,
      heat2Text: Color.lerp(heat2Text, other.heat2Text, t)!,
      heat3Text: Color.lerp(heat3Text, other.heat3Text, t)!,
      heat4Text: Color.lerp(heat4Text, other.heat4Text, t)!,
      heat5Text: Color.lerp(heat5Text, other.heat5Text, t)!,
    );
  }
}

extension AppSemanticColorsX on BuildContext {
  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.dark;
}
