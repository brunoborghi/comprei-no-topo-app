import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/market_intelligence_models.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/technical_indicators_service.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLiveMarketRepository extends Mock implements LiveMarketRepository {}

void main() {
  setUpAll(() => registerFallbackValue(const NewsFeedQuery()));
  final now = DateTime.utc(2026, 12, 18);

  group('TechnicalIndicatorsService e PriceAlertEntity', () {
    const indicators = TechnicalIndicatorsService();

    test('computes SMA, EMA, and RSI deterministically', () {
      final bars = List.generate(
        25,
        (i) => CandleBarEntity(
          time: i,
          open: 10.0 + i,
          high: 11.0 + i,
          low: 9.5 + i,
          close: 10.5 + i,
          volume: 1000,
        ),
      );

      final sma = indicators.computeSma(bars, period: 20);
      final ema = indicators.computeEma(bars, period: 9);
      final rsi = indicators.computeRsi(bars, period: 14);

      expect(sma[18], isNull);
      expect(sma[19], isNotNull);
      expect(ema.last, isNotNull);
      expect(rsi.last, closeTo(100.0, 0.01)); // strictly rising closes
    });

    test('disparado é o alerta que o servidor desligou ao disparar', () {
      PriceAlertEntity alert({required bool active, DateTime? firedAt}) =>
          PriceAlertEntity(
            id: 'a1',
            ownerId: 'u',
            ticker: 'ITUB4',
            ruleType: AlertRuleType.belowPrice,
            targetValue: 38,
            note: '',
            active: active,
            createdAt: now,
            updatedAt: now,
            lastFiredAt: firedAt,
          );
      expect(alert(active: false, firedAt: now).isFired, isTrue);
      expect(alert(active: true).isFired, isFalse);
      expect(alert(active: false).isFired, isFalse);
      // Reativado, guarda o último disparo e volta a vigiar.
      final again = alert(active: false, firedAt: now).copyWith(active: true);
      expect((again.isFired, again.lastFiredAt), (false, now));
    });
  });

  group('Market Intelligence Models Serialization', () {
    test('parses CandleSeriesModel, NewsItemModel, and PriceAlertModel', () {
      final candles = CandleSeriesModel.fromJson(const {
        'symbol': 'PETR4',
        'name': 'Petrobras PN',
        'currency': 'BRL',
        'bars': [
          {
            'time': 1700000000,
            'open': 35.0,
            'high': 36.0,
            'low': 34.5,
            'close': 35.8,
            'volume': 5000000,
          },
        ],
      }).entity;
      expect(candles.bars.length, 1);
      expect(candles.bars.first.close, closeTo(35.8, 0.01));

      final news = NewsItemModel.fromJson(const {
        'id': 'n1',
        'title': 'Resultados Itaú',
        'publisher': 'InfoMoney',
        'link': 'https://example.com',
        'publishedAt': '2026-12-18T12:00:00Z',
        'category': 'Carteira',
        'relatedTickers': ['itub4'],
        'source': 'rss',
      }).entity;
      expect(news.relatedTickers, ['ITUB4']);

      final alert = PriceAlertModel.fromFirestore(const {
        'ownerId': 'u1',
        'ticker': 'itub4',
        'ruleType': 'below_price',
        'targetValue': 38.0,
        'note': 'Alvo',
        'active': true,
      }, documentId: 'alert_1').entity;
      expect(alert.ticker, 'ITUB4');
      expect(alert.ruleType, AlertRuleType.belowPrice);
    });
  });

  group('NewsFocusBloc (live-market-and-news-focus spec)', () {
    late _MockLiveMarketRepository repo;

    setUp(() {
      repo = _MockLiveMarketRepository();
      when(() => repo.fetchFocusIndicators(read: any(named: "read")))
          .thenAnswer(
            (_) async => const Success(
              FocusBulletinEntity(
                indicators: [],
                source: 'bcb_public',
                updatedAt: '2026-12-18T12:00:00Z',
              ),
            ),
          );
      when(
        () => repo.fetchMarketCalendar(
          read: any(named: "read"),
          tickers: any(named: 'tickers'),
        ),
      ).thenAnswer((_) async => const Success([]));
      when(() => repo.fetchNewsFeed(any(), read: any(named: 'read')))
          .thenAnswer(
            (_) async => Success(
              FeedItems([
                NewsItemEntity(
                  id: '1',
                  title: 'ITUB4 anuncia proventos',
                  publisher: 'B3',
                  link: '',
                  publishedAt: now,
                  category: 'Carteira',
                  relatedTickers: const ['ITUB4'],
                  source: 'yahoo',
                ),
                NewsItemEntity(
                  id: '2',
                  title: 'Notícia macro sem ticker',
                  publisher: 'BCB',
                  link: '',
                  publishedAt: now,
                  category: 'Macro',
                  relatedTickers: const [],
                  source: 'rss',
                ),
              ], partial: false),
            ),
          );
    });

    blocTest<NewsFocusBloc, NewsFocusState>(
      'filters news strictly to owned tickers when Somente minha carteira is toggled',
      build: () => NewsFocusBloc(repo),
      act: (bloc) async {
        bloc.add(const NewsFocusLoaded(portfolioTickers: ['ITUB4']));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const NewsPortfolioOnlyToggled(true));
      },
      expect: () => [
        isA<NewsFocusState>().having(
          (s) => s.status,
          'status',
          NewsFocusStatus.loading,
        ),
        isA<NewsFocusState>().having(
          (s) => s.status,
          'status',
          NewsFocusStatus.loading,
        ),
        isA<NewsFocusState>()
            .having((s) => s.status, 'status', NewsFocusStatus.loading)
            .having((s) => s.focusPending, 'focusPending', false)
            .having((s) => s.calendarPending, 'calendarPending', false),
        isA<NewsFocusState>()
            .having((s) => s.status, 'status', NewsFocusStatus.ready)
            .having((s) => s.visibleNews.length, 'visibleNews.length', 2),
        isA<NewsFocusState>()
            .having((s) => s.onlyPortfolio, 'onlyPortfolio', isTrue)
            .having((s) => s.visibleNews.length, 'visibleNews.length', 1)
            .having((s) => s.visibleNews.first.id, 'first.id', '1'),
      ],
    );

    blocTest<NewsFocusBloc, NewsFocusState>(
      'calendar portfolio filter keeps owned tickers and macro events',
      build: () {
        when(
          () => repo.fetchMarketCalendar(
            read: any(named: "read"),
            tickers: any(named: 'tickers'),
          ),
        ).thenAnswer(
          (_) async => const Success([
            MarketEventEntity(
              id: 'copom',
              date: '2026-12-08',
              title: 'Reunião do Copom',
              category: 'Copom',
            ),
            MarketEventEntity(
              id: 'wege',
              date: '2026-12-15',
              title: 'Provento WEGE3',
              category: 'Datas-Com',
              ticker: 'WEGE3',
            ),
            MarketEventEntity(
              id: 'itub',
              date: '2026-12-16',
              title: 'Provento ITUB4',
              category: 'Datas-Com',
              ticker: 'ITUB4',
            ),
          ]),
        );
        return NewsFocusBloc(repo);
      },
      act: (bloc) async {
        bloc.add(const NewsFocusLoaded(portfolioTickers: ['WEGE3']));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const NewsCalendarPortfolioOnlyToggled(true));
      },
      verify: (bloc) {
        expect(
          bloc.state.visibleEvents.map((e) => e.id),
          containsAll(['copom', 'wege']),
        );
        expect(
          bloc.state.visibleEvents.map((e) => e.id),
          isNot(contains('itub')),
        );
      },
    );
  });
}
