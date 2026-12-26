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
      final snapshot = await _apiDataSource.fetchPortfolio(ownerId: ownerId);
      if (snapshot.assets.any((a) => a.ownerId != ownerId) ||
          snapshot.transactions.any((t) => t.ownerId != ownerId)) {
        throw StateError('Carteira pertence a outra conta.');
      }
      yield snapshot;
      return;
    }
    yield* _remoteDataSource.watchCloudPortfolio(ownerId);
  }

  @override
  Future<Result<PortfolioTransactionWriteResult>> saveTransactionAndAssets({
    required String ownerId,
    required bool isAuthenticated,
    required PortfolioTransactionEntity transaction,
    required List<PortfolioAssetEntity> updatedAssets,
    String? deletedAssetId,
  }) async {
    try {
      if (isAuthenticated && ownerId != 'guest') {
        if (_apiDataSource != null) {
          final recorded = await _apiDataSource.addTransaction(transaction);
          // Do not use a shared local cache for authenticated writes. A later
          // GET can fail or even belong to a newly authenticated account.
          PortfolioSnapshot? confirmedSnapshot;
          try {
            final refreshed = await _apiDataSource.fetchPortfolio(
              ownerId: ownerId,
            );
            if (refreshed.transactions.any(
              (tx) => tx.id == recorded.id && tx.ownerId == ownerId,
            )) {
              confirmedSnapshot = refreshed;
            }
          } catch (_) {
            // POST was acknowledged. Never repeat it to recover a read.
          }
          return Success(
            PortfolioTransactionWriteResult(
              transaction: recorded,
              snapshot: confirmedSnapshot,
            ),
          );
        }
        await _remoteDataSource.saveTransactionAndAssets(
          uid: ownerId,
          transaction: transaction,
          updatedAssets: updatedAssets,
          deletedAssetId: deletedAssetId,
        );
        return Success(
          PortfolioTransactionWriteResult(transaction: transaction),
        );
      }
      final current = _localDataSource.readSnapshot();
      final next = current.copyWith(
        assets: updatedAssets,
        transactions: [transaction, ...current.transactions],
      );
      await _localDataSource.saveSnapshot(next);
      return Success(
        PortfolioTransactionWriteResult(
          transaction: transaction,
          snapshot: next,
        ),
      );
    } on DioException catch (error) {
      // Only an explicit rejection is safe to correct and resubmit. A timeout
      // or 5xx can follow a commit. Resolve the saved operation before retrying.
      final status = error.response?.statusCode;
      if (status == 400 ||
          status == 401 ||
          status == 403 ||
          status == 409 ||
          status == 422) {
        return Err(
          ServerFailure(
            message: status == 409
                ? 'Carteira alterada. Atualize o extrato antes de registrar.'
                : 'O servidor rejeitou o lançamento. Revise os dados.',
            statusCode: status,
          ),
        );
      }
      return const Err(
        NetworkFailure(
          code: 'transaction_uncertain',
          message: 'Resultado inconclusivo. Confira o extrato antes de registrar novamente.',
        ),
      );
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') {
        return const Err(
          FirestoreFailure(
            message: 'Permissão negada ao gravar.',
            code: 'permission-denied',
          ),
        );
      }
      return const Err(
        NetworkFailure(
          code: 'transaction_uncertain',
          message: 'Resultado inconclusivo. Confira o extrato antes de registrar novamente.',
        ),
      );
    } catch (_) {
      return const Err(
        NetworkFailure(
          code: 'transaction_uncertain',
          message: 'Resultado inconclusivo. Confira o extrato antes de registrar novamente.',
        ),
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
        if (_apiDataSource != null) {
          await _apiDataSource.deleteTransaction(
            transactionIdToRemove,
            ownerId: ownerId,
          );
          try {
            return Success(
              await _apiDataSource.fetchPortfolio(ownerId: ownerId),
            );
          } catch (_) {
            return const Err(
              ServerFailure(
                code: 'undo_confirmed_refresh_failed',
                message: 'Lançamento removido. Atualize o extrato para conferir a carteira.',
              ),
            );
          }
        }
        await _remoteDataSource.restoreSnapshot(
          uid: ownerId,
          previousSnapshot: previousSnapshot,
          transactionIdToRemove: transactionIdToRemove,
        );
      }
      if (!isAuthenticated) {
        await _localDataSource.saveSnapshot(previousSnapshot);
      }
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
    int targetRevision = 0,
    required String ownerId,
    required bool isAuthenticated,
    required Map<AssetClass, double> targets,
  }) async {
    try {
      if (isAuthenticated && ownerId != 'guest') {
        if (_apiDataSource == null) {
          return const Err(
            ServerFailure(message: 'API indisponível. Metas mantidas.'),
          );
        }
        final confirmed = await _apiDataSource.updateClassTargets(
          targets,
          ownerId,
          targetRevision,
        );
        return Success(confirmed);
      }
      final current = _localDataSource.readSnapshot();
      await _localDataSource.saveSnapshot(
        current.copyWith(classTargets: targets),
      );
      return Success(targets);
    } on DioException catch (e) {
      return Err(
        ServerFailure(
          message: e.response?.statusCode == 409
              ? 'Metas alteradas em outra sessão. Atualize a carteira antes de editar novamente.'
              : 'Sem confirmação da API. Atualize a carteira para conferir as metas.',
        ),
      );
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
        return Success(product);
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
    required String preview,
    required int revision,
  }) async {
    if (!const ['ZERAR', 'RESTAURAR'].contains(confirmPhrase.trim())) {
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
          ownerId: ownerId,
          preview: preview,
          revision: revision,
        );
        return Success(
          PortfolioResetResultEntity(
            cleared: res.cleared,
            deletedCounts: res.deletedCounts,
            backupJson: res.backupJson,
            resetAt: res.resetAt,
          ),
        );
      }

      return const Err(
        ValidationFailure(message: 'Confirme sua conta e a conexão com a API.'),
      );
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response!.data['error']?.toString() ??
                'Falha ao zerar a carteira na API.')
          : 'Confirmação indisponível. Atualize a carteira antes de tentar novamente.';
      return Err(
        ServerFailure(message: msg, statusCode: e.response?.statusCode),
      );
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível zerar a carteira agora.'),
      );
    }
  }

  @override
  Future<ImportCheckpoint?> importProgress(String ownerId, String id) async {
    if (_apiDataSource == null || ownerId == 'guest') {
      throw StateError('Conta não confirmada');
    }
    return _apiDataSource.importProgress(ownerId, id);
  }

  @override
  Future<Result<PortfolioBatchImportResultEntity>> importTransactionsBatch({
    required ImportWindow window,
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
        final res = await _apiDataSource.importTransactions(
          transactions,
          ownerId,
          window,
        );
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
      return Err(
        ServerFailure(message: msg, statusCode: e.response?.statusCode),
      );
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
        await _apiDataSource.reconcilePortfolio(ownerId: ownerId);
        final snapshot = await _apiDataSource.fetchPortfolio(ownerId: ownerId);
        return Success(snapshot);
      }
      return Success(_localDataSource.readSnapshot());
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response!.data['error']?.toString() ??
                'Falha ao recalcular a consolidação da carteira.')
          : 'Falha de conexão ao recalcular a carteira.';
      return Err(
        ServerFailure(message: msg, statusCode: e.response?.statusCode),
      );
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
          ownerId: ownerId,
          ticker: ticker,
          manualBalanceBrl: manualBalanceBrl,
          yieldCurve: yieldCurve,
          name: name,
          clearManualBalance: clearManualBalance,
        );
        final snapshot = await _apiDataSource.fetchPortfolio(ownerId: ownerId);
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
      return Err(
        ServerFailure(message: msg, statusCode: e.response?.statusCode),
      );
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível atualizar o ativo agora.'),
      );
    }
  }
}
