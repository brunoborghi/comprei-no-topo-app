import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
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
class CntTradingViewChart extends StatefulWidget {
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
  State<CntTradingViewChart> createState() => _CntTradingViewChartState();
}

class _CntTradingViewChartState extends State<CntTradingViewChart> {
  /// Só os títulos se redesenham quando a página informa os painéis.
  final _panes = ValueNotifier<List<CntTvPane>>(const []);

  @override
  void dispose() {
    _panes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, box) => CntTradingViewChartImpl(
            data: CntTvChartData(
              bars: widget.bars,
              theme: CntTvTheme.of(context, width: box.maxWidth),
              chartStyle: widget.chartStyle,
              indicators: widget.indicators,
              isIntraday: widget.isIntraday,
              seriesKey: widget.seriesKey,
              drawings: widget.drawings,
            ),
            controller: widget.controller,
            disablePointerEvents: widget.disablePointerEvents,
            onPanes: (panes) => _panes.value = panes,
            onHoverBar: widget.onHoverBar,
            onChartClick: widget.onChartClick,
          ),
        ),
        // O ponteiro continua na página.
        IgnorePointer(
          child: ValueListenableBuilder(
            valueListenable: _panes,
            builder: (context, panes, _) => Stack(
              children: [
                for (final pane in panes)
                  Positioned(
                    left: CntSpace.x2,
                    top: pane.top + CntSpace.x1,
                    child: Text(
                      pane.title,
                      style: context.cntText.caption.copyWith(
                        color: context.cnt.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
