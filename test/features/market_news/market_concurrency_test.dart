import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/live_market_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/macro_strip_store.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/market_intelligence_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/market_quotes_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_overview_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_reference_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_series_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Store extends Mock implements FirebaseFirestore {}

class _Quotes extends Mock implements MarketQuotesRepository {}

void main() {
  late Dio dio;
  late SessionAccess session;
  late MarketRemoteDataSourceImpl remote;
  late LiveMarketRepositoryImpl market;
  late Completer<void> release;
  late List<RequestOptions> requests;
  late Completer<void> firstPair;
  var failing = false;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dio = DioClientFactory.create(baseUrl: 'http://127.0.0.1');
    session = SessionAccess()
      ..bind(dio)
      ..begin('A');
    remote = MarketRemoteDataSourceImpl(dio);
    market = LiveMarketRepositoryImpl(
      dio,
      _Store(),
      await SharedPreferences.getInstance(),
    );
    release = Completer<void>();
    failing = false;
    requests = [];
    firstPair = Completer<void>();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          requests.add(options);
          if (requests.length == 2) firstPair.complete();
          await release.future;
          if (failing) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
              ),
              true,
            );
          } else {
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: {'symbol': options.queryParameters['symbol']},
              ),
            );
          }
        },
      ),
    );
  });
  tearDown(() => dio.close(force: true));

  testWidgets('rede lenta não duplica consultas na virada dos 15 s', (
    tester,
  ) async {
    release = Completer<void>();
    final initial = [
      remote.fetchQuotes(['ITUB4']),
      market.fetchCandles(symbol: 'ITUB4'),
    ];
    await tester.pump(const Duration(seconds: 15));
    final repeated = [
      remote.fetchQuotes(['ITUB4']),
      market.fetchCandles(symbol: 'ITUB4'),
    ];
    await tester.pump(const Duration(seconds: 1));
    release.complete();
    await tester.pump(Duration.zero);
    await Future.wait([...initial, ...repeated]);
    expect(requests, hasLength(2));
  });

  test(
    'compartilha cotações só em trânsito; a vela diária fica na guarda',
    () async {
      final calls = [
        remote.fetchQuotes([' PETR4', 'ITUB4', 'PETR4']),
        remote.fetchQuotes(['ITUB4', 'petr4']),
        market.fetchCandles(symbol: 'ITUB4'),
        market.fetchCandles(symbol: ' ITUB4 '),
        market.fetchCandles(symbol: 'ITUB4', interval: '1wk'),
      ];
      await firstPair.future;
      release.complete();
      await Future.wait(calls);
      expect(requests, hasLength(3));
      expect(
        requests.every((r) => r.extra['skipAutomaticRetry'] == true),
        isTrue,
      );
      await market.fetchCandles(symbol: 'ITUB4');
      expect(requests, hasLength(3));
      await remote.fetchQuotes(['ITUB4', 'PETR4']);
      expect(requests, hasLength(4));
    },
  );

  test('falha compartilhada permite nova tentativa manual', () async {
    failing = true;
    final a = market.fetchCandles(symbol: 'PETR4');
    final b = market.fetchCandles(symbol: 'PETR4');
    release.complete();
    expect((await a).dataOrNull, isNull);
    expect((await b).dataOrNull, isNull);
    failing = false;
    expect(
      (await market.fetchCandles(symbol: 'PETR4')).dataOrNull?.symbol,
      'PETR4',
    );
    expect(requests, hasLength(2));
  });

  test(
    'nova geração isola a mesma série e interrompe lotes da anterior',
    () async {
      final old = market.fetchCandles(symbol: 'ITUB4');
      final batch = remote.fetchQuotes(List.generate(36, (i) => 'AAA$i'));
      await firstPair.future;
      session
        ..invalidate()
        ..begin('A');
      final current = market.fetchCandles(symbol: 'ITUB4');
      release.complete();
      await expectLater(
        batch,
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      expect((await old).dataOrNull, isNull);
      expect((await current).dataOrNull?.symbol, 'ITUB4');
      expect(requests.where((e) => e.path.endsWith('/candles')), hasLength(2));
      expect(requests.where((e) => e.path.endsWith('/quotes')), hasLength(1));
    },
  );

  test(
    'limpar antes de 350 ms descarta a busca e o resultado anterior',
    () async {
      final repo = _Quotes();
      final lookup = Completer<Result<List<MarketSearchItemEntity>>>();
      when(() => repo.searchSymbols(any(), read: any(named: 'read')))
          .thenAnswer((_) => lookup.future);
      final bloc = MarketSearchBloc(repo);
      addTearDown(bloc.close);
      final searching = bloc.stream.firstWhere(
        (state) => state.status == MarketSearchStatus.searching,
      );
      bloc.add(const MarketSearchQueryChanged('PETR'));
      await searching;
      bloc.add(const MarketSearchQueryChanged('ITUB'));
      final cleared = bloc.stream.firstWhere(
        (state) => state.status == MarketSearchStatus.idle,
      );
      bloc.add(const MarketSearchCleared());
      await cleared;
      lookup.complete(const Success([]));
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(bloc.state.status, MarketSearchStatus.idle);
      verify(() => repo.searchSymbols('PETR', read: any(named: 'read')))
          .called(1);
      verifyNever(() => repo.searchSymbols('ITUB', read: any(named: 'read')));
    },
  );

  test('a última busca vencida só sai ao voltar à tela', () async {
    final repo = _Quotes();
    when(() => repo.searchSymbols(any(), read: any(named: 'read')))
        .thenAnswer((_) async => const Success([]));
    final bloc = MarketSearchBloc(repo);
    addTearDown(bloc.close);
    bloc.add(const MarketSearchQueryChanged('ITUB'));
    bloc.add(const MarketSearchVisibilityChanged(false));
    await Future<void>.delayed(const Duration(milliseconds: 400));
    verifyNever(() => repo.searchSymbols(any(), read: any(named: 'read')));
    final done = bloc.stream.firstWhere(
      (s) => s.status == MarketSearchStatus.ready,
    );
    bloc.add(const MarketSearchVisibilityChanged(true));
    bloc.add(const MarketSearchVisibilityChanged(true));
    await done;
    verify(() => repo.searchSymbols('ITUB', read: any(named: 'read')))
        .called(1);
  });

  for (final action in ['limpar', 'ocultar', 'fechar', 'substituir']) {
    test('E07 · $action interrompe a busca no transporte', () async {
      final bloc = MarketSearchBloc(MarketQuotesRepositoryImpl(remote));
      bloc.add(const MarketSearchQueryChanged('PETR'));
      await bloc.stream.firstWhere(
        (s) => s.status == MarketSearchStatus.searching,
      );
      await pumpEventQueue();
      final pending = requests.single;
      switch (action) {
        case 'limpar':
          bloc.add(const MarketSearchCleared());
        case 'ocultar':
          bloc.add(const MarketSearchVisibilityChanged(false));
        case 'fechar':
          await bloc.close();
        case 'substituir':
          bloc.add(const MarketSearchQueryChanged('VALE'));
      }
      await pumpEventQueue();
      final cancelled = pending.cancelToken?.isCancelled ?? false;
      release.complete();
      await pumpEventQueue();
      if (!bloc.isClosed) await bloc.close();
      expect(cancelled, isTrue);
    });
  }

  test(
    'E07 · macro e Focus dividem a leitura até o último consumidor sair',
    () async {
      final series = MarketSeriesBloc(MarketIntelligenceRepositoryImpl(remote));
      final news = NewsFocusBloc(market);
      series.add(const MarketSeriesRequested.all());
      news.add(const NewsFocusLoaded(portfolioTickers: ['PETR4']));
      await pumpEventQueue();
      expect(
        requests.map((r) => r.path.split('/').last),
        unorderedEquals([
          'news',
          'calendar',
          'macro',
          'treasury',
          'investor-flow',
        ]),
      );
      final tokens = {
        for (final r in requests) r.path.split('/').last: r.cancelToken!,
      };
      news.add(const NewsSectionRequested(NewsSection.calendar));
      await pumpEventQueue();
      // Quem atualiza entra no pedido que já está em voo.
      expect(requests.length, 5);
      expect(tokens['calendar']!.isCancelled, isFalse);
      expect(tokens['news']!.isCancelled, isFalse);
      await news.close();
      await pumpEventQueue();
      expect(tokens['calendar']!.isCancelled, isTrue);
      expect(tokens['news']!.isCancelled, isTrue);
      expect(tokens['macro']!.isCancelled, isFalse);
      expect(tokens['treasury']!.isCancelled, isFalse);
      series.add(const MarketSeriesRequested.flow('12m'));
      await pumpEventQueue();
      expect(tokens['investor-flow']!.isCancelled, isTrue);
      expect(requests.last.queryParameters['range'], '12m');
      await series.close();
      await pumpEventQueue();
      expect(requests.every((r) => r.cancelToken!.isCancelled), isTrue);
      release.complete();
      await pumpEventQueue();
      expect(requests.length, 6);
    },
  );
  test('E07 · sair do resumo não cancela o Focus ainda visível e não retém a leitura', () async {
    final overview = MarketOverviewBloc(market)
      ..add(const OverviewFocusRequested())
      ..add(OverviewNewsRequested(['VALE3']));
    final news = NewsFocusBloc(market)
      ..add(const NewsSectionRequested(NewsSection.focus));
    await pumpEventQueue();
    expect(requests.length, 2);
    await overview.close();
    await pumpEventQueue();
    expect(
      requests
          .singleWhere((r) => r.path.endsWith('/news'))
          .cancelToken!
          .isCancelled,
      isTrue,
    );
    expect(
      requests
          .singleWhere((r) => r.path.endsWith('/macro'))
          .cancelToken!
          .isCancelled,
      isFalse,
    );
    release.complete();
    await pumpEventQueue();
    expect(news.state.focusPending, isFalse);
    expect(news.state.focusFailed, isFalse);
    news.add(const NewsSectionRequested(NewsSection.focus));
    await pumpEventQueue();
    expect(requests.length, 3);
    await news.close();
  });
  test(
    'E07 · nova geração nunca reutiliza o boletim pendente da anterior',
    () async {
      final old = market.fetchFocusIndicators();
      await pumpEventQueue();
      session
        ..invalidate()
        ..begin('A');
      final fresh = market.fetchFocusIndicators();
      await pumpEventQueue();
      expect(requests.length, 2);
      release.complete();
      expect((await old).failureOrNull, isNotNull);
      expect((await fresh).failureOrNull, isNull);
    },
  );

  test('E07 · trocar o gráfico e descartar a página encerra as leituras independentes', () async {
    final candles = LoadMarketCandles(market);
    final chart = LiveMarketBloc(candles);
    final strip = MarketIndicesBloc(
      MarketQuotesRepositoryImpl(remote),
      MacroStripStore(await SharedPreferences.getInstance()),
    );
    final tile = MarketReferenceBloc(candles);
    chart.add(const LiveMarketSymbolRequested(symbol: 'PETR4'));
    strip.add(const MarketIndicesStarted());
    tile.add(const ReferenceRequested('^BVSP'));
    await pumpEventQueue();
    expect(requests.length, 3);
    final first = requests.singleWhere(
      (r) => r.queryParameters['symbol'] == 'PETR4',
    );
    final indices = requests.singleWhere((r) => r.path.endsWith('/quotes'));
    final reference = requests.singleWhere(
      (r) => r.queryParameters['symbol'] == '^BVSP',
    );
    chart.add(const LiveMarketSymbolRequested(symbol: 'VALE3'));
    await pumpEventQueue();
    expect(first.cancelToken!.isCancelled, isTrue);
    expect(indices.cancelToken!.isCancelled, isFalse);
    expect(reference.cancelToken!.isCancelled, isFalse);
    expect(requests.last.queryParameters['symbol'], 'VALE3');
    await tile.close();
    expect(reference.cancelToken!.isCancelled, isTrue);
    expect(requests.last.cancelToken!.isCancelled, isFalse);
    await chart.close();
    expect(indices.cancelToken!.isCancelled, isFalse);
    await strip.close();
    expect(requests.every((r) => r.cancelToken!.isCancelled), isTrue);
    final last = chart.state;
    release.complete();
    await pumpEventQueue();
    expect(chart.state, same(last));
    expect(requests.length, 4);
  });

  test(
    'E07 · retorno da visibilidade relança só a última busca cancelada',
    () async {
      final bloc = MarketSearchBloc(MarketQuotesRepositoryImpl(remote));
      addTearDown(bloc.close);
      bloc.add(const MarketSearchQueryChanged('PETR'));
      await bloc.stream.firstWhere(
        (s) => s.status == MarketSearchStatus.searching,
      );
      await pumpEventQueue();
      bloc.add(const MarketSearchVisibilityChanged(false));
      await pumpEventQueue();
      expect(requests.single.cancelToken!.isCancelled, isTrue);
      bloc
        ..add(const MarketSearchVisibilityChanged(true))
        ..add(const MarketSearchVisibilityChanged(true));
      await pumpEventQueue();
      expect(requests.length, 2);
      expect(requests.last.cancelToken!.isCancelled, isFalse);
      release.complete();
      await pumpEventQueue();
      expect(bloc.state.status, MarketSearchStatus.ready);
    },
  );
}
