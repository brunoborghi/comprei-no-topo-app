import 'dart:async';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_bridge.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart_mobile.dart';
import 'package:material_ui/material_ui.dart';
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
  final scripts = <String>[];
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

  @override
  Future<void> runJavaScript(String javaScript) async =>
      scripts.add(javaScript);

  void ready() => channel.onMessageReceived(
    const JavaScriptMessage(message: '{"type":"ready","data":null}'),
  );

  void panes(String data) => channel.onMessageReceived(
    JavaScriptMessage(message: '{"type":"panes","data":$data}'),
  );

  void hover() => channel.onMessageReceived(
    const JavaScriptMessage(message: '{"type":"hover","data":null}'),
  );
}

CntTvChartData data({String? line, bool macd = false}) => CntTvChartData(
  bars: const [],
  theme: line == null ? null : CntTvTheme({'line': line}),
  chartStyle: CntTvChartStyle.line,
  indicators: CntTvIndicatorFlags(macd: macd),
  isIntraday: false,
);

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

  Widget chart(VoidCallback hover) =>
      CntTradingViewChartImpl(data: data(), onHoverBar: (_) => hover());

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

  testWidgets('o título de cada painel segue a posição que a página informa', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: const CntTradingViewChart(
          bars: [],
          chartStyle: CntTvChartStyle.line,
          indicators: CntTvIndicatorFlags(),
          isIntraday: false,
        ),
      ),
    );
    final controller = platform.controller..registered.complete();
    await tester.pump();
    controller.ready();
    // Sem a mensagem, o gráfico fica como antes.
    expect(find.text('RSI 14'), findsNothing);

    controller.panes(
      '[{"name":"rsi","top":300,"height":90},'
      '{"name":"macd","top":391.5,"height":90},{"name":"rsi"}]',
    );
    await tester.pump();
    final top = tester.getTopLeft(find.byType(CntTradingViewChart)).dy;
    expect(tester.getTopLeft(find.text('RSI 14')).dy - top, 304);
    expect(tester.getTopLeft(find.text('MACD 12, 26, 9')).dy - top, 395.5);

    controller.panes('[]');
    await tester.pump();
    expect(find.text('RSI 14'), findsNothing);
    controller.panes('null');
    expect(tester.takeException(), isNull);
  });

  testWidgets('manda só o comando que a mudança pede', (tester) async {
    final scale = CntTvChartController();
    addTearDown(scale.dispose);
    Widget chart(CntTvChartData data) =>
        CntTradingViewChartImpl(data: data, controller: scale);
    await tester.pumpWidget(chart(data(line: '#111111')));
    final controller = platform.controller..registered.complete();
    await tester.pump();
    scale.resetScale();
    expect(controller.scripts, isEmpty, reason: 'a página ainda não abriu');

    controller.ready();
    expect(
      controller.scripts.single,
      startsWith('window.cntChartCommand("render", {'),
    );
    controller.scripts.clear();

    await tester.pumpWidget(chart(data(line: '#222222')));
    expect(controller.scripts, [
      'window.cntChartCommand("applyTheme", {"line":"#222222"});',
    ]);
    controller.scripts.clear();

    await tester.pumpWidget(chart(data(line: '#222222', macd: true)));
    expect(
      controller.scripts.single,
      startsWith('window.cntChartCommand("setIndicators", {"volume":true'),
    );
    controller.scripts.clear();

    scale.resetScale();
    expect(controller.scripts, ['window.cntChartCommand("resetScale", null);']);

    await tester.pumpWidget(const SizedBox());
    controller.scripts.clear();
    scale.resetScale();
    expect(controller.scripts, isEmpty);
  });
}
