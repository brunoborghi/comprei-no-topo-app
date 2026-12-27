import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/dividends/data/models/ledger_page_model.dart';
import 'package:comprei_no_topo_app/features/dividends/data/repositories/dio_ledger_repository.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/entities/ledger.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/ledger_csv.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/usecases/query_ledger.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  for (final restore in [false, true]) {
    for (final mismatch in [false, true]) {
      test(
        '23 · retomada restore=$restore, revisão divergente=$mismatch',
        () async {
          final dio = Dio();
          addTearDown(dio.close);
          final preview = 'A' * 64;
          final revision = restore ? 3 : 2;
          var posts = 0;
          dio.interceptors.add(
            InterceptorsWrapper(
              onRequest: (request, handler) {
                expect(request.headers['Idempotency-Key'], preview);
                expect(
                  request.headers['X-Expected-Revision'],
                  revision.toString(),
                );
                final post = request.method == 'POST';
                if (post && ++posts == 1) {
                  handler.reject(
                    DioException(
                      requestOptions: request,
                      type: DioExceptionType.receiveTimeout,
                    ),
                  );
                  return;
                }
                handler.resolve(
                  Response<Map<String, dynamic>>(
                    requestOptions: request,
                    statusCode: 200,
                    data: {
                      'id': preview,
                      'revision': mismatch ? 1 : 2,
                      'status': post
                          ? (restore ? 'restored' : 'cleared')
                          : (restore ? 'restoring' : 'clearing'),
                    },
                  ),
                );
              },
            ),
          );
          final operation = PortfolioApiDataSourceImpl(dio).resetPortfolio(
            ownerId: 'u1',
            confirmPhrase: restore ? 'RESTAURAR' : 'ZERAR',
            preview: preview,
            revision: revision,
          );
          if (mismatch) {
            await expectLater(operation, throwsA(isA<DioException>()));
            expect(posts, 1);
          } else {
            expect((await operation).cleared, !restore);
            expect(posts, 2);
          }
        },
      );
    }
  }
  Future<List<String>> conferir(String arquivo, int revisao) async {
    final generated = arquivo == '23-http'
        ? const bool.fromEnvironment('ACCEPTANCE_23')
        : const bool.fromEnvironment('ACCEPTANCE_BACKUP');
    final dir = generated ? 'build' : 'test/fixtures/e01';
    final fixture = jsonDecode(await File('$dir/$arquivo.json').readAsString());
    final dio = Dio();
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: request,
              statusCode: 200,
              data: request.path == '/api/v1/portfolio'
                  ? fixture['snapshot'] as Map<String, dynamic>
                  : <String, dynamic>{},
            ),
          );
        },
      ),
    );
    final portfolio = await PortfolioApiDataSourceImpl(dio).fetchPortfolio();
    expect(portfolio.assets.single.quantity, 2);
    expect(portfolio.revision, revisao);
    expect(portfolio.transactions.length, 2);
    final rows = ledgerCsv(
      decodeLedgerPage(fixture['ledger'] as Map<String, Object?>),
    ).split('\r\n').skip(1).toList();
    expect(rows.length, 2);
    for (final date in ['2025-01-01', '2025-02-03']) {
      expect(
        portfolio.transactions.singleWhere((t) => t.date == date).totalBrl,
        10,
      );
      final row = rows
          .singleWhere((r) => r.contains(date))
          .replaceAll('"', '')
          .split(';');
      expect(row[0], revisao.toString());
      expect(row[4], 'SYN3');
      expect(double.parse(row.last), 10);
    }
    return rows.map((row) => row.split(';').skip(2).join(';')).toList()..sort();
  }

  test(
    'E06 · as duas páginas da API reproduzem o CSV integral da mesma consulta',
    () async {
      const generated = bool.fromEnvironment('ACCEPTANCE_LEDGER');
      const dir = generated ? 'build' : 'test/fixtures/e06';
      final sample = jsonDecode(
        await File('$dir/ledger-pages.json').readAsString(),
      ) as Map<String, dynamic>;
      final dio = Dio();
      addTearDown(dio.close);
      final requests = <RequestOptions>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            requests.add(request);
            final params = request.queryParameters;
            final key = params.containsKey('exportQuery')
                ? 'export'
                : params.containsKey('cursor')
                ? 'last'
                : 'initial';
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: request,
                statusCode: 200,
                data: sample[key] as Map<String, dynamic>,
              ),
            );
          },
        ),
      );
      final query = QueryLedger(
        DioLedgerRepository(
          dio,
          ownerId: 'synthetic',
          generation: 7,
          active: () => true,
        ),
      );
      final filter = LedgerFilters(
        view: LedgerView.transactions,
        from: DateTime(2024, 11),
        to: DateTime(2025, 5, 31),
      );
      final initial = (await query(filter)).dataOrNull!;
      expect(initial.rows, hasLength(50));
      expect(initial.knownCount, 61);
      expect(initial.knownAmountBrl, closeTo(1905.03, 0.001));
      expect(initial.months.first.amountBrl, isNull);
      expect(initial.months[2].amountBrl, 0);
      expect(initial.isFullExport, isFalse);
      final last = (await query(
        filter,
        cursor: initial.nextCursor,
        previous: initial,
      )).dataOrNull!;
      expect(last.rows, hasLength(11));
      expect(last.nextCursor, isNull);
      expect(last.months, initial.months);
      final full = (await query(
        filter,
        previous: last,
        export: true,
      )).dataOrNull!;
      expect(full.isFullExport, isTrue);
      expect(full.rows, [...initial.rows, ...last.rows]);
      final lines = ledgerCsv(full).split('\r\n').skip(1).toList();
      expect(lines, hasLength(61));
      expect(lines.map((l) => l.split(';')[2]).toSet(), hasLength(61));
      expect(requests, hasLength(3));
      expect(requests[1].queryParameters['cursor'], initial.nextCursor);
      expect(requests.last.queryParameters['exportQuery'], initial.queryId);
      expect(requests.last.queryParameters.containsKey('cursor'), isFalse);
      for (final request in requests) {
        expect(request.path, '/api/v1/portfolio/ledger');
        expect(request.extra['expectedOwnerId'], 'synthetic');
        expect(request.extra['sessionGeneration'], 7);
        expect(request.queryParameters['from'], '2024-11-01');
        expect(request.queryParameters['to'], '2025-05-31');
      }
    },
    tags: 'integration',
  );
  test(
    '23 · restauração preserva todas as colunas financeiras e IDs',
    () async {
      final antes = await conferir('23-restore-2', 2);
      final depois = await conferir('23-restore-4', 4);
      expect(depois, antes);
    },
    tags: 'integration',
  );
  test(
    '23 · snapshot HTTP sintético, projeção, Flutter e CSV por competência',
    () async {
      await conferir('23-http', 19);
    },
    tags: 'integration',
  );
}
