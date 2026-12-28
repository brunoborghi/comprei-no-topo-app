import 'dart:io';

import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/trade_mark.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_candle_countdown.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_bridge.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

CntTvTheme _theme(CntColors c) =>
    CntTvTheme.from(c, CntChartTheme.fromColors(c));

void main() {
  final palettes = {
    'escuro': CntColors.dark,
    'claro': CntColors.light,
    'escuro, alto contraste': CntColors.darkHighContrast,
    'claro, alto contraste': CntColors.lightHighContrast,
  };

  for (final MapEntry(key: name, value: c) in palettes.entries) {
    test('tema $name: superfícies, velas e série saem dos tokens', () {
      final json = _theme(c).toJson();
      expect(json['mode'], c.isDarkPalette ? 'dark' : 'light');
      expect(json['background'], tvColor(c.card));
      expect(json['text'], tvColor(c.textTertiary));
      expect(json['grid'], tvColor(c.borderFaint));
      expect(json['crosshair'], tvColor(c.borderStrong));
      expect(json['up'], tvColor(c.positive));
      expect(json['down'], tvColor(c.negative));
      expect(json['line'], tvColor(c.primary));
      expect(json['volumeAlpha'], .34);
      expect(json['highContrast'], c.highContrast);
    });

    test('tema $name: a legenda tem a cor da linha desenhada', () {
      final chart = CntChartTheme.fromColors(c);
      final json = _theme(c).toJson();
      final sent = json['indicators']! as Map<String, Object>;
      // A legenda mostra a cor cheia. O desenho pode ter transparência.
      for (final key in const CntTvIndicatorFlags().toJson().keys) {
        final drawn = key == 'volume' ? json['up'] : sent[key];
        expect(
          drawn,
          tvColor(
            chart.indicators[key]!.withValues(
              alpha: key == 'volume' ? 1 : null,
            ),
          ),
          reason: key,
        );
        expect(
          chart.indicatorDot(key),
          chart.indicators[key]!.withValues(alpha: 1),
          reason: key,
        );
      }
    });
  }

  test('cor opaca vai em hexadecimal e translúcida em rgba', () {
    expect(tvColor(const Color(0xFF0A0B0C)), '#0A0B0C');
    expect(
      tvColor(const Color(0xFFAF97FF).withValues(alpha: .2)),
      'rgba(175, 151, 255, 0.2)',
    );
  });

  testWidgets('largura, escala de texto e movimento reduzido chegam ao tema', (
    tester,
  ) async {
    late Map<String, Object> narrow, wide;
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: MediaQuery(
          data: const MediaQueryData(
            textScaler: TextScaler.linear(1.5),
            disableAnimations: true,
          ),
          child: Builder(
            builder: (context) {
              narrow = CntTvTheme.of(context, width: 390).toJson();
              wide = CntTvTheme.of(context, width: 900).toJson();
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(narrow['fontSize'], 15);
    expect(wide['fontSize'], 16.5);
    expect(wide['reducedMotion'], isTrue);
  });

  group('comandos', () {
    const bars = <CandleBarEntity>[];
    CntTvChartData data({
      List<CandleBarEntity> bars = bars,
      CntTvTheme? theme,
      String key = 'VALE3|6mo|1d',
      CntTvIndicatorFlags indicators = const CntTvIndicatorFlags(),
      List<CntTvDrawing> drawings = const [],
      List<CntTvMarker> markers = const [],
      List<CntTvPriceLine> lines = const [],
    }) => CntTvChartData(
      bars: bars,
      theme: theme,
      seriesKey: key,
      chartStyle: CntTvChartStyle.candlestick,
      indicators: indicators,
      isIntraday: false,
      drawings: drawings,
      markers: markers,
      priceLines: lines,
    );
    List<String> actions(CntTvChartData from, CntTvChartData to) => [
      for (final command in to.since(from)) command.action,
    ];
    final dark = _theme(CntColors.dark), light = _theme(CntColors.light);

    test('nada mudou, nada é enviado', () {
      expect(
        actions(data(theme: dark), data(theme: _theme(CntColors.dark))),
        isEmpty,
      );
    });

    test('tema e indicadores não pedem outro desenho', () {
      expect(actions(data(theme: dark), data(theme: light)), ['applyTheme']);
      expect(
        actions(
          data(theme: dark),
          data(theme: light, indicators: const CntTvIndicatorFlags(macd: true)),
        ),
        ['applyTheme', 'setIndicators'],
      );
    });

    const marker = CntTvMarker(
      id: '0',
      time: 86400,
      kind: TradeKind.purchase,
      color: Color(0xFFFF7686),
    );
    const line = CntTvPriceLine(
      price: 9.38,
      title: 'PM',
      color: Color(0xFFFFFFFF),
      labelColor: Color(0xFF19191E),
      labelText: Color(0x80FFFFFF),
    );

    test('marcadores e níveis vão sozinhos, na forma do contrato', () {
      final sent = data(
        theme: dark,
        markers: const [marker],
        lines: const [line],
      ).since(data(theme: dark));
      expect(sent, hasLength(2));
      expect(sent.first.action, 'setMarkers');
      expect(sent.first.payload, [
        {'id': '0', 'time': 86400, 'kind': 'purchase', 'color': '#FF7686'},
      ]);
      expect(sent.last.action, 'setPriceLines');
      expect(sent.last.payload, [
        {
          'price': 9.38,
          'title': 'PM',
          'color': '#FFFFFF',
          'labelColor': '#19191E',
          'labelText': 'rgba(255, 255, 255, 0.502)',
        },
      ]);
      expect(
        actions(
          data(theme: dark, markers: const [marker]),
          data(theme: dark, markers: [marker].toList()),
        ),
        isEmpty,
      );
    });

    test(
      'o desenho completo só leva os campos novos quando há o que marcar',
      () {
        Map<String, dynamic> payload(CntTvChartData data) =>
            data.render.payload! as Map<String, dynamic>;
        expect(
          payload(data(theme: dark)).keys,
          isNot(anyOf(contains('markers'), contains('priceLines'))),
        );
        final full = payload(
          data(theme: dark, markers: const [marker], lines: const [line]),
        );
        expect((full['markers'] as List).single, marker.toJson());
        expect((full['priceLines'] as List).single, line.toJson());
      },
    );

    test('a página diz qual marcador está sob o ponteiro', () {
      expect(parseTvMarker({'id': '3', 'x': 12, 'y': 40.5}), (
        id: '3',
        at: const Offset(12, 40.5),
      ));
      for (final raw in [
        null,
        'x',
        {'id': 3, 'x': 1, 'y': 1},
        {'id': '3', 'x': double.nan, 'y': 1},
      ]) {
        expect(parseTvMarker(raw), isNull);
      }
    });

    test('velas, série e desenhos pedem o desenho completo', () {
      expect(actions(data(), data(bars: [])), ['render']);
      expect(actions(data(), data(key: 'PETR4|6mo|1d')), ['render']);
      expect(
        actions(
          data(theme: dark),
          data(
            theme: light,
            drawings: const [
              CntTvDrawing.horizontal(id: 'h', price: 1, label: ''),
            ],
          ),
        ),
        ['render'],
      );
    });

    test('desenho sem cor própria deixa a cor para o tema', () {
      final payload =
          data(
                theme: dark,
                drawings: const [
                  CntTvDrawing.horizontal(id: 'h', price: 1, label: ''),
                ],
              ).render.payload!
              as Map<String, dynamic>;
      expect((payload['drawings'] as List).single, isNot(contains('color')));
      expect(payload['seriesKey'], 'VALE3|6mo|1d');
      expect((payload['theme'] as Map)['drawing'], {
        'horizontal': '#F8C829',
        'trend': '#6EE4FF',
      });
    });
  });

  test('a página embute a fonte e responde a cada comando', () {
    final page = File('assets/charts/tv_chart.html').readAsStringSync();
    expect(page, contains('url(data:font/woff;base64,'));
    expect(
      page,
      contains(
        'const actions = { render: renderCntChart, applyTheme, setIndicators, setMarkers, setPriceLines, resetScale };',
      ),
    );
  });

  test('tempo restante da vela', () {
    final at = DateTime.utc(2026, 12, 28, 18, 3, 20);
    expect(candleRemaining(at, 300), '01:40');
    expect(candleRemaining(at, 86400), '05:56:40');
    expect(CntLiveMarketHelpers.candleLabel('6M'), 'Vela diária');
  });

  testWidgets('o contador anda a cada segundo e para ao desmontar', (
    tester,
  ) async {
    var now = DateTime.utc(2026, 12, 28, 18, 3, 20);
    await withClock(Clock(() => now), () async {
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: const Center(child: CntCandleCountdown(intervalSeconds: 300)),
        ),
      );
      expect(find.text('01:40'), findsOneWidget);
      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('01:39'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
