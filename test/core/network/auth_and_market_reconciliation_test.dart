import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/config/env_config.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:comprei_no_topo_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/cubit/dividends_ledger_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/live_market_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

class _MockFirestore extends Mock implements FirebaseFirestore {}

class _MockPrefs extends Mock implements SharedPreferences {}

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockMarketQuotesRepository extends Mock
    implements MarketQuotesRepository {}

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonBody(Map<String, dynamic> data, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: ['application/json; charset=utf-8'],
    },
  );
}

void main() {
  group('EnvConfig', () {
    test('defaults apiBaseUrl to the .NET 10 Cloud Run service', () {
      expect(
        EnvConfig.apiBaseUrl,
        'https://comprei-no-topo-api-dotnet10-213953763714.us-west2.run.app',
      );
    });
  });

  group('AuthBearerInterceptor', () {
    test('attaches Bearer token to /api/market/* and skips /api/health', () async {
      final seenHeaders = <String, String?>{};
      final dio = DioClientFactory.create(
        baseUrl: EnvConfig.defaultApiBaseUrl,
        tokenProvider: ({bool forceRefresh = false}) async =>
            forceRefresh ? 'fresh-jwt' : 'initial-jwt',
      );
      dio.httpClientAdapter = _FakeHttpClientAdapter((options) async {
        seenHeaders[options.path] =
            options.headers['Authorization']?.toString();
        return _jsonBody({'ok': true}, 200);
      });

      await dio.get<Map<String, dynamic>>('/api/health');
      await dio.get<Map<String, dynamic>>('/api/market/quotes');

      expect(seenHeaders['/api/health'], isNull);
      expect(seenHeaders['/api/market/quotes'], 'Bearer initial-jwt');
    });

    test('retries once on 401 with force-refreshed Firebase ID token', () async {
      var calls = 0;
      final dio = DioClientFactory.create(
        baseUrl: EnvConfig.defaultApiBaseUrl,
        tokenProvider: ({bool forceRefresh = false}) async =>
            forceRefresh ? 'refreshed-jwt' : 'stale-jwt',
      );
      dio.httpClientAdapter = _FakeHttpClientAdapter((options) async {
        calls++;
        final auth = options.headers['Authorization']?.toString();
        if (auth == 'Bearer stale-jwt') {
          return _jsonBody({'error': 'Token expirado'}, 401);
        }
        return _jsonBody({'quotes': {}}, 200);
      });

      final res = await dio.get<Map<String, dynamic>>('/api/market/quotes');
      expect(calls, 2);
      expect(res.statusCode, 200);
    });

    test('invokes onForbidden on 403 EMAIL_NOT_ALLOWLISTED', () async {
      String? forbiddenEmail;
      String? forbiddenMsg;
      final dio = DioClientFactory.create(
        baseUrl: EnvConfig.defaultApiBaseUrl,
        tokenProvider: ({bool forceRefresh = false}) async => 'valid-jwt',
        onForbidden: (email, msg) {
          forbiddenEmail = email;
          forbiddenMsg = msg;
        },
      );
      dio.httpClientAdapter = _FakeHttpClientAdapter((options) async {
        return _jsonBody(
          {
            'error': 'E-mail fora da allowlist.',
            'code': 'EMAIL_NOT_ALLOWLISTED',
            'email': 'intruder@example.com',
          },
          403,
        );
      });

      await expectLater(
        () => dio.get<Map<String, dynamic>>('/api/market/quotes'),
        throwsA(isA<DioException>()),
      );
      expect(forbiddenEmail, 'intruder@example.com');
      expect(forbiddenMsg, 'E-mail fora da allowlist.');
    });
  });

  group('CntApiAuthClient.verifyBackendAccess (/api/auth/me)', () {
    late _MockFirebaseAuth mockAuth;
    late _MockUser mockUser;

    setUp(() {
      mockAuth = _MockFirebaseAuth();
      mockUser = _MockUser();
      when(() => mockAuth.currentUser).thenReturn(mockUser);
      when(() => mockUser.email).thenReturn('bruno@compreinotopo.app');
      when(() => mockUser.getIdToken(true))
          .thenAnswer((_) async => 'firebase-id-token-123');
    });

    test('returns authorized with CntAuthMe on HTTP 200', () async {
      String? sentAuth;
      final dio = Dio(BaseOptions(baseUrl: EnvConfig.defaultApiBaseUrl));
      dio.httpClientAdapter = _FakeHttpClientAdapter((options) async {
        sentAuth = options.headers['Authorization']?.toString();
        return _jsonBody(
          {
            'authenticated': true,
            'authorized': true,
            'uid': 'uid_1',
            'email': 'bruno@compreinotopo.app',
            'name': 'Bruno',
            'authProvider': 'firebase_oidc',
            'scopes': ['market:read', 'portfolio:read'],
            'serverRuntime': 'dotnet-10',
            'serverVersion': '2.5.0',
            'scalarUrl': '/scalar',
          },
          200,
        );
      });

      final client = CntApiAuthClient(mockAuth, dio: dio);
      final result = await client.verifyBackendAccess();

      expect(sentAuth, 'Bearer firebase-id-token-123');
      expect(result.status, CntAuthGateStatus.authorized);
      expect(result.profile?.serverRuntime, 'dotnet-10');
      expect(result.profile?.email, 'bruno@compreinotopo.app');
    });

    test('returns forbidden on HTTP 403 allowlist denial', () async {
      final dio = Dio(BaseOptions(baseUrl: EnvConfig.defaultApiBaseUrl));
      dio.httpClientAdapter = _FakeHttpClientAdapter((options) async {
        return _jsonBody(
          {
            'error': 'Conta não autorizada.',
            'code': 'EMAIL_NOT_ALLOWLISTED',
            'email': 'blocked@example.com',
          },
          403,
        );
      });

      final client = CntApiAuthClient(mockAuth, dio: dio);
      final result = await client.verifyBackendAccess();

      expect(result.status, CntAuthGateStatus.forbidden);
      expect(result.email, 'blocked@example.com');
      expect(result.code, 'EMAIL_NOT_ALLOWLISTED');
    });
  });

  group('MarketRemoteDataSourceImpl (.NET 10 endpoints)', () {
    late Dio dio;
    late MarketRemoteDataSourceImpl dataSource;
    late List<RequestOptions> requests;

    setUp(() {
      requests = [];
      dio = DioClientFactory.create(
        baseUrl: EnvConfig.defaultApiBaseUrl,
        tokenProvider: ({bool forceRefresh = false}) async => 'jwt-token',
      );
      dio.httpClientAdapter = _FakeHttpClientAdapter((options) async {
        requests.add(options);
        if (options.path == '/api/market/catalog') {
          return _jsonBody(
            {
              'items': [
                {
                  'symbol': 'ITUB4.SA',
                  'displayTicker': 'ITUB4',
                  'name': 'Itaú Unibanco',
                  'exchange': 'B3',
                  'quoteType': 'EQUITY',
                  'assetClass': 'Ações BR',
                  'currency': 'BRL',
                  'sector': 'Bancos',
                  'price': 36.10,
                  'changePct': 1.2,
                  'volume': 12500000,
                  'source': 'brapi',
                },
              ],
              'totalCount': 1,
              'sectors': ['Bancos'],
              'brapiTokenConfigured': true,
              'fetchedAt': '2026-12-19T12:00:00.000Z',
            },
            200,
          );
        }
        if (options.path == '/api/market/profile/ITUB4') {
          return _jsonBody(
            {
              'ticker': 'ITUB4',
              'name': 'Itaú Unibanco',
              'assetClass': 'Ações BR',
              'sector': 'Bancos',
              'exchange': 'B3',
              'currency': 'BRL',
              'price': 36.10,
              'changePct': 1.2,
              'sparkline': [35.0, 35.5, 36.1],
              'dy12m': 7.5,
              'annualDps5y': [2.1, 2.3, 2.5, 2.6, 2.7],
              'fundamentals': {'pl': 8.4, 'pvp': 1.7, 'roePct': 21.2},
              'events': [],
              'source': 'brapi',
              'brapiEnhanced': true,
              'fetchedAt': '2026-12-19T12:00:00.000Z',
            },
            200,
          );
        }
        if (options.path == '/api/market/events') {
          return _jsonBody(
            {
              'eventsByTicker': {
                'ITUB4': [
                  {
                    'id': 'ev1',
                    'ticker': 'ITUB4',
                    'kind': 'split',
                    'exDate': '2026-06-01',
                    'numerator': 11,
                    'denominator': 10,
                    'currency': 'BRL',
                    'label': 'Bonificação 10%',
                    'source': 'brapi',
                  },
                ],
              },
              'tickersCount': 1,
              'totalEvents': 1,
              'range': '5y',
              'brapiTokenConfigured': true,
              'fetchedAt': '2026-12-19T12:00:00.000Z',
            },
            200,
          );
        }
        return _jsonBody({'items': []}, 200);
      });
      dataSource = MarketRemoteDataSourceImpl(dio);
    });

    test('fetches catalog, profile, and corporate events with Bearer auth', () async {
      final catalog = await dataSource.fetchCatalog(market: 'acoes', limit: 20);
      final profile = await dataSource.fetchAssetProfile('ITUB4');
      final events = await dataSource.fetchCorporateEvents(['ITUB4']);

      expect(catalog.items.length, 1);
      expect(catalog.items.first.displayTicker, 'ITUB4');
      expect(profile.entity.fundamentals.pl, 8.4);
      expect(events.totalEvents, 1);
      expect(
        events.eventsByTicker['ITUB4']?.first.toEntity().kind,
        CorporateEventKind.split,
      );
      for (final req in requests) {
        expect(req.headers['Authorization'], 'Bearer jwt-token');
      }
    });
  });

  group('LiveMarketRepositoryImpl (exclusive API, zero fake fallbacks)', () {
    test('returns Err(AuthFailure) on 401 for candles and news', () async {
      final dio = DioClientFactory.create(
        baseUrl: EnvConfig.defaultApiBaseUrl,
        tokenProvider: ({bool forceRefresh = false}) async => 'jwt',
      );
      dio.httpClientAdapter = _FakeHttpClientAdapter(
        (_) async => _jsonBody({'error': 'Não autenticado'}, 401),
      );

      final repo = LiveMarketRepositoryImpl(
        dio,
        _MockFirestore(),
        _MockPrefs(),
      );

      final candles = await repo.fetchCandles(symbol: 'PETR4');
      final news = await repo.fetchNews(portfolioTickers: const ['PETR4']);

      expect(candles, isA<Err>());
      expect(candles.failureOrNull, isA<AuthFailure>());
      expect(news, isA<Err>());
      expect(news.failureOrNull, isA<AuthFailure>());
    });
  });

  group('Login Gate & Dividends /api/market/events checks', () {
    test('ContinueAsGuestUseCase is disabled by Login Gate', () async {
      final useCase = ContinueAsGuestUseCase(_MockAuthRepository());
      final result = await useCase();

      expect(result, isA<Err>());
      expect(result.failureOrNull, isA<AuthFailure>());
      expect(result.failureOrNull?.code, 'GUEST_DISABLED');
    });

    test('DividendsLedgerCubit fetches /api/market/events without inferring past ownership from current position', () async {
      final mockRepo = _MockMarketQuotesRepository();
      final now = DateTime.utc(2026, 12, 19);

      when(
        () => mockRepo.fetchCorporateEvents(
          any(),
          range: any(named: 'range'),
        ),
      ).thenAnswer(
        (_) async => Success(
          CorporateEventsBatchEntity(
            eventsByTicker: {
              'ITUB4': const [
                CorporateEventEntity(
                  id: 'ev_div_1',
                  ticker: 'ITUB4',
                  kind: CorporateEventKind.jcp,
                  exDate: '2026-12-01',
                  paymentDate: '2026-12-15',
                  amountPerShare: 0.50,
                  currency: 'BRL',
                  label: 'JCP Dez/2026',
                  source: 'brapi',
                ),
              ],
            },
            tickersCount: 1,
            totalEvents: 1,
            range: '5y',
            brapiTokenConfigured: true,
            fetchedAt: now,
          ),
        ),
      );

      final cubit = DividendsLedgerCubit(
        const DividendsAnalyticsService(),
        mockRepo,
      );

      cubit.syncPortfolioData(
        assets: [
          PortfolioAssetEntity(
            id: 'asset_itub4',
            ownerId: 'uid_1',
            ticker: 'ITUB4',
            name: 'Itaú Unibanco',
            assetClass: AssetClass.acoesBr,
            sector: 'Bancos',
            quantity: 100,
            avgPrice: 30,
            currentPrice: 36,
            currency: CurrencyCode.brl,
            fxRate: 1.0,
            investedBrl: 3000,
            balanceBrl: 3600,
            createdAt: now,
            updatedAt: now,
          ),
        ],
        transactions: const [],
        now: now,
      );

      await Future<void>.delayed(const Duration(milliseconds: 20));

      verify(
        () => mockRepo.fetchCorporateEvents(['ITUB4'], range: '5y'),
      ).called(1);
      expect(cubit.state.corporateEventsByTicker['ITUB4']?.length, 1);
      expect(
        cubit.state.filteredTransactions.any((t) => t.id == 'api_ev_ev_div_1'),
        isFalse,
      );
      await cubit.close();
    });
  });
}
