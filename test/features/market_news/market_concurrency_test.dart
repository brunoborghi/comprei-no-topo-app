import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/live_market_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_search_bloc.dart';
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
    'compartilha cotações equivalentes e velas só enquanto estão em trânsito',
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
      await remote.fetchQuotes(['ITUB4', 'PETR4']);
      expect(requests, hasLength(5));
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
      when(() => repo.searchSymbols(any())).thenAnswer((_) => lookup.future);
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
      verify(() => repo.searchSymbols('PETR')).called(1);
      verifyNever(() => repo.searchSymbols('ITUB'));
    },
  );

  test('a última busca vencida só sai ao voltar à tela', () async {
    final repo = _Quotes();
    when(() => repo.searchSymbols(any()))
        .thenAnswer((_) async => const Success([]));
    final bloc = MarketSearchBloc(repo);
    addTearDown(bloc.close);
    bloc.add(const MarketSearchQueryChanged('ITUB'));
    bloc.add(const MarketSearchVisibilityChanged(false));
    await Future<void>.delayed(const Duration(milliseconds: 400));
    verifyNever(() => repo.searchSymbols(any()));
    final done = bloc.stream.firstWhere(
      (s) => s.status == MarketSearchStatus.ready,
    );
    bloc.add(const MarketSearchVisibilityChanged(true));
    bloc.add(const MarketSearchVisibilityChanged(true));
    await done;
    verify(() => repo.searchSymbols('ITUB')).called(1);
  });
}
