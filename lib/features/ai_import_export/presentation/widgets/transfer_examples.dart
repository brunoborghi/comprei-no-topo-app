import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';

abstract final class TransferExamples {
  static const enabled = bool.fromEnvironment('UX_TRANSFER_EXAMPLES');
  static const exportService = PortfolioExportService();

  static final now = DateTime.utc(2026, 12, 18);

  static final snapshot = PortfolioSnapshot(
    assets: [
      PortfolioAssetEntity(
        id: 'a1',
        ownerId: 'u',
        ticker: 'DEMO3',
        name: 'Exemplo Unibanco PN',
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
        ticker: 'DEMO3',
        assetClass: AssetClass.acoesBr,
        quantity: 100,
        unitPrice: 31.50,
        totalBrl: 3150.0,
        feesBrl: 4.50,
        status: 'Confirmado',
        notes: 'Aporte inicial Exemplo',
        createdAt: now,
        updatedAt: now,
      ),
    ],
  );
  static const names = ['invalido.json', 'extrato.csv', 'backup.json'];
  static Uint8List bytes(String name) {
    return Uint8List.fromList(
      utf8.encode(switch (name) {
        'extrato.csv' => exportService.buildLedgerCsvPtBr(snapshot),
        'backup.json' => exportService.buildJsonBackup(snapshot),
        _ => '{"transactions":',
      }),
    );
  }
}
