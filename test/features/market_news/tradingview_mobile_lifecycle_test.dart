import 'dart:async';

import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart_mobile.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

class _Platform extends WebViewPlatform {
  late _Controller controller;

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) => controller = _Controller(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) => _View(params);
}

class _View extends PlatformWebViewWidget {
  _View(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox();
}

class _Controller extends PlatformWebViewController {
  _Controller(super.params) : super.implementation();

  final registered = Completer<void>();
  final removed = <String>[];
  final assets = <String>[];
  late JavaScriptChannelParams channel;

  @override
  Future<void> setJavaScriptMode(JavaScriptMode mode) async {}

  @override
  Future<void> setBackgroundColor(Color color) async {}

  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) {
    channel = params;
    return registered.future;
  }

  @override
  Future<void> removeJavaScriptChannel(String name) async => removed.add(name);

  @override
  Future<void> loadFlutterAsset(String key) async => assets.add(key);

  void hover() => channel.onMessageReceived(
    const JavaScriptMessage(message: '{"type":"hover","data":null}'),
  );
}

void main() {
  late _Platform platform;
  setUp(() {
    final previous = WebViewPlatform.instance;
    platform = _Platform();
    WebViewPlatform.instance = platform;
    if (previous != null) {
      addTearDown(() => WebViewPlatform.instance = previous);
    }
  });

  Widget chart(VoidCallback hover) => CntTradingViewChartImpl(
    bars: const [],
    isDark: false,
    chartStyle: CntTvChartStyle.line,
    indicators: const CntTvIndicatorFlags(),
    isIntraday: false,
    onHoverBar: (_) => hover(),
  );

  testWidgets('remove o canal e ignora mensagens atrasadas', (tester) async {
    var updates = 0;
    await tester.pumpWidget(chart(() => updates++));
    final controller = platform.controller;
    expect(controller.channel.name, 'CntChartBridge');
    expect(controller.assets, isEmpty);
    controller.registered.complete();
    await tester.pump();
    expect(controller.assets, ['assets/charts/tv_chart.html']);
    controller.hover();
    expect(updates, 1);

    await tester.pumpWidget(const SizedBox());
    expect(controller.removed, ['CntChartBridge']);
    controller.hover();
    expect(updates, 1);
  });

  testWidgets('desmontagem durante o registro não carrega o HTML', (
    tester,
  ) async {
    var updates = 0;
    await tester.pumpWidget(chart(() => updates++));
    final controller = platform.controller;
    await tester.pumpWidget(const SizedBox());
    controller.registered.complete();
    await tester.pump();
    expect(controller.assets, isEmpty);
    expect(controller.removed, ['CntChartBridge']);
    controller.hover();
    expect(updates, 0);
  });
}
