import 'dart:convert';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Mobile (Android / iOS) TradingView Lightweight Charts v5 widget powered by
/// `webview_flutter` loading the local bundled `assets/charts/tv_chart.html`.
class CntTradingViewChartImpl extends StatefulWidget {
  const CntTradingViewChartImpl({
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
  State<CntTradingViewChartImpl> createState() =>
      _CntTradingViewChartImplState();
}

class _CntTradingViewChartImplState extends State<CntTradingViewChartImpl> {
  WebViewController? _controller;
  bool _isReady = false;
  bool _unsupportedPlatform = false;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    try {
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.transparent)
        ..addJavaScriptChannel(
          'CntChartBridge',
          onMessageReceived: (JavaScriptMessage message) {
            _handleBridgeMessage(message.message);
          },
        )
        ..loadFlutterAsset('assets/charts/tv_chart.html');

      _controller = controller;
    } catch (_) {
      // Fallback safely on test/desktop environments without WebViewPlatform.
      _unsupportedPlatform = true;
    }
  }

  void _handleBridgeMessage(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final type = decoded['type'];
      final data = decoded['data'];
      if (type == 'ready') {
        _isReady = true;
        _pushRender();
      } else if (type == 'hover') {
        widget.onHoverBar?.call(parseTvHoverBar(data));
      } else if (type == 'click') {
        final pt = parseTvClickPoint(data);
        if (pt != null) widget.onChartClick?.call(pt);
      }
    } catch (_) {
      // Ignore malformed bridge messages.
    }
  }

  void _pushRender() {
    if (!_isReady || _controller == null) return;
    final payloadJson = buildCntTradingViewPayloadJson(
      bars: widget.bars,
      isDark: widget.isDark,
      chartStyle: widget.chartStyle,
      indicators: widget.indicators,
      isIntraday: widget.isIntraday,
      intervalSeconds: widget.intervalSeconds,
      intervalLabel: widget.intervalLabel,
      drawings: widget.drawings,
    );
    _controller!.runJavaScript('window.renderCntChart($payloadJson);');
  }

  @override
  void didUpdateWidget(covariant CntTradingViewChartImpl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bars != widget.bars ||
        oldWidget.isDark != widget.isDark ||
        oldWidget.chartStyle != widget.chartStyle ||
        oldWidget.indicators != widget.indicators ||
        oldWidget.isIntraday != widget.isIntraday ||
        oldWidget.intervalSeconds != widget.intervalSeconds ||
        oldWidget.intervalLabel != widget.intervalLabel ||
        oldWidget.drawings != widget.drawings) {
      _pushRender();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_unsupportedPlatform || _controller == null) {
      final c = context.cnt;
      return Center(
        child: Text(
          'TradingView Lightweight Charts v5 (${widget.bars.length} velas)',
          style: TextStyle(fontSize: 12, color: c.textSecondary),
        ),
      );
    }
    return WebViewWidget(controller: _controller!);
  }
}
