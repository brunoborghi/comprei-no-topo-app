import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart_mobile.dart'
    if (dart.library.js_interop) 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart_web.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:material_ui/material_ui.dart';

export 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';

/// Cross-platform TradingView Lightweight Charts v5.4.0 widget.
/// - Android / iOS: `webview_flutter` loading `assets/charts/tv_chart.html`
/// - Web: `HtmlElementView` + `iframe.srcdoc` with `lightweight-charts.standalone.production.js` inlined
class CntTradingViewChart extends StatelessWidget {
  const CntTradingViewChart({
    super.key,
    required this.bars,
    required this.isDark,
    required this.chartStyle,
    required this.indicators,
    required this.isIntraday,
    this.intervalSeconds = 300,
    this.intervalLabel = '5 min',
    this.drawings = const [],
    this.disablePointerEvents = false,
    this.onHoverBar,
    this.onChartClick,
  });

  final List<CandleBarEntity> bars;
  final bool isDark;
  final CntTvChartStyle chartStyle;
  final CntTvIndicatorFlags indicators;
  final bool isIntraday;
  final int intervalSeconds;
  final String intervalLabel;
  final List<CntTvDrawing> drawings;
  final bool disablePointerEvents;
  final ValueChanged<CandleBarEntity?>? onHoverBar;
  final ValueChanged<CntTvClickPoint>? onChartClick;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CntTradingViewChartImpl(
        bars: bars,
        isDark: isDark,
        chartStyle: chartStyle,
        indicators: indicators,
        isIntraday: isIntraday,
        intervalSeconds: intervalSeconds,
        intervalLabel: intervalLabel,
        drawings: drawings,
        disablePointerEvents: disablePointerEvents,
        onHoverBar: onHoverBar,
        onChartClick: onChartClick,
      ),
    );
  }
}
