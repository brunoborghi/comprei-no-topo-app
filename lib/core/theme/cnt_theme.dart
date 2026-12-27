import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_palette.dart';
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
/// 3. Todo par de texto e fundo é conferido por `tool/design/palette_check.dart`.
@immutable
class CntColors extends ThemeExtension<CntColors> {
  const CntColors({
    required this.canvas,
    required this.surface,
    required this.card,
    required this.elevated,
    required this.overlay,
    required this.fieldWell,
    required this.scrim,
    required this.chrome,
    required this.chromeText,
    required this.chromeMuted,
    required this.chromeFaint,
    required this.chromeElevated,
    required this.chromeBorder,
    required this.chromeActiveBg,
    required this.chromeActiveBar,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.textOnPrimary,
    required this.onPrimary,
    required this.borderFaint,
    required this.borderSubtle,
    required this.borderStrong,
    required this.borderControl,
    required this.hover,
    required this.pressed,
    required this.primary,
    required this.primaryHover,
    required this.primaryButtonBg,
    required this.primaryButtonHover,
    required this.primaryButtonPressed,
    required this.primarySoft,
    required this.primarySoftHover,
    required this.primaryBorder,
    required this.pin,
    required this.pinHalo,
    required this.topLevel,
    required this.positive,
    required this.positiveSoft,
    required this.negative,
    required this.negativeSoft,
    required this.dangerButtonBg,
    required this.dangerButtonHover,
    required this.warning,
    required this.warningSoft,
    required this.info,
    required this.infoSoft,
    required this.focus,
    required this.focusOnChrome,
    required this.selection,
    required this.assetClass,
    required this.benchmark,
    required this.sequential,
    required this.diverging,
    required this.gainLoss,
    this.highContrast = false,
  });

  /// Fundo da página e do cabeçalho.
  final Color canvas;

  /// Faixa agrupadora.
  final Color surface;

  /// Card e seção.
  final Color card;

  /// Card interno, trilho e linha em hover.
  final Color elevated;

  /// Camada flutuante.
  final Color overlay;

  /// Fundo de campo.
  final Color fieldWell;

  /// Véu atrás de camada.
  final Color scrim;

  /// Barra lateral e barra inferior.
  final Color chrome;
  final Color chromeText;
  final Color chromeMuted;
  final Color chromeFaint;
  final Color chromeElevated;
  final Color chromeBorder;

  /// Item ativo da moldura.
  final Color chromeActiveBg;

  /// Marca e ícone do item ativo da moldura.
  final Color chromeActiveBar;

  /// Valor e título.
  final Color textPrimary;

  /// Rótulo e apoio.
  final Color textSecondary;

  /// Data, unidade e eixo. Sobre [elevated], use [textSecondary].
  final Color textTertiary;

  /// Controle desabilitado, isento de contraste.
  final Color textDisabled;

  /// Texto no botão principal.
  final Color textOnPrimary;

  /// Tinta sobre [primary] e sobre cores de texto usadas como fundo.
  final Color onPrimary;

  /// Divisor interno e grade.
  final Color borderFaint;

  /// Contorno de card.
  final Color borderSubtle;

  /// Contorno de campo e de camada.
  final Color borderStrong;

  /// Contorno de controle que precisa de 3:1.
  final Color borderControl;

  /// Véu de hover em linha e item.
  final Color hover;

  /// Véu de pressão.
  final Color pressed;
  final Color primary;
  final Color primaryHover;
  final Color primaryButtonBg;
  final Color primaryButtonHover;
  final Color primaryButtonPressed;
  final Color primarySoft;
  final Color primarySoftHover;

  /// Borda do card em destaque.
  final Color primaryBorder;

  /// Alfinete de compra perto da máxima.
  final Color pin;
  final Color pinHalo;

  /// Nível do topo, tracejado.
  final Color topLevel;
  final Color positive;
  final Color positiveSoft;
  final Color negative;
  final Color negativeSoft;
  final Color dangerButtonBg;
  final Color dangerButtonHover;
  final Color warning;
  final Color warningSoft;
  final Color info;
  final Color infoSoft;
  final Color focus;
  final Color focusOnChrome;

  /// Seleção de texto.
  final Color selection;

  /// Cor de cada classe de ativo, pela ordem fixa de atribuição.
  final Map<String, Color> assetClass;

  /// Referências de mercado com cor própria. As demais usam [textSecondary].
  final Map<String, Color> benchmark;

  /// Intensidade, do menor para o maior.
  final List<Color> sequential;

  /// Desvio sem julgamento: turquesa, neutro, violeta.
  final List<Color> diverging;

  /// Resultado: rosa, neutro, verde. O número fica sempre visível.
  final List<Color> gainLoss;
  final bool highContrast;

  static const _otherClasses = 'Previdência / Outros';

  /// Brilho da arte de entrada, fora das rampas.
  static const summitGlow = Color(0xFFFFF6DA);

  /// Gradiente e ponto do logotipo. Não são usados fora da marca.
  static const Color brandGradStart = Color(0xFF8B5CF6);
  static const Color brandGradEnd = Color(0xFF5B21B6);
  static const Color brandPeakDot = Color(0xFFE9D5FF);

  Color get sidebar => chrome;
  Color get primaryButtonFg => textOnPrimary;
  Color get accent => focus;

  /// Returns whether this token set represents the dark theme.
  bool get isDarkPalette => canvas.computeLuminance() < 0.25;

  /// Cores do painel da marca e de `CntPinChart`, que são grafite nos dois
  /// temas.
  CntColors get graphite => isDarkPalette
      ? this
      : highContrast
      ? darkHighContrast
      : dark;

  /// Classe desconhecida recebe o cinza de "Previdência e outros".
  Color assetClassColor(String label) =>
      assetClass[label] ?? assetClass[_otherClasses]!;

  /// Cor da série de referência, pela chave ou pelo nome exibido.
  Color benchmarkColor(String key) {
    final id = key.toLowerCase();
    return benchmark[id == 's&p 500' ? 'sp500' : id] ?? textSecondary;
  }

  static Map<String, Color> _benchmarks(Map<String, Color> classes) => {
    'cdi': classes['FIIs']!,
    'ipca': classes['Tesouro']!,
    'ibov': classes['Cripto']!,
    'ifix': classes['ETFs']!,
    'sp500': classes['Stocks EUA']!,
  };

  static const Map<String, Color> _darkClasses = {
    'Ações BR': Color(0xFFAF97FF),
    'FIIs': Color(0xFF2BDAC1),
    'Stocks EUA': Color(0xFF93BEF5),
    'BDRs': Color(0xFF6EE4FF),
    'ETFs': Color(0xFFD789C6),
    'Cripto': Color(0xFFFC9252),
    'Tesouro': Color(0xFFF8C829),
    'Renda Fixa': Color(0xFFB2D18C),
    _otherClasses: Color(0xFF91919B),
  };

  static final CntColors dark = _dark();
  static CntColors _dark() {
    final primary = CntPalette.violet.dark[8],
        positive = CntPalette.green.dark[8],
        negative = CntPalette.rose.dark[8];
    final warning = CntPalette.amber.dark[8], info = CntPalette.sky.dark[8];
    return CntColors(
      canvas: CntPalette.neutral.dark[2],
      surface: CntPalette.neutral.dark[3],
      card: CntPalette.neutral.dark[4],
      elevated: CntPalette.neutral.dark[5],
      overlay: CntPalette.neutral.dark[6],
      fieldWell: CntPalette.neutral.dark[1],
      scrim: Colors.black.withValues(alpha: .55),
      chrome: CntPalette.neutral.dark[0],
      chromeText: CntPalette.neutral.dark[11],
      chromeMuted: CntPalette.neutral.dark[10],
      chromeFaint: CntPalette.neutral.dark[9],
      chromeElevated: CntPalette.neutral.dark[3],
      chromeBorder: Colors.white.withValues(alpha: .07),
      chromeActiveBg: primary.withValues(alpha: .14),
      chromeActiveBar: primary,
      textPrimary: CntPalette.neutral.dark[11],
      textSecondary: CntPalette.neutral.dark[10],
      textTertiary: CntPalette.neutral.dark[9],
      textDisabled: CntPalette.neutral.dark[8],
      textOnPrimary: Colors.white,
      onPrimary: CntPalette.neutral.dark[2],
      borderFaint: Colors.white.withValues(alpha: .07),
      borderSubtle: Colors.white.withValues(alpha: .12),
      borderStrong: Colors.white.withValues(alpha: .22),
      borderControl: Colors.white.withValues(alpha: .34),
      hover: Colors.white.withValues(alpha: .05),
      pressed: Colors.white.withValues(alpha: .09),
      primary: primary,
      primaryHover: CntPalette.violet.dark[9],
      primaryButtonBg: CntPalette.violet.dark[6],
      primaryButtonHover: CntPalette.violet.dark[7],
      primaryButtonPressed: const Color(0xFF6A2FD0),
      primarySoft: primary.withValues(alpha: .14),
      primarySoftHover: primary.withValues(alpha: .20),
      primaryBorder: primary.withValues(alpha: .32),
      pin: negative,
      pinHalo: negative.withValues(alpha: .18),
      topLevel: CntPalette.neutral.dark[11].withValues(alpha: .24),
      positive: positive,
      positiveSoft: positive.withValues(alpha: .14),
      negative: negative,
      negativeSoft: negative.withValues(alpha: .14),
      dangerButtonBg: CntPalette.rose.dark[6],
      dangerButtonHover: CntPalette.rose.dark[7],
      warning: warning,
      warningSoft: warning.withValues(alpha: .14),
      info: info,
      infoSoft: info.withValues(alpha: .14),
      focus: CntPalette.violet.dark[9],
      focusOnChrome: CntPalette.violet.dark[9],
      selection: primary.withValues(alpha: .28),
      assetClass: _darkClasses,
      benchmark: _benchmarks(_darkClasses),
      sequential: const [
        Color(0xFF252036),
        Color(0xFF3A3059),
        Color(0xFF534381),
        Color(0xFF705AAF),
        Color(0xFF8E73E0),
        Color(0xFFAF97FF),
        Color(0xFFD2C9FE),
      ],
      diverging: const [
        Color(0xFF4CD7C8),
        Color(0xFF38988D),
        Color(0xFF305C56),
        Color(0xFF2D2D34),
        Color(0xFF584987),
        Color(0xFF8667DB),
        Color(0xFFBAA8FE),
      ],
      gainLoss: const [
        Color(0xFFFF7686),
        Color(0xFF97464F),
        Color(0xFF4F2D2F),
        Color(0xFF28282F),
        Color(0xFF204C38),
        Color(0xFF288B63),
        Color(0xFF4BDBA0),
      ],
    );
  }

  static const Map<String, Color> _lightClasses = {
    'Ações BR': Color(0xFF5D25B8),
    'FIIs': Color(0xFF056D5F),
    'Stocks EUA': Color(0xFF3069B2),
    'BDRs': Color(0xFF2C8396),
    'ETFs': Color(0xFF9D268C),
    'Cripto': Color(0xFFB24B02),
    'Tesouro': Color(0xFFAB8704),
    'Renda Fixa': Color(0xFF5E7F50),
    _otherClasses: Color(0xFF8F9098),
  };

  static final CntColors light = _light();
  static CntColors _light() {
    final ink = CntPalette.neutral.light[11];
    final primary = CntPalette.violet.light[8],
        positive = CntPalette.green.light[8],
        negative = CntPalette.rose.light[8];
    final warning = CntPalette.amber.light[8], info = CntPalette.sky.light[8];
    return CntColors(
      canvas: CntPalette.neutral.light[1],
      surface: Colors.white,
      card: Colors.white,
      elevated: CntPalette.neutral.light[2],
      overlay: Colors.white,
      fieldWell: CntPalette.neutral.light[0],
      scrim: ink.withValues(alpha: .28),
      chrome: CntPalette.neutral.light[3],
      chromeText: CntPalette.neutral.light[11],
      chromeMuted: CntPalette.neutral.light[9],
      // Mais escuro que `textTertiary`: a moldura clara é mais escura que o card.
      chromeFaint: const Color(0xFF666770),
      chromeElevated: CntPalette.neutral.light[1],
      chromeBorder: ink.withValues(alpha: .10),
      chromeActiveBg: primary.withValues(alpha: .10),
      chromeActiveBar: primary,
      textPrimary: CntPalette.neutral.light[11],
      textSecondary: CntPalette.neutral.light[9],
      textTertiary: CntPalette.neutral.light[8],
      textDisabled: CntPalette.neutral.light[6],
      textOnPrimary: Colors.white,
      onPrimary: Colors.white,
      borderFaint: ink.withValues(alpha: .08),
      borderSubtle: ink.withValues(alpha: .14),
      borderStrong: ink.withValues(alpha: .26),
      borderControl: ink.withValues(alpha: .48),
      hover: ink.withValues(alpha: .04),
      pressed: ink.withValues(alpha: .08),
      primary: primary,
      primaryHover: CntPalette.violet.light[9],
      primaryButtonBg: CntPalette.violet.light[6],
      primaryButtonHover: CntPalette.violet.light[7],
      primaryButtonPressed: CntPalette.violet.light[9],
      primarySoft: primary.withValues(alpha: .09),
      primarySoftHover: primary.withValues(alpha: .14),
      primaryBorder: primary.withValues(alpha: .32),
      pin: negative,
      pinHalo: negative.withValues(alpha: .18),
      topLevel: ink.withValues(alpha: .30),
      positive: positive,
      positiveSoft: positive.withValues(alpha: .09),
      negative: negative,
      negativeSoft: negative.withValues(alpha: .09),
      dangerButtonBg: CntPalette.rose.light[6],
      dangerButtonHover: CntPalette.rose.light[7],
      warning: warning,
      warningSoft: warning.withValues(alpha: .10),
      info: info,
      infoSoft: info.withValues(alpha: .09),
      focus: CntPalette.violet.light[8],
      focusOnChrome: CntPalette.violet.light[8],
      selection: primary.withValues(alpha: .20),
      assetClass: _lightClasses,
      benchmark: _benchmarks(_lightClasses),
      sequential: const [
        Color(0xFFEFECFF),
        Color(0xFFD8D1FC),
        Color(0xFFBCB0F0),
        Color(0xFF9E8CDF),
        Color(0xFF7F65CA),
        Color(0xFF633CB4),
        Color(0xFF480099),
      ],
      diverging: const [
        Color(0xFF005A52),
        Color(0xFF26998E),
        Color(0xFF9ED8CF),
        Color(0xFFEBEBEE),
        Color(0xFFCCC3F5),
        Color(0xFF9176E3),
        Color(0xFF581CB1),
      ],
      gainLoss: const [
        Color(0xFFB6143F),
        Color(0xFFE37A84),
        Color(0xFFF7CBCD),
        Color(0xFFEBEBEE),
        Color(0xFFC2E9D4),
        Color(0xFF5DBA8F),
        Color(0xFF006D49),
      ],
    );
  }

  static final CntColors darkHighContrast = dark._highContrast(
    support: const Color(0xFFE4E4E9),
    line: Colors.white.withValues(alpha: .34),
    strongLine: Colors.white.withValues(alpha: .60),
    primary: CntPalette.violet.dark[9],
    positive: CntPalette.green.dark[9],
    negative: CntPalette.rose.dark[9],
    warning: dark.warning,
    info: dark.info,
    soft: .22,
  );

  static final CntColors lightHighContrast = light._highContrast(
    support: const Color(0xFF2A2A32),
    line: light.textPrimary.withValues(alpha: .46),
    strongLine: light.textPrimary.withValues(alpha: .72),
    primary: CntPalette.violet.light[9],
    positive: CntPalette.green.light[9],
    negative: CntPalette.rose.light[9],
    warning: const Color(0xFF715400),
    info: const Color(0xFF005E85),
    soft: .16,
  );

  CntColors _highContrast({
    required Color support,
    required Color line,
    required Color strongLine,
    required Color primary,
    required Color positive,
    required Color negative,
    required Color warning,
    required Color info,
    required double soft,
  }) => copyWith(
    textSecondary: support,
    textTertiary: support,
    chromeMuted: support,
    chromeFaint: support,
    borderFaint: line,
    borderSubtle: line,
    chromeBorder: line,
    borderStrong: strongLine,
    borderControl: strongLine,
    primary: primary,
    chromeActiveBar: primary,
    primaryBorder: primary.withValues(alpha: primaryBorder.a),
    selection: primary.withValues(alpha: selection.a),
    positive: positive,
    negative: negative,
    warning: warning,
    info: info,
    primarySoft: primary.withValues(alpha: soft),
    primarySoftHover: primary.withValues(alpha: soft),
    chromeActiveBg: primary.withValues(alpha: soft),
    positiveSoft: positive.withValues(alpha: soft),
    negativeSoft: negative.withValues(alpha: soft),
    warningSoft: warning.withValues(alpha: soft),
    infoSoft: info.withValues(alpha: soft),
    highContrast: true,
  );

  @override
  CntColors copyWith({
    Color? canvas,
    Color? surface,
    Color? card,
    Color? elevated,
    Color? overlay,
    Color? fieldWell,
    Color? scrim,
    Color? chrome,
    Color? chromeText,
    Color? chromeMuted,
    Color? chromeFaint,
    Color? chromeElevated,
    Color? chromeBorder,
    Color? chromeActiveBg,
    Color? chromeActiveBar,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textDisabled,
    Color? textOnPrimary,
    Color? onPrimary,
    Color? borderFaint,
    Color? borderSubtle,
    Color? borderStrong,
    Color? borderControl,
    Color? hover,
    Color? pressed,
    Color? primary,
    Color? primaryHover,
    Color? primaryButtonBg,
    Color? primaryButtonHover,
    Color? primaryButtonPressed,
    Color? primarySoft,
    Color? primarySoftHover,
    Color? primaryBorder,
    Color? pin,
    Color? pinHalo,
    Color? topLevel,
    Color? positive,
    Color? positiveSoft,
    Color? negative,
    Color? negativeSoft,
    Color? dangerButtonBg,
    Color? dangerButtonHover,
    Color? warning,
    Color? warningSoft,
    Color? info,
    Color? infoSoft,
    Color? focus,
    Color? focusOnChrome,
    Color? selection,
    Map<String, Color>? assetClass,
    Map<String, Color>? benchmark,
    List<Color>? sequential,
    List<Color>? diverging,
    List<Color>? gainLoss,
    bool? highContrast,
  }) {
    return CntColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      elevated: elevated ?? this.elevated,
      overlay: overlay ?? this.overlay,
      fieldWell: fieldWell ?? this.fieldWell,
      scrim: scrim ?? this.scrim,
      chrome: chrome ?? this.chrome,
      chromeText: chromeText ?? this.chromeText,
      chromeMuted: chromeMuted ?? this.chromeMuted,
      chromeFaint: chromeFaint ?? this.chromeFaint,
      chromeElevated: chromeElevated ?? this.chromeElevated,
      chromeBorder: chromeBorder ?? this.chromeBorder,
      chromeActiveBg: chromeActiveBg ?? this.chromeActiveBg,
      chromeActiveBar: chromeActiveBar ?? this.chromeActiveBar,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textDisabled: textDisabled ?? this.textDisabled,
      textOnPrimary: textOnPrimary ?? this.textOnPrimary,
      onPrimary: onPrimary ?? this.onPrimary,
      borderFaint: borderFaint ?? this.borderFaint,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      borderControl: borderControl ?? this.borderControl,
      hover: hover ?? this.hover,
      pressed: pressed ?? this.pressed,
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      primaryButtonBg: primaryButtonBg ?? this.primaryButtonBg,
      primaryButtonHover: primaryButtonHover ?? this.primaryButtonHover,
      primaryButtonPressed: primaryButtonPressed ?? this.primaryButtonPressed,
      primarySoft: primarySoft ?? this.primarySoft,
      primarySoftHover: primarySoftHover ?? this.primarySoftHover,
      primaryBorder: primaryBorder ?? this.primaryBorder,
      pin: pin ?? this.pin,
      pinHalo: pinHalo ?? this.pinHalo,
      topLevel: topLevel ?? this.topLevel,
      positive: positive ?? this.positive,
      positiveSoft: positiveSoft ?? this.positiveSoft,
      negative: negative ?? this.negative,
      negativeSoft: negativeSoft ?? this.negativeSoft,
      dangerButtonBg: dangerButtonBg ?? this.dangerButtonBg,
      dangerButtonHover: dangerButtonHover ?? this.dangerButtonHover,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      info: info ?? this.info,
      infoSoft: infoSoft ?? this.infoSoft,
      focus: focus ?? this.focus,
      focusOnChrome: focusOnChrome ?? this.focusOnChrome,
      selection: selection ?? this.selection,
      assetClass: assetClass ?? this.assetClass,
      benchmark: benchmark ?? this.benchmark,
      sequential: sequential ?? this.sequential,
      diverging: diverging ?? this.diverging,
      gainLoss: gainLoss ?? this.gainLoss,
      highContrast: highContrast ?? this.highContrast,
    );
  }

  @override
  CntColors lerp(ThemeExtension<CntColors>? other, double t) {
    if (other is! CntColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    List<Color> scale(List<Color> a, List<Color> b) => [
      for (final (i, color) in a.indexed) mix(color, b[i]),
    ];
    final late = t >= 0.5;
    return CntColors(
      canvas: mix(canvas, other.canvas),
      surface: mix(surface, other.surface),
      card: mix(card, other.card),
      elevated: mix(elevated, other.elevated),
      overlay: mix(overlay, other.overlay),
      fieldWell: mix(fieldWell, other.fieldWell),
      scrim: mix(scrim, other.scrim),
      chrome: mix(chrome, other.chrome),
      chromeText: mix(chromeText, other.chromeText),
      chromeMuted: mix(chromeMuted, other.chromeMuted),
      chromeFaint: mix(chromeFaint, other.chromeFaint),
      chromeElevated: mix(chromeElevated, other.chromeElevated),
      chromeBorder: mix(chromeBorder, other.chromeBorder),
      chromeActiveBg: mix(chromeActiveBg, other.chromeActiveBg),
      chromeActiveBar: mix(chromeActiveBar, other.chromeActiveBar),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textTertiary: mix(textTertiary, other.textTertiary),
      textDisabled: mix(textDisabled, other.textDisabled),
      textOnPrimary: mix(textOnPrimary, other.textOnPrimary),
      onPrimary: mix(onPrimary, other.onPrimary),
      borderFaint: mix(borderFaint, other.borderFaint),
      borderSubtle: mix(borderSubtle, other.borderSubtle),
      borderStrong: mix(borderStrong, other.borderStrong),
      borderControl: mix(borderControl, other.borderControl),
      hover: mix(hover, other.hover),
      pressed: mix(pressed, other.pressed),
      primary: mix(primary, other.primary),
      primaryHover: mix(primaryHover, other.primaryHover),
      primaryButtonBg: mix(primaryButtonBg, other.primaryButtonBg),
      primaryButtonHover: mix(primaryButtonHover, other.primaryButtonHover),
      primaryButtonPressed: mix(
        primaryButtonPressed,
        other.primaryButtonPressed,
      ),
      primarySoft: mix(primarySoft, other.primarySoft),
      primarySoftHover: mix(primarySoftHover, other.primarySoftHover),
      primaryBorder: mix(primaryBorder, other.primaryBorder),
      pin: mix(pin, other.pin),
      pinHalo: mix(pinHalo, other.pinHalo),
      topLevel: mix(topLevel, other.topLevel),
      positive: mix(positive, other.positive),
      positiveSoft: mix(positiveSoft, other.positiveSoft),
      negative: mix(negative, other.negative),
      negativeSoft: mix(negativeSoft, other.negativeSoft),
      dangerButtonBg: mix(dangerButtonBg, other.dangerButtonBg),
      dangerButtonHover: mix(dangerButtonHover, other.dangerButtonHover),
      warning: mix(warning, other.warning),
      warningSoft: mix(warningSoft, other.warningSoft),
      info: mix(info, other.info),
      infoSoft: mix(infoSoft, other.infoSoft),
      focus: mix(focus, other.focus),
      focusOnChrome: mix(focusOnChrome, other.focusOnChrome),
      selection: mix(selection, other.selection),
      assetClass: late ? other.assetClass : assetClass,
      benchmark: late ? other.benchmark : benchmark,
      sequential: scale(sequential, other.sequential),
      diverging: scale(diverging, other.diverging),
      gainLoss: scale(gainLoss, other.gainLoss),
      highContrast: late ? other.highContrast : highContrast,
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

  /// Tema dos gráficos, montado uma vez por tema.
  CntChartTheme get cntChart =>
      Theme.of(this).extension<CntChartTheme>() ??
      CntChartTheme.fromColors(cnt);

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
        darkHighContrastTextStyles,
      );
    }
    return _darkCache ??= _build(
      Brightness.dark,
      CntColors.dark,
      darkTextStyles,
    );
  }

  static ThemeData light({bool highContrast = false}) {
    if (highContrast) {
      return _lightHighContrastCache ??= _build(
        Brightness.light,
        CntColors.lightHighContrast,
        lightHighContrastTextStyles,
      );
    }
    return _lightCache ??= _build(
      Brightness.light,
      CntColors.light,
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
      extensions: [c, texts, CntChartTheme.fromColors(c), const CntDensity()],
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
        selectionColor: c.selection,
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
