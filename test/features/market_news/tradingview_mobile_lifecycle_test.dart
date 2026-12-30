import 'dart:async';
import 'dart:ui';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/trade_mark.dart';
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

  void marker(String data) => channel.onMessageReceived(
    JavaScriptMessage(message: '{"type":"marker","data":$data}'),
  );

  void wheel(String data) => channel.onMessageReceived(
    JavaScriptMessage(message: '{"type":"wheel","data":$data}'),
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

  testWidgets('a roda sobre as velas rola o painel, e no fim dele a página', (
    tester,
  ) async {
    final outer = ScrollController(), inner = ScrollController();
    addTearDown(outer.dispose);
    addTearDown(inner.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: ListView(
          controller: outer,
          children: [
            SizedBox(
              height: 400,
              child: SingleChildScrollView(
                controller: inner,
                child: SizedBox(
                  height: 500,
                  child: CntTradingViewChart(
                    bars: _bars,
                    chartStyle: CntTvChartStyle.candlestick,
                    indicators: const CntTvIndicatorFlags(),
                    isIntraday: false,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    );
    final controller = platform.controller..registered.complete();
    await tester.pump();
    controller.ready();
    controller.wheel('{"dy":60}');
    expect((inner.offset, outer.offset), (60, 0));
    controller.wheel('{"dy":60}');
    expect((inner.offset, outer.offset), (100, 0));
    controller.wheel('{"dy":60}');
    expect((inner.offset, outer.offset), (100, 60));
    controller.wheel('{"dy":"x"}');
    controller.wheel('null');
    expect((inner.offset, outer.offset), (100, 60));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a etiqueta abre sobre o marcador e o quadro solta o ponteiro', (
    tester,
  ) async {
    final day = DateTime.utc(2026, 3, 4);
    Widget page({bool covered = false}) => MaterialApp(
      theme: CntTheme.dark(),
      home: Center(
        child: SizedBox(
          width: 600,
          height: 400,
          child: CntTradingViewChart(
            bars: _bars,
            chartStyle: CntTvChartStyle.candlestick,
            indicators: const CntTvIndicatorFlags(),
            isIntraday: false,
            seriesKey: 'VALE3',
            disablePointerEvents: covered,
            trades: [
              TradeMark(
                kind: TradeKind.purchase,
                date: day,
                quantity: 10,
                price: 9.3801,
                nearTop: true,
              ),
            ],
            averagePrice: 9.3801,
            tradeLabel: (_, mark) => Text('compra de ${mark.quantity}'),
          ),
        ),
      ),
    );
    await tester.pumpWidget(page());
    final controller = platform.controller;
    controller.registered.complete();
    await tester.pump();
    controller.ready();
    await tester.pump();
    final sent = controller.scripts.last;
    expect(sent, contains('"kind":"purchase","color":"#FF7686"'));
    expect(sent, contains('"price":9.38,"title":"PM"'));

    bool blocked() => tester
        .widget<CntTradingViewChartImpl>(find.byType(CntTradingViewChartImpl))
        .disablePointerEvents;
    final label = find.text('compra de 10.0');
    controller.marker('{"id":"7","x":300,"y":200}');
    await tester.pump();
    expect(label, findsNothing);
    controller.marker('{"id":"0","x":300,"y":200}');
    await tester.pump();
    expect(label, findsOneWidget);
    expect(blocked(), isTrue);
    final box = tester.getRect(find.byType(CntTradingViewChart));
    expect(tester.getRect(label).bottom, lessThan(box.top + 200));
    // A página avisa que o ponteiro saiu dela. Quem fecha é o Flutter.
    controller.marker('null');
    await tester.pump();
    expect(label, findsOneWidget);

    await tester.tapAt(box.topLeft + const Offset(20, 20));
    await tester.pump();
    expect(label, findsNothing);
    expect(blocked(), isFalse);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: box.topLeft + const Offset(300, 200));
    addTearDown(mouse.removePointer);
    controller.marker('{"id":"0","x":300,"y":200}');
    await tester.pump();
    await mouse.moveTo(box.topLeft + const Offset(304, 204));
    await tester.pump();
    expect(label, findsOneWidget);
    await mouse.moveTo(box.topLeft + const Offset(340, 240));
    await tester.pump();
    expect(label, findsNothing);

    controller.marker('{"id":"0","x":300,"y":200}');
    await tester.pump();
    await tester.pumpWidget(page(covered: true));
    expect(label, findsNothing);
  });
}

final _bars = [
  for (final day in [2, 3, 4, 5])
    CandleBarEntity(
      time: DateTime.utc(2026, 3, day).millisecondsSinceEpoch ~/ 1000,
      open: 9,
      high: 10,
      low: 8,
      close: 9,
      volume: 1,
    ),
];
