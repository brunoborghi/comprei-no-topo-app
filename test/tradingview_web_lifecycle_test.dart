// Keep this file at the root of test. Flutter 3.50.3 writes Windows path
// separators directly into the JavaScript test selector for nested files.
@TestOn('chrome')
library;

import 'dart:ui_web' as ui_web;

import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_bridge.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart_web.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;

class _Registry extends Fake implements ui_web.PlatformViewRegistry {
  final frames = <int, web.HTMLIFrameElement>{};
  int created = 0;

  @override
  Object getViewById(int viewId) => frames[viewId]!;

  Future<Object?> handle(MethodCall call) async {
    if (call.method == 'create') {
      final args = call.arguments as Map<Object?, Object?>;
      expect(
        args['viewType'],
        ui_web.PlatformViewRegistry.defaultVisibleViewType,
      );
      expect(args['params'], {'tagName': 'iframe'});
      frames[args['id']! as int] = web.HTMLIFrameElement();
      created++;
    } else if (call.method == 'dispose') {
      frames.remove(call.arguments);
    }
    return null;
  }
}

void main() {
  testWidgets('reutiliza o iframe e o libera ao desmontar', (tester) async {
    final registry = _Registry();
    ui_web.debugOverridePlatformViewRegistry(registry);
    addTearDown(() => ui_web.debugOverridePlatformViewRegistry(null));
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      SystemChannels.platform_views,
      registry.handle,
    );
    messenger.setMockMessageHandler('flutter/assets', (_) async => ByteData(0));

    Widget chart({bool covered = false}) => Directionality(
      textDirection: TextDirection.ltr,
      child: CntTradingViewChartImpl(
        data: CntTvChartData(
          bars: const [],
          theme: CntTvTheme({'mode': covered ? 'dark' : 'light'}),
          chartStyle: CntTvChartStyle.line,
          indicators: const CntTvIndicatorFlags(),
          isIntraday: false,
        ),
        disablePointerEvents: covered,
      ),
    );

    await tester.pumpWidget(chart());
    final frame = registry.frames.values.single;
    expect(frame.style.pointerEvents, 'auto');
    await tester.pumpWidget(chart(covered: true));
    expect(registry.frames.values.single, same(frame));
    expect(frame.style.pointerEvents, 'none');
    expect(registry.created, 1);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(registry.frames, isEmpty);
    await tester.pumpWidget(chart());
    expect(registry.frames.values.single, isNot(same(frame)));
    expect(registry.created, 2);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(registry.frames, isEmpty);
  });
}
