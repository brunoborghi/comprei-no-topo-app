import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_file_parser_and_exporter.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_deduplication_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Dio extends Mock implements Dio {}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  const exportService = PortfolioExportService();
  const dedupService = ImportDeduplicationService();
  final fileService = LocalFileParserAndExporter(exportService);
  final now = DateTime.utc(2026, 12, 18);

  final snapshot = PortfolioSnapshot(
    assets: [
      PortfolioAssetEntity(
        id: 'a1',
        ownerId: 'u',
        ticker: 'ITUB4',
        name: 'Itaú Unibanco PN',
        assetClass: AssetClass.acoesBr,
        sector: 'Bancos',
        currency: CurrencyCode.brl,
        quantity: 100,
        avgPrice: 31.50,
        currentPrice: 35.80,
        fxRate: 1.0,
        balanceBrl: 3580.0,
        investedBrl: 3150.0,
        createdAt: now,
        updatedAt: now,
      ),
    ],
    transactions: [
      PortfolioTransactionEntity(
        id: 'tx_1',
        ownerId: 'u',
        date: '2026-08-15',
        group: TransactionGroup.negociacao,
        type: TransactionType.compra,
        ticker: 'ITUB4',
        assetClass: AssetClass.acoesBr,
        quantity: 100,
        unitPrice: 31.50,
        totalBrl: 3150.0,
        feesBrl: 4.50,
        status: 'Confirmado',
        notes: 'Aporte inicial Itaú',
        createdAt: now,
        updatedAt: now,
      ),
    ],
  );

  for (final committed in [true, false]) {
    test(
      'Resposta de lote perdida com commit=$committed consulta sem reenviar',
      () async {
        const path = '/api/v1/portfolio/imports/test';
        final dio = _Dio();
        final ds = PortfolioApiDataSourceImpl(dio);
        final request = RequestOptions(path: path);
        when(
          () => dio.post<Map<String, dynamic>>(
            path,
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenThrow(DioException(requestOptions: request));
        when(
          () => dio.get<Map<String, dynamic>>(
            path,
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response(
            requestOptions: request,
            data: {
              'version': 1,
              'id': 'test',
              'total': 401,
              'processed': committed ? 401 : 400,
              'revision': committed ? 2 : 1,
              'confirmed': committed ? 401 : 400,
              'ignored': 0,
              'batches': [
                <String, Object?>{},
                if (committed)
                  {
                    'revision': 2,
                    'outcomes': 'C',
                    'imported': 1,
                    'ignored': 0,
                    'assets': 1,
                  },
              ],
            },
          ),
        );
        final call = ds.importTransactions(
          snapshot.transactions,
          'u',
          const ImportWindow('test', 401, 1, 1, ['include']),
        );
        if (committed) {
          expect((await call).importedCount, 1);
        } else {
          await expectLater(call, throwsA(isA<DioException>()));
        }
        verify(
          () => dio.post<Map<String, dynamic>>(
            path,
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).called(1);
        verify(
          () => dio.get<Map<String, dynamic>>(
            path,
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          ),
        ).called(1);
      },
    );
  }
  test('XLSX mantém as cinco abas e valores do exportador anterior', () {
    final parsed = fileService.parse(
      fileName: 'dados.xlsx',
      bytes: fileService.buildMultiSheetExcelBytes(snapshot),
    );
    final expected = jsonDecode(
      File('test/fixtures/e10/xlsx.json').readAsStringSync(),
    );
    expect([
      for (final tab in parsed.sheets) [tab.sheetName, tab.headers, tab.rows],
    ], expected);
  });

  for (final ext in ['csv', 'xlsx']) {
    test('Extrato nativo $ext preserva valores sem duplicar abas', () {
      final parsed = fileService.parse(
        fileName: 'dados.$ext',
        bytes: ext == 'csv'
            ? Uint8List.fromList(
                utf8.encode(exportService.buildLedgerCsvPtBr(snapshot)),
              )
            : fileService.buildMultiSheetExcelBytes(snapshot),
      );
      final row = dedupService
          .nativeLedger(parsed.sheets, const PortfolioSnapshot())!
          .single;
      expect(row.ticker, 'ITUB4');
      expect(row.quantity, 100);
      expect(row.unitPrice, 31.50);
      expect(row.feesBrl, 4.50);
      expect(row.totalBrl, 3150);
      expect(row.date, '2026-08-15');
    });
  }
  test('Separadores e dados inválidos não viram valores inventados', () {
    expect(parseImportNumber('1.234,50'), 1234.50);
    expect(parseImportNumber('1,234.50'), 1234.50);
    expect(parseImportNumber('1.23,4'), isNaN);
    for (final values in [
      ';BRL;1',
      '31/02/2025;BRL;1',
      '01/01/2025;EUR;1',
      '01/01/2025;USD;-1',
      '01/01/2025;USD;abc',
    ]) {
      final parsed = fileService.parse(
        fileName: 'mov.csv',
        bytes: Uint8List.fromList(
          utf8.encode('Ticker;Total;Data;Moeda;Taxas\nSYN3;10;$values'),
        ),
      );
      final line = dedupService
          .buildPreviewRows(
            sheets: parsed.sheets,
            proposal: dedupService.buildLocalHeuristicProposal(parsed.sheets),
            existingSnapshot: const PortfolioSnapshot(),
          )
          .single;
      expect(line.matchStatus, ImportMatchStatus.conflito);
      expect(line.action, ImportRowAction.ignorar);
    }
  });
  test('Rejeita arquivos incompletos antes da análise', () {
    for (final entry in {
      'x.json': '{"transactions":',
      'dup.csv': 'ticker;ticker\nA;B',
      'x.csv': 'a;b\n1;2;3',
      'y.csv': 'a;b\n1;"2',
      'v.csv': '',
    }.entries) {
      expect(
        () => fileService.parse(
          fileName: entry.key,
          bytes: Uint8List.fromList(utf8.encode(entry.value)),
        ),
        throwsFormatException,
      );
    }
  });
  group('PortfolioExportService (ai-and-smart-import-export spec)', () {
    test('exports PT-BR CSV with UTF-8 BOM, semicolon delimiter, and decimal comma', () {
      final csv = exportService.buildPositionsCsvPtBr(snapshot);

      expect(csv.startsWith('\uFEFF'), isTrue);
      expect(csv, contains('Ticker;Nome;Classe;'));
      expect(csv, contains('ITUB4;Itaú Unibanco PN;Ações BR;'));
      expect(csv, contains('31,50;35,80;3150,00;3580,00'));
    });

    test('re-importing exported JSON backup marks 100% of existing items as Duplicado (zero AI)', () {
      final jsonStr = exportService.buildJsonBackup(snapshot);
      final parsed = fileService.parse(
        fileName: 'backup.json',
        bytes: Uint8List.fromList(utf8.encode(jsonStr)),
      );

      expect(parsed.isNativeBackup, isTrue);

      final rows = dedupService.reconcileNativeBackup(
        backupSnapshot: parsed.nativeBackupSnapshot!,
        existingSnapshot: snapshot,
      );

      expect(rows.length, 1);
      expect(rows.single.totalBrl, 3150);
      expect(rows.single.feesBrl, 4.50);
      expect(rows.first.matchStatus, ImportMatchStatus.duplicado);
      expect(rows.first.action, ImportRowAction.ignorar);
    });

    test(
      'generates 5-sheet Excel (.xlsx) workbook with expected sheet names',
      () {
        final xlsxBytes = fileService.buildMultiSheetExcelBytes(snapshot);
        final parsed = fileService.parse(
          fileName: 'export.xlsx',
          bytes: xlsxBytes,
        );

        final names = parsed.sheets.map((s) => s.sheetName).toSet();
        expect(names, containsAll(['Posicoes', 'Extrato', 'Metas_e_IR']));
      },
    );
  });

  group('ImportDeduplicationService', () {
    test('Amortização de renda fixa espera a decisão da pessoa', () {
      const headers = [
        'Data',
        'Tipo',
        'Ticker',
        'Classe',
        'Quantidade',
        'Total',
      ];
      List<ImportPreviewRowEntity> read(
        PortfolioSnapshot book, [
        String assetClass = 'Renda Fixa',
      ]) {
        final sheets = [
          ParsedSheetData(
            sheetName: 'Extrato',
            headers: headers,
            rows: [
              {
                'Data': '2026-09-10',
                'Tipo': 'Amortização',
                'Ticker': 'CDB-TESTE',
                'Classe': assetClass,
                'Quantidade': '',
                'Total': '400,00',
              },
            ],
          ),
        ];
        return dedupService.buildPreviewRows(
          sheets: sheets,
          proposal: dedupService.buildLocalHeuristicProposal(sheets),
          existingSnapshot: book,
        );
      }

      final row = read(snapshot).single;
      expect(row.type.label, 'Amortização');
      expect(row.assetClass, AssetClass.rendaFixa);
      expect(row.matchStatus, ImportMatchStatus.novo);
      expect(row.action, ImportRowAction.revisar);
      expect(row.reason, contains('contrato'));
      bool applies(ImportPreviewRowEntity r) =>
          SmartImportReviewingProposal.canApply(
            r.copyWith(action: ImportRowAction.importar),
          );
      expect(SmartImportReviewingProposal.canApply(row), isFalse);
      expect(applies(row), isTrue);

      // Fora da renda fixa a API recusa o lote inteiro: a decisão continua `ignore`.
      final fund = read(snapshot, 'FIIs').single;
      expect(fund.matchStatus, ImportMatchStatus.conflito);
      expect(fund.action, ImportRowAction.ignorar);
      expect(applies(fund), isFalse);

      final book = PortfolioSnapshot(
        transactions: [
          PortfolioTransactionEntity(
            id: 'am_1',
            ownerId: 'u',
            date: '2026-09-10',
            group: row.type.defaultGroup,
            type: row.type,
            ticker: 'CDB-TESTE',
            assetClass: AssetClass.rendaFixa,
            totalBrl: 400,
            feesBrl: 0,
            status: 'Confirmado',
            notes: '',
            createdAt: now,
            updatedAt: now,
          ),
        ],
      );
      expect(read(book).single.matchStatus, ImportMatchStatus.duplicado);
      final backup = dedupService.reconcileNativeBackup(
        backupSnapshot: book,
        existingSnapshot: snapshot,
      );
      expect(backup.single.type.label, 'Amortização');
      expect(backup.single.action, ImportRowAction.revisar);
      expect(applies(backup.single), isTrue);
    });

    test('classifies novo, duplicado, and conflito deterministically', () {
      final sheets = [
        const ParsedSheetData(
          sheetName: 'Extrato',
          headers: ['Data', 'Tipo', 'Ticker', 'Quantidade', 'Total'],
          rows: [
            // Exact duplicate of tx_1
            {
              'Data': '2026-08-15',
              'Tipo': 'Compra',
              'Ticker': 'ITUB4',
              'Quantidade': '100',
              'Total': '3150,00',
            },
            // Conflict: same date/type/ticker, different total
            {
              'Data': '2026-08-15',
              'Tipo': 'Compra',
              'Ticker': 'ITUB4',
              'Quantidade': '100',
              'Total': '3200,00',
            },
            // New transaction
            {
              'Data': '2026-09-10',
              'Tipo': 'Compra',
              'Ticker': 'WEGE3',
              'Quantidade': '50',
              'Total': '2600,00',
            },
          ],
        ),
      ];

      final proposal = dedupService.buildLocalHeuristicProposal(sheets);
      final preview = dedupService.buildPreviewRows(
        sheets: sheets,
        proposal: proposal,
        existingSnapshot: snapshot,
      );

      expect(preview.length, 3);
      expect(preview[0].matchStatus, ImportMatchStatus.duplicado);
      expect(preview[0].action, ImportRowAction.ignorar);

      expect(preview[1].matchStatus, ImportMatchStatus.conflito);
      expect(preview[1].action, ImportRowAction.ignorar);

      expect(preview[2].matchStatus, ImportMatchStatus.novo);
      expect(preview[2].action, ImportRowAction.importar);
    });
  });
}
