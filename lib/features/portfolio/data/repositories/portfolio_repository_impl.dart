import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_operations.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/transaction_correction.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/wealth_daily.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PortfolioRepository)
class PortfolioRepositoryImpl implements PortfolioRepository {
  PortfolioRepositoryImpl(this._localDataSource, this._apiDataSource);

  final PortfolioLocalDataSource _localDataSource;
  final PortfolioApiDataSource _apiDataSource;

  @override
  Stream<PortfolioSnapshot> watchPortfolio({
    required String ownerId,
    required bool isAuthenticated,
  }) async* {
    if (!isAuthenticated || ownerId == 'guest') {
      yield* _localDataSource.watchLocalSnapshot();
      return;
    }
    try {
      yield await _apiDataSource.fetchPortfolio(
        ownerId: ownerId,
        forSubscription: true,
      );
    } on DioException catch (error, trace) {
      if (error.type != DioExceptionType.cancel) rethrow;
      // A sessão mudou durante a leitura. Lançado aqui, o erro sairia pelo
      // `cancel()` da assinatura, que o bloc não espera. Pelo stream, ele só
      // chega a quem ainda ouve.
      yield* Stream.error(error, trace);
    }
  }

  @override
  Future<Result<WealthDailySeries>> wealthDaily(
    String ownerId,
    DateTime from,
    DateTime to, {
    CancellationSignal? cancellation,
  }) async {
    if (ownerId == 'guest') {
      return const Err(AuthFailure(message: 'Conta não confirmada'));
    }
    try {
      return Success(
        await _apiDataSource.wealthDaily(
          ownerId,
          from,
          to,
          cancellation: cancellation,
        ),
      );
    } on DioException catch (error) {
      // Uma API anterior à rota equivale a uma carteira sem a série.
      if (error.response?.statusCode == 404) {
        return Success(WealthDailySeries(unavailable: true));
      }
      return Err(DioClientFactory.mapDioException(error));
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível ler o patrimônio por dia.'),
      );
    }
  }

  @override
  Future<Result<PortfolioTransactionWriteResult>> saveTransactionAndAssets({
    required String ownerId,
    required bool isAuthenticated,
    required PortfolioTransactionEntity transaction,
    required List<PortfolioAssetEntity> updatedAssets,
    String? deletedAssetId,
    int? expectedRevision,
  }) async {
    try {
      if (isAuthenticated && ownerId != 'guest') {
        if (transaction.ownerId != ownerId) {
          return const Err(ValidationFailure(message: 'Conta incompatível.'));
        }
        final recorded = await _apiDataSource.addTransaction(
          transaction,
          expectedRevision: expectedRevision,
        );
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
    } on StaleOrderRevision {
      return const Err(
        ServerFailure(message: CntFailureCopy.changed, statusCode: 409),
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
            message: CntFailureCopy.response(
              status,
              serverText: error.response?.data is Map
                  ? error.response!.data['error']
                  : null,
            ),
            statusCode: status,
          ),
        );
      }
      return const Err(
        NetworkFailure(
          code: 'transaction_uncertain',
          message: CntFailureCopy.uncertain,
        ),
      );
    } catch (_) {
      return const Err(
        NetworkFailure(
          code: 'transaction_uncertain',
          message: CntFailureCopy.uncertain,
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
    int? expectedRevision,
  }) async {
    try {
      if (isAuthenticated && ownerId != 'guest') {
        await _apiDataSource.deleteTransaction(
          transactionIdToRemove,
          ownerId: ownerId,
          expectedRevision: expectedRevision,
        );
        try {
          return Success(await _apiDataSource.fetchPortfolio(ownerId: ownerId));
        } catch (_) {
          return const Err(
            ServerFailure(
              code: 'undo_confirmed_refresh_failed',
              message: 'Movimentação removida. Atualize o extrato para conferir a carteira.',
            ),
          );
        }
      }
      await _localDataSource.saveSnapshot(previousSnapshot);
      return Success(previousSnapshot);
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível desfazer a movimentação.'),
      );
    }
  }

  @override
  Future<Result<PortfolioSnapshot?>> amendTransaction({
    required String ownerId,
    required String transactionId,
    required TransactionCorrection? correction,
    required int? expectedRevision,
  }) async {
    if (ownerId == 'guest') {
      return const Err(AuthFailure(message: 'Conta não confirmada'));
    }
    try {
      if (correction == null) {
        await _apiDataSource.deleteTransaction(
          transactionId,
          ownerId: ownerId,
          expectedRevision: expectedRevision,
        );
      } else {
        await _apiDataSource.updateTransaction(
          transactionId,
          correction,
          ownerId: ownerId,
          expectedRevision: expectedRevision,
        );
      }
    } on StaleOrderRevision {
      return const Err(
        ServerFailure(message: CntFailureCopy.changed, statusCode: 409),
      );
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (!const [400, 401, 403, 404, 409, 422, 428].contains(status)) {
        return const Err(
          NetworkFailure(
            code: 'transaction_uncertain',
            message: CntFailureCopy.uncertainAmendment,
          ),
        );
      }
      final data = error.response?.data;
      return Err(
        ServerFailure(
          statusCode: status,
          message:
              (status == 422 && data is Map
                  ? CntFailureCopy.amendment(data['code'], data['reason'])
                  : null) ??
              (status == 404
                  ? CntFailureCopy.transactionGone
                  : CntFailureCopy.response(status)),
        ),
      );
    } catch (_) {
      return const Err(
        NetworkFailure(
          code: 'transaction_uncertain',
          message: CntFailureCopy.uncertainAmendment,
        ),
      );
    }
    try {
      return Success(await _apiDataSource.fetchPortfolio(ownerId: ownerId));
    } catch (_) {
      // The write was acknowledged. Never repeat it to recover a read.
      return const Success(null);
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
              ? 'Suas metas mudaram em outro acesso. Atualize a carteira antes de editar de novo.'
              : 'Não recebemos a confirmação. Atualize a carteira para conferir as metas.',
        ),
      );
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível salvar as metas.'),
      );
    }
  }

  @override
  Future<Result<PortfolioSnapshot>> upsertCustomProduct({
    required String ownerId,
    required bool isAuthenticated,
    required CustomProductEntity product,
  }) async {
    try {
      if (isAuthenticated && ownerId != 'guest') {
        await _apiDataSource.saveCustomProduct(ownerId, product);
        final book = await _apiDataSource.fetchPortfolio(ownerId: ownerId);
        if (book.recoveredOperation != 'custom-product' ||
            !book.customProducts.any(
              (p) => p.id == product.id && p.ownerId == ownerId,
            )) {
          throw const FormatException('Produto ainda sem confirmação.');
        }
        return Success(book);
      }
      final current = _localDataSource.readSnapshot();
      final nextProducts = [
        ...current.customProducts.where((p) => p.id != product.id),
        product,
      ];
      final next = current.copyWith(customProducts: nextProducts);
      await _localDataSource.saveSnapshot(next);
      return Success(next);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (const [400, 401, 403, 409, 422].contains(status)) {
        return Err(
          ServerFailure(
            statusCode: status,
            message:
                'Produto rejeitado. Confira os dados e atualize a carteira.',
          ),
        );
      }
      return const Err(
        NetworkFailure(
          message: 'Produto sem confirmação. Atualize a carteira antes de tentar novamente.',
        ),
      );
    } catch (_) {
      return const Err(
        NetworkFailure(
          message: 'Produto sem confirmação. Atualize a carteira antes de tentar novamente.',
        ),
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
      if (isAuthenticated && ownerId != 'guest') {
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
        ValidationFailure(
          message: 'Confirme sua conta e sua conexão e tente de novo.',
        ),
      );
    } on DioException catch (e) {
      return Err(
        _rejected(
          e,
          unconfirmed: 'Não recebemos a confirmação. Atualize a carteira antes de tentar de novo.',
        ),
      );
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível zerar a carteira agora.'),
      );
    }
  }

  @override
  Future<Result<ImportCheckpoint?>> importProgress(
    String ownerId,
    String id, {
    CancellationSignal? cancellation,
  }) async {
    if (ownerId == 'guest') {
      return const Err(AuthFailure(message: 'Conta não confirmada'));
    }
    try {
      final progress = await _apiDataSource.importProgress(
        ownerId,
        id,
        cancellation: cancellation,
      );
      return Success(progress);
    } on DioException catch (error) {
      return Err(DioClientFactory.mapDioException(error));
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível consultar a importação.'),
      );
    }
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
      if (isAuthenticated && ownerId != 'guest') {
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

      return const Err(ServerFailure(message: CntFailureCopy.sessionEnded));
    } on DioException catch (e) {
      return Err(_rejected(e, unconfirmed: CntFailureCopy.uncertain));
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível importar agora.'),
      );
    }
  }

  @override
  Future<Result<PortfolioSnapshot>> reconcilePortfolio({
    required String ownerId,
    required bool isAuthenticated,
  }) async {
    try {
      if (isAuthenticated && ownerId != 'guest') {
        DioException? unanswered;
        try {
          await _apiDataSource.reconcilePortfolio(ownerId: ownerId);
        } on DioException catch (error) {
          if (error.type == DioExceptionType.cancel ||
              (error.response?.statusCode ?? 500) < 500) {
            rethrow;
          }
          unanswered = error;
        }
        // The read resolves the receipt first. Never resend the recalculation.
        final snapshot = await _apiDataSource.fetchPortfolio(ownerId: ownerId);
        if (unanswered != null && snapshot.recoveredOperation != 'reconcile') {
          throw unanswered;
        }
        return Success(snapshot);
      }
      return Success(_localDataSource.readSnapshot());
    } on DioException catch (e) {
      return Err(_rejected(e, unconfirmed: CntFailureCopy.offline));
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
      if (isAuthenticated && ownerId != 'guest') {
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
      return const Err(ServerFailure(message: CntFailureCopy.sessionEnded));
    } on DioException catch (e) {
      return Err(
        _rejected(
          e,
          unconfirmed: 'Não recebemos a confirmação. Atualize a carteira antes de tentar de novo.',
        ),
      );
    } catch (_) {
      return const Err(
        ServerFailure(message: 'Não foi possível atualizar o ativo agora.'),
      );
    }
  }

  ServerFailure _rejected(DioException error, {required String unconfirmed}) {
    final status = error.response?.statusCode;
    final data = error.response?.data;
    return ServerFailure(
      message: status == null
          ? unconfirmed
          : CntFailureCopy.response(
              status,
              serverText: data is Map ? data['error'] : null,
            ),
      statusCode: status,
    );
  }
}
