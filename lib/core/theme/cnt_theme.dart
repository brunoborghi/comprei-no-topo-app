import 'package:comprei_no_topo_app/core/theme/app_semantic_colors.dart';
import 'package:material_ui/material_ui.dart';

part 'cnt_action_styles.dart';
part 'cnt_interactive_theme.dart';

abstract final class CntRadius {
  static const compact = 6.0;
  static const control = 8.0;
  static const panel = 10.0;
  static const card = 14.0;
  static const overlay = 18.0;
  static const smallCorners = BorderRadius.all(Radius.circular(compact));
  static const controls = BorderRadius.all(Radius.circular(control));
  static const panels = BorderRadius.all(Radius.circular(panel));
  static const cards = BorderRadius.all(Radius.circular(card));
  static const dialogs = BorderRadius.all(Radius.circular(overlay));
  static const sheets = BorderRadius.vertical(top: Radius.circular(overlay));
  static const fields = panels;
}

/// Official Design Tokens for Comprei no Topo (Flutter Android, iOS & Web).
/// Published from Flutter into `openspec/contracts/design-tokens.json`.
///
/// Key guarantees:
/// 1. 100% `IBM Plex Sans` + `FontFeature.tabularFigures()` for ALL KPIs, tables,
///    prices, percentages, and legends. `IBM Plex Mono` is ONLY for `kbdShortcut` (`⌘K`).
/// 2. Zero `GoogleFonts.*()` calls inside `Widget.build()` — all themes and
///    `CntTextStyles` are statically cached.
/// 3. Primary CTA contrast WCAG AA: `#7C3AED` + `#FFFFFF` in Dark (`#5B2BB8` in Light).
@immutable
class CntColors extends ThemeExtension<CntColors> {
  const CntColors({
    required this.canvas,
    required this.surface,
    required this.card,
    required this.elevated,
    required this.fieldWell,
    required this.sidebar,
    required this.chrome,
    required this.chromeText,
    required this.chromeMuted,
    required this.chromeAccent,
    required this.chromeElevated,
    required this.chromeBorder,
    required this.chromeButtonBg,
    required this.primary,
    required this.primaryButtonBg,
    required this.primaryButtonFg,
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
    required this.focus,
    required this.heatLevels,
    this.highContrast = false,
  });

  final Color canvas;
  final Color surface;
  final Color card;
  final Color elevated;
  final Color fieldWell;
  final Color sidebar;
  final Color chrome;
  final Color chromeText;
  final Color chromeMuted;
  final Color chromeAccent;
  final Color chromeElevated;
  final Color chromeBorder;
  final Color chromeButtonBg;
  final Color primary;
  final Color primaryButtonBg;
  final Color primaryButtonFg;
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
  final Color focus;
  final List<Color> heatLevels;
  final bool highContrast;

  /// Harmonized asset class palette (Obsidian Dark default).
  /// For theme-aware charts, prefer `context.cnt.assetClassColor(label)`.
  static const Map<String, Color> assetClassColors = {
    'Ações BR': Color(0xFFA78BFA),
    'FIIs': Color(0xFF2DD4BF),
    'BDRs': Color(0xFF38BDF8),
    'Stocks EUA': Color(0xFF60A5FA),
    'Cripto': Color(0xFFF97316),
    'Tesouro': Color(0xFFF59E0B),
    'Renda Fixa': Color(0xFF818CF8),
    'Previdência / Outros': Color(0xFFFB7185),
    'Outros Ativos': Color(0xFFFB7185),
  };

  /// Harmonized asset class palette calibrated for Editorial Light surfaces.
  static const Map<String, Color> lightAssetClassColors = {
    'Ações BR': Color(0xFF6D28D9),
    'FIIs': Color(0xFF0D9488),
    'BDRs': Color(0xFF0284C7),
    'Stocks EUA': Color(0xFF2563EB),
    'Cripto': Color(0xFFEA580C),
    'Tesouro': Color(0xFFD97706),
    'Renda Fixa': Color(0xFF4F46E5),
    'Previdência / Outros': Color(0xFFE11D48),
    'Outros Ativos': Color(0xFFE11D48),
  };

  /// Chart benchmark palette calibrated for Obsidian Dark.
  static const Color chartPortfolioLine = Color(0xFFA78BFA);
  static const Color chartPortfolioFill = chartPortfolioLine;
  static const Color benchmarkCdi = Color(0xFF2DD4BF);
  static const Color benchmarkIpca = Color(0xFFF59E0B);
  static const Color benchmarkIbov = Color(0xFFFFA579);
  static const Color benchmarkIfix = Color(0xFFFB7185);
  static const Color benchmarkSp500 = Color(0xFF60A5FA);
  static const Color benchmarkNasdaq = Color(0xFFE879F9);
  static const Color benchmarkDow = Color(0xFFA3E635);
  static const Color benchmarkFtse = Color(0xFF22D3EE);
  static const Color benchmarkNikkei = Color(0xFFFDE047);
  static const Color benchmarkDax = Color(0xFFB9C7DC);

  /// Returns whether this token set represents the sober graphite dark theme.
  bool get isDarkPalette => canvas.computeLuminance() < 0.25;

  /// Theme-calibrated asset class color harmonized with Obsidian Violet.
  Color assetClassColor(String label) {
    final map = isDarkPalette ? assetClassColors : lightAssetClassColors;
    return map[label] ?? primary;
  }

  /// Theme-calibrated benchmark series color harmonized with Obsidian Violet.
  Color benchmarkColor(String key) {
    final dark = isDarkPalette;
    return switch (key.toLowerCase()) {
      'cdi' => dark ? benchmarkCdi : const Color(0xFF0D9488),
      'ipca' => dark ? benchmarkIpca : const Color(0xFFD97706),
      'ibov' => dark ? benchmarkIbov : const Color(0xFF9F4800),
      'ifix' => dark ? benchmarkIfix : const Color(0xFFE11D48),
      'sp500' || 's&p 500' => dark ? benchmarkSp500 : const Color(0xFF2563EB),
      'nasdaq' => dark ? benchmarkNasdaq : const Color(0xFFA21CAF),
      'dow' => dark ? benchmarkDow : const Color(0xFF4D7C0F),
      'ftse' => dark ? benchmarkFtse : const Color(0xFF0E7490),
      'nikkei' => dark ? benchmarkNikkei : const Color(0xFF927000),
      'dax' => dark ? benchmarkDax : const Color(0xFF475569),
      _ => primary,
    };
  }

  /// BrandMark gradient & peak dot tokens matching `DesignSystem.tsx`.
  static const Color brandGradStart = Color(0xFF8B5CF6);
  static const Color brandGradEnd = Color(0xFF5B21B6);
  static const Color brandPeakDot = Color(0xFFE9D5FF);
  static const Color brandSunGlowLight = Color(0xFFFFF6DA);

  /// TradingView indicator dot colors matching `LiveMarketView.tsx`.
  static const Map<String, Color> tvIndicatorDotColors = {
    'volume': Color(0xFF94A3B8),
    'ema9': Color(0xFFF59E0B),
    'ema21': Color(0xFF38BDF8),
    'sma50': Color(0xFFA855F7),
    'sma200': Color(0xFFFB7185),
    'bollinger': Color(0xFF6366F1),
    'rsi': Color(0xFF9D7BFF),
    'macd': Color(0xFF34D399),
  };

  /// Grafite Sóbrio — default dark theme.
  static const CntColors dark = CntColors(
    canvas: Color(0xFF101114),
    surface: Color(0xFF16171C),
    card: Color(0xFF1C1D24),
    elevated: Color(0xFF20212A),
    fieldWell: Color(0xFF0C0D10),
    sidebar: Color(0xFF0C0D10),
    chrome: Color(0xFF0C0D10),
    chromeText: Color(0xFFF4F4F5),
    chromeMuted: Color(0xFFB4B4BE),
    chromeAccent: Color(0xFFC4B5FD),
    chromeElevated: Color(0xFF1C1D24),
    chromeBorder: Color(0x14FFFFFF),
    chromeButtonBg: Color(0xFF7C3AED),
    primary: Color(0xFFA78BFA),
    primaryButtonBg: Color(0xFF7C3AED),
    primaryButtonFg: Color(0xFFFFFFFF),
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
    focus: Color(0xFFC4B5FD),
    heatLevels: [
      Color(0xFF16171C),
      Color(0xFF24252E),
      Color(0xFF3A2A5C),
      Color(0xFF5B3A9A),
      Color(0xFF7C4FD4),
      Color(0xFFC4B5FD),
    ],
  );

  /// Claro — white page and header with graphite navigation.
  static const CntColors light = CntColors(
    canvas: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    elevated: Color(0xFFF8F8FB),
    fieldWell: Color(0xFFFAFAFC),
    sidebar: Color(0xFF16141A),
    chrome: Color(0xFF16141A),
    chromeText: Color(0xFFF4F4F5),
    chromeMuted: Color(0xFFB4B4BE),
    chromeAccent: Color(0xFFC4B5FD),
    chromeElevated: Color(0xFF221F28),
    chromeBorder: Color(0x14FFFFFF),
    chromeButtonBg: Color(0xFF7C3AED),
    primary: Color(0xFF5B2BB8),
    primaryButtonBg: Color(0xFF5B2BB8),
    primaryButtonFg: Color(0xFFFFFFFF),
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
    focus: Color(0xFF5B2BB8),
    heatLevels: [
      Color(0xFFEBE6DC),
      Color(0xFFDDD4F0),
      Color(0xFFC4B5FD),
      Color(0xFFA78BFA),
      Color(0xFF7C3AED),
      Color(0xFF5B2BB8),
    ],
  );

  static final CntColors darkHighContrast = dark.copyWith(
    textSecondary: const Color(0xFFE8E8EE),
    chromeMuted: const Color(0xFFE8E8EE),
    borderSubtle: const Color(0x52FFFFFF),
    borderStrong: const Color(0x85FFFFFF),
    chromeBorder: const Color(0x52FFFFFF),
    focus: const Color(0xFFE9D5FF),
    highContrast: true,
  );

  static final CntColors lightHighContrast = light.copyWith(
    textSecondary: const Color(0xFF2F2B26),
    chromeMuted: const Color(0xFFE8E8EE),
    borderSubtle: const Color(0x5C1C1915),
    borderStrong: const Color(0x8F1C1915),
    chromeBorder: const Color(0x52FFFFFF),
    focus: const Color(0xFF3B1A7A),
    highContrast: true,
  );

  @override
  CntColors copyWith({
    Color? canvas,
    Color? surface,
    Color? card,
    Color? elevated,
    Color? fieldWell,
    Color? sidebar,
    Color? chrome,
    Color? chromeText,
    Color? chromeMuted,
    Color? chromeAccent,
    Color? chromeElevated,
    Color? chromeBorder,
    Color? chromeButtonBg,
    Color? primary,
    Color? primaryButtonBg,
    Color? primaryButtonFg,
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
    Color? focus,
    List<Color>? heatLevels,
    bool? highContrast,
  }) {
    return CntColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      elevated: elevated ?? this.elevated,
      fieldWell: fieldWell ?? this.fieldWell,
      sidebar: sidebar ?? this.sidebar,
      chrome: chrome ?? this.chrome,
      chromeText: chromeText ?? this.chromeText,
      chromeMuted: chromeMuted ?? this.chromeMuted,
      chromeAccent: chromeAccent ?? this.chromeAccent,
      chromeElevated: chromeElevated ?? this.chromeElevated,
      chromeBorder: chromeBorder ?? this.chromeBorder,
      chromeButtonBg: chromeButtonBg ?? this.chromeButtonBg,
      primary: primary ?? this.primary,
      primaryButtonBg: primaryButtonBg ?? this.primaryButtonBg,
      primaryButtonFg: primaryButtonFg ?? this.primaryButtonFg,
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
      focus: focus ?? this.focus,
      heatLevels: heatLevels ?? this.heatLevels,
      highContrast: highContrast ?? this.highContrast,
    );
  }

  @override
  CntColors lerp(ThemeExtension<CntColors>? other, double t) {
    if (other is! CntColors) return this;
    return CntColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      fieldWell: Color.lerp(fieldWell, other.fieldWell, t)!,
      sidebar: Color.lerp(sidebar, other.sidebar, t)!,
      chrome: Color.lerp(chrome, other.chrome, t)!,
      chromeText: Color.lerp(chromeText, other.chromeText, t)!,
      chromeMuted: Color.lerp(chromeMuted, other.chromeMuted, t)!,
      chromeAccent: Color.lerp(chromeAccent, other.chromeAccent, t)!,
      chromeElevated: Color.lerp(chromeElevated, other.chromeElevated, t)!,
      chromeBorder: Color.lerp(chromeBorder, other.chromeBorder, t)!,
      chromeButtonBg: Color.lerp(chromeButtonBg, other.chromeButtonBg, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryButtonBg: Color.lerp(primaryButtonBg, other.primaryButtonBg, t)!,
      primaryButtonFg: Color.lerp(primaryButtonFg, other.primaryButtonFg, t)!,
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
      focus: Color.lerp(focus, other.focus, t)!,
      highContrast: t < 0.5 ? highContrast : other.highContrast,
      heatLevels: [
        for (var i = 0; i < heatLevels.length; i++)
          Color.lerp(heatLevels[i], other.heatLevels[i], t)!,
      ],
    );
  }
}

/// Pre-computed Typography Extension (ZERO `GoogleFonts.*()` calls inside `build()`).
/// Uses `IBM Plex Sans` + `FontFeature.tabularFigures()` for ALL KPIs, values, and tables.
@immutable
class CntTextStyles extends ThemeExtension<CntTextStyles> {
  const CntTextStyles({
    required this.pageTitle,
    required this.headerTitle,
    required this.sectionTitle,
    required this.kpiValue,
    required this.kpiValueSm,
    required this.body,
    required this.bodySemiBold,
    required this.tableValue,
    required this.label,
    required this.labelSemiBold,
    required this.micro,
    required this.bottomBarLabel,
    required this.chartAxis,
    required this.kbdShortcut,
  });

  final TextStyle pageTitle;
  final TextStyle headerTitle;
  final TextStyle sectionTitle;
  final TextStyle kpiValue;
  final TextStyle kpiValueSm;
  final TextStyle body;
  final TextStyle bodySemiBold;
  final TextStyle tableValue;
  final TextStyle label;
  final TextStyle labelSemiBold;
  final TextStyle micro;
  final TextStyle bottomBarLabel;
  final TextStyle chartAxis;

  /// ONLY place using `IBM Plex Mono` in Flutter UI (`⌘K` shortcut hint).
  final TextStyle kbdShortcut;

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  factory CntTextStyles.fromColors(
    CntColors c, {
    required String? sansFamily,
    required String? monoFamily,
    bool isMobile = false,
  }) {
    return CntTextStyles(
      pageTitle: TextStyle(
        fontFamily: sansFamily,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        color: c.textPrimary,
      ),
      headerTitle: TextStyle(
        fontFamily: sansFamily,
        fontSize: isMobile ? 20 : 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        color: c.textPrimary,
      ),
      sectionTitle: TextStyle(
        fontFamily: sansFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: c.textPrimary,
      ),
      kpiValue: TextStyle(
        fontFamily: sansFamily,
        fontSize: isMobile ? 24 : 28,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
        fontFeatures: tabular,
        color: c.textPrimary,
      ),
      kpiValueSm: TextStyle(
        fontFamily: sansFamily,
        fontSize: isMobile ? 24 : 28,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        fontFeatures: tabular,
        color: c.textPrimary,
      ),
      body: TextStyle(
        fontFamily: sansFamily,
        fontSize: isMobile ? 16 : 15,
        fontWeight: FontWeight.w400,
        color: c.textPrimary,
      ),
      bodySemiBold: TextStyle(
        fontFamily: sansFamily,
        fontSize: isMobile ? 16 : 15,
        fontWeight: FontWeight.w600,
        color: c.textPrimary,
      ),
      tableValue: TextStyle(
        fontFamily: sansFamily,
        fontSize: isMobile ? 16 : 15,
        fontWeight: FontWeight.w600,
        fontFeatures: tabular,
        color: c.textPrimary,
      ),
      label: TextStyle(
        fontFamily: sansFamily,
        fontSize: isMobile ? 14 : 13,
        fontWeight: FontWeight.w400,
        color: c.textSecondary,
      ),
      labelSemiBold: TextStyle(
        fontFamily: sansFamily,
        fontSize: isMobile ? 14 : 13,
        fontWeight: FontWeight.w600,
        fontFeatures: tabular,
        color: c.textPrimary,
      ),
      micro: TextStyle(
        fontFamily: sansFamily,
        fontSize: isMobile ? 14 : 12,
        fontWeight: FontWeight.w500,
        fontFeatures: tabular,
        color: c.textSecondary,
      ),
      bottomBarLabel: TextStyle(
        fontFamily: sansFamily,
        fontSize: 13,
        height: 1.0,
        fontWeight: FontWeight.w500,
        color: c.chromeMuted,
      ),
      chartAxis: TextStyle(
        fontFamily: sansFamily,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        fontFeatures: tabular,
        color: c.textSecondary,
      ),
      kbdShortcut: TextStyle(
        fontFamily: monoFamily,
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: c.chromeMuted,
      ),
    );
  }

  @override
  CntTextStyles copyWith() => this;

  @override
  CntTextStyles lerp(ThemeExtension<CntTextStyles>? other, double t) =>
      t < 0.5 ? this : (other as CntTextStyles? ?? this);
}

@immutable
class CntDensity extends ThemeExtension<CntDensity> {
  const CntDensity({this.compact = false});

  final bool compact;

  double get cardPadding => compact ? 12 : 16;
  double get sectionPadding => compact ? 16 : 24;
  double get rowMinHeight => compact ? 44 : 52;
  double get listGap => compact ? 6 : 10;

  @override
  CntDensity copyWith({bool? compact}) =>
      CntDensity(compact: compact ?? this.compact);

  @override
  CntDensity lerp(ThemeExtension<CntDensity>? other, double t) {
    if (other is! CntDensity) return this;
    return t < 0.5 ? this : other;
  }
}

extension CntThemeContext on BuildContext {
  CntColors get cnt => Theme.of(this).extension<CntColors>() ?? CntColors.dark;

  CntDensity get cntDensity =>
      Theme.of(this).extension<CntDensity>() ?? const CntDensity();

  /// Returns pre-computed responsive typography (`mobile` profile on `< 768px`,
  /// desktop profile on `>= 768px`). Zero runtime font allocations.
  CntTextStyles get cntText {
    final colors = cnt;
    final isMobile = MediaQuery.sizeOf(this).width < 768;
    return CntTheme.textStylesFor(colors, isMobile: isMobile);
  }

  /// Desktop text styles for the active brightness, used by catalog stories.
  CntTextStyles get cntDesktopText {
    return Theme.of(this).brightness == Brightness.dark
        ? CntTheme.darkTextStyles
        : CntTheme.lightTextStyles;
  }
}

final class CntTheme {
  const CntTheme._();

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static ThemeData? _darkCache;
  static ThemeData? _lightCache;
  static ThemeData? _darkHighContrastCache;
  static ThemeData? _lightHighContrastCache;
  static CntTextStyles? _darkTextsCache;
  static CntTextStyles? _lightTextsCache;
  static CntTextStyles? _darkMobileTextsCache;
  static CntTextStyles? _lightMobileTextsCache;
  static CntTextStyles? _darkHighContrastTextsCache;
  static CntTextStyles? _lightHighContrastTextsCache;
  static CntTextStyles? _darkHighContrastMobileTextsCache;
  static CntTextStyles? _lightHighContrastMobileTextsCache;
  // Bundled, weight-specific IBM Plex assets registered in pubspec.yaml.
  // No asynchronous font fetch or font-change notification during builds.
  static String? get sansFontFamily => 'IBM Plex Sans';

  static String? get monoFontFamily => 'IBM Plex Mono';

  static CntTextStyles get darkTextStyles =>
      _darkTextsCache ??= CntTextStyles.fromColors(
        CntColors.dark,
        sansFamily: sansFontFamily,
        monoFamily: monoFontFamily,
      );

  static CntTextStyles get lightTextStyles =>
      _lightTextsCache ??= CntTextStyles.fromColors(
        CntColors.light,
        sansFamily: sansFontFamily,
        monoFamily: monoFontFamily,
      );

  static CntTextStyles get darkMobileTextStyles =>
      _darkMobileTextsCache ??= CntTextStyles.fromColors(
        CntColors.dark,
        sansFamily: sansFontFamily,
        monoFamily: monoFontFamily,
        isMobile: true,
      );

  static CntTextStyles get lightMobileTextStyles =>
      _lightMobileTextsCache ??= CntTextStyles.fromColors(
        CntColors.light,
        sansFamily: sansFontFamily,
        monoFamily: monoFontFamily,
        isMobile: true,
      );

  static CntTextStyles get darkHighContrastTextStyles =>
      _darkHighContrastTextsCache ??= CntTextStyles.fromColors(
        CntColors.darkHighContrast,
        sansFamily: sansFontFamily,
        monoFamily: monoFontFamily,
      );

  static CntTextStyles get lightHighContrastTextStyles =>
      _lightHighContrastTextsCache ??= CntTextStyles.fromColors(
        CntColors.lightHighContrast,
        sansFamily: sansFontFamily,
        monoFamily: monoFontFamily,
      );

  static CntTextStyles get darkHighContrastMobileTextStyles =>
      _darkHighContrastMobileTextsCache ??= CntTextStyles.fromColors(
        CntColors.darkHighContrast,
        sansFamily: sansFontFamily,
        monoFamily: monoFontFamily,
        isMobile: true,
      );

  static CntTextStyles get lightHighContrastMobileTextStyles =>
      _lightHighContrastMobileTextsCache ??= CntTextStyles.fromColors(
        CntColors.lightHighContrast,
        sansFamily: sansFontFamily,
        monoFamily: monoFontFamily,
        isMobile: true,
      );

  static CntTextStyles textStylesFor(
    CntColors colors, {
    required bool isMobile,
  }) {
    if (colors.highContrast) {
      if (colors.isDarkPalette) {
        return isMobile
            ? darkHighContrastMobileTextStyles
            : darkHighContrastTextStyles;
      }
      return isMobile
          ? lightHighContrastMobileTextStyles
          : lightHighContrastTextStyles;
    }
    if (colors.isDarkPalette) {
      return isMobile ? darkMobileTextStyles : darkTextStyles;
    }
    return isMobile ? lightMobileTextStyles : lightTextStyles;
  }

  /// Pre-computed tabular numeric style (`IBM Plex Sans` + `tabularFigures()`).
  /// ZERO `GoogleFonts.*()` calls on rebuilds!
  static TextStyle monoNum({
    required Color color,
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w600,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: sansFontFamily,
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      fontFeatures: tabular,
    );
  }

  /// Cached ThemeData instances — zero re-allocation on rebuilds.
  static ThemeData dark({bool highContrast = false}) {
    if (highContrast) {
      return _darkHighContrastCache ??= _build(
        Brightness.dark,
        CntColors.darkHighContrast,
        AppSemanticColors.darkHighContrast,
        darkHighContrastTextStyles,
      );
    }
    return _darkCache ??= _build(
      Brightness.dark,
      CntColors.dark,
      AppSemanticColors.dark,
      darkTextStyles,
    );
  }

  static ThemeData light({bool highContrast = false}) {
    if (highContrast) {
      return _lightHighContrastCache ??= _build(
        Brightness.light,
        CntColors.lightHighContrast,
        AppSemanticColors.lightHighContrast,
        lightHighContrastTextStyles,
      );
    }
    return _lightCache ??= _build(
      Brightness.light,
      CntColors.light,
      AppSemanticColors.light,
      lightTextStyles,
    );
  }

  static ThemeData withDensity(
    ThemeData theme, {
    required bool compact,
    double? viewportWidth,
  }) {
    final extensions = theme.extensions.values
        .where((extension) => extension is! CntDensity)
        .toList();
    final colors =
        theme.extension<CntColors>() ??
        (theme.brightness == Brightness.dark
            ? CntColors.dark
            : CntColors.light);
    final text = textStylesFor(colors, isMobile: false);
    return theme.copyWith(
      snackBarTheme: viewportWidth != null && viewportWidth >= 640
          ? theme.snackBarTheme.copyWith(width: 536)
          : theme.snackBarTheme,
      filledButtonTheme: FilledButtonThemeData(
        style: CntActionStyles._style(
          colors,
          text,
          CntActionKind.primary,
          compact: compact,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: CntActionStyles._style(
          colors,
          text,
          CntActionKind.secondary,
          compact: compact,
        ),
      ),
      extensions: [
        ...extensions,
        CntDensity(compact: compact),
      ],
    );
  }

  static ThemeData _build(
    Brightness brightness,
    CntColors c,
    AppSemanticColors semantic,
    CntTextStyles texts,
  ) {
    final baseText =
        (brightness == Brightness.dark
                ? ThemeData.dark().textTheme
                : ThemeData.light().textTheme)
            .apply(
              fontFamily: sansFontFamily,
              bodyColor: c.textPrimary,
              displayColor: c.textPrimary,
            );

    OutlineInputBorder fieldBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: CntRadius.fields,
          borderSide: BorderSide(color: color, width: width),
        );
    Color fieldInk(Set<WidgetState> states) {
      if (states.contains(WidgetState.error)) return c.negative;
      if (states.contains(WidgetState.focused)) return c.primary;
      return c.textSecondary;
    }

    // Keep a 2 dp keyboard focus indicator independent of the ink response.
    ButtonStyle action(CntActionKind kind) =>
        CntActionStyles._style(c, texts, kind);

    final controls = _CntInteractiveTheme(c, texts);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: c.canvas,
      canvasColor: c.canvas,
      hoverColor: c.primary.withValues(alpha: .065),
      focusColor: c.focus.withValues(alpha: c.highContrast ? .32 : .16),
      highlightColor: c.primary.withValues(alpha: .1),
      snackBarTheme: controls.snackBar,
      tooltipTheme: controls.tooltip,
      datePickerTheme: controls.calendar,
      scrollbarTheme: controls.scrollbar,
      checkboxTheme: controls.checkbox,
      radioTheme: controls.radio,
      switchTheme: controls.switches,
      expansionTileTheme: ExpansionTileThemeData(
        iconColor: c.primary,
        collapsedIconColor: c.textSecondary,
        textColor: c.textPrimary,
        collapsedTextColor: c.textPrimary,
        shape: const RoundedRectangleBorder(borderRadius: CntRadius.panels),
        collapsedShape: const RoundedRectangleBorder(
          borderRadius: CntRadius.panels,
        ),
      ),
      dividerColor: c.borderSubtle,
      splashFactory: NoSplash.splashFactory,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.primaryButtonBg,
        onPrimary: c.primaryButtonFg,
        secondary: c.accent,
        onSecondary: c.onPrimary,
        error: c.negative,
        onError: Colors.white,
        surface: c.card,
        onSurface: c.textPrimary,
        surfaceContainerHighest: c.elevated,
        outline: c.borderSubtle,
        outlineVariant: c.borderStrong,
      ),
      textTheme: baseText,
      extensions: [c, semantic, texts, const CntDensity()],
      // Neutralize generic Material 3 elevation & surfaceTint washes
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: c.chrome,
        foregroundColor: c.chromeText,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        minVerticalPadding: 8,
        horizontalTitleGap: 10,
        minLeadingWidth: 24,
        iconColor: c.textSecondary,
        selectedColor: c.accent,
        selectedTileColor: c.primarySoft,
        titleTextStyle: texts.tableValue,
        subtitleTextStyle: texts.label.copyWith(
          fontFeatures: tabular,
          height: 1.35,
        ),
        shape: const RoundedRectangleBorder(borderRadius: CntRadius.panels),
      ),
      popupMenuTheme: PopupMenuThemeData(
        elevation: 0,
        position: PopupMenuPosition.under,
        menuPadding: const EdgeInsets.symmetric(vertical: 5),
        labelTextStyle: WidgetStatePropertyAll(texts.body),
        color: c.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: CntRadius.panels,
          side: BorderSide(color: c.borderStrong),
        ),
        textStyle: texts.body,
      ),
      iconButtonTheme: IconButtonThemeData(style: action(CntActionKind.icon)),
      textButtonTheme: TextButtonThemeData(style: action(CntActionKind.text)),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.card,
        elevation: 0,
        indicatorColor: c.primarySoft,
        indicatorShape: const RoundedRectangleBorder(
          borderRadius: CntRadius.controls,
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? c.primary
                : c.textSecondary,
            size: 20,
          ),
        ),
        height: 64,
        labelTextStyle: WidgetStatePropertyAll(texts.labelSemiBold),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: CntRadius.cards,
          side: BorderSide(color: c.borderSubtle, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: CntRadius.dialogs,
          side: BorderSide(color: c.borderStrong, width: 1),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: c.card,
        shape: const RoundedRectangleBorder(borderRadius: CntRadius.sheets),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.focus,
        selectionColor: c.primary.withValues(
          alpha: c.isDarkPalette ? .32 : .18,
        ),
        selectionHandleColor: c.primary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.fieldWell,
        hoverColor: c.primary.withValues(alpha: .035),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        hintStyle: texts.body.copyWith(color: c.textSecondary),
        labelStyle: texts.labelSemiBold,
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (states) => texts.bodySemiBold.copyWith(color: fieldInk(states)),
        ),
        prefixStyle: texts.labelSemiBold,
        suffixStyle: texts.labelSemiBold,
        prefixIconColor: WidgetStateColor.resolveWith(fieldInk),
        suffixIconColor: WidgetStateColor.resolveWith(fieldInk),
        helperStyle: texts.label,
        errorStyle: texts.label.copyWith(color: c.negative),
        errorMaxLines: 4,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        border: fieldBorder(c.borderStrong),
        enabledBorder: fieldBorder(c.borderStrong),
        disabledBorder: fieldBorder(
          c.highContrast ? c.borderStrong : c.borderSubtle,
        ),
        focusedBorder: fieldBorder(c.focus, 2),
        errorBorder: fieldBorder(c.negative, 1.5),
        focusedErrorBorder: fieldBorder(c.negative, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: action(CntActionKind.primary),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: action(CntActionKind.secondary),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        linearTrackColor: c.primarySoft,
        circularTrackColor: c.primarySoft,
        refreshBackgroundColor: c.card,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: c.primary,
        inactiveTrackColor: c.borderStrong,
        thumbColor: c.primary,
        overlayColor: c.primarySoft,
        // RoundedRectSliderTrackShape adds 2 dp on the filled side.
        // Keep both sides at the same weight, including discrete sliders.
        trackShape: const RectangularSliderTrackShape(),
        trackHeight: 2,
        thumbShape: const RoundSliderThumbShape(
          enabledThumbRadius: 6,
          elevation: 0,
          pressedElevation: 0,
        ),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
        tickMarkShape: SliderTickMarkShape.noTickMark,
      ),
      dividerTheme: DividerThemeData(
        color: c.borderSubtle,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
