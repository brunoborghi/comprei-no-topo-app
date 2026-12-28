import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/trade_mark.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// O campo `theme` da mensagem de desenho. A página não decide cor nenhuma
/// quando ele vem.
final class CntTvTheme extends Equatable {
  const CntTvTheme(this._json);

  factory CntTvTheme.from(
    CntColors c,
    CntChartTheme chart, {
    double axisSize = 11,
    bool reducedMotion = false,
  }) {
    final marks = chart.indicators;
    // Já vão nos campos próprios do contrato.
    const elsewhere = {
      'up',
      'down',
      'volume',
      'volumeDown',
      'horizontalLine',
      'trendLine',
    };
    final line = c.primary;
    return CntTvTheme({
      'mode': c.isDarkPalette ? 'dark' : 'light',
      'background': tvColor(c.card),
      'text': tvColor(c.textTertiary),
      'grid': tvColor(c.borderFaint),
      'border': tvColor(c.borderSubtle),
      'crosshair': tvColor(c.borderStrong),
      'crosshairLabel': tvColor(c.overlay),
      'priceLabel': tvColor(c.primaryButtonBg),
      'priceLabelText': tvColor(c.textOnPrimary),
      'up': tvColor(marks['up']!),
      'down': tvColor(marks['down']!),
      'volumeAlpha': _alpha(marks['volume']!.a),
      'pin': tvColor(c.pin),
      'line': tvColor(line),
      'areaTop': tvColor(
        line,
        c.isDarkPalette ? CntOpacity.areaTop : CntOpacity.areaTopLight,
      ),
      'areaBottom': tvColor(line, 0),
      'indicators': {
        for (final MapEntry(:key, :value) in marks.entries)
          if (!elsewhere.contains(key)) key: tvColor(value),
      },
      'drawing': {
        'horizontal': tvColor(marks['horizontalLine']!),
        'trend': tvColor(marks['trendLine']!),
      },
      'fontFamily': 'IBM Plex Mono',
      'fontSize': axisSize,
      'reducedMotion': reducedMotion,
      'highContrast': c.highContrast,
    });
  }

  /// [width] é a do gráfico: abaixo de 640 o eixo usa 1 px a menos.
  factory CntTvTheme.of(BuildContext context, {required double width}) =>
      CntTvTheme.from(
        context.cnt,
        context.cntChart,
        axisSize: MediaQuery.textScalerOf(context)
            .scale(context.cntText.axis.fontSize! - (width < 640 ? 1 : 0)),
        reducedMotion: MediaQuery.disableAnimationsOf(context),
      );

  final Map<String, Object> _json;

  Map<String, Object> toJson() => _json;

  @override
  List<Object?> get props => [_json];
}

double _alpha(double value) => double.parse(value.toStringAsFixed(3));

/// `#RRGGBB`, ou `rgba()` quando a cor é translúcida. [opacity] troca a
/// opacidade da cor.
String tvColor(Color color, [double? opacity]) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  final alpha = _alpha(opacity ?? color.a);
  if (alpha == 1) {
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
  return 'rgba(${rgb >> 16}, ${(rgb >> 8) & 0xFF}, ${rgb & 0xFF}, $alpha)';
}

/// [payload] é um mapa ou uma lista, no formato de JSON.
typedef CntTvCommand = ({String action, Object? payload});

/// Um movimento do titular na vela que começa em [time].
final class CntTvMarker extends Equatable {
  const CntTvMarker({
    required this.id,
    required this.time,
    required this.kind,
    required this.color,
  });
  final String id;
  final int time;
  final TradeKind kind;
  final Color color;

  Map<String, Object> toJson() => {
    'id': id,
    'time': time,
    'kind': kind.name,
    'color': tvColor(color),
  };

  @override
  List<Object?> get props => [id, time, kind, color];
}

/// Nível tracejado com nome no eixo, como o preço médio.
final class CntTvPriceLine extends Equatable {
  const CntTvPriceLine({
    required this.price,
    required this.title,
    required this.color,
    required this.labelColor,
    required this.labelText,
  });
  final double price;
  final String title;
  final Color color, labelColor, labelText;

  Map<String, Object> toJson() => {
    'price': price,
    'title': title,
    'color': tvColor(color),
    'labelColor': tvColor(labelColor),
    'labelText': tvColor(labelText),
  };

  @override
  List<Object?> get props => [price, title, color, labelColor, labelText];
}

/// O que a página desenha.
@immutable
final class CntTvChartData {
  const CntTvChartData({
    required this.bars,
    required this.chartStyle,
    required this.indicators,
    required this.isIntraday,
    this.seriesKey,
    this.theme,
    this.drawings = const [],
    this.markers = const [],
    this.priceLines = const [],
  });

  final List<CandleBarEntity> bars;
  final CntTvChartStyle chartStyle;
  final CntTvIndicatorFlags indicators;
  final bool isIntraday;

  /// Ativo, período e intervalo. Com a mesma chave, a página atualiza as velas
  /// sem recriar o gráfico. Sem ela, recria a cada desenho.
  final String? seriesKey;

  /// Sem ele, a página usa as cores antigas.
  final CntTvTheme? theme;
  final List<CntTvDrawing> drawings;
  final List<CntTvMarker> markers;
  final List<CntTvPriceLine> priceLines;

  List<Object> get _markersJson => [for (final m in markers) m.toJson()];
  List<Object> get _linesJson => [for (final l in priceLines) l.toJson()];

  CntTvCommand get render =>
      (action: 'render', payload: buildCntTradingViewPayloadMap(this));

  /// Os comandos que levam a página de [old] a este estado.
  List<CntTvCommand> since(CntTvChartData old) {
    final theme = this.theme;
    if (!identical(bars, old.bars) ||
        seriesKey != old.seriesKey ||
        chartStyle != old.chartStyle ||
        isIntraday != old.isIntraday ||
        !identical(drawings, old.drawings) ||
        (theme == null && old.theme != null)) {
      return [render];
    }
    return [
      if (theme != null && theme != old.theme)
        (action: 'applyTheme', payload: theme.toJson()),
      if (indicators != old.indicators)
        (action: 'setIndicators', payload: indicators.toJson()),
      if (!listEquals(markers, old.markers))
        (action: 'setMarkers', payload: _markersJson),
      if (!listEquals(priceLines, old.priceLines))
        (action: 'setPriceLines', payload: _linesJson),
    ];
  }
}

/// Monta a mensagem `render` de `assets/charts/tv_chart.html`.
Map<String, dynamic> buildCntTradingViewPayloadMap(CntTvChartData data) => {
  'seriesKey': ?data.seriesKey,
  'bars': [
    for (final b in data.bars)
      {
        'time': b.time,
        'open': b.open,
        'high': b.high,
        'low': b.low,
        'close': b.close,
        'volume': b.volume,
      },
  ],
  'theme': ?data.theme?.toJson(),
  'chartStyle': data.chartStyle.wireValue,
  'indicators': data.indicators.toJson(),
  'isIntraday': data.isIntraday,
  'drawings': [for (final d in data.drawings) d.toJson()],
  if (data.markers.isNotEmpty) 'markers': data._markersJson,
  if (data.priceLines.isNotEmpty) 'priceLines': data._linesJson,
};

/// Leva à página o que não é dado, como "Restaurar escala".
class CntTvChartController extends ChangeNotifier {
  void resetScale() => notifyListeners();
}
