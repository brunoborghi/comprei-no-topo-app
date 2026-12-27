import 'dart:async';
import 'dart:js_interop';

import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

/// Web TradingView Lightweight Charts v5 widget powered by `HtmlElementView` +
/// `iframe.srcdoc` with `lightweight-charts.standalone.production.js` inlined
/// via `rootBundle.loadString` (zero CDN, zero path/base-href bugs, Wasm-safe!).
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
  static Future<String>? _cachedStandaloneHtmlFuture;

  web.HTMLIFrameElement? _iframe;
  late final StreamSubscription<web.MessageEvent> _messageSub;
  bool _isReady = false;

  static Future<String> _loadStandaloneHtml() {
    return _cachedStandaloneHtmlFuture ??= () async {
      final results = await Future.wait([
        rootBundle.loadString('assets/charts/tv_chart.html'),
        rootBundle.loadString(
          'assets/charts/lightweight-charts.standalone.production.js',
        ),
      ]);
      final html = results[0];
      final js = results[1];
      return html.replaceFirst(
        '<script src="./lightweight-charts.standalone.production.js"></script>',
        '<script>$js</script>',
      );
    }();
  }

  @override
  void initState() {
    super.initState();
    _messageSub = web.window.onMessage.listen(_onWindowMessage);
  }

  // Use Flutter's shared factory. Per-chart factories would retain the State
  // and its iframe in the global platform view registry after unmounting.
  void _attachFrame(Object element) {
    if (!mounted) return;
    final iframe = element as web.HTMLIFrameElement;
    _iframe = iframe;
    _isReady = false;
    iframe
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.display = 'block'
      ..style.pointerEvents = widget.disablePointerEvents ? 'none' : 'auto';

    unawaited(_hydrateSrcDoc(iframe));
  }

  Future<void> _hydrateSrcDoc(web.HTMLIFrameElement iframe) async {
    final standaloneHtml = await _loadStandaloneHtml();
    if (!mounted || _iframe != iframe) return;
    iframe.srcdoc = standaloneHtml.toJS;
  }

  void _onWindowMessage(web.MessageEvent event) {
    // Only handle messages originating from this iframe instance.
    final source = _iframe?.contentWindow;
    if (source == null || event.source != source) return;

    final dartData = event.data.dartify();
    if (dartData is! Map) return;
    if (dartData['source'] != 'cnt_tv_chart') return;

    final type = dartData['type'];
    final data = dartData['data'];

    if (type == 'ready') {
      _isReady = true;
      _pushRender();
    } else if (type == 'hover') {
      widget.onHoverBar?.call(parseTvHoverBar(data));
    } else if (type == 'click') {
      final pt = parseTvClickPoint(data);
      if (pt != null) widget.onChartClick?.call(pt);
    }
  }

  void _pushRender() {
    if (!_isReady) return;
    final contentWindow = _iframe?.contentWindow;
    if (contentWindow == null) return;

    final payloadMap = buildCntTradingViewPayloadMap(
      bars: widget.bars,
      isDark: widget.isDark,
      chartStyle: widget.chartStyle,
      indicators: widget.indicators,
      isIntraday: widget.isIntraday,
      intervalSeconds: widget.intervalSeconds,
      intervalLabel: widget.intervalLabel,
      drawings: widget.drawings,
    );

    final envelope = <String, dynamic>{
      'target': 'cnt_tv_chart',
      'action': 'render',
      'payload': payloadMap,
    };
    contentWindow.postMessage(envelope.jsify(), '*'.toJS);
  }

  @override
  void didUpdateWidget(covariant CntTradingViewChartImpl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.disablePointerEvents != widget.disablePointerEvents) {
      _iframe?.style.pointerEvents = widget.disablePointerEvents
          ? 'none'
          : 'auto';
    }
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
  void dispose() {
    _iframe = null;
    unawaited(_messageSub.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView.fromTagName(
      tagName: 'iframe',
      onElementCreated: _attachFrame,
    );
  }
}
