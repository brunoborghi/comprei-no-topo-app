import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/core/network/settings_api.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_reads.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/live_market_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/market_intelligence_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/market_quotes_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_overview_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:dio/dio.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Store extends Mock implements FirebaseFirestore {}

class _Prefs extends Mock implements SharedPreferences {}

const _keep = MarketKeep.news;
const _limit = Duration(seconds: 300);

void main() {
  late Dio dio;
  late SessionAccess session;
  late MarketReads reads;
  late MarketRemoteDataSourceImpl remote;
  late LiveMarketRepositoryImpl live;
  late List<RequestOptions> requests;
  Completer<void>? gate;
  late Object? Function(RequestOptions) answer;

  setUp(() {
    dio = Dio();
    session = SessionAccess()
      ..bind(dio)
      ..begin('A');
    reads = MarketReads(dio);
    remote = MarketRemoteDataSourceImpl(dio);
    live = LiveMarketRepositoryImpl(dio, _Store(), _Prefs());
    requests = [];
    gate = null;
    answer = (_) => <String, dynamic>{'items': <Object?>[], 'total': 0};
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          requests.add(options);
          await gate?.future;
          final body = answer(options);
          if (body == null) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
              ),
            );
          } else {
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: body as Map<String, dynamic>,
              ),
            );
          }
        },
      ),
    );
  });
  tearDown(() => dio.close(force: true));

  /// Pede e deixa a resposta chegar.
  void ask(
    FakeAsync time, {
    String path = '/x',
    Map<String, Object> query = const {},
    CancelToken? token,
    MarketKeep? keep = _keep,
  }) {
    unawaited(
      reads
          .get(path, query, keep: keep, cancelToken: token)
          .then<void>((_) {}, onError: (_) {}),
    );
    time.elapse(Duration.zero);
  }

  group('prazo', () {
    test('dentro dele não há pedido; vencido, há', () {
      fakeAsync((time) {
        ask(time);
        time.elapse(_limit - const Duration(seconds: 1));
        ask(time);
        expect(requests, hasLength(1));
        time.elapse(const Duration(seconds: 1));
        ask(time);
        expect(requests, hasLength(2));
      });
    });

    test(
      'a configuração que chega depois muda o prazo do que já está guardado',
      () {
        fakeAsync((time) {
          ask(time);
          answer = (_) => <String, dynamic>{
            'values': {'clientCache.newsSeconds': 60},
          };
          unawaited(SettingsApi(dio).read());
          time.elapse(const Duration(seconds: 60));
          ask(time);
          expect(requests.map((r) => r.path), ['/x', '/api/v1/config', '/x']);
        });
      },
    );

    test('sem tipo de guarda, cada leitura é um pedido', () {
      fakeAsync((time) {
        ask(time, keep: null);
        ask(time, keep: null);
        expect(requests, hasLength(2));
      });
    });

    test('a ordem dos ativos não muda a chave, e outro filtro muda', () {
      fakeAsync((time) {
        ask(time, query: {'tickers': 'B,A', 'page': 1});
        ask(time, query: {'page': 1, 'tickers': 'A,B'});
        ask(time, query: {'page': 2, 'tickers': 'A,B'});
        expect(requests, hasLength(2));
      });
    });

    test('acima do limite sai a resposta mais antiga', () {
      fakeAsync((time) {
        for (var i = 0; i <= MarketReads.capacity; i++) {
          ask(time, path: '/$i');
        }
        requests.clear();
        ask(time, path: '/1');
        expect(requests, isEmpty);
        ask(time, path: '/0');
        expect(requests, hasLength(1));
      });
    });

    test('erro e fonte indisponível não são guardados', () {
      fakeAsync((time) {
        for (final body in <Map<String, dynamic>?>[
          null,
          {},
          {
            'coverage': {'status': 'unavailable'},
          },
          {'status': 'expired'},
          {'bars': <Object?>[]},
        ]) {
          requests.clear();
          answer = (_) => body;
          ask(time, path: '/falha');
          ask(time, path: '/falha');
          expect(requests, hasLength(2), reason: '$body');
        }
      });
    });
  });

  group('pedido novo', () {
    test(
      'sem ele nada sai no prazo; com ele sai e a resposta fica guardada',
      () {
        fakeAsync((time) {
          ask(time);
          time.elapse(const Duration(seconds: 200));
          ask(time, token: CancelToken());
          expect(requests, hasLength(1));
          ask(time, token: FreshReadToken());
          expect(requests, hasLength(2));
          // O prazo conta da resposta nova.
          time.elapse(const Duration(seconds: 200));
          ask(time);
          expect(requests, hasLength(2));
        });
      },
    );

    test('dois iguais em voo são um pedido só', () {
      fakeAsync((time) {
        ask(time);
        gate = Completer();
        ask(time, token: FreshReadToken());
        ask(time, token: FreshReadToken());
        expect(requests, hasLength(2));
        gate!.complete();
        time.elapse(Duration.zero);
        ask(time);
        expect(requests, hasLength(2));
      });
    });

    test('se falhar, a resposta anterior continua no prazo', () {
      fakeAsync((time) {
        ask(time);
        answer = (_) => null;
        ask(time, token: FreshReadToken());
        ask(time);
        expect(requests, hasLength(2));
      });
    });
  });

  group('em voo', () {
    test(
      'cancelar um leitor não cancela o outro; sem leitores, para',
      () async {
        gate = Completer();
        final one = CancelToken(), two = CancelToken();
        final first = reads.get('/x', const {}, keep: _keep, cancelToken: one);
        final second = reads.get('/x', const {}, keep: _keep, cancelToken: two);
        final left = expectLater(first, throwsA(isA<DioException>()));
        await pumpEventQueue();
        expect(requests, hasLength(1));
        one.cancel();
        await left;
        expect(requests.single.cancelToken!.isCancelled, isFalse);
        gate!.complete();
        expect((await second).statusCode, 200);

        gate = Completer();
        final alone = CancelToken();
        final last = expectLater(
          reads.get('/y', const {}, keep: _keep, cancelToken: alone),
          throwsA(isA<DioException>()),
        );
        await pumpEventQueue();
        alone.cancel();
        await last;
        expect(requests.last.cancelToken!.isCancelled, isTrue);
      },
    );
  });

  test(
    'sair da conta esvazia a guarda, e a resposta atrasada não entra',
    () async {
      await reads.get('/x', const {}, keep: _keep);
      gate = Completer();
      final late = expectLater(
        reads.get('/y', const {}, keep: _keep),
        throwsA(isA<DioException>()),
      );
      await pumpEventQueue();
      session
        ..invalidate()
        ..begin('A');
      gate!.complete();
      await late;
      requests.clear();
      await reads.get('/x', const {}, keep: _keep);
      await reads.get('/y', const {}, keep: _keep);
      expect(requests, hasLength(2));
    },
  );

  group('telas', () {
    LatestMarketRead slot() => LatestMarketRead();

    test('cada leitura tem o prazo do seu tipo', () {
      final quotes = MarketQuotesRepositoryImpl(remote);
      final intelligence = MarketIntelligenceRepositoryImpl(remote);
      Future<Object?> candles(String interval) =>
          live.fetchCandles(symbol: 'CNTA3', interval: interval);
      const query = ScreenerQuery(market: ScreenerMarket.acoes);
      final cases = <(String, int, Future<Object?> Function())>[
        ('news', 300, () => live.fetchNewsFeed(const NewsFeedQuery())),
        ('calendar', 300, live.fetchMarketCalendar),
        ('macro', 900, live.fetchFocusIndicators),
        ('treasury', 900, intelligence.getTreasurySnapshot),
        ('flow', 900, () => intelligence.getInvestorFlow('30d')),
        ('profile', 600, () => quotes.fetchAssetProfile('CNTA3')),
        ('catalog', 600, quotes.fetchCatalog),
        ('screener', 600, () => intelligence.searchScreener(query)),
        ('fii', 600, () => intelligence.getFiiInsight('CNTA11')),
        ('ownership', 600, () => intelligence.getOwnership('CNTA3')),
        ('options', 600, () => intelligence.getOptions('CNTA3')),
        (
          'fundamentals',
          600,
          () => intelligence.getTickerFundamentals('CNTA3'),
        ),
        ('diária', 3600, () => candles('1d')),
        ('semanal', 3600, () => candles('1wk')),
        ('eventos', 3600, () => quotes.fetchCorporateEvents(['CNTA3'])),
        ('balanço', 3600, () => intelligence.getFinancials('CNTA3')),
        ('cvm', 3600, () => intelligence.getCvmFinancials('CNTA3')),
        ('cotação', 0, () => quotes.fetchQuotes(['CNTA3'])),
        ('busca', 0, () => quotes.searchSymbols('CNTA3')),
        ('intradiária', 0, () => candles('15m')),
      ];
      fakeAsync((time) {
        for (final (name, seconds, read) in cases) {
          void run() {
            unawaited(read().then<void>((_) {}, onError: (_) {}));
            time.elapse(Duration.zero);
          }

          requests.clear();
          run();
          if (seconds > 0) {
            time.elapse(Duration(seconds: seconds - 1));
            run();
            expect(requests, hasLength(1), reason: '$name no prazo');
            time.elapse(const Duration(seconds: 1));
          }
          run();
          expect(requests, hasLength(2), reason: '$name vencido');
        }
      });
    });

    test('o aviso de pedido novo chega da tela à guarda', () async {
      await live.fetchFocusIndicators(read: slot().start());
      await live.fetchFocusIndicators(read: slot().start());
      expect(requests, hasLength(1));
      await live.fetchFocusIndicators(read: slot().start(fresh: true));
      expect(requests, hasLength(2));
    });

    test(
      'Visão geral e Panorama em sequência fazem um pedido de notícias',
      () async {
        final overview = MarketOverviewBloc(live)
          ..add(OverviewNewsRequested(const ['CNTB3', 'CNTA3']));
        addTearDown(overview.close);
        await pumpEventQueue();
        final news = NewsFocusBloc(live)
          ..add(
            const NewsFocusLoaded(
              portfolioTickers: ['CNTA3', 'CNTB3'],
              sections: {NewsSection.feed},
            ),
          );
        addTearDown(news.close);
        await pumpEventQueue();
        expect(news.state.status, NewsFocusStatus.ready);
        expect(requests.map((r) => r.path), ['/api/market/news']);
        news.add(const NewsSectionRequested(NewsSection.feed));
        await pumpEventQueue();
        expect(requests, hasLength(2));
      },
    );

    test(
      'gráfico diário: abrir e trocar usam a guarda; atualizar, não',
      () async {
        answer = (o) => <String, dynamic>{
          'symbol': o.queryParameters['symbol'],
          'range': o.queryParameters['range'],
          'interval': o.queryParameters['interval'],
          'bars': [
            {
              'time': 1,
              'open': 1,
              'high': 1,
              'low': 1,
              'close': 1,
              'volume': 1,
            },
          ],
        };
        final chart = LiveMarketBloc(LoadMarketCandles(live));
        addTearDown(chart.close);
        Future<void> open(String symbol, [CntTvTimeframe? period]) {
          chart.add(
            LiveMarketSymbolRequested(symbol: symbol, timeframe: period),
          );
          return pumpEventQueue();
        }

        await open('CNTA3');
        await open('CNTB3');
        await open('CNTA3');
        expect(chart.state.series?.bars, hasLength(1));
        expect(requests, hasLength(2));
        // Escolher de novo o mesmo ativo na busca não é atualizar.
        await open('CNTA3');
        expect(requests, hasLength(2));
        // A recarga periódica e o botão mandam o período à vista.
        await open('CNTA3', chart.state.timeframe);
        expect(requests, hasLength(3));
        await open('CNTB3');
        expect(requests, hasLength(3));
      },
    );
  });
}
