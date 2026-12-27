part of 'direcao_cume.dart';

/// Recorte do tema do app usado na prova de direção, com a moldura grafite
/// como alternativa.
class _CumeColors {
  _CumeColors(CntColors c, {required bool graphiteChrome})
    : dark = c.isDarkPalette,
      canvas = c.canvas,
      card = c.card,
      elevated = c.elevated,
      textPrimary = c.textPrimary,
      textSecondary = c.textSecondary,
      textTertiary = c.textTertiary,
      borderFaint = c.borderFaint,
      borderSubtle = c.borderSubtle,
      borderStrong = c.borderStrong,
      primary = c.primary,
      primaryButton = c.primaryButtonBg,
      primarySoft = c.primarySoft,
      positive = c.positive,
      negative = c.negative,
      focus = c.focus,
      topLevel = c.topLevel,
      areaTop = c.isDarkPalette ? .20 : .14,
      chrome = !c.isDarkPalette && graphiteChrome
          ? _CumeChrome(c.graphite, background: CntColors.dark.surface)
          : _CumeChrome(c, background: c.chrome),
      classes = c.assetClass;

  final bool dark;
  final Color canvas, card, elevated;
  final Color textPrimary, textSecondary, textTertiary;
  final Color borderFaint, borderSubtle, borderStrong;
  final Color primary, primaryButton, primarySoft;
  final Color positive, negative, focus, topLevel;
  final double areaTop;
  final _CumeChrome chrome;
  final Map<String, Color> classes;

  /// Cores de classe anteriores à onda 1, só para a comparação. ETFs não
  /// tinham cor própria e usavam o violeta da marca.
  Map<String, Color> get previousClasses => dark
      ? const {
          'Ações BR': Color(0xFFA78BFA),
          'FIIs': Color(0xFF2DD4BF),
          'BDRs': Color(0xFF38BDF8),
          'Stocks EUA': Color(0xFF60A5FA),
          'ETFs': Color(0xFFA78BFA),
          'Cripto': Color(0xFFF97316),
          'Tesouro': Color(0xFFF59E0B),
          'Renda Fixa': Color(0xFF818CF8),
          'Previdência / Outros': Color(0xFFFB7185),
        }
      : const {
          'Ações BR': Color(0xFF6D28D9),
          'FIIs': Color(0xFF0D9488),
          'BDRs': Color(0xFF0284C7),
          'Stocks EUA': Color(0xFF2563EB),
          'ETFs': Color(0xFF5B2BB8),
          'Cripto': Color(0xFFEA580C),
          'Tesouro': Color(0xFFD97706),
          'Renda Fixa': Color(0xFF4F46E5),
          'Previdência / Outros': Color(0xFFE11D48),
        };
}

/// Moldura: barra lateral e barra inferior.
class _CumeChrome {
  _CumeChrome(CntColors c, {required this.background})
    : text = c.chromeText,
      muted = c.chromeMuted,
      faint = c.chromeFaint,
      border = c.chromeBorder,
      activeBackground = c.chromeActiveBg,
      accent = c.chromeActiveBar;

  final Color background, text, muted, faint, border, activeBackground, accent;
}

class _CumeScope extends InheritedWidget {
  const _CumeScope({
    required this.colors,
    required this.text,
    required this.masked,
    required super.child,
  });

  final _CumeColors colors;
  final CntTextStyles text;
  final bool masked;

  static _CumeScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CumeScope>()!;

  @override
  bool updateShouldNotify(_CumeScope old) =>
      colors != old.colors || text != old.text || masked != old.masked;
}
