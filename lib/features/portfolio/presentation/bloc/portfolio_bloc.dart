import 'dart:convert';

import 'package:comprei_no_topo_app/core/error/failure.dart';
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
import 'package:crypto/crypto.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:injectable/injectable.dart';

String portfolioDayInBrasilia(DateTime instant) => instant
    .toUtc()
    .subtract(const Duration(hours: 3))
    .toIso8601String()
    .substring(0, 10);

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
    on<PortfolioTransactionRecorded>(_onTransactionRecorded);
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
    on<PortfolioResetRequested>(_onResetRequested, transformer: droppable());
    on<PortfolioDailyRefreshRequested>(_onDailyRefresh);
    on<PortfolioReconcileRequested>(
      _onReconcileRequested,
      transformer: droppable(),
    );
    on<PortfolioListedAssetsHydrationRequested>(
      _onListedAssetsHydrationRequested,
      transformer: sequential(),
    );
    on<PortfolioAssetValuationUpdated>(
      _onAssetValuationUpdated,
      transformer: droppable(),
    );
    on<PortfolioFeedbackCleared>(_onFeedbackCleared);
  }

  static const List<String> _benchmarkTickers = [
    '^BVSP',
    'USDBRL=X',
    '^GSPC',
    'IFIX.SA',
  ];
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

  int _sessionEpoch = 0;
  int _confirmedWriteRevision = 0;
  int _attemptSequence = 0;
  final _activeOwners = <String>{};
  final _unresolvedOwners = <String>{};
  final _attemptIds = <String, Set<String>>{};
  final _drafts = <String, PortfolioTransactionRecorded>{};

  String newAttemptId() =>
      'attempt_${DateTime.now().microsecondsSinceEpoch}_${++_attemptSequence}';
  PortfolioTransactionRecorded? get recoverableDraft => _drafts[state.ownerId];
  void discardDraft(String ownerId) => _drafts.remove(ownerId);

  String _lastAutoQuotesKey = '';
  bool _hydrationPrimed = false;
  final Set<String> _knownListedTickers = <String>{};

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
    final switched =
        state.ownerId != event.ownerId ||
        state.isAuthenticated != event.isAuthenticated ||
        event.clearOnly;
    if (switched) {
      _sessionEpoch++;
      _lastAutoQuotesKey = '';
      _hydrationPrimed = false;
      _knownListedTickers.clear();
      emit(
        PortfolioState(
          ownerId: event.ownerId,
          isAuthenticated: event.isAuthenticated,
          status: PortfolioLoadStatus.loading,
          readInProgress: !event.clearOnly,
          transactionStatus: _activeOwners.contains(event.ownerId)
              ? PortfolioTransactionStatus.pending
              : _unresolvedOwners.contains(event.ownerId)
              ? PortfolioTransactionStatus.uncertain
              : PortfolioTransactionStatus.idle,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: state.summary == null
              ? PortfolioLoadStatus.loading
              : PortfolioLoadStatus.refreshing,
          readInProgress: true,
          // A new attempt is under way: the failure notice gives way to the
          // loading state until this read answers.
          readFailed: false,
          clearError: true,
        ),
      );
    }
    if (event.clearOnly) return;
    final epoch = _sessionEpoch;
    final revision = _confirmedWriteRevision;
    var firstResponse = true;

    await emit.forEach<PortfolioSnapshot>(
      _portfolioRepository.watchPortfolio(
        ownerId: event.ownerId,
        isAuthenticated: event.isAuthenticated,
      ),
      onData: (rawSnapshot) {
        if (epoch != _sessionEpoch) return state;
        // A GET begun before a confirmed write must not replace its ledger
        // with an older snapshot. A subsequent explicit read can recover it.
        if (firstResponse && revision != _confirmedWriteRevision) {
          firstResponse = false;
          return state.copyWith(
            status: PortfolioLoadStatus.failure,
            readInProgress: false,
            readFailed: true,
          );
        }
        if (firstResponse &&
            event.isAuthenticated &&
            event.ownerId != 'guest' &&
            event.ownerId.trim().isNotEmpty &&
            rawSnapshot.transactions.isNotEmpty &&
            !isClosed) {
          add(PortfolioDailyRefreshRequested(epoch));
        }
        firstResponse = false;
        final resolved =
            !_activeOwners.contains(event.ownerId) &&
            _unresolvedOwners.remove(event.ownerId);
        final recovery = rawSnapshot.recoveredOperation;
        final recovered = recovery == 'add' || recovery == 'delete';
        if (recovered || recovery == 'superseded') {
          _drafts.remove(event.ownerId);
        }
        final enriched = _applyQuotesToSnapshot(rawSnapshot, state.liveQuotes);
        final summary = _valuationService.computeSummary(enriched);

        final listedTickers =
            rawSnapshot.assets
                .where(
                  (a) =>
                      !a.isCustomCurveAsset &&
                      _isListedQuoteAsset(a.assetClass, a.ticker),
                )
                .map((a) => a.ticker.trim().toUpperCase())
                .toSet()
                .toList()
              ..sort();
        final autoKey = '${event.ownerId}|${listedTickers.join(',')}';
        if (listedTickers.isNotEmpty && autoKey != _lastAutoQuotesKey) {
          _lastAutoQuotesKey = autoKey;
          add(const PortfolioLiveQuotesRequested());
        }

        final listedSet = listedTickers.toSet();
        var hydrating = state.hydratingTickers;
        if (!_hydrationPrimed) {
          _hydrationPrimed = true;
          _knownListedTickers
            ..clear()
            ..addAll(listedSet);
        } else {
          final fresh = listedSet.difference(_knownListedTickers).toList();
          _knownListedTickers.addAll(listedSet);
          if (fresh.isNotEmpty) {
            hydrating = {...hydrating, ...fresh};
            add(PortfolioListedAssetsHydrationRequested(fresh));
          }
        }

        return state.copyWith(
          status: PortfolioLoadStatus.ready,
          snapshot: enriched,
          summary: summary,
          hydratingTickers: hydrating,
          readFailed: false,
          readInProgress: false,
          transactionStatus: recovered
              ? PortfolioTransactionStatus.confirmed
              : resolved || recovery != null
              ? PortfolioTransactionStatus.rejected
              : null,
          clearTransactionError: recovered,
          transactionError: !recovered && (resolved || recovery != null)
              ? 'Extrato atualizado. Confira os lançamentos antes de uma nova tentativa.'
              : null,
          clearError: true,
        );
      },
      onError: (_, _) => state.copyWith(
        status: PortfolioLoadStatus.failure,
        readFailed: true,
        readInProgress: false,
        errorMessage: 'Não foi possível carregar os dados da carteira.',
      ),
    );
  }

  Future<void> _onLiveQuotesRequested(
    PortfolioLiveQuotesRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    if (state.summary == null ||
        state.readFailed ||
        state.readInProgress ||
        state.status == PortfolioLoadStatus.refreshing) {
      return;
    }
    final epoch = _sessionEpoch;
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

    // A full pulse replaces the previous batch, including omitted symbols.
    final mergedQuotes = <String, LiveQuoteEntity>{};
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
          totalLiveCount += batch.quotes.values
              .where((q) => q.clock['operational'] == true)
              .length;
          latestFetchedAt = batch.fetchedAt;
        },
        onFailure: (_) {},
      );
    }

    if (epoch != _sessionEpoch ||
        emit.isDone ||
        state.readFailed ||
        state.readInProgress ||
        state.status != PortfolioLoadStatus.refreshing) {
      return;
    }
    final enriched = _applyQuotesToSnapshot(state.snapshot, mergedQuotes);
    emit(
      state.copyWith(
        status: PortfolioLoadStatus.ready,
        snapshot: enriched,
        summary: _valuationService.computeSummary(enriched),
        liveQuotes: mergedQuotes,
        isLiveMarketConnected: totalLiveCount > 0,
        lastQuotesUpdatedAt: latestFetchedAt,
        quotesSettled: true,
        clearError: anySuccess,
      ),
    );
  }

  Future<void> _onTransactionRecorded(
    PortfolioTransactionRecorded event,
    Emitter<PortfolioState> emit,
  ) async {
    final owner = state.ownerId;
    final authenticated = state.isAuthenticated;
    final epoch = _sessionEpoch;
    if ((event.originOwnerId != null && event.originOwnerId != owner) ||
        (event.originAuthenticated != null &&
            event.originAuthenticated != authenticated)) {
      return;
    }
    final attempt = event.attemptId ?? newAttemptId();
    final seen = _attemptIds.putIfAbsent(owner, () => <String>{});
    if (_activeOwners.contains(owner) || seen.contains(attempt)) return;
    if (_unresolvedOwners.contains(owner) ||
        state.readFailed ||
        state.summary == null) {
      _unresolvedOwners.add(owner);
      _drafts[owner] = event;
      emit(
        state.copyWith(
          transactionAttemptId: attempt,
          transactionStatus: PortfolioTransactionStatus.uncertain,
          transactionError: 'Atualize e confira o extrato antes de registrar.',
        ),
      );
      return;
    }
    _activeOwners.add(owner);
    seen.add(attempt);
    _drafts[owner] = event;
    final previousSnapshot = state.snapshot;
    emit(
      state.copyWith(
        transactionAttemptId: attempt,
        transactionStatus: PortfolioTransactionStatus.pending,
        clearTransactionError: true,
        clearUndo: true,
        clearFeedback: true,
      ),
    );
    bool sameContext() => epoch == _sessionEpoch && !emit.isDone;
    try {
      final product = event.newCustomProduct;
      if (product != null) {
        final saved = await _portfolioRepository.upsertCustomProduct(
          ownerId: owner,
          isAuthenticated: authenticated,
          product: product,
        );
        if (saved.isErr || !sameContext()) {
          if (sameContext()) {
            emit(
              state.copyWith(
                transactionStatus: PortfolioTransactionStatus.rejected,
                transactionError: 'Não foi possível confirmar o produto. Revise e tente novamente.',
              ),
            );
          }
          return;
        }
      }
      final result = await _recordTransactionUseCase(
        RecordTransactionParams(
          ownerId: owner,
          isAuthenticated: authenticated,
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
          _drafts.remove(owner);
          if (!sameContext()) {
            _unresolvedOwners.add(owner);
            return;
          }
          _confirmedWriteRevision++;
          final enriched = _applyQuotesToSnapshot(
            outcome.snapshot,
            state.liveQuotes,
          );
          final ticker = event.ticker.trim().toUpperCase();
          final shouldHydrate =
              !outcome.refreshRequired &&
              !previousSnapshot.assets.any(
                (asset) => asset.ticker.toUpperCase() == ticker,
              ) &&
              enriched.assets.any(
                (asset) => asset.ticker.toUpperCase() == ticker,
              ) &&
              _isListedQuoteAsset(event.assetClass, ticker) &&
              (event.type == TransactionType.compra ||
                  event.type == TransactionType.aporte);
          if (shouldHydrate) {
            _knownListedTickers.add(ticker);
            add(PortfolioListedAssetsHydrationRequested([ticker]));
          }
          emit(
            state.copyWith(
              hydratingTickers: shouldHydrate
                  ? {...state.hydratingTickers, ticker}
                  : state.hydratingTickers,
              status: outcome.refreshRequired
                  ? PortfolioLoadStatus.failure
                  : PortfolioLoadStatus.ready,
              readFailed: outcome.refreshRequired,
              snapshot: enriched,
              summary: _valuationService.computeSummary(enriched),
              undoSnapshot: previousSnapshot,
              undoTransactionId: outcome.recordedTransaction.id,
              transactionStatus: PortfolioTransactionStatus.confirmed,
              clearTransactionError: true,
              clearError: true,
            ),
          );
        },
        onFailure: (failure) {
          final rejected =
              failure is ValidationFailure ||
              (failure is ServerFailure &&
                  [400, 401, 403, 409, 422].contains(failure.statusCode)) ||
              (failure is FirestoreFailure &&
                  failure.code == 'permission-denied');
          if (!rejected) _unresolvedOwners.add(owner);
          if (!sameContext()) return;
          emit(
            state.copyWith(
              transactionStatus: rejected
                  ? PortfolioTransactionStatus.rejected
                  : PortfolioTransactionStatus.uncertain,
              transactionError: failure.message,
            ),
          );
        },
      );
    } catch (_) {
      _unresolvedOwners.add(owner);
      if (sameContext()) {
        emit(
          state.copyWith(
            transactionStatus: PortfolioTransactionStatus.uncertain,
            transactionError: 'Resultado inconclusivo. Confira o extrato antes de registrar novamente.',
          ),
        );
      }
    } finally {
      _activeOwners.remove(owner);
      if (!sameContext() &&
          state.ownerId == owner &&
          state.isAuthenticated == authenticated &&
          !emit.isDone) {
        emit(
          state.copyWith(
            transactionStatus: PortfolioTransactionStatus.uncertain,
            transactionError:
                'Atualize e confira o extrato antes de registrar novamente.',
          ),
        );
      }
    }
  }

  Future<void> _onUndoLastTransaction(
    PortfolioUndoLastTransactionRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    final prev = state.undoSnapshot;
    final txId = state.undoTransactionId;
    if (prev == null ||
        txId == null ||
        (event.transactionId != null && event.transactionId != txId) ||
        state.transactionStatus == PortfolioTransactionStatus.pending) {
      return;
    }
    final epoch = _sessionEpoch;
    final owner = state.ownerId;
    final authenticated = state.isAuthenticated;
    _activeOwners.add(owner);
    emit(
      state.copyWith(
        clearUndo: true,
        transactionStatus: PortfolioTransactionStatus.pending,
      ),
    );

    final result = await _portfolioRepository.restoreSnapshot(
      ownerId: owner,
      isAuthenticated: authenticated,
      previousSnapshot: prev,
      transactionIdToRemove: txId,
    );
    _activeOwners.remove(owner);
    if (epoch != _sessionEpoch || emit.isDone) {
      _unresolvedOwners.add(owner);
      if (state.ownerId == owner && !emit.isDone) {
        emit(
          state.copyWith(
            transactionStatus: PortfolioTransactionStatus.uncertain,
          ),
        );
      }
      return;
    }

    result.fold(
      onSuccess: (restored) {
        _confirmedWriteRevision++;
        final summary = _valuationService.computeSummary(restored);
        emit(
          state.copyWith(
            status: PortfolioLoadStatus.ready,
            readFailed: false,
            snapshot: restored,
            summary: summary,
            clearUndo: true,
            transactionStatus: PortfolioTransactionStatus.idle,
            feedbackMessage: 'Lançamento desfeito com sucesso.',
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        _unresolvedOwners.add(owner);
        emit(
          state.copyWith(
            transactionStatus: PortfolioTransactionStatus.uncertain,
            errorMessage: failure.message,
            readFailed: true,
            status: PortfolioLoadStatus.failure,
          ),
        );
      },
    );
  }

  Future<void> _onClassTargetsSaved(
    PortfolioClassTargetsSaved event,
    Emitter<PortfolioState> emit,
  ) async {
    if (state.savingTargets) return;
    final version = state.snapshot.targetRevision;
    final epoch = _sessionEpoch;
    emit(
      state.copyWith(
        savingTargets: true,
        clearError: true,
        clearFeedback: true,
      ),
    );
    final result = await _saveClassTargetsUseCase(
      ownerId: state.ownerId,
      isAuthenticated: state.isAuthenticated,
      targets: event.targets,
      targetRevision: version,
    );

    if (epoch != _sessionEpoch || emit.isDone) return;
    result.fold(
      onSuccess: (savedTargets) {
        _confirmedWriteRevision++;
        final updatedSnapshot = state.snapshot.copyWith(
          classTargets: savedTargets,
          targetRevision: state.isAuthenticated ? version + 1 : version,
        );
        final summary = _valuationService.computeSummary(updatedSnapshot);
        emit(
          state.copyWith(
            snapshot: updatedSnapshot,
            summary: summary,
            savingTargets: false,
            feedbackMessage: 'Metas de alocação salvas.',
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            savingTargets: false,
            targetsError: failure.message,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  Future<void> _onCustomProductSaved(
    PortfolioCustomProductSaved event,
    Emitter<PortfolioState> emit,
  ) async {
    final epoch = _sessionEpoch;
    final result = await _portfolioRepository.upsertCustomProduct(
      ownerId: state.ownerId,
      isAuthenticated: state.isAuthenticated,
      product: event.product,
    );

    if (epoch != _sessionEpoch || emit.isDone) return;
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
    final epoch = _sessionEpoch;
    final restore = state.snapshot.restoreId != null;
    final preview = state.snapshot.restoreId ?? state.snapshot.resetPreview;
    final revision = state.snapshot.revision;
    if (preview == null ||
        preview != event.preview ||
        revision == null ||
        !state.isAuthenticated ||
        state.readFailed ||
        state.readInProgress ||
        state.transactionStatus == PortfolioTransactionStatus.pending ||
        state.transactionStatus == PortfolioTransactionStatus.uncertain ||
        event.confirmPhrase != (restore ? 'RESTAURAR' : 'ZERAR')) {
      return;
    }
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
      preview: preview,
      revision: revision,
    );

    if (epoch != _sessionEpoch || emit.isDone) return;
    result.fold(
      onSuccess: (resetRes) {
        _confirmedWriteRevision++;
        emit(
          state.copyWith(
            status: PortfolioLoadStatus.refreshing,
            clearUndo: true,
            lastResetBackupJson: resetRes.backupJson,
            feedbackMessage: restore
                ? 'Carteira restaurada.'
                : 'Carteira zerada. Cópia privada confirmada.',
            clearError: true,
          ),
        );
        add(
          PortfolioSubscriptionRequested(
            ownerId: state.ownerId,
            isAuthenticated: true,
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

  Future<void> _onListedAssetsHydrationRequested(
    PortfolioListedAssetsHydrationRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    final epoch = _sessionEpoch;
    final tickers = event.tickers
        .map((t) => t.trim().toUpperCase())
        .where((t) => t.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (tickers.isEmpty) return;

    emit(
      state.copyWith(hydratingTickers: {...state.hydratingTickers, ...tickers}),
    );

    final quotesResult = await _marketQuotesRepository.fetchQuotes(tickers);
    if (epoch != _sessionEpoch || emit.isDone) return;
    quotesResult.fold(
      onSuccess: (batch) {
        final merged = <String, LiveQuoteEntity>{
          ...state.liveQuotes,
          ...batch.quotes,
        };
        final enriched = _applyQuotesToSnapshot(state.snapshot, merged);
        emit(
          state.copyWith(
            snapshot: enriched,
            summary: _valuationService.computeSummary(enriched),
            liveQuotes: merged,
            lastQuotesUpdatedAt: batch.fetchedAt,
          ),
        );
      },
      onFailure: (_) {},
    );

    for (final ticker in tickers) {
      final profileResult = await _marketQuotesRepository.fetchAssetProfile(
        ticker,
      );
      if (epoch != _sessionEpoch || emit.isDone) return;
      profileResult.fold(
        onSuccess: (profile) {
          final assets = [
            for (final asset in state.snapshot.assets)
              if (asset.ticker.trim().toUpperCase() == ticker)
                asset.copyWith(
                  name: asset.name.trim().isEmpty ? profile.name : asset.name,
                  sector:
                      asset.sector.trim().isEmpty || asset.sector == 'Importado'
                      ? profile.sector
                      : asset.sector,
                  dy12m: asset.dy12m ?? profile.dy12m,
                  currentPrice:
                      asset.pricing != null ||
                          !asset.effectiveDisplayProfile.hasUnitPrice ||
                          asset.currentPrice > 0 ||
                          !profile.priceAvailable
                      ? asset.currentPrice
                      : profile.price,
                )
              else
                asset,
          ];
          final snapshot = state.snapshot.copyWith(assets: assets);
          emit(
            state.copyWith(
              snapshot: snapshot,
              summary: _valuationService.computeSummary(snapshot),
            ),
          );
        },
        onFailure: (_) {},
      );
    }
    await _marketQuotesRepository.fetchCorporateEvents(tickers);

    if (epoch != _sessionEpoch || emit.isDone) return;
    // The attempt is over either way: a ticker whose quote and profile both
    // failed must not stay "syncing" forever. The reconcile below retries.
    final remaining = {...state.hydratingTickers}..removeAll(tickers);
    emit(state.copyWith(hydratingTickers: remaining));
    add(const PortfolioReconcileRequested(silent: true));
  }

  final _dailyAttempts = <String, String>{};

  bool _needsDailyRefresh(String today) {
    final report = state.snapshot.managementReturns.daily;
    // A report calculated today may still have missed yesterday's close.
    var previous = DateTime.parse('${today}T00:00:00Z')
        .subtract(const Duration(days: 1));
    while (previous.weekday > DateTime.friday) {
      previous = previous.subtract(const Duration(days: 1));
    }
    final last = report?.lastQuoteDate;
    final stale =
        last != null &&
        last.compareTo(previous.toIso8601String().substring(0, 10)) < 0 &&
        report?.months.lastOrNull?.estimates.containsKey('carried_price') ==
            true;
    return report == null ||
        stale ||
        report.through.compareTo(today) < 0 ||
        report.months.lastOrNull?.available != true;
  }

  Future<void> _onDailyRefresh(
    PortfolioDailyRefreshRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    final owner = state.ownerId;
    final revision = _confirmedWriteRevision;
    final today = portfolioDayInBrasilia(DateTime.now());
    final original = state.snapshot;
    bool current() =>
        !emit.isDone &&
        !isClosed &&
        event.epoch == _sessionEpoch &&
        state.ownerId == owner &&
        state.isAuthenticated &&
        owner != 'guest' &&
        owner.trim().isNotEmpty &&
        revision == _confirmedWriteRevision &&
        state.status == PortfolioLoadStatus.ready &&
        !state.readFailed &&
        !state.readInProgress &&
        !_activeOwners.contains(owner) &&
        !_unresolvedOwners.contains(owner) &&
        state.transactionStatus != PortfolioTransactionStatus.pending &&
        state.transactionStatus != PortfolioTransactionStatus.uncertain &&
        state.snapshot.revision == original.revision &&
        state.snapshot.importEpoch == original.importEpoch &&
        state.snapshot.restoreId == original.restoreId &&
        state.snapshot.targetRevision == original.targetRevision &&
        _needsDailyRefresh(today);

    if (!current() ||
        original.transactions.isEmpty ||
        original.transactions.any((t) => t.ownerId != owner) ||
        _dailyAttempts[owner] == today) {
      return;
    }
    // Reserve before the first await, including failed attempts. Never store
    // account identifiers or portfolio data in the device preferences.
    _dailyAttempts[owner] = today;
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'portfolio.dailyTwr.${sha256.convert(utf8.encode(owner))}';
      if (prefs.getString(key) == today) return;
      if (!current()) {
        _dailyAttempts.remove(owner);
        return;
      }
      if (!await prefs.setString(key, today) || !current()) return;
      final result = await _portfolioRepository.reconcilePortfolio(
        ownerId: owner,
        isAuthenticated: true,
      );
      if (!current()) return;
      final next = result.dataOrNull;
      if (next == null ||
          next.importEpoch != original.importEpoch ||
          next.restoreId != original.restoreId ||
          next.targetRevision < original.targetRevision ||
          (next.revision ?? -1) < (original.revision ?? -1) ||
          next.assets.any((a) => a.ownerId != owner) ||
          next.customProducts.any((p) => p.ownerId != owner) ||
          next.transactions.length != original.transactions.length ||
          next.transactions.any((t) => t.ownerId != owner)) {
        return;
      }
      final ids = original.transactions.map((t) => t.id).toSet();
      if (next.transactions.any((t) => !ids.remove(t.id)) || ids.isNotEmpty) {
        return;
      }
      final incoming = next.managementReturns.daily;
      final previous = original.managementReturns.daily;
      if (incoming == null ||
          incoming.months.isEmpty ||
          (previous != null &&
              incoming.through.compareTo(previous.through) < 0)) {
        return;
      }
      if (previous != null) {
        final available = incoming.months
            .where((m) => m.available)
            .map((m) => m.month)
            .toSet();
        if (previous.months.any(
          (m) => m.available && !available.contains(m.month),
        )) {
          return;
        }
      }
      final enriched = _applyQuotesToSnapshot(next, state.liveQuotes);
      emit(
        state.copyWith(
          snapshot: enriched,
          summary: _valuationService.computeSummary(enriched),
        ),
      );
    } on Exception {
      // Background refresh is optional. Keep the successful read intact.
    }
  }

  Future<void> _onReconcileRequested(
    PortfolioReconcileRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    final epoch = _sessionEpoch;
    final revision = _confirmedWriteRevision;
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

    if (epoch != _sessionEpoch || emit.isDone) return;
    if (revision != _confirmedWriteRevision) {
      // A write landed meanwhile and this result is stale. Still release the
      // refresh, or the rail stays lit and live quotes stop being requested.
      if (state.status == PortfolioLoadStatus.refreshing) {
        emit(state.copyWith(status: PortfolioLoadStatus.ready));
      }
      return;
    }
    result.fold(
      onSuccess: (rawSnapshot) {
        final enriched = _applyQuotesToSnapshot(rawSnapshot, state.liveQuotes);
        final summary = _valuationService.computeSummary(enriched);
        emit(
          state.copyWith(
            status: PortfolioLoadStatus.ready,
            snapshot: enriched,
            readFailed: false,
            summary: summary,
            feedbackMessage: event.silent ? null : 'Consolidação recalculada com curvas de Renda Fixa, Tesouro e histórico completo.',
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          state.copyWith(
            status: PortfolioLoadStatus.failure,
            readFailed: true,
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
    final epoch = _sessionEpoch;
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

    if (epoch != _sessionEpoch || emit.isDone) return;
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
                'Saldo/curva de ${event.ticker.toUpperCase()} atualizado.',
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
    final quoteInputs = <String, QuoteUpdateInput>{
      for (final entry in quotes.entries)
        if (entry.value.clock['operational'] == true ||
            entry.value.source == 'brapi' ||
            entry.value.source == 'yahoo')
          entry.key.toUpperCase(): QuoteUpdateInput(
            price: entry.value.price,
            operational: entry.value.clock['operational'] == true,
            changePct: switch (entry.value.clock['previousClose']) {
              num previous when previous.isFinite && previous > 0 =>
                entry.value.changePct,
              _ => null,
            },
            currency: entry.value.currency,
            label: 'Ao vivo (${entry.value.source})',
          ),
    };

    final fx = quoteInputs['USDBRL=X'];
    final usdRate = fx != null && fx.operational ? fx.price : null;
    final updatedAssets = _valuationService.applyLiveQuotes(
      // Never carry an old daily move from a stored position into a new pulse.
      assets: [
        for (final asset in rawSnapshot.assets)
          if (asset.dailyChangePct != null || asset.priceChangePct != 0)
            asset.copyWith(clearDailyChange: true, priceChangePct: 0)
          else
            asset,
      ],
      quotes: quoteInputs,
      usdBrlRate: usdRate,
    );

    return rawSnapshot.copyWith(assets: updatedAssets);
  }
}
