import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PortfolioRepository)
class PortfolioRepositoryImpl implements PortfolioRepository {
  PortfolioRepositoryImpl(
    this._localDataSource,
    this._remoteDataSource, [
    this._apiDataSource,
  ]);

  final PortfolioLocalDataSource _localDataSource;
  final PortfolioRemoteDataSource _remoteDataSource;
  final PortfolioApiDataSource? _apiDataSource;

  @override
  Stream<PortfolioSnapshot> watchPortfolio({
    required String ownerId,
    required bool isAuthenticated,
  }) async* {
    if (!isAuthenticated || ownerId == 'guest') {
      yield* _localDataSource.watchLocalSnapshot();
      return;
    }
    if (_apiDataSource != null) {
      try {
        final snapshot = await _apiDataSource.fetchPortfolio();
        await _localDataSource.saveSnapshot(snapshot);
        yield snapshot;
        return;
      } catch (_) {
        // Fallback to direct Firestore stream if API is temporarily unreachable.
      }
    }
    yield* _remoteDataSource.watchCloudPortfolio(ownerId);
  }

  @override
  Future<Result<PortfolioSnapshot>> saveTransactionAndAssets({
    required String ownerId,
    required bool isAuthenticated,
    required PortfolioTransactionEntity transaction,
    required List<PortfolioAssetEntity> updatedAssets,
    String? deletedAssetId,
  }) async {
    try {
      if (isAuthenticated && ownerId != 'guest') {
        if (_apiDataSource != null) {
          await _apiDataSource.addTransaction(transaction);
        } else {
          await _remoteDataSource.saveTransactionAndAssets(
            uid: ownerId,
            transaction: transaction,
            updatedAssets: updatedAssets,
            deletedAssetId: deletedAssetId,
          );
        }
      }

      final current = _localDataSource.readSnapshot();
      final nextSnapshot = current.copyWith(
        assets: updatedAssets,
        transactions: [transaction, ...current.transactions],
      );
      await _localDataSource.saveSnapshot(nextSnapshot);
      return Success(nextSnapshot);
    } on FirebaseException catch (e) {
      return Err(
        FirestoreFailure(
          message: e.code == 'permission-denied'
              ? 'Permissão negada ao gravar no Firestore.'
              : (e.message ?? 'Erro ao salvar movimentação na nuvem.'),
          code: e.code,
        ),
      );
    } catch (_) {
      return const Err(
        FirestoreFailure(message: 'Não foi possível salvar a movimentação.'),
      );
    }
  }

  @override
  Future<Result<PortfolioSnapshot>> restoreSnapshot({
    required String ownerId,
    required bool isAuthenticated,
    required PortfolioSnapshot previousSnapshot,
    required String transactionIdToRemove,
  }) async {
    try {
      if (isAuthenticated && ownerId != 'guest') {
        await _remoteDataSource.restoreSnapshot(
          uid: ownerId,
          previousSnapshot: previousSnapshot,
          transactionIdToRemove: transactionIdToRemove,
        );
      }
      await _localDataSource.saveSnapshot(previousSnapshot);
      return Success(previousSnapshot);
    } on FirebaseException catch (e) {
      return Err(
        FirestoreFailure(
          message: e.message ?? 'Erro ao desfazer movimentação na nuvem.',
          code: e.code,
        ),
      );
    } catch (_) {
      return const Err(
        FirestoreFailure(message: 'Não foi possível desfazer a movimentação.'),
      );
    }
  }

  @override
  Future<Result<Map<AssetClass, double>>> saveClassTargets({
    required String ownerId,
    required bool isAuthenticated,
    required Map<AssetClass, double> targets,
  }) async {
    try {
      if (isAuthenticated && ownerId != 'guest') {
        if (_apiDataSource != null) {
          await _apiDataSource.updateClassTargets(targets);
        } else {
          await _remoteDataSource.saveClassTargets(uid: ownerId, targets: targets);
        }
      }
      final current = _localDataSource.readSnapshot();
      await _localDataSource.saveSnapshot(
        current.copyWith(classTargets: targets),
      );
      return Success(targets);
    } on FirebaseException catch (e) {
      return Err(
        FirestoreFailure(
          message: e.message ?? 'Erro ao salvar metas de alocação.',
          code: e.code,
        ),
      );
    } catch (_) {
      return const Err(
        FirestoreFailure(message: 'Não foi possível salvar as metas.'),
      );
    }
  }

  @override
  Future<Result<CustomProductEntity>> upsertCustomProduct({
    required String ownerId,
    required bool isAuthenticated,
    required CustomProductEntity product,
  }) async {
    try {
      if (isAuthenticated && ownerId != 'guest') {
        await _remoteDataSource.upsertCustomProduct(
          uid: ownerId,
          product: product,
        );
      }
      final current = _localDataSource.readSnapshot();
      final nextProducts = [
        ...current.customProducts.where((p) => p.id != product.id),
        product,
      ];
      await _localDataSource.saveSnapshot(
        current.copyWith(customProducts: nextProducts),
      );
      return Success(product);
    } on FirebaseException catch (e) {
      return Err(
        FirestoreFailure(
          message: e.message ?? 'Erro ao salvar produto customizado.',
          code: e.code,
        ),
      );
    } catch (_) {
      return const Err(
        FirestoreFailure(message: 'Não foi possível salvar o produto.'),
      );
    }
  }

  @override
  Future<Result<PortfolioResetResultEntity>> resetPortfolio({
    required String ownerId,
    required bool isAuthenticated,
    required String confirmPhrase,
  }) async {
    if (confirmPhrase.trim() != 'ZERAR') {
      return const Err(
        ValidationFailure(
          message: 'Confirmação inválida. Digite exatamente "ZERAR".',
        ),
      );
    }

    try {
      if (isAuthenticated && ownerId != 'guest' && _apiDataSource != null) {
        final res = await _apiDataSource.resetPortfolio(
          confirmPhrase: confirmPhrase.trim(),
        );
        await _localDataSource.saveSnapshot(const PortfolioSnapshot());
        return Success(
          PortfolioResetResultEntity(
            cleared: res.cleared,
            deletedCounts: res.deletedCounts,
            backupJson: res.backupJson,
            resetAt: res.resetAt,
          ),
        );
      }

      await _localDataSource.saveSnapshot(const PortfolioSnapshot());
      return Success(
        PortfolioResetResultEntity(
          cleared: true,
          deletedCounts: const {'assets': 0, 'transactions': 0},
          backupJson: '{}',
          resetAt: DateTime.now().toUtc().toIso8601String(),
        ),
      );
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response!.data['error']?.toString() ??
              'Falha ao zerar a carteira na API.')
          : 'Falha de conexão ao zerar a carteira.';
      return Err(ServerFailure(message: msg, statusCode: e.response?.statusCode));
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível zerar a carteira agora.'),
      );
    }
  }

  @override
  Future<Result<PortfolioBatchImportResultEntity>> importTransactionsBatch({
    required String ownerId,
    required bool isAuthenticated,
    required List<PortfolioTransactionEntity> transactions,
  }) async {
    if (transactions.isEmpty) {
      return const Success(
        PortfolioBatchImportResultEntity(
          importedCount: 0,
          skippedDuplicatesCount: 0,
          consolidatedAssetsCount: 0,
        ),
      );
    }

    try {
      if (isAuthenticated && ownerId != 'guest' && _apiDataSource != null) {
        final res = await _apiDataSource.importTransactions(transactions);
        return Success(
          PortfolioBatchImportResultEntity(
            importedCount: res.importedCount,
            skippedDuplicatesCount: res.skippedDuplicatesCount,
            consolidatedAssetsCount: res.consolidatedAssetsCount,
          ),
        );
      }

      return const Err(
        ServerFailure(
          message: 'Autenticação necessária para importação em lote na API.',
        ),
      );
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response!.data['error']?.toString() ??
              'Falha ao importar lote de transações na API.')
          : 'Falha de conexão ao importar lote de transações.';
      return Err(ServerFailure(message: msg, statusCode: e.response?.statusCode));
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível importar o lote agora.'),
      );
    }
  }

  @override
  Future<Result<PortfolioSnapshot>> reconcilePortfolio({
    required String ownerId,
    required bool isAuthenticated,
  }) async {
    try {
      if (isAuthenticated && ownerId != 'guest' && _apiDataSource != null) {
        await _apiDataSource.reconcilePortfolio();
        final snapshot = await _apiDataSource.fetchPortfolio();
        await _localDataSource.saveSnapshot(snapshot);
        return Success(snapshot);
      }
      return Success(_localDataSource.readSnapshot());
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response!.data['error']?.toString() ??
              'Falha ao recalcular a consolidação da carteira.')
          : 'Falha de conexão ao recalcular a carteira.';
      return Err(ServerFailure(message: msg, statusCode: e.response?.statusCode));
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível recalcular a carteira agora.'),
      );
    }
  }

  @override
  Future<Result<PortfolioSnapshot>> updateAssetValuation({
    required String ownerId,
    required bool isAuthenticated,
    required String ticker,
    double? manualBalanceBrl,
    YieldCurveConfig? yieldCurve,
    String? name,
    bool clearManualBalance = false,
  }) async {
    try {
      if (isAuthenticated && ownerId != 'guest' && _apiDataSource != null) {
        await _apiDataSource.updateAssetValuation(
          ticker: ticker,
          manualBalanceBrl: manualBalanceBrl,
          yieldCurve: yieldCurve,
          name: name,
          clearManualBalance: clearManualBalance,
        );
        final snapshot = await _apiDataSource.fetchPortfolio();
        await _localDataSource.saveSnapshot(snapshot);
        return Success(snapshot);
      }
      return const Err(
        ServerFailure(
          message: 'Autenticação necessária para atualizar valuation na API.',
        ),
      );
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response!.data['error']?.toString() ??
              'Falha ao atualizar valuation do ativo.')
          : 'Falha de conexão ao atualizar valuation.';
      return Err(ServerFailure(message: msg, statusCode: e.response?.statusCode));
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível atualizar o ativo agora.'),
      );
    }
  }
}
