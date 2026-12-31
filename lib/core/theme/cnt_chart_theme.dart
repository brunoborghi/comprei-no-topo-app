import 'package:comprei_no_topo_app/core/theme/cnt_palette.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Segundo sinal de uma área, no alto contraste. A hachura do previsto é outra
/// coisa: fica sobre a cor a 16%, e estes ficam sobre a cor cheia.
enum CntAreaPattern {
  solid,
  diagonal,
  dots,
  antiDiagonal,
  horizontal,
  checker,
  vertical,
  crossed,
  diamond,
}

/// Tema dos gráficos, montado uma vez por tema em `CntTheme` e lido por
/// `context.cntChart`. As medidas são as mesmas em todos os temas.
@immutable
class CntChartTheme extends ThemeExtension<CntChartTheme> {
  const CntChartTheme._({
    required this.indicators,
    required this.ink,
    required this.oppositeInk,
    required this.surface,
    required this.grid,
    required this.zeroLine,
    required this.cursor,
    required this.readBand,
    required this.areaTop,
    required this.glow,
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
      surface: c.card,
      grid: c.borderFaint,
      zeroLine: c.borderStrong,
      cursor: c.borderStrong,
      readBand: (c.isDarkPalette ? const Color(0xFFFFFFFF) : c.textPrimary)
          .withValues(alpha: .06),
      areaTop: c.isDarkPalette ? CntOpacity.areaTop : CntOpacity.areaTopLight,
      glow: c.isDarkPalette && !c.highContrast ? CntOpacity.glow : 0,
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

  /// Entre a área de desenho e o eixo.
  static const axisGap = 8.0;
  static const linePrimary = 2.0;
  static const lineSecondary = 1.5;
  static const glowBlur = 6.0;
  static const barRadius = 4.0;
  static const barMaxWidth = 28.0;

  /// Cada barra de um par, no comparativo de dois anos.
  static const barMaxWidthPaired = 14.0;

  /// Barra do período de comparação, com contorno na cor cheia.
  static const comparedFill = .4;

  /// Parte vazia da faixa de cada categoria.
  static const barGapRatio = .42;

  /// Vão entre partes de uma pilha e entre barras do mesmo grupo.
  static const stackGap = 2.0;
  static const hatchStep = 5.0;
  static const hatchStroke = 1.0;
  static const hatchFill = .16;
  static const cursorDot = 3.5;
  static const cursorHalo = 6.5;
  static const haloFill = .28;

  /// Faixa entre cenários e faixa aceita de um indicador.
  static const bandFill = .14;
  static const zoneFill = .10;

  /// Fundo do número do eixo quando ele fica sobre o desenho.
  static const axisBacking = .72;

  /// Distância mínima entre rótulos no fim das séries.
  static const endLabelGap = 14.0;
  static const tooltipPadding = 12.0;
  static const tooltipMin = 180.0;
  static const tooltipMax = 280.0;
  static const donutStroke = 12.0;
  static const donutGap = 2.0;
  static const sparkStroke = 1.5;

  /// Folga do intervalo acima e abaixo dos dados.
  static const scaleMargin = .08;

  /// Larguras da área em que o gráfico muda de forma.
  static const mediumWidth = 420.0;
  static const wideWidth = 720.0;
  static const heightCompact = 210.0;
  static const heightMedium = 260.0;
  static const heightWide = 320.0;

  /// Acima disto a série é reduzida para a largura em pixels.
  static const maxPoints = 400;

  /// Altura da área de desenho. A 200% de texto, cresce 20%.
  static double heightFor(double width, double textScale) =>
      (width >= wideWidth
          ? heightWide
          : width >= mediumWidth
          ? heightMedium
          : heightCompact) *
      (1 + .2 * (textScale - 1).clamp(0, 1));

  /// A cor com [part] da opacidade que já tem.
  static Color fade(Color color, double part) =>
      color.withValues(alpha: color.a * part);

  static const investedDash = [6, 4];

  /// Média sobre as barras e linha que é toda projeção.
  static const averageDash = [3, 3];
  static const projectionDash = [10, 4];

  /// Curva de juros de uma semana e de um mês atrás.
  static const weekAgoDash = [4, 3];
  static const monthAgoDash = [9, 4];

  /// Traço de cada índice. Os cinco últimos têm a mesma cor.
  static const benchmarkDash = {
    'cdi': [6, 3],
    'ipca': [1, 3],
    'ibov': [10, 4],
    'ifix': [4, 2],
    'idiv': [5, 2, 1, 2],
    'smll': [12, 2],
    'sp500': [2, 3],
    'nasdaq': [3, 3],
    'dow': [8, 3, 2, 3],
    'ftse': [6, 2, 2, 2],
    'nikkei': [2, 4],
    'dax': [8, 6],
  };

  /// Traço de cada classe. "Ações BR" é a linha cheia.
  static const classDash = {
    'FIIs': [6, 3],
    'Stocks EUA': [2, 3],
    'BDRs': [8, 3, 2, 3],
    'ETFs': [4, 2],
    'Cripto': [10, 4],
    'Tesouro': [1, 3],
    'Renda Fixa': [6, 2, 2, 2],
    'Previdência / Outros': [3, 3],
    'Fundos Listados': [5, 2, 1, 2],
  };

  static const classPattern = {
    'Ações BR': CntAreaPattern.solid,
    'FIIs': CntAreaPattern.diagonal,
    'Stocks EUA': CntAreaPattern.dots,
    'BDRs': CntAreaPattern.antiDiagonal,
    'ETFs': CntAreaPattern.horizontal,
    'Cripto': CntAreaPattern.checker,
    'Tesouro': CntAreaPattern.vertical,
    'Renda Fixa': CntAreaPattern.crossed,
    'Previdência / Outros': CntAreaPattern.solid,
    'Fundos Listados': CntAreaPattern.diamond,
  };

  /// Cores dos indicadores do gráfico de preço, na linha e na legenda.
  final Map<String, Color> indicators;

  /// Texto principal do tema e a tinta usada quando ele não alcança 4,5:1.
  final Color ink, oppositeInk;

  /// Fundo do gráfico: o vão entre fatias e o contorno dos pontos.
  final Color surface;
  final Color grid, zeroLine, cursor;

  /// Trecho medido, entre o início e o cursor.
  final Color readBand;

  /// Opacidade da área junto da linha. Embaixo é zero.
  final double areaTop;

  /// Opacidade do brilho da linha principal. Zero no claro e no alto contraste.
  final double glow;

  /// Ponto da legenda: a cor do indicador, sem a transparência do desenho.
  Color? indicatorDot(String key) => indicators[key]?.withValues(alpha: 1);

  /// Texto sobre uma cor cheia de dado, como a célula de um mapa. Calcule uma
  /// vez por passo da escala, não por célula.
  Color inkOn(Color fill) {
    final own = _contrast(ink, fill);
    if (own >= 4.5) return ink;
    return _contrast(oppositeInk, fill) > own ? oppositeInk : ink;
  }

  /// A cor da série como texto. A marca só precisa de 3:1 e o texto, de 4,5:1:
  /// quando falta, a cor ganha a menor parte da tinta que resolve.
  Color labelInk(Color series) {
    for (var part = 0.0; part < 1; part += .1) {
      final color = Color.lerp(series, ink, part)!;
      if (_contrast(color, surface) >= 4.5) return color;
    }
    return ink;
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
