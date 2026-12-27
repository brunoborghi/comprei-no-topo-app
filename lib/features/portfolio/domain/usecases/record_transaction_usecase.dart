import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';

final class RecordTransactionParams {
  const RecordTransactionParams({
    required this.ownerId,
    required this.isAuthenticated,
    required this.currentSnapshot,
    required this.date,
    required this.type,
    required this.ticker,
    required this.assetName,
    required this.assetClass,
    required this.sector,
    required this.currency,
    required this.quantity,
    required this.unitPrice,
    required this.totalBrl,
    required this.feesBrl,
    required this.notes,
    this.fxRate = 1.0,
    this.customProductId,
    this.yieldCurve,
    this.now,
  });

  final String ownerId;
  final bool isAuthenticated;
  final PortfolioSnapshot currentSnapshot;
  final String date;
  final TransactionType type;
  final String ticker;
  final String assetName;
  final AssetClass assetClass;
  final String sector;
  final CurrencyCode currency;
  final double quantity;
  final double unitPrice;
  final double totalBrl;
  final double feesBrl;
  final String notes;
  final double fxRate;
  final String? customProductId;
  final YieldCurveConfig? yieldCurve;
  final DateTime? now;
}

final class RecordTransactionOutcome {
  const RecordTransactionOutcome({
    required this.snapshot,
    required this.recordedTransaction,
    this.refreshRequired = false,
  });

  final PortfolioSnapshot snapshot;
  final PortfolioTransactionEntity recordedTransaction;
  final bool refreshRequired;
}

class RecordTransactionUseCase {
  const RecordTransactionUseCase(
    this._repository,
    this._valuationService,
    this._curveEngine,
  );

  final PortfolioRepository _repository;
  final PortfolioValuationService _valuationService;
  final CustomCurveEngine _curveEngine;

  Future<Result<RecordTransactionOutcome>> call(
    RecordTransactionParams params,
  ) async {
    final normalizedTicker = params.ticker.trim().toUpperCase();
    if (normalizedTicker.isEmpty) {
      return const Err(
        ValidationFailure(message: 'Informe o ticker ou código do ativo.'),
      );
    }
    if (params.totalBrl <= 0) {
      return const Err(
        ValidationFailure(
          message: 'O valor total em BRL deve ser maior que zero.',
        ),
      );
    }
    if (params.assetClass == AssetClass.previdenciaOutros &&
        params.yieldCurve == null) {
      return const Err(
        ValidationFailure(
          message: 'Ativos de Previdência / Outros exigem uma curva anualizada configurada.',
        ),
      );
    }

    final timestamp = params.now ?? DateTime.now().toUtc();
    final txId = 'tx_${timestamp.microsecondsSinceEpoch}_$normalizedTicker';

    final transaction = PortfolioTransactionEntity(
      id: txId,
      ownerId: params.ownerId,
      date: params.date,
      group: params.type.defaultGroup,
      type: params.type,
      ticker: normalizedTicker,
      assetClass: params.assetClass,
      quantity: params.quantity > 0 ? params.quantity : null,
      unitPrice: params.unitPrice > 0 ? params.unitPrice : null,
      totalBrl: params.totalBrl,
      feesBrl: params.feesBrl < 0 ? 0.0 : params.feesBrl,
      status: 'Confirmado',
      notes: params.notes.trim(),
      customProductId: params.customProductId,
      yieldCurve: params.yieldCurve,
      currency: params.currency,
      createdAt: timestamp,
      updatedAt: timestamp,
    );

    final updatedAssets = List<PortfolioAssetEntity>.from(
      params.currentSnapshot.assets,
    );
    String? deletedAssetId;

    final existingIdx = updatedAssets.indexWhere(
      (a) => a.ticker.toUpperCase() == normalizedTicker,
    );

    if (existingIdx >= 0) {
      final existing = updatedAssets[existingIdx];
      final updated = _valuationService.applyPositionUpdate(
        existing: existing,
        type: params.type,
        quantity: params.quantity,
        unitPrice: params.unitPrice,
        totalBrl: params.totalBrl,
        timestamp: timestamp,
      );
      if (updated == null) {
        deletedAssetId = existing.id;
        updatedAssets.removeAt(existingIdx);
      } else {
        updatedAssets[existingIdx] = updated;
      }
    } else if (params.type == TransactionType.compra ||
        params.type == TransactionType.aporte) {
      var balanceBrl = params.totalBrl;
      var sparkline = const <double>[];
      var returnPct = 0.0;

      if (params.yieldCurve != null) {
        final contribDate = DateTime.tryParse(params.date) ?? timestamp;
        final accrual = _curveEngine.accrue(
          principalBrl: params.totalBrl,
          contributionDate: contribDate,
          curve: params.yieldCurve!,
          asOfDate: timestamp,
        );
        balanceBrl = accrual.accruedBalanceBrl;
        sparkline = accrual.sparkline;
        returnPct = accrual.returnPct;
      }

      final newAsset = PortfolioAssetEntity(
        id: 'asset_$normalizedTicker',
        ownerId: params.ownerId,
        ticker: normalizedTicker,
        name: params.assetName.trim().isEmpty
            ? normalizedTicker
            : params.assetName.trim(),
        assetClass: params.assetClass,
        sector: params.sector.trim().isEmpty ? 'Geral' : params.sector.trim(),
        currency: params.currency,
        quantity: params.quantity > 0 ? params.quantity : 1.0,
        avgPrice: params.unitPrice > 0 ? params.unitPrice : params.totalBrl,
        currentPrice: params.unitPrice > 0 ? params.unitPrice : balanceBrl,
        fxRate: params.currency == CurrencyCode.usd ? params.fxRate : 1.0,
        balanceBrl: balanceBrl,
        investedBrl: params.totalBrl,
        personalReturnPct: returnPct,
        brandCode: normalizedTicker.length > 4
            ? normalizedTicker.substring(0, 4)
            : normalizedTicker,
        sparkline: sparkline,
        customProductId: params.customProductId,
        yieldCurve: params.yieldCurve,
        lastQuoteLabel: params.yieldCurve != null
            ? 'Curva anualizada'
            : 'Manual',
        createdAt: timestamp,
        updatedAt: timestamp,
      );
      updatedAssets.add(newAsset);
    }

    final reweightedAssets = _valuationService.recalculateWeights(
      updatedAssets,
    );

    final saveResult = await _repository.saveTransactionAndAssets(
      ownerId: params.ownerId,
      isAuthenticated: params.isAuthenticated,
      transaction: transaction,
      updatedAssets: reweightedAssets,
      deletedAssetId: deletedAssetId,
      expectedRevision: params.currentSnapshot.revision,
    );

    return saveResult.fold(
      onSuccess: (write) => Success(
        RecordTransactionOutcome(
          snapshot:
              write.snapshot ??
              params.currentSnapshot.copyWith(
                transactions: [
                  write.transaction,
                  ...params.currentSnapshot.transactions.where(
                    (tx) => tx.id != write.transaction.id,
                  ),
                ],
              ),
          recordedTransaction: write.transaction,
          refreshRequired: write.snapshot == null,
        ),
      ),
      onFailure: Err.new,
    );
  }
}
