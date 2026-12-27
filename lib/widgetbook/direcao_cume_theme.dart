part of 'direcao_cume.dart';

/// Tema local da prova de direção. Os valores vêm de
/// `openspec/changes/ds-cume/tokens.md` e não passam por [CntTheme].
class _CumeColors {
  const _CumeColors({
    required this.dark,
    required this.canvas,
    required this.card,
    required this.elevated,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.borderFaint,
    required this.borderSubtle,
    required this.borderStrong,
    required this.primary,
    required this.primaryButton,
    required this.primarySoft,
    required this.positive,
    required this.negative,
    required this.focus,
    required this.topLevel,
    required this.areaTop,
    required this.chrome,
    required this.classes,
  });

  final bool dark;
  final Color canvas, card, elevated;
  final Color textPrimary, textSecondary, textTertiary;
  final Color borderFaint, borderSubtle, borderStrong;
  final Color primary, primaryButton, primarySoft;
  final Color positive, negative, focus, topLevel;
  final double areaTop;
  final _CumeChrome chrome;
  final Map<String, Color> classes;

  static const darkTheme = _CumeColors(
    dark: true,
    canvas: Color(0xFF0E0E12),
    card: Color(0xFF19191E),
    elevated: Color(0xFF212127),
    textPrimary: Color(0xFFF1F1F4),
    textSecondary: Color(0xFFB9BAC2),
    textTertiary: Color(0xFF91919B),
    borderFaint: Color(0x12FFFFFF),
    borderSubtle: Color(0x1FFFFFFF),
    borderStrong: Color(0x38FFFFFF),
    primary: Color(0xFFAF97FF),
    primaryButton: Color(0xFF7B3AEC),
    primarySoft: Color(0x24AF97FF),
    positive: Color(0xFF4BDBA0),
    negative: Color(0xFFFC7182),
    focus: Color(0xFFC6B9FE),
    topLevel: Color(0x3DF1F1F4),
    areaTop: .20,
    chrome: _CumeChrome.dark,
    classes: {
      'Ações BR': Color(0xFFAF97FF),
      'FIIs': Color(0xFF2BDAC1),
      'Stocks EUA': Color(0xFF93BEF5),
      'BDRs': Color(0xFF6EE4FF),
      'ETFs': Color(0xFFD789C6),
      'Cripto': Color(0xFFFC9252),
      'Tesouro': Color(0xFFF8C829),
      'Renda Fixa': Color(0xFFB2D18C),
      'Previdência / Outros': Color(0xFF91919B),
    },
  );

  static const lightTheme = _CumeColors(
    dark: false,
    canvas: Color(0xFFF5F5F8),
    card: Color(0xFFFFFFFF),
    elevated: Color(0xFFF0F0F3),
    textPrimary: Color(0xFF1A1A21),
    textSecondary: Color(0xFF54545E),
    textTertiary: Color(0xFF6D6E77),
    borderFaint: Color(0x141A1A21),
    borderSubtle: Color(0x241A1A21),
    borderStrong: Color(0x421A1A21),
    primary: Color(0xFF5D25B8),
    primaryButton: Color(0xFF6725CC),
    primarySoft: Color(0x175D25B8),
    positive: Color(0xFF00764F),
    negative: Color(0xFFB6143F),
    focus: Color(0xFF5D25B8),
    topLevel: Color(0x4D1A1A21),
    areaTop: .14,
    chrome: _CumeChrome.light,
    classes: {
      'Ações BR': Color(0xFF5D25B8),
      'FIIs': Color(0xFF056D5F),
      'Stocks EUA': Color(0xFF3069B2),
      'BDRs': Color(0xFF2C8396),
      'ETFs': Color(0xFF9D268C),
      'Cripto': Color(0xFFB24B02),
      'Tesouro': Color(0xFFAB8704),
      'Renda Fixa': Color(0xFF5E7F50),
      'Previdência / Outros': Color(0xFF8F9098),
    },
  );

  _CumeColors resolve({
    required bool graphiteChrome,
    required bool highContrast,
  }) {
    final chrome = !dark && graphiteChrome ? _CumeChrome.graphite : this.chrome;
    if (!highContrast) {
      return chrome == this.chrome ? this : _with(chrome: chrome);
    }
    return _with(
      chrome: chrome,
      support: dark ? const Color(0xFFE4E4E9) : const Color(0xFF2A2A32),
      line: dark ? const Color(0x57FFFFFF) : const Color(0x751A1A21),
      strongLine: dark ? const Color(0x99FFFFFF) : const Color(0xB81A1A21),
      primary: dark ? const Color(0xFFC6B9FE) : const Color(0xFF4B089C),
      positive: dark ? const Color(0xFF93EEC2) : const Color(0xFF015F3F),
      negative: dark ? const Color(0xFFFE9FA6) : const Color(0xFF970030),
    );
  }

  _CumeColors _with({
    required _CumeChrome chrome,
    Color? support,
    Color? line,
    Color? strongLine,
    Color? primary,
    Color? positive,
    Color? negative,
  }) => _CumeColors(
    dark: dark,
    canvas: canvas,
    card: card,
    elevated: elevated,
    textPrimary: textPrimary,
    textSecondary: support ?? textSecondary,
    textTertiary: support ?? textTertiary,
    borderFaint: line ?? borderFaint,
    borderSubtle: line ?? borderSubtle,
    borderStrong: strongLine ?? borderStrong,
    primary: primary ?? this.primary,
    primaryButton: primaryButton,
    primarySoft: primarySoft,
    positive: positive ?? this.positive,
    negative: negative ?? this.negative,
    focus: focus,
    topLevel: topLevel,
    areaTop: areaTop,
    chrome: chrome,
    classes: classes,
  );
}

/// Moldura: barra lateral e barra inferior.
class _CumeChrome {
  const _CumeChrome({
    required this.background,
    required this.text,
    required this.muted,
    required this.faint,
    required this.border,
    required this.activeBackground,
    required this.accent,
  });

  final Color background, text, muted, faint, border, activeBackground, accent;

  static const dark = _CumeChrome(
    background: Color(0xFF08080B),
    text: Color(0xFFF1F1F4),
    muted: Color(0xFFB9BAC2),
    faint: Color(0xFF91919B),
    border: Color(0x12FFFFFF),
    activeBackground: Color(0x24AF97FF),
    accent: Color(0xFFAF97FF),
  );

  static const light = _CumeChrome(
    background: Color(0xFFE7E7EC),
    text: Color(0xFF1A1A21),
    muted: Color(0xFF54545E),
    faint: Color(0xFF6D6E77),
    border: Color(0x1A1A1A21),
    activeBackground: Color(0x1A5D25B8),
    accent: Color(0xFF5D25B8),
  );

  /// A alternativa comparada na onda 0: grafite também no tema claro.
  static const graphite = _CumeChrome(
    background: Color(0xFF131318),
    text: Color(0xFFF1F1F4),
    muted: Color(0xFFB9BAC2),
    faint: Color(0xFF91919B),
    border: Color(0x12FFFFFF),
    activeBackground: Color(0x24AF97FF),
    accent: Color(0xFFAF97FF),
  );
}

/// Os papéis tipográficos usados na prova, montados uma vez por tema.
class _CumeText {
  _CumeText(_CumeColors c, {required bool compact})
    : hero = _display(c.textPrimary, compact ? 36 : 48, 600, 1.02, -.02, 96),
      pageTitle = _display(c.textPrimary, compact ? 22 : 24, 650, 1.2, -.01),
      sectionTitle = _display(c.textPrimary, compact ? 16 : 17, 650, 1.3, 0),
      kpi = _sans(c.textPrimary, compact ? 22 : 26, 600, 1.1, -.01),
      kpiSm = _sans(c.textPrimary, compact ? 18 : 20, 600, 1.15),
      body = _sans(c.textPrimary, compact ? 16 : 15, 400, 1.45),
      bodyStrong = _sans(c.textPrimary, compact ? 16 : 15, 600, 1.45),
      label = _sans(c.textSecondary, compact ? 14 : 13, 500, 1.35),
      labelStrong = _sans(c.textPrimary, compact ? 14 : 13, 600, 1.35),
      caption = _sans(c.textTertiary, compact ? 13 : 12, 500, 1.35, .005),
      overline = _sans(c.textTertiary, compact ? 12 : 11, 600, 1.3, .06),
      axis = _sans(c.textTertiary, 11, 500, 1.2);

  final TextStyle hero, pageTitle, sectionTitle, kpi, kpiSm;
  final TextStyle body, bodyStrong, label, labelStrong;
  final TextStyle caption, overline, axis;

  static const _tabular = [
    FontFeature.tabularFigures(),
    FontFeature.liningFigures(),
  ];

  /// O Flutter não ajusta `opsz` ao corpo: cada papel declara o eixo.
  static TextStyle _display(
    Color color,
    double size,
    double weight,
    double height,
    double spacing, [
    double width = 100,
  ]) => TextStyle(
    fontFamily: 'BricolageGrotesque',
    fontSize: size,
    fontVariations: [
      FontVariation('wght', weight),
      FontVariation('opsz', size),
      FontVariation('wdth', width),
    ],
    height: height,
    letterSpacing: spacing * size,
    fontFeatures: _tabular,
    color: color,
  );

  static TextStyle _sans(
    Color color,
    double size,
    int weight,
    double height, [
    double spacing = 0,
  ]) => TextStyle(
    fontFamily: 'IBM Plex Sans',
    fontSize: size,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    height: height,
    letterSpacing: spacing * size,
    fontFeatures: _tabular,
    color: color,
  );
}

class _CumeScope extends InheritedWidget {
  const _CumeScope({
    required this.colors,
    required this.text,
    required this.masked,
    required super.child,
  });

  final _CumeColors colors;
  final _CumeText text;
  final bool masked;

  static _CumeScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CumeScope>()!;

  @override
  bool updateShouldNotify(_CumeScope old) =>
      colors != old.colors || text != old.text || masked != old.masked;
}
