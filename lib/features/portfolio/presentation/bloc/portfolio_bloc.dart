import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  PortfolioBloc(
    this._portfolioRepository,
    this._marketQuotesRepository,
    this._valuationService,
    this._recordTransactionUseCase,
    this._saveClassTargetsUseCase,
  ) : super(const PortfolioState()) {
    on<PortfolioSubscriptionRequested>(
      _onSubscriptionRequested,
      transformer: restartable(),
    );
    on<PortfolioLiveQuotesRequested>(
      _onLiveQuotesRequested,
      transformer: droppable(),
    );
    on<PortfolioTransactionRecorded>(
      _onTransactionRecorded,
      transformer: droppable(),
    );
    on<PortfolioUndoLastTransactionRequested>(
      _onUndoLastTransaction,
      transformer: droppable(),
    );
    on<PortfolioClassTargetsSaved>(
      _onClassTargetsSaved,
      transformer: droppable(),
    );
    on<PortfolioCustomProductSaved>(
      _onCustomProductSaved,
      transformer: droppable(),
    );
    on<PortfolioResetRequested>(
      _onResetRequested,
      transformer: droppable(),
    );
    on<PortfolioReconcileRequested>(
      _onReconcileRequested,
      transformer: droppable(),
    );
    on<PortfolioAssetValuationUpdated>(
      _onAssetValuationUpdated,
      transformer: droppable(),
    );
    on<PortfolioFeedbackCleared>(_onFeedbackCleared);
  }

  static const List<String> _benchmarkTickers = ['^BVSP', 'USDBRL=X', '^GSPC'];
  static const int _quoteChunkSize = 25;
  static const List<String> _nonListedPrefixes = [
    'RDB-',
    'PREV-',
    'TESOURO-',
    'TD-',
    'CDB-',
    'LCI-',
    'LCA-',
  ];

  final PortfolioRepository _portfolioRepository;
  final MarketQuotesRepository _marketQuotesRepository;
  final PortfolioValuationService _valuationService;
  final RecordTransactionUseCase _recordTransactionUseCase;
  final SaveClassTargetsUseCase _saveClassTargetsUseCase;

  String _lastAutoQuotesKey = '';

  static bool _isListedQuoteAsset(AssetClass assetClass, String ticker) {
    if (assetClass == AssetClass.rendaFixa ||
        assetClass == AssetClass.tesouro ||
        assetClass == AssetClass.previdenciaOutros) {
      return false;
    }
    final upper = ticker.trim().toUpperCase();
    if (upper.isEmpty) return false;
    return !_nonListedPrefixes.any(upper.startsWith);
  }

  Future<void> _onSubscriptionRequested(
    PortfolioSubscriptionRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(
      state.copyWith(
        status: PortfolioLoadStatus.loading,
        ownerId: event.ownerId,
        isAuthenticated: event.isAuthenticated,
        clearError: true,
      ),
    );

    await emit.forEach<PortfolioSnapshot>(
      _portfolioRepository.watchPortfolio(
        ownerId: event.ownerId,
        isAuthenticated: event.isAuthenticated,
      ),
      onData: (rawSnapshot) {
        final enriched = _applyQuotesToSnapshot(rawSnapshot, state.liveQuotes);
        final summary = _valuationService.computeSummary(enriched);

        final listedTickers = rawSnapshot.assets
            .where((a) => !a.isCustomCurveAsset && _isListedQuoteAsset(a.assetClass, a.ticker))
            .map((a) => a.ticker.trim().toUpperCase())
            .toSet()
            .toList()
          ..sort();
        final autoKey = '${event.ownerId}|${listedTickers.join(',')}';
        if (listedTickers.isNotEmpty && autoKey != _lastAutoQuotesKey) {
          _lastAutoQuotesKey = autoKey;
          add(const PortfolioLiveQuotesRequested());
        }

        return state.copyWith(
          status: PortfolioLoadStatus.ready,
          snapshot: enriched,
          summary: summary,
          clearError: true,
        );
      },
      onError: (_, _) => state.copyWith(
        status: PortfolioLoadStatus.failure,
        errorMessage: 'Não foi possível carregar os dados da carteira.',
      ),
    );
  }

  Future<void> _onLiveQuotesRequested(
    PortfolioLiveQuotesRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(
      state.copyWith(
        status: state.summary != null
            ? PortfolioLoadStatus.refreshing
            : PortfolioLoadStatus.loading,
        clearError: true,
      ),
    );

    final listedTickers = state.snapshot.assets
        .where(
          (a) =>
              !a.isCustomCurveAsset &&
              _isListedQuoteAsset(a.assetClass, a.ticker),
        )
        .map((a) => a.ticker.trim().toUpperCase())
        .toSet()
        .toList(growable: false);

    final requestTickers = <String>{
      ...listedTickers,
      ..._benchmarkTickers,
    }.toList(growable: false);

    final mergedQuotes = <String, LiveQuoteEntity>{...state.liveQuotes};
    var totalLiveCount = 0;
    DateTime? latestFetchedAt;
    var anySuccess = false;

    for (var i = 0; i < requestTickers.length; i += _quoteChunkSize) {
      final end = (i + _quoteChunkSize).clamp(0, requestTickers.length);
      final chunk = requestTickers.sublist(i, end);
      final result = await _marketQuotesRepository.fetchQuotes(chunk);
      result.fold(
        onSuccess: (batch) {
          anySuccess = true;
          mergedQuotes.addAll(batch.quotes);
          totalLiveCount += batch.liveCount;
          latestFetchedAt = batch.fetchedAt;
        },
        onFailure: (_) {},
      );
    }

    if (anySuccess) {
      final enriched = _applyQuotesToSnapshot(state.snapshot, mergedQuotes);
      final summary = _valuationService.computeSummary(enriched);

      emit(
        state.copyWith(
          status: PortfolioLoadStatus.ready,
          snapshot: enriched,
          summary: summary,
          liveQuotes: mergedQuotes,
          isLiveMarketConnected: totalLiveCount > 0,
          lastQuotesUpdatedAt: latestFetchedAt,
          clearError: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: PortfolioLoadStatus.ready,
          isLiveMarketConnected: false,
        ),
      );
    }
  }

  Future<void> _onTransactionRecorded(
    PortfolioTransactionRecorded event,
    Emitter<PortfolioState> emit,
  ) async {
    final previousSnapshot = state.snapshot;
    final result = await _recordTransactionUseCase(
      RecordTransactionParams(
        ownerId: state.ownerId,
        isAuthenticated: state.isAuthenticated,
        currentSnapshot: previousSnapshot,
        date: event.date,
        type: event.type,
        ticker: event.ticker,
        assetName: event.assetName,
        assetClass: event.assetClass,
        sector: event.sector,
        currency: event.currency,
        quantity: event.quantity,
        unitPrice: event.unitPrice,
        totalBrl: event.totalBrl,
        feesBrl: event.feesBrl,
        notes: event.notes,
        fxRate: event.fxRate,
        customProductId: event.customProductId,
        yieldCurve: event.yieldCurve,
      ),
    );

    result.fold(
      onSuccess: (outcome) {
        final enriched = _applyQuotesToSnapshot(
          outcome.snapshot,
          state.liveQuotes,
        );
        final summary = _valuationService.computeSummary(enriched);
        emit(
          state.copyWith(
            status: PortfolioLoadStatus.ready,
            snapshot: enriched,
            summary: summary,
            undoSnapshot: previousSnapshot,
            undoTransactionId: outcome.recordedTransaction.id,
            feedbackMessage:
                '${event.type.label} de ${event.ticker.toUpperCase()} registrada.',
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(state.copyWith(errorMessage: failure.message));
      },
    );
  }

  Future<void> _onUndoLastTransaction(
    PortfolioUndoLastTransactionRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    final prev = state.undoSnapshot;
    final txId = state.undoTransactionId;
    if (prev == null || txId == null) return;

    final result = await _portfolioRepository.restoreSnapshot(
      ownerId: state.ownerId,
      isAuthenticated: state.isAuthenticated,
      previousSnapshot: prev,
      transactionIdToRemove: txId,
    );

    result.fold(
      onSuccess: (restored) {
        final summary = _valuationService.computeSummary(restored);
        emit(
          state.copyWith(
            status: PortfolioLoadStatus.ready,
            snapshot: restored,
            summary: summary,
            clearUndo: true,
            feedbackMessage: 'Lançamento desfeito com sucesso.',
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(state.copyWith(errorMessage: failure.message));
      },
    );
  }

  Future<void> _onClassTargetsSaved(
    PortfolioClassTargetsSaved event,
    Emitter<PortfolioState> emit,
  ) async {
    final result = await _saveClassTargetsUseCase(
      ownerId: state.ownerId,
      isAuthenticated: state.isAuthenticated,
      targets: event.targets,
    );

    result.fold(
      onSuccess: (savedTargets) {
        final updatedSnapshot = state.snapshot.copyWith(
          classTargets: savedTargets,
        );
        final summary = _valuationService.computeSummary(updatedSnapshot);
        emit(
          state.copyWith(
            snapshot: updatedSnapshot,
            summary: summary,
            feedbackMessage: 'Metas de alocação salvas.',
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(state.copyWith(errorMessage: failure.message));
      },
    );
  }

  Future<void> _onCustomProductSaved(
    PortfolioCustomProductSaved event,
    Emitter<PortfolioState> emit,
  ) async {
    final result = await _portfolioRepository.upsertCustomProduct(
      ownerId: state.ownerId,
      isAuthenticated: state.isAuthenticated,
      product: event.product,
    );

    result.fold(
      onSuccess: (saved) {
        final nextProducts = [
          ...state.snapshot.customProducts.where((p) => p.id != saved.id),
          saved,
        ];
        emit(
          state.copyWith(
            snapshot: state.snapshot.copyWith(customProducts: nextProducts),
            feedbackMessage: 'Produto "${saved.name}" salvo.',
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(state.copyWith(errorMessage: failure.message));
      },
    );
  }

  Future<void> _onResetRequested(
    PortfolioResetRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(
      state.copyWith(
        status: PortfolioLoadStatus.refreshing,
        clearError: true,
        clearFeedback: true,
      ),
    );

    final result = await _portfolioRepository.resetPortfolio(
      ownerId: state.ownerId,
      isAuthenticated: state.isAuthenticated,
      confirmPhrase: event.confirmPhrase,
    );

    result.fold(
      onSuccess: (resetRes) {
        const emptySnapshot = PortfolioSnapshot();
        final emptySummary = _valuationService.computeSummary(emptySnapshot);
        emit(
          state.copyWith(
            status: PortfolioLoadStatus.ready,
            snapshot: emptySnapshot,
            summary: emptySummary,
            clearUndo: true,
            lastResetBackupJson: resetRes.backupJson,
            feedbackMessage:
                'Carteira zerada com sucesso. Backup JSON pronto para download.',
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: PortfolioLoadStatus.ready,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  Future<void> _onReconcileRequested(
    PortfolioReconcileRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(
      state.copyWith(
        status: PortfolioLoadStatus.refreshing,
        clearError: true,
        clearFeedback: true,
      ),
    );

    final result = await _portfolioRepository.reconcilePortfolio(
      ownerId: state.ownerId,
      isAuthenticated: state.isAuthenticated,
    );

    result.fold(
      onSuccess: (rawSnapshot) {
        final enriched = _applyQuotesToSnapshot(rawSnapshot, state.liveQuotes);
        final summary = _valuationService.computeSummary(enriched);
        emit(
          state.copyWith(
            status: PortfolioLoadStatus.ready,
            snapshot: enriched,
            summary: summary,
            feedbackMessage:
                'Consolidação recalculada com curvas de Renda Fixa, Tesouro e histórico completo.',
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: PortfolioLoadStatus.ready,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  Future<void> _onAssetValuationUpdated(
    PortfolioAssetValuationUpdated event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(
      state.copyWith(
        status: PortfolioLoadStatus.refreshing,
        clearError: true,
        clearFeedback: true,
      ),
    );

    final result = await _portfolioRepository.updateAssetValuation(
      ownerId: state.ownerId,
      isAuthenticated: state.isAuthenticated,
      ticker: event.ticker,
      manualBalanceBrl: event.manualBalanceBrl,
      yieldCurve: event.yieldCurve,
      name: event.name,
      clearManualBalance: event.clearManualBalance,
    );

    result.fold(
      onSuccess: (rawSnapshot) {
        final enriched = _applyQuotesToSnapshot(rawSnapshot, state.liveQuotes);
        final summary = _valuationService.computeSummary(enriched);
        emit(
          state.copyWith(
            status: PortfolioLoadStatus.ready,
            snapshot: enriched,
            summary: summary,
            feedbackMessage: 'Saldo/curva de ${event.ticker.toUpperCase()} atualizado.',
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: PortfolioLoadStatus.ready,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  void _onFeedbackCleared(
    PortfolioFeedbackCleared event,
    Emitter<PortfolioState> emit,
  ) {
    emit(
      state.copyWith(
        clearFeedback: true,
        clearError: true,
        clearResetBackup: true,
      ),
    );
  }

  PortfolioSnapshot _applyQuotesToSnapshot(
    PortfolioSnapshot rawSnapshot,
    Map<String, LiveQuoteEntity> quotes,
  ) {
    if (quotes.isEmpty) {
      return rawSnapshot.copyWith(
        assets: _valuationService.recalculateWeights(rawSnapshot.assets),
      );
    }

    final quoteInputs = <String, QuoteUpdateInput>{
      for (final entry in quotes.entries)
        entry.key.toUpperCase(): QuoteUpdateInput(
          price: entry.value.price,
          changePct: entry.value.changePct,
          currency: entry.value.currency,
          label: 'Ao vivo (${entry.value.source})',
        ),
    };

    final usdRate = quotes['USDBRL=X']?.price;
    final updatedAssets = _valuationService.applyLiveQuotes(
      assets: rawSnapshot.assets,
      quotes: quoteInputs,
      usdBrlRate: usdRate,
    );

    return rawSnapshot.copyWith(assets: updatedAssets);
  }
}
