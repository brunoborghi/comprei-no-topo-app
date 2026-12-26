import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/dividends/data/models/ledger_models.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/ledger_csv_export_service.dart';

void main() {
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
    final fixture = jsonDecode(
      await File('build/$arquivo.json').readAsString(),
    );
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
                  ? fixture['snapshot'] as Map<String, dynamic>?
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
    final rows = const LedgerCsvExportService()
        .buildCsv(
          LedgerPageModel.fromJson(
            Map<String, dynamic>.from(fixture['ledger'] as Map),
          ),
        )
        .split('\r\n')
        .skip(1)
        .toList();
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
    '23 · restauração preserva todas as colunas financeiras e IDs',
    () async {
      final antes = await conferir('23-restore-2', 2);
      final depois = await conferir('23-restore-4', 4);
      expect(depois, antes);
    },
    skip: !const bool.fromEnvironment('ACCEPTANCE_BACKUP'),
  );
  test(
    '23 · snapshot HTTP sintético, projeção, Flutter e CSV por competência',
    () async {
      await conferir('23-http', 19);
    },
    skip: !const bool.fromEnvironment('ACCEPTANCE_23')
        ? 'Gerar captura HTTP com ACCEPTANCE_23 antes do ensaio integrado'
        : false,
  );
}
