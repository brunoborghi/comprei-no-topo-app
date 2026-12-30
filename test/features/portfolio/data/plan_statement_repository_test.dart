import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/copy/plan_statement_copy.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/plan_statement_api.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_operations.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/repositories/plan_statement_repository_impl.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/plan_statement.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/plan_statement_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/plan_statement_fixture.dart';

const _slot = 'portfolio.operation.v1.fixture';
const _known = 'portfolio.plan_migrations.v1.fixture';

/// API falsa no nível do transporte, para conferir corpo e cabeçalhos reais.
class _Server implements HttpClientAdapter {
  final requests = <({RequestOptions options, List<int> body})>[];
  int revision = 17;

  /// Nulo perde a resposta depois de gravar.
  int? status = 200;
  Map<String, dynamic> body = {};
  bool failRead = false;

  /// O que a consulta do recibo encontra.
  bool recorded = true;

  Iterable<({RequestOptions options, List<int> body})> get writes => requests
      .where((r) => r.options.path.contains('/statements/'))
      .where((r) => !r.options.path.endsWith('/preview'));

  Map<String, dynamic> receipt() {
    final last = writes.last.options;
    final revert = last.path.endsWith('/revert');
    return {
      'operationId': last.headers['Idempotency-Key'],
      'action': revert ? 'plan_revert' : 'plan_statement',
      'status': 'confirmed',
      'transactionId': revert
          ? last.path.split('/').reversed.skip(1).first
          : 'extrato',
      'revision': 18,
    };
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final sent = <int>[
      if (requestStream != null)
        await for (final part in requestStream) ...part,
    ];
    requests.add((options: options, body: sent));
    ResponseBody reply(int code, Object data) => ResponseBody.fromString(
      jsonEncode(data),
      code,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
    if (options.path.contains('/operations/')) {
      if (options.method == 'DELETE') {
        return reply(200, {
          'receipt': {
            'status': 'cancelled',
            'operationId': writes.last.options.headers['Idempotency-Key'],
          },
        });
      }
      return recorded
          ? reply(200, {'receipt': receipt()})
          : reply(404, {'code': 'operation_not_found'});
    }
    if (options.path.contains('/statements/')) {
      if (status == null) {
        if (recorded) revision = 18;
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'queda simulada',
        );
      }
      return reply(status!, body);
    }
    if (failRead) return reply(503, {'error': 'indisponível'});
    return reply(200, {
      'ownerId': 'fixture',
      'assets': <Object?>[],
      'transactions': <Object?>[],
      'coverage': {
        'status': 'current',
        'complete': true,
        'rejected': 0,
        'assetCount': 0,
        'transactionCount': 0,
        'revision': revision,
        'projectionRevision': revision,
      },
    });
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Server server;
  late SharedPreferences prefs;
  late PortfolioApiDataSourceImpl book;
  late PlanStatementRepositoryImpl plans;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    server = _Server();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid'))
      ..httpClientAdapter = server;
    final operations = PortfolioOperations(dio);
    book = PortfolioApiDataSourceImpl(dio, operations);
    plans = PlanStatementRepositoryImpl(PlanStatementApi(dio, operations));
    await book.fetchPortfolio(ownerId: 'fixture');
    server.requests.clear();
  });

  Future<Object?> preview([
    PlanStatementMode mode = PlanStatementMode.append,
  ]) async {
    final result = await plans.preview(
      ownerId: 'fixture',
      file: PlanStatementFile('historico.pdf', planPdf),
      mode: mode,
    );
    return result.dataOrNull ?? result.failureOrNull;
  }

  Future<Object?> import(PlanImportAttempt attempt) async {
    final result = await plans.import(attempt);
    return result.dataOrNull ?? result.failureOrNull;
  }

  Future<Object?> revert({
    String key = planRevertKey,
    int revision = 17,
  }) async {
    final result = await plans.revert(
      PlanRevertAttempt(
        operationId: key,
        ownerId: 'fixture',
        revision: revision,
        migration: const PlanMigration(id: planKey, ticker: 'PLANO-A'),
      ),
    );
    return result.dataOrNull ?? result.failureOrNull;
  }

  Future<List<PlanMigration>> known() async =>
      (await plans.migrations('fixture')).dataOrNull!;

  Map<String, dynamic> accepted({String id = planKey, int? removed}) => {
    'ok': true,
    'preview': planPreviewJson(),
    'imported': 1,
    'quotes': 2,
    'removed': ?removed,
    'receipt': {
      'operationId': id,
      'action': 'plan_statement',
      'status': 'confirmed',
      'transactionId': 'extrato',
      'revision': 18,
    },
  };

  group('prévia', () {
    test('envia o PDF cru, com a fonte e sem cabeçalho de gravação', () async {
      server.body = planPreviewJson();
      expect(await preview(), isA<PlanStatementPreview>());
      final (:options, :body) = server.requests.single;
      expect(options.path, '/api/v1/portfolio/statements/preview');
      expect(options.queryParameters, {'source': 'ifm'});
      expect(options.contentType, 'application/pdf');
      expect(body, planPdf);
      expect(options.headers.keys, isNot(contains('Idempotency-Key')));
      expect(options.extra['expectedOwnerId'], 'fixture');
      expect(prefs.getKeys(), isEmpty, reason: 'Nada do extrato fica salvo');
    });
    test('migrar acrescenta o modo', () async {
      server.body = planPreviewJson(swap: planSwapJson);
      await preview(PlanStatementMode.migrate);
      expect(server.requests.single.options.queryParameters, {
        'source': 'ifm',
        'mode': 'migrate',
      });
    });
    test('cada recusa tem o próprio texto', () async {
      server
        ..status = 400
        ..body = {'code': 'invalid_statement'};
      expect(
        (await preview() as Failure).message,
        PlanStatementCopy.invalidFile,
      );
      server
        ..status = 409
        ..body = {'code': 'portfolio_conflict', 'error': 'x'};
      expect(
        (await preview() as Failure).message,
        PlanStatementCopy.bookNotReady,
      );
      server
        ..status = 503
        ..body = {'code': 'IDENTITY_UNAVAILABLE'};
      expect(await preview(), isA<Failure>());
      server
        ..status = 200
        ..body = {'source': 'ifm'};
      expect(
        (await preview() as Failure).message,
        PlanStatementCopy.unreadablePreview,
      );
    });
    test('visitante não envia nada', () async {
      final result = await plans.preview(
        ownerId: 'guest',
        file: PlanStatementFile('historico.pdf', planPdf),
        mode: PlanStatementMode.append,
      );
      expect(result.failureOrNull, isA<AuthFailure>());
      expect(server.requests, isEmpty);
    });
  });

  group('gravação', () {
    test('leva a chave, a revisão da prévia e o mesmo PDF', () async {
      server.body = accepted();
      final receipt = await import(planAttempt()) as PlanImportReceipt;
      expect(receipt.imported, 1);
      expect(receipt.quotes, 2);
      expect(receipt.changed, isTrue);
      final (:options, :body) = server.writes.single;
      expect(options.path, '/api/v1/portfolio/statements/import');
      expect(options.headers['Idempotency-Key'], planKey);
      expect('${options.headers['X-Expected-Revision']}', '17');
      expect(options.contentType, 'application/pdf');
      expect(body, planPdf);
      expect(await known(), isEmpty, reason: 'Sem migração, nada a desfazer');
    });
    test('só o recibo confirma, sem inventar contagens', () async {
      server.body = {'receipt': accepted()['receipt']};
      final receipt = await import(planAttempt()) as PlanImportReceipt;
      expect(receipt.changed, isTrue);
      expect(receipt.imported, isNull);
    });
    test('nada novo não tem recibo e libera a próxima gravação', () async {
      server.body = {
        'ok': true,
        'preview': planPreviewJson(),
        'imported': 0,
        'quotes': 0,
      };
      final receipt = await import(planAttempt()) as PlanImportReceipt;
      expect(receipt.changed, isFalse);
      expect(prefs.containsKey(_slot), isFalse);
    });
    test('200 sem recibo que diz ter gravado fica sem confirmação', () async {
      server.body = accepted()..remove('receipt');
      expect(
        PlanFailure.isUncertain(await import(planAttempt()) as Failure),
        isTrue,
      );
      expect(prefs.containsKey(_slot), isTrue);
    });
    test('409 com a prévia mostra os avisos novos', () async {
      server
        ..status = 409
        ..body = {
          'ok': false,
          'preview': planPreviewJson(
            writable: false,
            issues: [planIssueJson('quote_conflict', '2026-11')],
          ),
          'imported': 0,
          'quotes': 0,
        };
      final blocked = await import(planAttempt()) as PlanImportBlocked;
      expect(blocked.preview.issues.single.code, 'quote_conflict');
      expect(prefs.containsKey(_slot), isFalse);
    });
    for (final (status, body, message) in [
      (
        409,
        {'code': 'portfolio_conflict', 'error': 'x'},
        PlanStatementCopy.outdated,
      ),
      (410, {'code': 'operation_expired'}, PlanStatementCopy.expired),
      (
        428,
        {'code': 'operation_precondition_required'},
        PlanStatementCopy.precondition,
      ),
    ]) {
      test('$status pede outra prévia', () async {
        server
          ..status = status
          ..body = body;
        final failure = await import(planAttempt()) as Failure;
        expect(PlanFailure.isOutdated(failure), isTrue);
        expect(failure.message, message);
      });
    }
    test('400 e 403 não oferecem repetição', () async {
      for (final (status, code) in [
        (400, 'invalid_statement'),
        (403, 'ACCESS_REVOKED'),
      ]) {
        server
          ..status = status
          ..body = {'code': code};
        final failure = await import(planAttempt()) as Failure;
        expect(PlanFailure.isUncertain(failure), isFalse, reason: code);
        expect(PlanFailure.isOutdated(failure), isFalse, reason: code);
        expect(prefs.containsKey(_slot), isFalse, reason: code);
      }
    });
    test('503 mantém a chave, e a repetição usa a mesma', () async {
      for (final body in [
        {'code': 'IDENTITY_UNAVAILABLE'},
        {'error': 'Transação disputada'},
      ]) {
        server
          ..status = 503
          ..body = body;
        final failure = await import(planAttempt()) as Failure;
        expect(PlanFailure.isUncertain(failure), isTrue);
        expect(failure.message, PlanStatementCopy.unavailable);
      }
      server
        ..status = 200
        ..body = accepted();
      expect(await import(planAttempt()), isA<PlanImportReceipt>());
      expect(
        {for (final w in server.writes) w.options.headers['Idempotency-Key']},
        {planKey},
      );
    });
    test('resposta perdida repete com a mesma chave e o mesmo corpo', () async {
      server.status = null;
      final failure = await import(planAttempt()) as Failure;
      expect(failure.message, PlanStatementCopy.uncertain);
      server
        ..status = 200
        ..body = {'receipt': accepted()['receipt']};
      expect(await import(planAttempt()), isA<PlanImportReceipt>());
      expect(server.writes, hasLength(2));
      expect(server.writes.first.body, server.writes.last.body);
      expect(
        server.writes.first.options.headers['Idempotency-Key'],
        server.writes.last.options.headers['Idempotency-Key'],
      );
      expect(
        server.writes.first.options.headers['X-Expected-Revision'],
        server.writes.last.options.headers['X-Expected-Revision'],
      );
    });
    test('a leitura que confirma a tentativa responde a repetição', () async {
      server.status = null;
      await import(planAttempt());
      await book.fetchPortfolio(ownerId: 'fixture');
      expect(prefs.containsKey(_slot), isFalse);
      expect(await import(planAttempt()), isA<PlanImportReceipt>());
      expect(server.writes, hasLength(1), reason: 'Não reenvia');
    });
    test('a leitura que cancela a tentativa exige outra prévia', () async {
      server
        ..status = null
        ..recorded = false;
      await import(planAttempt());
      await book.fetchPortfolio(ownerId: 'fixture');
      final failure = await import(planAttempt()) as Failure;
      expect(PlanFailure.isOutdated(failure), isTrue);
      expect(server.writes, hasLength(1));
    });
    test('revisão antiga não sai do aparelho', () async {
      final failure = await import(planAttempt(revision: 16)) as Failure;
      expect(failure.message, PlanStatementCopy.outdated);
      expect(server.writes, isEmpty);
    });
    test('outra gravação sem confirmação bloqueia o extrato', () async {
      await prefs.setString(
        _slot,
        jsonEncode({
          'operationId': 'outra',
          'action': 'add',
          'baseRevision': 17,
        }),
      );
      final failure = await import(planAttempt()) as Failure;
      expect(failure.message, PlanStatementCopy.earlierOperation);
      expect(server.writes, isEmpty);
    });
    test('o aparelho não guarda valores nem o nome do arquivo', () async {
      server.status = null;
      await import(planAttempt());
      final saved = jsonDecode(prefs.getString(_slot)!) as Map;
      expect(
        saved.keys,
        unorderedEquals(['operationId', 'action', 'baseRevision']),
      );
    });
  });

  group('migração e reversão', () {
    final migrate = planAttempt(
      mode: PlanStatementMode.migrate,
      migratedTicker: 'PLANO-A',
    );
    Map<String, dynamic> undone() => {
      'ok': true,
      'restored': 3,
      'removed': 2,
      'receipt': {
        'operationId': planRevertKey,
        'action': 'plan_revert',
        'status': 'confirmed',
        'transactionId': planKey,
        'revision': 18,
      },
    };

    test('a chave da migração fica guardada para desfazer', () async {
      server.body = accepted(removed: 3);
      final receipt = await import(migrate) as PlanImportReceipt;
      expect(receipt.removed, 3);
      expect(await known(), [
        const PlanMigration(id: planKey, ticker: 'PLANO-A'),
      ]);
      expect((await plans.migrations('outra-conta')).dataOrNull, isEmpty);
    });
    test('resposta perdida: a leitura confirma e guarda a migração', () async {
      server.status = null;
      await import(migrate);
      expect(await known(), isEmpty);
      await book.fetchPortfolio(ownerId: 'fixture');
      expect((await known()).single.id, planKey);
    });
    test('desfazer usa o id da migração e a esquece', () async {
      await prefs.setString(_known, jsonEncode({planKey: 'PLANO-A'}));
      server.body = undone();
      final receipt = await revert() as PlanRevertReceipt;
      expect((receipt.restored, receipt.removed), (3, 2));
      final options = server.writes.single.options;
      expect(
        options.path,
        '/api/v1/portfolio/statements/migrations/$planKey/revert',
      );
      expect(options.headers['Idempotency-Key'], planRevertKey);
      expect('${options.headers['X-Expected-Revision']}', '17');
      expect(await known(), isEmpty);
    });
    test('resposta perdida na reversão repete com a mesma chave', () async {
      await prefs.setString(_known, jsonEncode({planKey: 'PLANO-A'}));
      server.status = null;
      expect(PlanFailure.isUncertain(await revert() as Failure), isTrue);
      expect(await known(), hasLength(1));
      server
        ..status = 200
        ..body = {'receipt': undone()['receipt']};
      expect((await revert() as PlanRevertReceipt).restored, isNull);
      expect(
        {for (final w in server.writes) w.options.headers['Idempotency-Key']},
        {planRevertKey},
      );
    });
    test('inexistente ou já desfeita deixa de ser oferecida', () async {
      for (final (status, body) in [
        (404, <String, dynamic>{}),
        (
          409,
          {
            'code': 'portfolio_conflict',
            'error': 'A migração já foi desfeita ou o livro mudou depois dela.',
          },
        ),
      ]) {
        await prefs.setString(_known, jsonEncode({planKey: 'PLANO-A'}));
        server
          ..status = status
          ..body = body;
        final failure =
            await revert(key: '$status'.padRight(32, '0')) as Failure;
        expect(failure.code, PlanFailure.gone);
        expect(await known(), isEmpty);
      }
    });
    test('revisão alterada, 428 e 503 mantêm a oferta', () async {
      await prefs.setString(_known, jsonEncode({planKey: 'PLANO-A'}));
      for (final (status, code) in [
        (409, PlanFailure.outdated),
        (428, PlanFailure.outdated),
        (503, PlanFailure.uncertain),
      ]) {
        server
          ..status = status
          ..body = {'code': 'portfolio_conflict', 'error': 'Revisão alterada'};
        expect((await revert() as Failure).code, code, reason: '$status');
        expect(await known(), hasLength(1));
      }
    });
    test('registro ilegível não impede o fluxo', () async {
      await prefs.setString(_known, '{');
      expect(await known(), isEmpty);
    });
  });
}
