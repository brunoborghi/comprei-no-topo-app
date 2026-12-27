import 'package:comprei_no_topo_app/core/theme/cnt_palette.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Tema dos gráficos, montado uma vez por tema em `CntTheme` e lido por
/// `context.cntChart`. Traço, eixo e área entram na onda 5 de `ds-cume`.
@immutable
class CntChartTheme extends ThemeExtension<CntChartTheme> {
  const CntChartTheme._({
    required this.indicators,
    required this.ink,
    required this.oppositeInk,
  });

  factory CntChartTheme.fromColors(CntColors c) {
    final classes = c.assetClass;
    final cyan = classes['BDRs']!, yellow = classes['Tesouro']!;
    final violet = classes['Ações BR']!, blue = classes['Stocks EUA']!;
    return CntChartTheme._(
      ink: c.textPrimary,
      oppositeInk: c.isDarkPalette
          ? CntPalette.neutral.dark[2]
          : const Color(0xFFFFFFFF),
      indicators: {
        'up': c.positive,
        'down': c.negative,
        'volume': c.positive.withValues(alpha: .34),
        'volumeDown': c.negative.withValues(alpha: .34),
        'ema9': cyan,
        'ema21': yellow,
        'sma50': violet,
        'sma200': classes['ETFs']!,
        'bollinger': blue.withValues(alpha: .65),
        'bollingerSoft': blue.withValues(alpha: .45),
        'rsi': violet,
        'rsiUpper': c.negative.withValues(alpha: .45),
        'rsiLower': c.positive.withValues(alpha: .45),
        'macd': cyan,
        'macdSignal': yellow,
        'macdUp': c.positive.withValues(alpha: .55),
        'macdDown': c.negative.withValues(alpha: .55),
        'horizontalLine': yellow,
        'trendLine': cyan,
      },
    );
  }

  /// Cores dos indicadores do gráfico de preço, na linha e na legenda.
  final Map<String, Color> indicators;

  /// Texto principal do tema e a tinta usada quando ele não alcança 4,5:1.
  final Color ink, oppositeInk;

  /// Ponto da legenda: a cor do indicador, sem a transparência do desenho.
  Color? indicatorDot(String key) => indicators[key]?.withValues(alpha: 1);

  /// Texto sobre uma cor cheia de dado, como a célula de um mapa. Calcule uma
  /// vez por passo da escala, não por célula.
  Color inkOn(Color fill) {
    final own = _contrast(ink, fill);
    if (own >= 4.5) return ink;
    return _contrast(oppositeInk, fill) > own ? oppositeInk : ink;
  }

  static double _contrast(Color a, Color b) {
    final x = a.computeLuminance() + .05, y = b.computeLuminance() + .05;
    return x > y ? x / y : y / x;
  }

  @override
  CntChartTheme copyWith() => this;

  @override
  CntChartTheme lerp(ThemeExtension<CntChartTheme>? other, double t) =>
      t < 0.5 ? this : (other as CntChartTheme? ?? this);
}
