import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/transaction_correction.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Local extends Fake implements PortfolioLocalDataSource {}

final _at = DateTime.utc(2026, 12, 1);

PortfolioTransactionEntity _tx({
  TransactionType type = TransactionType.compra,
  TransactionGroup? group,
  String? ticker = 'TESTE3',
  double? quantity = 10,
  double total = 100,
  String? externalId,
}) => PortfolioTransactionEntity(
  id: 'tx-1',
  ownerId: 'fixture',
  date: '2026-11-10',
  group: group ?? type.defaultGroup,
  type: type,
  ticker: ticker,
  assetClass: AssetClass.acoesBr,
  quantity: quantity,
  unitPrice: 10,
  totalBrl: total,
  feesBrl: 0,
  status: 'Confirmado',
  notes: '',
  externalId: externalId,
  createdAt: _at,
  updatedAt: _at,
);

const _slot = 'portfolio.operation.v1.fixture';
const _correction = TransactionCorrection(
  date: '2026-12-02',
  type: TransactionType.compra,
  quantity: 12,
  unitPrice: null,
  totalBrl: 120,
  feesBrl: 1.5,
  notes: 'nota',
);

void main() {
  late List<RequestOptions> writes;
  late SharedPreferences prefs;
  late PortfolioRepositoryImpl repository;
  late PortfolioApiDataSourceImpl api;
  late int revision;
  late bool present, failRead, receiptKnown;

  /// Resposta da gravação: 200 grava; -1 grava e perde a resposta.
  late int status;
  late Map<String, dynamic> body;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    writes = [];
    revision = 17;
    present = true;
    failRead = false;
    receiptKnown = true;
    status = 200;
    body = {};
    final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (o, h) {
          void reply(Map<String, dynamic> data) => h.resolve(
            Response(requestOptions: o, statusCode: 200, data: data),
          );
          void fail(int? code, [Map<String, dynamic>? data]) => h.reject(
            DioException(
              requestOptions: o,
              response: code == null
                  ? null
                  : Response(requestOptions: o, statusCode: code, data: data),
            ),
          );
          Map<String, dynamic> receipt() => {
            'operationId': writes.single.headers['Idempotency-Key'],
            'transactionId': 'tx-1',
            'action': writes.single.method == 'PUT' ? 'edit' : 'delete',
            'status': 'confirmed',
            'revision': 18,
          };
          if (o.path.contains('/operations/')) {
            if (o.method == 'DELETE') {
              return reply({
                'receipt': {
                  'status': 'cancelled',
                  'operationId': writes.single.headers['Idempotency-Key'],
                },
              });
            }
            return receiptKnown
                ? reply({'receipt': receipt()})
                : fail(404, {'code': 'operation_not_found'});
          }
          if (o.method != 'GET') {
            writes.add(o);
            if (status == 200 || status == -1) {
              revision = 18;
              if (o.method == 'DELETE') present = false;
            }
            return status == 200
                ? reply({'receipt': receipt()})
                : fail(status < 0 ? null : status, body);
          }
          if (failRead) return fail(503);
          reply({
            'ownerId': 'fixture',
            'assets': <Object?>[],
            'transactions': [
              if (present)
                {'id': 'tx-1', 'ownerId': 'fixture', 'ticker': 'TESTE3'},
            ],
            'coverage': {
              'status': 'current',
              'complete': true,
              'rejected': 0,
              'assetCount': 0,
              'transactionCount': present ? 1 : 0,
              'revision': revision,
              'projectionRevision': revision,
            },
          });
        },
      ),
    );
    api = PortfolioApiDataSourceImpl(dio);
    repository = PortfolioRepositoryImpl(_Local(), api);
    await api.fetchPortfolio(ownerId: 'fixture');
  });

  Future<Result<PortfolioSnapshot?>> amend({
    TransactionCorrection? correction = _correction,
    int expected = 17,
  }) => repository.amendTransaction(
    ownerId: 'fixture',
    transactionId: 'tx-1',
    correction: correction,
    expectedRevision: expected,
  );

  Failure failure(Result<PortfolioSnapshot?> result) => result.fold(
    onSuccess: (_) => fail('deveria recusar'),
    onFailure: (failure) => failure,
  );

  test(
    'a correção envia os sete campos, com chave e revisão conferida',
    () async {
      final result = await amend();
      final sent = writes.single;
      expect(sent.method, 'PUT');
      expect(sent.path, '/api/v1/portfolio/transactions/tx-1');
      expect(sent.data, {
        'date': '2026-12-02',
        'type': 'Compra',
        'quantity': 12.0,
        'unitPrice': null,
        'totalBrl': 120.0,
        'feesBrl': 1.5,
        'notes': 'nota',
      });
      expect(sent.headers['X-Expected-Revision'], '17');
      expect(sent.headers['Idempotency-Key'], matches(r'^[0-9a-f]{32}$'));
      expect(sent.extra['expectedOwnerId'], 'fixture');
      result.fold(
        onSuccess: (book) => expect(book!.revision, 18),
        onFailure: (failure) => fail(failure.message),
      );
      expect(prefs.containsKey(_slot), isFalse);
    },
  );

  test('a exclusão usa DELETE sem corpo', () async {
    final result = await amend(correction: null);
    expect(writes.single.method, 'DELETE');
    expect(writes.single.data, isNull);
    result.fold(
      onSuccess: (book) => expect(book!.transactions, isEmpty),
      onFailure: (failure) => fail(failure.message),
    );
  });

  for (final (code, reason, text) in [
    ('transaction_locked', 'plan_statement', 'extrato da previdência'),
    ('transaction_locked', 'plan_pending', 'aguarda a cota'),
    ('transaction_locked', 'imported', 'foi importada'),
    ('transaction_locked', 'conversion', 'parte de uma conversão'),
    ('position_oversold', null, 'venda maior'),
    ('plan_units', null, 'controlado em cotas'),
    ('amortization_unmatched', null, 'Amortização'),
    ('conversion_broken', null, 'desfaria uma conversão'),
    ('product_missing', null, 'não está mais cadastrado'),
    ('codigo_novo', null, CntFailureCopy.invalid),
  ]) {
    test(
      '422 $code ${reason ?? ''} vira texto próprio e libera a tentativa',
      () async {
        status = 422;
        body = {'code': code, 'reason': ?reason, 'error': 'texto do servidor'};
        final refused = failure(await amend()) as ServerFailure;
        expect(refused.statusCode, 422);
        expect(refused.message, contains(text));
        expect(refused.message, isNot(contains('servidor')));
        expect(prefs.containsKey(_slot), isFalse);
      },
    );
  }

  for (final code in [400, 404, 409, 428]) {
    test('$code recusa sem prender a próxima tentativa', () async {
      status = code;
      body = {'code': code == 409 ? 'portfolio_conflict' : 'x'};
      expect((failure(await amend()) as ServerFailure).statusCode, code);
      expect(prefs.containsKey(_slot), isFalse);
      status = 200;
      writes.clear();
      (await amend()).fold(
        onSuccess: (book) => expect(book!.revision, 18),
        onFailure: (failure) => fail(failure.message),
      );
    });
  }

  test('revisão diferente da conferida não sai do aparelho', () async {
    final refused = failure(await amend(expected: 16)) as ServerFailure;
    expect(refused.statusCode, 409);
    expect(writes, isEmpty);
  });

  for (final (name, correction, action) in [
    ('correção', _correction, 'edit'),
    ('exclusão', null, 'delete'),
  ]) {
    test(
      '$name com resposta perdida se confirma pelo recibo, sem reenviar',
      () async {
        status = -1;
        expect(
          failure(await amend(correction: correction)).code,
          'transaction_uncertain',
        );
        expect(prefs.getString(_slot), isNot(contains('tx-1')));
        final book = await api.fetchPortfolio(ownerId: 'fixture');
        expect(book.recoveredOperation, action);
        expect(prefs.containsKey(_slot), isFalse);
        expect(writes, hasLength(1));
      },
    );
  }

  test('correção que não chegou é cancelada na leitura seguinte', () async {
    status = 503;
    receiptKnown = false;
    expect(failure(await amend()).code, 'transaction_uncertain');
    final book = await api.fetchPortfolio(ownerId: 'fixture');
    expect(book.recoveredOperation, 'cancelled');
    expect(prefs.containsKey(_slot), isFalse);
  });

  test('gravação confirmada com leitura perdida não vira falha', () async {
    failRead = true;
    (await amend()).fold(
      onSuccess: (book) => expect(book, isNull),
      onFailure: (failure) => fail(failure.message),
    );
    expect(writes, hasLength(1));
  });

  test('o bloqueio segue a origem da movimentação', () {
    expect(TransactionLock.of(_tx()), isNull);
    expect(TransactionLock.of(_tx(externalId: ' ')), isNull);
    expect(
      TransactionLock.of(_tx(externalId: 'b3-1')),
      TransactionLock.imported,
    );
    expect(
      TransactionLock.of(_tx(externalId: 'plano:1:pendente')),
      TransactionLock.pendingQuote,
    );
    expect(
      TransactionLock.of(_tx(group: TransactionGroup.conversao)),
      TransactionLock.conversion,
    );
  });

  test('a conferência aceita só o que a API aceita', () {
    Set<CorrectionIssue> check(
      PortfolioTransactionEntity tx, {
      TransactionType? type,
      double? quantity,
      double? total = 100,
    }) => TransactionCorrection.check(
      tx,
      date: tx.date,
      type: type ?? tx.type,
      quantity: quantity,
      total: total,
      fees: 0,
    );
    expect(check(_tx()), {CorrectionIssue.quantity});
    expect(check(_tx(), quantity: 1, total: 0), {CorrectionIssue.total});
    // Uma exceção antiga pode continuar, mas não nasce de uma correção.
    expect(check(_tx(quantity: null, total: 0), total: 0), isEmpty);
    final income = _tx(type: TransactionType.dividendo, quantity: null);
    expect(check(income), isEmpty);
    expect(check(income, type: TransactionType.venda), {
      CorrectionIssue.quantity,
    });
    expect(
      check(_tx(), type: TransactionType.bonificacao, quantity: 1, total: 0),
      isEmpty,
    );
    expect(TransactionCorrection.typesFor(_tx(ticker: null)), [
      TransactionType.compra,
      TransactionType.aporte,
      TransactionType.retirada,
      TransactionType.taxaCorretagem,
    ]);
  });
}
