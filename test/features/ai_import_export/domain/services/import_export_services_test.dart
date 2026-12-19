import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_file_parser_and_exporter.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_deduplication_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
      expect(rows.first.matchStatus, ImportMatchStatus.duplicado);
      expect(rows.first.action, ImportRowAction.ignorar);
    });

    test('generates 5-sheet Excel (.xlsx) workbook with expected sheet names', () {
      final xlsxBytes = fileService.buildMultiSheetExcelBytes(snapshot);
      final parsed = fileService.parse(
        fileName: 'export.xlsx',
        bytes: xlsxBytes,
      );

      final names = parsed.sheets.map((s) => s.sheetName).toSet();
      expect(
        names,
        containsAll(['Posicoes', 'Extrato', 'Metas_e_IR']),
      );
    });
  });

  group('ImportDeduplicationService', () {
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
      expect(preview[1].action, ImportRowAction.mesclar);

      expect(preview[2].matchStatus, ImportMatchStatus.novo);
      expect(preview[2].action, ImportRowAction.importar);
    });
  });
}
