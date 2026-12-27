import 'package:shared_preferences/shared_preferences.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Dio extends Mock implements Dio {}

class _Api extends Mock implements PortfolioApiDataSource {}

class _Local extends Mock implements PortfolioLocalDataSource {}

final now = DateTime.utc(2026, 12, 23);
PortfolioTransactionEntity transaction(String id) => PortfolioTransactionEntity(
  id: id,
  ownerId: 'fixture',
  date: '2026-12-23',
  group: TransactionGroup.negociacao,
  type: TransactionType.compra,
  ticker: 'TESTE3',
  assetClass: AssetClass.acoesBr,
  quantity: 1,
  unitPrice: 10,
  totalBrl: 10,
  feesBrl: 0,
  status: 'Confirmado',
  notes: '',
  createdAt: now,
  updatedAt: now,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  setUpAll(() {
    registerFallbackValue(Options());
    registerFallbackValue(const PortfolioSnapshot());
  });

  test('201 returns server identity and carries the originating account in local request metadata', () async {
    final dio = _Dio();
    when(
      () => dio.post<Map<String, dynamic>>(
        '/api/v1/portfolio/transactions',
        data: any(named: 'data'),
        options: any(named: 'options'),
      ),
    ).thenAnswer(
      (call) async => Response(
        requestOptions: RequestOptions(path: '/api/v1/portfolio/transactions'),
        statusCode: 201,
        data: {
          'receipt': {
            'operationId': (call.namedArguments[#options] as Options)
                .headers!['Idempotency-Key'],
            'status': 'confirmed',
            'action': 'add',
            'revision': 6,
            'transactionId': 'server-id',
          },
          'transaction': {
            'id': 'server-id',
            'ownerId': 'fixture',
            'date': '2026-12-23',
            'type': 'Compra',
            'ticker': 'TESTE3',
            'assetClass': 'Ações BR',
            'totalBrl': 10,
            'createdAt': now.toIso8601String(),
            'updatedAt': now.toIso8601String(),
          },
        },
      ),
    );
    when(
      () => dio.get<Map<String, dynamic>>(
        '/api/v1/portfolio',
        queryParameters: const {'includeIncomeEvidence': true},
        options: any(named: 'options'),
      ),
    ).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(path: ''),
        data: {
          'ownerId': 'fixture',
          'assets': <Object?>[],
          'transactions': <Object?>[],
          'coverage': {
            'complete': true,
            'rejected': 0,
            'status': 'current',
            'revision': 5,
            'projectionRevision': 5,
            'assetCount': 0,
            'transactionCount': 0,
          },
        },
      ),
    );
    final client = PortfolioApiDataSourceImpl(dio);
    await client.fetchPortfolio(ownerId: 'fixture');
    final result = await client.addTransaction(transaction('local-id'));
    expect(result.id, 'server-id');
    final options =
        verify(
              () => dio.post<Map<String, dynamic>>(
                '/api/v1/portfolio/transactions',
                data: any(named: 'data'),
                options: captureAny(named: 'options'),
              ),
            ).captured.single
            as Options;
    expect(options.extra?['expectedOwnerId'], 'fixture');
  });

  test('201 followed by a failed GET is a confirmed write with refresh required; no local cross-account cache', () async {
    final api = _Api();
    final local = _Local();
    final input = transaction('local');
    final confirmed = transaction('server');
    when(() => api.addTransaction(input)).thenAnswer((_) async => confirmed);
    when(() => api.fetchPortfolio(ownerId: 'fixture'))
        .thenThrow(StateError('offline'));
    final repository = PortfolioRepositoryImpl(local, api);
    final result = await repository.saveTransactionAndAssets(
      ownerId: 'fixture',
      isAuthenticated: true,
      transaction: input,
      updatedAssets: const [],
    );
    expect(result.dataOrNull?.transaction.id, 'server');
    expect(result.dataOrNull?.snapshot, isNull);
    verify(() => api.addTransaction(input)).called(1);
    verifyNever(() => local.readSnapshot());
    verifyNever(() => local.saveSnapshot(any()));
  });

  test('undo removes the server ID through API and reads the current portfolio instead of overwriting the previous snapshot', () async {
    final api = _Api();
    final local = _Local();
    when(() => api.deleteTransaction('server', ownerId: 'fixture'))
        .thenAnswer((_) async {});
    final after = PortfolioSnapshot(transactions: [transaction('other')]);
    when(() => api.fetchPortfolio(ownerId: 'fixture'))
        .thenAnswer((_) async => after);
    final repository = PortfolioRepositoryImpl(local, api);
    final result = await repository.restoreSnapshot(
      ownerId: 'fixture',
      isAuthenticated: true,
      previousSnapshot: const PortfolioSnapshot(),
      transactionIdToRemove: 'server',
    );
    expect(result.dataOrNull, after);
    verify(() => api.deleteTransaction('server', ownerId: 'fixture')).called(1);
    verifyNever(() => local.saveSnapshot(any()));
  });

  test('malformed or different-account GET must not report an empty confirmed portfolio', () async {
    final dio = _Dio();
    when(
      () => dio.get<Map<String, dynamic>>(
        '/api/v1/portfolio',
        queryParameters: const {'includeIncomeEvidence': true},
        options: any(named: 'options'),
      ),
    ).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(path: '/api/v1/portfolio'),
        statusCode: 200,
        data: {
          'ownerId': 'other',
          'assets': <Object?>[],
          'transactions': <Object?>[],
        },
      ),
    );
    await expectLater(
      PortfolioApiDataSourceImpl(dio).fetchPortfolio(ownerId: 'fixture'),
      throwsFormatException,
    );
  });

  test(
    'rejeita revisões incompatíveis, pendências e cortes explícitos',
    () async {
      for (final delta in [
        {'projectionRevision': 16},
        {'status': 'pending'},
        {'transactionCount': 5001},
        {'rejected': 1},
        {'complete': false},
      ]) {
        final dio = _Dio();
        when(() => dio.get<Map<String, dynamic>>('/api/v1/portfolio'))
            .thenAnswer(
              (_) async => Response(
                requestOptions: RequestOptions(path: '/api/v1/portfolio'),
                data: {
                  'ownerId': 'fixture',
                  'assets': <Object?>[],
                  'transactions': <Object?>[],
                  'coverage': {
                    'revision': 17,
                    'projectionRevision': 17,
                    'transactionCount': 0,
                    'assetCount': 0,
                    'rejected': 0,
                    'complete': true,
                    'status': 'current',
                    ...delta,
                  },
                },
              ),
            );
        await expectLater(
          PortfolioApiDataSourceImpl(dio).fetchPortfolio(),
          throwsFormatException,
        );
      }
    },
  );

  group('recibos de operações', () {
    late Dio dio;
    late SharedPreferences prefs;
    var sends = 0;
    late String key;
    var known = false;
    var failGet = false;
    var revision = 17;
    var action = 'add';
    Map<String, dynamic> receipt() => {
      'operationId': key,
      'transactionId': 'server-id',
      'action': action,
      'status': 'confirmed',
      'revision': 18,
    };
    setUp(() async {
      prefs = await SharedPreferences.getInstance();
      known = false;
      revision = 17;
      action = 'add';
      failGet = false;
      sends = 0;
      dio = Dio(BaseOptions(baseUrl: 'https://example.invalid'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            void reply(Map<String, dynamic> body) => h.resolve(
              Response(requestOptions: o, statusCode: 200, data: body),
            );
            void fail(int status, String code) => h.reject(
              DioException(
                requestOptions: o,
                response: Response(
                  requestOptions: o,
                  statusCode: status,
                  data: {'code': code},
                ),
              ),
            );
            if (o.path.contains('/operations/')) {
              expect(o.path.endsWith(key), isTrue);
              expect(o.extra['expectedOwnerId'], 'fixture');
              if (o.method == 'DELETE') {
                return reply({
                  'receipt': {'status': 'cancelled', 'operationId': key},
                });
              }
              if (!known) return fail(404, 'operation_not_found');
              return reply({'receipt': receipt()});
            }
            if (o.method == 'POST' || o.method == 'DELETE') {
              sends++;
              key = o.headers['Idempotency-Key'] as String;
              expect(
                prefs.getString('portfolio.operation.v1.fixture'),
                contains(key),
              );
              expect(o.headers['X-Expected-Revision'], '17');
              if (!known) return fail(503, 'lost');
              return reply({'receipt': receipt()});
            }
            if (failGet) return fail(503, 'projection_pending');
            final rows = revision == 18 && action == 'add'
                ? [
                    {
                      'id': 'server-id',
                      'ownerId': 'fixture',
                      'ticker': 'TESTE3',
                    },
                  ]
                : <Object?>[];
            return reply({
              'ownerId': o.extra['expectedOwnerId'],
              'transactions': rows,
              'assets': <Object?>[],
              'coverage': {
                'status': 'current',
                'complete': true,
                'rejected': 0,
                'assetCount': 0,
                'transactionCount': rows.length,
                'revision': revision,
                'projectionRevision': revision,
              },
            });
          },
        ),
      );
    });
    test('resposta perdida e reinício consultam recibo sem reenviar nem cruzar contas', () async {
      final api = PortfolioApiDataSourceImpl(dio);
      await api.fetchPortfolio(ownerId: 'fixture');
      await expectLater(
        api.addTransaction(transaction('local')),
        throwsA(isA<DioException>()),
      );
      expect(
        prefs.getString('portfolio.operation.v1.fixture'),
        isNot(contains('TESTE3')),
      );
      final fresh = PortfolioApiDataSourceImpl(dio);
      known = true;
      await fresh.fetchPortfolio(ownerId: 'other');
      expect(prefs.containsKey('portfolio.operation.v1.fixture'), isTrue);
      await expectLater(
        fresh.addTransaction(transaction('local')),
        throwsStateError,
      );
      await expectLater(
        fresh.fetchPortfolio(ownerId: 'fixture'),
        throwsStateError,
      );
      revision = 18;
      final result = await fresh.fetchPortfolio(ownerId: 'fixture');
      expect(result.recoveredOperation, 'add');
      expect(result.transactions.single.id, 'server-id');
      expect(prefs.containsKey('portfolio.operation.v1.fixture'), isFalse);
      expect(sends, 1);
    });
    test(
      'POST confirmado e atualização interrompida preservam recibo',
      () async {
        revision = 17;
        known = true;
        final api = PortfolioApiDataSourceImpl(dio);
        await api.fetchPortfolio(ownerId: 'fixture');
        final recorded = await api.addTransaction(transaction('local'));
        expect(recorded.id, 'server-id');
        failGet = true;
        await expectLater(
          api.fetchPortfolio(ownerId: 'fixture'),
          throwsA(isA<DioException>()),
        );
        expect(
          prefs.getString('portfolio.operation.v1.fixture'),
          contains('server-id'),
        );
        failGet = false;
        revision = 18;
        expect(
          (await api.fetchPortfolio(ownerId: 'fixture')).recoveredOperation,
          'add',
        );
        expect(sends, 1);
      },
    );
    test('ausência de recibo requer cancelamento antes de liberar', () async {
      revision = 17;
      known = false;
      final api = PortfolioApiDataSourceImpl(dio);
      await api.fetchPortfolio(ownerId: 'fixture');
      await expectLater(
        api.addTransaction(transaction('local')),
        throwsA(isA<DioException>()),
      );
      expect(
        (await api.fetchPortfolio(ownerId: 'fixture')).recoveredOperation,
        'cancelled',
      );
      expect(prefs.containsKey('portfolio.operation.v1.fixture'), isFalse);
      expect(sends, 1);
    });
    test('DELETE confirmado só libera após leitura da nova revisão', () async {
      revision = 17;
      known = true;
      action = 'delete';
      final api = PortfolioApiDataSourceImpl(dio);
      await api.fetchPortfolio(ownerId: 'fixture');
      await api.deleteTransaction('server-id', ownerId: 'fixture');
      await expectLater(
        api.fetchPortfolio(ownerId: 'fixture'),
        throwsStateError,
      );
      revision = 18;
      expect(
        (await api.fetchPortfolio(ownerId: 'fixture')).recoveredOperation,
        'delete',
      );
      expect(sends, 1);
    });
  });
}
