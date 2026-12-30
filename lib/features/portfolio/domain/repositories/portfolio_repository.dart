import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/transaction_correction.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/wealth_daily.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';

abstract interface class PortfolioRepository {
  /// Verified API snapshot for the authenticated owner, local stream for guest.
  Stream<PortfolioSnapshot> watchPortfolio({
    required String ownerId,
    required bool isAuthenticated,
  });

  /// Patrimônio por dia, de [from] a [to], da conta autenticada. A carteira que
  /// ainda não tem a série devolve `unavailable`, e não erro.
  Future<Result<WealthDailySeries>> wealthDaily(
    String ownerId,
    DateTime from,
    DateTime to, {
    CancellationSignal? cancellation,
  });

  /// Atomically records a transaction and updates affected assets (weights summing 100%).
  Future<Result<PortfolioTransactionWriteResult>> saveTransactionAndAssets({
    required String ownerId,
    required bool isAuthenticated,
    required PortfolioTransactionEntity transaction,
    required List<PortfolioAssetEntity> updatedAssets,
    String? deletedAssetId,
    int? expectedRevision,
  });

  /// Restores a previous snapshot (used by the Undo action after recording a transaction).
  Future<Result<PortfolioSnapshot>> restoreSnapshot({
    required String ownerId,
    required bool isAuthenticated,
    required PortfolioSnapshot previousSnapshot,
    required String transactionIdToRemove,
    int? expectedRevision,
  });

  /// Corrects a recorded transaction in one revision, or removes it when
  /// [correction] is null. A confirmed write whose later read failed succeeds
  /// with null.
  Future<Result<PortfolioSnapshot?>> amendTransaction({
    required String ownerId,
    required String transactionId,
    required TransactionCorrection? correction,
    required int? expectedRevision,
  });

  /// Persists target allocation percentages across the 6 asset classes.
  Future<Result<Map<AssetClass, double>>> saveClassTargets({
    int targetRevision = 0,
    required String ownerId,
    required bool isAuthenticated,
    required Map<AssetClass, double> targets,
  });

  /// Creates or updates a CustomProduct (Previdência / Outros).
  Future<Result<PortfolioSnapshot>> upsertCustomProduct({
    required String ownerId,
    required bool isAuthenticated,
    required CustomProductEntity product,
  });

  /// Clears all portfolio collections via the .NET 10 API (`POST /api/v1/portfolio/reset`)
  /// after explicit confirmation ("ZERAR"), returning the pre-reset JSON backup.
  Future<Result<PortfolioResetResultEntity>> resetPortfolio({
    required String ownerId,
    required bool isAuthenticated,
    required String confirmPhrase,
    required String preview,
    required int revision,
  });

  /// Only a successful read with no previous import returns Success(null).
  Future<Result<ImportCheckpoint?>> importProgress(
    String ownerId,
    String id, {
    CancellationSignal? cancellation,
  });

  /// Imports a batch with server-side deduplication and position consolidation.
  Future<Result<PortfolioBatchImportResultEntity>> importTransactionsBatch({
    required ImportWindow window,
    required String ownerId,
    required bool isAuthenticated,
    required List<PortfolioTransactionEntity> transactions,
  });

  /// Recomputes consolidated positions, fixed income curves, Tesouro PU,
  /// and real monthly wealth history via `POST /api/v1/portfolio/reconcile`.
  Future<Result<PortfolioSnapshot>> reconcilePortfolio({
    required String ownerId,
    required bool isAuthenticated,
  });

  /// Updates manual current balance and/or yield curve for a non-listed asset
  /// via `PUT /api/v1/portfolio/assets/{ticker}/valuation`.
  Future<Result<PortfolioSnapshot>> updateAssetValuation({
    required String ownerId,
    required bool isAuthenticated,
    required String ticker,
    double? manualBalanceBrl,
    YieldCurveConfig? yieldCurve,
    String? name,
    bool clearManualBalance = false,
  });
}

final class PortfolioBatchImportResultEntity {
  const PortfolioBatchImportResultEntity({
    required this.importedCount,
    required this.skippedDuplicatesCount,
    required this.consolidatedAssetsCount,
  });

  final int importedCount;
  final int skippedDuplicatesCount;
  final int consolidatedAssetsCount;
}

final class PortfolioResetResultEntity {
  const PortfolioResetResultEntity({
    required this.cleared,
    required this.deletedCounts,
    required this.backupJson,
    required this.resetAt,
  });

  final bool cleared;
  final Map<String, int> deletedCounts;
  final String backupJson;
  final String resetAt;
}

/// A confirmed write can outlive a failed subsequent read. Its server identity
/// remains authoritative even when the consolidated snapshot is unavailable.
final class PortfolioTransactionWriteResult {
  const PortfolioTransactionWriteResult({
    required this.transaction,
    this.snapshot,
  });
  final PortfolioTransactionEntity transaction;
  final PortfolioSnapshot? snapshot;
}

final class ImportCheckpoint {
  const ImportCheckpoint(
    this.total,
    this.confirmed,
    this.ignored,
    this.revision,
  );
  final int total;
  final int confirmed;
  final int ignored;
  final int revision;
  int get processed => confirmed + ignored;
}

final class ImportWindow {
  const ImportWindow(
    this.id,
    this.total,
    this.index,
    this.revision,
    this.decisions,
  );
  final String id;
  final int total;
  final int index;
  final int revision;
  final List<String> decisions;
}
