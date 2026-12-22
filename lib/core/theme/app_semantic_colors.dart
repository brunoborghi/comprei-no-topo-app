import 'package:material_ui/material_ui.dart';

/// Design tokens mapped from `openspec/contracts/design-tokens.json` (v3.0.0).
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

  /// Grafite Sóbrio (Default)
  static const AppSemanticColors dark = AppSemanticColors(
    canvas: Color(0xFF101114),
    bg: Color(0xFF101114),
    surface: Color(0xFF16171C),
    card: Color(0xFF1C1D24),
    elevated: Color(0xFF262830),
    sidebar: Color(0xFF0C0D10),
    sidebarElevated: Color(0xFF1C1D24),
    sidebarText: Color(0xFFF4F4F5),
    sidebarMuted: Color(0xFFB4B4BE),
    sidebarBorder: Color(0x14FFFFFF),
    primary: Color(0xFFA78BFA),
    primaryHover: Color(0xFFC4B5FD),
    primarySoft: Color(0x29A78BFA),
    onPrimary: Color(0xFF101114),
    accent: Color(0xFFC4B5FD),
    info: Color(0xFF38BDF8),
    infoSoft: Color(0x2138BDF8),
    positive: Color(0xFF34D399),
    positiveSoft: Color(0x1F34D399),
    negative: Color(0xFFFB7185),
    negativeSoft: Color(0x1FFB7185),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0x1FFBBF24),
    textPrimary: Color(0xFFF4F4F5),
    textSecondary: Color(0xFFB4B4BE),
    borderSubtle: Color(0x1AFFFFFF),
    borderStrong: Color(0x38FFFFFF),
    heat0: Color(0xFF16171C),
    heat1: Color(0xFF24252E),
    heat2: Color(0xFF3A2A5C),
    heat3: Color(0xFF5B3A9A),
    heat4: Color(0xFF7C4FD4),
    heat5: Color(0xFFC4B5FD),
    heat1Text: Color(0xFFF4F4F5),
    heat2Text: Color(0xFFF4F4F5),
    heat3Text: Color(0xFFF4F4F5),
    heat4Text: Color(0xFFFFFFFF),
    heat5Text: Color(0xFF101114),
  );

  /// Papel Quente
  static const AppSemanticColors light = AppSemanticColors(
    canvas: Color(0xFFF4F1EA),
    bg: Color(0xFFF4F1EA),
    surface: Color(0xFFFBF8F2),
    card: Color(0xFFFFFCF7),
    elevated: Color(0xFFEBE6DC),
    sidebar: Color(0xFF16141A),
    sidebarElevated: Color(0xFF221F28),
    sidebarText: Color(0xFFF4F4F5),
    sidebarMuted: Color(0xFFB4B4BE),
    sidebarBorder: Color(0x14FFFFFF),
    primary: Color(0xFF5B2BB8),
    primaryHover: Color(0xFF4C2399),
    primarySoft: Color(0x1A5B2BB8),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFF5B2BB8),
    info: Color(0xFF0369A1),
    infoSoft: Color(0x170369A1),
    positive: Color(0xFF047857),
    positiveSoft: Color(0x17047857),
    negative: Color(0xFFBE123C),
    negativeSoft: Color(0x17BE123C),
    warning: Color(0xFFB45309),
    warningSoft: Color(0x1AB45309),
    textPrimary: Color(0xFF1C1915),
    textSecondary: Color(0xFF5C564E),
    borderSubtle: Color(0x1F1C1915),
    borderStrong: Color(0x3D1C1915),
    heat0: Color(0xFFEBE6DC),
    heat1: Color(0xFFDDD4F0),
    heat2: Color(0xFFC4B5FD),
    heat3: Color(0xFFA78BFA),
    heat4: Color(0xFF7C3AED),
    heat5: Color(0xFF5B2BB8),
    heat1Text: Color(0xFF1C1915),
    heat2Text: Color(0xFF1C1915),
    heat3Text: Color(0xFF1C1915),
    heat4Text: Color(0xFFFFFFFF),
    heat5Text: Color(0xFFFFFFFF),
  );

  static final AppSemanticColors darkHighContrast = dark.copyWith(
    sidebarMuted: const Color(0xFFE8E8EE),
    textSecondary: const Color(0xFFE8E8EE),
    borderSubtle: const Color(0x52FFFFFF),
    borderStrong: const Color(0x85FFFFFF),
    sidebarBorder: const Color(0x52FFFFFF),
  );

  static final AppSemanticColors lightHighContrast = light.copyWith(
    sidebarMuted: const Color(0xFFE8E8EE),
    textSecondary: const Color(0xFF2F2B26),
    borderSubtle: const Color(0x5C1C1915),
    borderStrong: const Color(0x8F1C1915),
    sidebarBorder: const Color(0x52FFFFFF),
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
