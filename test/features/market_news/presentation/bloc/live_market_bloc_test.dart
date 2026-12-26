import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/preferences/macro_strip_store.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockLiveMarketRepo extends Mock implements LiveMarketRepository {}

class _MockMarketQuotesRepo extends Mock implements MarketQuotesRepository {}

void main() {
  final now = DateTime.utc(2026, 12, 18);

  group('CntTradingViewChart payload & bridge helpers', () {
    test('builds exact payload expected by tv_chart.html renderCntChart()', () {
      final bars = [
        const CandleBarEntity(
          time: 1700000000,
          open: 35.0,
          high: 36.2,
          low: 34.8,
          close: 35.9,
          volume: 1200000,
        ),
      ];

      final map = buildCntTradingViewPayloadMap(
        bars: bars,
        isDark: true,
        chartStyle: CntTvChartStyle.area,
        indicators: const CntTvIndicatorFlags(macd: true, bollinger: true),
        isIntraday: false,
        drawings: const [
          CntTvDrawing.horizontal(id: 'h1', price: 35.5, label: 'S/R 35,50'),
        ],
      );

      expect(map['theme'], 'dark');
      expect(map['chartStyle'], 'area');
      expect((map['indicators'] as Map)['macd'], isTrue);
      expect((map['indicators'] as Map)['bollinger'], isTrue);
      expect((map['drawings'] as List).length, 1);
      expect(
        CntTradingViewHeightHelper.computeHeight(
          isMobile: false,
          isFullscreen: false,
          indicators: const CntTvIndicatorFlags(rsi: true, macd: true),
        ),
        580,
      );
    });

    test('parses hover OHLCV bar and click point from JS bridge', () {
      final bar = parseTvHoverBar(const {
        'time': 1700000000,
        'open': 35.0,
        'high': 36.0,
        'low': 34.0,
        'close': 35.5,
        'volume': 900000,
      });
      expect(bar?.close, closeTo(35.5, 0.01));

      final pt = parseTvClickPoint(const {'time': 1700000000, 'price': 35.567});
      expect(pt?.price, closeTo(35.57, 0.01));
    });
  });

  group('LiveMarketBloc (1:1 LiveMarketView.tsx)', () {
    late _MockLiveMarketRepo liveRepo;
    late _MockMarketQuotesRepo quotesRepo;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      liveRepo = _MockLiveMarketRepo();
      quotesRepo = _MockMarketQuotesRepo();

      when(() => quotesRepo.fetchQuotes(any())).thenAnswer(
        (_) async => Success(
          MarketQuotesBatchEntity(
            quotes: {
              '^BVSP': LiveQuoteEntity(
                ticker: '^BVSP',
                price: 132000,
                changePct: 1.1,
                currency: 'BRL',
                source: 'yahoo',
                updatedAt: now,
              ),
            },
            liveCount: 1,
            requestedCount: 5,
            fetchedAt: now,
          ),
        ),
      );

      when(
        () => liveRepo.fetchCandles(
          symbol: any(named: 'symbol'),
          range: any(named: 'range'),
          interval: any(named: 'interval'),
        ),
      ).thenAnswer(
        (_) async => Success(
          CandleSeriesEntity(
            symbol: 'PETR4',
            resolvedSymbol: 'PETR4.SA',
            name: 'Petrobras PN',
            exchange: 'B3',
            currency: 'BRL',
            regularMarketPrice: 38.4,
            changePct: 1.5,
            range: '6mo',
            interval: '1d',
            isIntraday: false,
            bars: const [
              CandleBarEntity(
                time: 1700000000,
                open: 37.5,
                high: 38.6,
                low: 37.2,
                close: 38.4,
                volume: 2500000,
              ),
            ],
            fetchedAt: now,
          ),
        ),
      );
    });

    test('late interval cannot replace newest series', () async {
      final pending = Completer<void>();
      final started = Completer<void>();
      when(
        () =>
            liveRepo.fetchCandles(symbol: 'PETR4', range: '1d', interval: '5m'),
      ).thenAnswer((_) async {
        started.complete();
        await pending.future;
        return Success(
          CandleSeriesEntity(
            symbol: 'PETR4',
            resolvedSymbol: 'PETR4.SA',
            name: 'PN',
            exchange: 'B3',
            currency: 'BRL',
            regularMarketPrice: 1,
            changePct: null,
            range: '1d',
            interval: '5m',
            isIntraday: true,
            bars: const [],
            fetchedAt: DateTime.now(),
          ),
        );
      });
      final bloc = LiveMarketBloc(liveRepo, quotesRepo, MacroStripStore.fromSharedPreferences(prefs));
      addTearDown(bloc.close);
      bloc.add(
        const LiveMarketSymbolRequested(
          symbol: 'PETR4',
          timeframe: CntTvTimeframe.d1,
        ),
      );
      await started.future;
      final done = bloc.stream.firstWhere((s) => s.series?.range == '6mo');
      bloc.add(
        const LiveMarketSymbolRequested(
          symbol: 'PETR4',
          timeframe: CntTvTimeframe.m6,
        ),
      );
      await done;
      pending.complete();
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.series?.range, '6mo');
    });
    blocTest<LiveMarketBloc, LiveMarketState>(
      'toggles styles, indicators, and adds/clears horizontal support drawing',
      build: () => LiveMarketBloc(liveRepo, quotesRepo, MacroStripStore.fromSharedPreferences(prefs)),
      act: (bloc) {
        bloc
          ..add(const LiveMarketStyleChanged(CntTvChartStyle.line))
          ..add(const LiveMarketIndicatorToggled('macd'))
          ..add(const LiveMarketDrawToolChanged(CntTvDrawTool.horizontal))
          ..add(
            const LiveMarketChartClicked(
              CntTvClickPoint(time: 1700000000, price: 38.0),
            ),
          )
          ..add(const LiveMarketDrawingsCleared());
      },
      expect: () => [
        isA<LiveMarketState>().having(
          (s) => s.chartStyle,
          'style',
          CntTvChartStyle.line,
        ),
        isA<LiveMarketState>().having((s) => s.indicators.macd, 'macd', isTrue),
        isA<LiveMarketState>().having(
          (s) => s.drawTool,
          'tool',
          CntTvDrawTool.horizontal,
        ),
        isA<LiveMarketState>()
            .having((s) => s.drawTool, 'tool reset', CntTvDrawTool.cursor)
            .having((s) => s.activeDrawings.length, 'drawings', 1),
        isA<LiveMarketState>().having(
          (s) => s.activeDrawings,
          'cleared',
          isEmpty,
        ),
      ],
    );
  });
}
