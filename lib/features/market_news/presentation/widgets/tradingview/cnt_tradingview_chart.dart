import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_bridge.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart_mobile.dart'
    if (dart.library.js_interop) 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart_web.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:material_ui/material_ui.dart';

export 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_bridge.dart'
    show CntTvChartController;
export 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';

/// Cross-platform TradingView Lightweight Charts v5.4.0 widget.
/// - Android / iOS: `webview_flutter` loading `assets/charts/tv_chart.html`
/// - Web: `HtmlElementView` + `iframe.srcdoc` with `lightweight-charts.standalone.production.js` inlined
class CntTradingViewChart extends StatelessWidget {
  const CntTradingViewChart({
    super.key,
    required this.bars,
    required this.chartStyle,
    required this.indicators,
    required this.isIntraday,
    this.seriesKey,
    this.drawings = const [],
    this.controller,
    this.disablePointerEvents = false,
    this.onHoverBar,
    this.onChartClick,
  });

  final List<CandleBarEntity> bars;
  final CntTvChartStyle chartStyle;
  final CntTvIndicatorFlags indicators;
  final bool isIntraday;

  /// Ver [CntTvChartData.seriesKey].
  final String? seriesKey;
  final List<CntTvDrawing> drawings;
  final CntTvChartController? controller;

  /// Ligue enquanto houver algo do Flutter sobre o gráfico. Rotas já são
  /// tratadas pela página. Um `CntPopover` avisa por `onOpenChanged`.
  final bool disablePointerEvents;
  final ValueChanged<CandleBarEntity?>? onHoverBar;
  final ValueChanged<CntTvClickPoint>? onChartClick;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, box) => CntTradingViewChartImpl(
          data: CntTvChartData(
            bars: bars,
            theme: CntTvTheme.of(context, width: box.maxWidth),
            chartStyle: chartStyle,
            indicators: indicators,
            isIntraday: isIntraday,
            seriesKey: seriesKey,
            drawings: drawings,
          ),
          controller: controller,
          disablePointerEvents: disablePointerEvents,
          onHoverBar: onHoverBar,
          onChartClick: onChartClick,
        ),
      ),
    );
  }
}
