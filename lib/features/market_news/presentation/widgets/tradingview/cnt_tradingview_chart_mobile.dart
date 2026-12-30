import 'dart:async';
import 'dart:convert';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_bridge.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:flutter/services.dart'
    show MissingPluginException, PlatformException;
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Mobile (Android / iOS) TradingView Lightweight Charts v5 widget powered by
/// `webview_flutter` loading the local bundled `assets/charts/tv_chart.html`.
class CntTradingViewChartImpl extends StatefulWidget {
  const CntTradingViewChartImpl({
    super.key,
    required this.data,
    this.controller,
    this.disablePointerEvents = false,
    this.onPanes,
    this.onMarker,
    this.onHoverBar,
    this.onChartClick,
    this.onWheel,
    this.onEscape,
    this.title = 'Gráfico',
  });

  final CntTvChartData data;
  final CntTvChartController? controller;
  final bool disablePointerEvents;
  final ValueChanged<List<CntTvPane>>? onPanes;
  final ValueChanged<CntTvMarkerSpot?>? onMarker;
  final ValueChanged<CandleBarEntity?>? onHoverBar;
  final ValueChanged<CntTvClickPoint>? onChartClick;

  /// A roda sobre o gráfico, em pixels. Sem Ctrl, ela é de quem está em volta.
  final ValueChanged<double>? onWheel;

  /// Esc com o foco dentro da página do gráfico.
  final VoidCallback? onEscape;

  /// Nome do quadro para o leitor de tela, na Web.
  final String title;

  @override
  State<CntTradingViewChartImpl> createState() =>
      _CntTradingViewChartImplState();
}

class _CntTradingViewChartImplState extends State<CntTradingViewChartImpl> {
  static const _channel = 'CntChartBridge';
  WebViewController? _controller;
  bool _bridgeAttached = false;
  bool _isReady = false;
  bool _unsupportedPlatform = false;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_resetScale);
    _initController();
  }

  void _initController() {
    try {
      final controller = WebViewController();
      _controller = controller;
      unawaited(_configure(controller));
    } catch (_) {
      // Fallback safely on test/desktop environments without WebViewPlatform.
      _unsupportedPlatform = true;
    }
  }

  Future<void> _configure(WebViewController controller) async {
    try {
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      if (!mounted) return;
      await controller.setBackgroundColor(Colors.transparent);
      if (!mounted) return;
      await controller.addJavaScriptChannel(
        _channel,
        onMessageReceived: (message) => _handleBridgeMessage(message.message),
      );
      _bridgeAttached = true;
      // Registration can finish after dispose. Remove that channel as well.
      if (!mounted) {
        await _detachBridge(controller);
        return;
      }
      await controller.loadFlutterAsset('assets/charts/tv_chart.html');
    } catch (_) {
      if (!mounted) return;
      setState(() => _unsupportedPlatform = true);
      await _detachBridge(controller);
    }
  }

  Future<void> _detachBridge(WebViewController controller) async {
    if (!_bridgeAttached) return;
    _bridgeAttached = false;
    try {
      await controller.removeJavaScriptChannel(_channel);
    } on MissingPluginException {
      // The platform view may already have been torn down.
    } on PlatformException {
      // A queued native callback is also guarded by _bridgeAttached.
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_resetScale);
    final controller = _controller;
    _controller = null;
    if (controller != null) unawaited(_detachBridge(controller));
    super.dispose();
  }

  void _handleBridgeMessage(String raw) {
    if (!mounted || !_bridgeAttached) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final type = decoded['type'];
      final data = decoded['data'];
      if (type == 'ready') {
        _isReady = true;
        _send(widget.data.render);
      } else if (type == 'hover') {
        widget.onHoverBar?.call(parseTvHoverBar(data));
      } else if (type == 'marker') {
        widget.onMarker?.call(parseTvMarker(data));
      } else if (type == 'panes') {
        widget.onPanes?.call(parseTvPanes(data));
      } else if (type == 'click') {
        final pt = parseTvClickPoint(data);
        if (pt != null) widget.onChartClick?.call(pt);
      } else if (type == 'wheel') {
        final dy = parseTvWheel(data);
        if (dy != null) widget.onWheel?.call(dy);
      } else if (type == 'escape') {
        widget.onEscape?.call();
      }
    } catch (_) {
      // Ignore malformed bridge messages.
    }
  }

  void _resetScale() => _send((action: 'resetScale', payload: null));

  void _send(CntTvCommand command) {
    if (!_isReady || _controller == null) return;
    final payload = jsonEncode(command.payload);
    _controller!.runJavaScript(
      'window.cntChartCommand("${command.action}", $payload);',
    );
  }

  @override
  void didUpdateWidget(covariant CntTradingViewChartImpl oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.data.since(oldWidget.data).forEach(_send);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_resetScale);
      widget.controller?.addListener(_resetScale);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_unsupportedPlatform || _controller == null) {
      return Center(
        child: Text(
          'TradingView Lightweight Charts v5 (${widget.data.bars.length} velas)',
          style: context.cntText.caption,
        ),
      );
    }
    return WebViewWidget(controller: _controller!);
  }
}
