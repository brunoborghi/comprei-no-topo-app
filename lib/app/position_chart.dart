import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/trade_mark.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart.dart';
import 'package:flutter/widgets.dart';

/// O gráfico do Mercado dentro da tela de um ativo, só com volume: os
/// indicadores e os desenhos ficam no Mercado.
Widget positionChart({
  required List<CandleBarEntity> bars,
  required String seriesKey,
  required List<TradeMark> trades,
  required double? averagePrice,
  required Widget Function(BuildContext context, TradeMark mark) tradeLabel,
}) => CntTradingViewChart(
  bars: bars,
  chartStyle: CntTvChartStyle.candlestick,
  indicators: const CntTvIndicatorFlags(ema9: false, ema21: false, rsi: false),
  isIntraday: false,
  seriesKey: seriesKey,
  trades: trades,
  averagePrice: averagePrice,
  tradeLabel: tradeLabel,
);
