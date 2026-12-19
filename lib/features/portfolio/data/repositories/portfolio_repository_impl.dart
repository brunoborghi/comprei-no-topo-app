import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PortfolioRepository)
class PortfolioRepositoryImpl implements PortfolioRepository {
  PortfolioRepositoryImpl(
    this._localDataSource,
    this._remoteDataSource,
  );

  final PortfolioLocalDataSource _localDataSource;
  final PortfolioRemoteDataSource _remoteDataSource;

  @override
  Stream<PortfolioSnapshot> watchPortfolio({
    required String ownerId,
    required bool isAuthenticated,
  }) {
    if (!isAuthenticated || ownerId == 'guest') {
      return _localDataSource.watchLocalSnapshot();
    }
    return _remoteDataSource.watchCloudPortfolio(ownerId);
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
        await _remoteDataSource.saveTransactionAndAssets(
          uid: ownerId,
          transaction: transaction,
          updatedAssets: updatedAssets,
          deletedAssetId: deletedAssetId,
        );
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
        await _remoteDataSource.saveClassTargets(uid: ownerId, targets: targets);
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
}
