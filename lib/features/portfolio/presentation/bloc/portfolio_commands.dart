import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/transaction_amendment.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/transaction_draft.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'portfolio_quotes.dart';
import 'portfolio_reader.dart';
import 'portfolio_session.dart';

String portfolioDayInBrasilia(DateTime instant) => instant
    .toUtc()
    .subtract(const Duration(hours: 3))
    .toIso8601String()
    .substring(0, 10);

final class PortfolioCommands {
  PortfolioCommands(
    this.session,
    this.quotes,
    this._commands,
    this._portfolioRepository,
    this._valuationService,
    this._recordTransactionUseCase,
    this._saveClassTargetsUseCase,
  );
  final PortfolioSession session;
  final PortfolioQuotes quotes;
  final PortfolioCommandCoordinator _commands;
  final PortfolioRepository _portfolioRepository;
  final PortfolioValuationService _valuationService;
  final RecordTransactionUseCase _recordTransactionUseCase;
  final SaveClassTargetsUseCase _saveClassTargetsUseCase;
  int _attemptSequence = 0;
  final _attemptIds = <String, Set<String>>{};

  String newAttemptId() =>
      'attempt_${DateTime.now().microsecondsSinceEpoch}_${++_attemptSequence}';

  Future<void> dispatch(PortfolioCommand event, Emitter<PortfolioState> emit) {
    final owner = session.state.ownerId;
    final epoch = session.epoch;
    final targetRevision = session.state.snapshot.targetRevision;
    return _commands.run(owner, () async {
      if (emit.isDone ||
          session.isClosed() ||
          epoch != session.epoch ||
          owner != session.state.ownerId) {
        return;
      }
      if (event is PortfolioClassTargetsSaved &&
          targetRevision != session.state.snapshot.targetRevision) {
        emit(
          session.state.copyWith(
            savingTargets: false,
            targetsError: 'As metas mudaram. Confira os valores atuais.',
          ),
        );
        return;
      }
      // Sem isto, a mesma falha duas vezes seguidas não muda o estado, e quem
      // salvou não fica sabendo que a segunda tentativa terminou.
      if (event is PortfolioCustomProductSaved) {
        emit(session.state.copyWith(clearError: true));
      }
      if (session.unresolvedOwners.contains(owner) &&
          event is! PortfolioTransactionRecorded &&
          event is! PortfolioTransactionAmended &&
          event is! PortfolioClassTargetsSaved) {
        emit(
          session.state.copyWith(
            errorMessage: 'Atualize a carteira e confira a operação anterior.',
          ),
        );
        return;
      }
      await switch (event) {
        PortfolioTransactionRecorded() => _onTransactionRecorded(
          event.draft,
          emit,
        ),
        PortfolioTransactionAmended() => _onTransactionAmended(
          event.amendment,
          emit,
        ),
        PortfolioUndoLastTransactionRequested() => _onUndoLastTransaction(
          event,
          emit,
        ),
        PortfolioClassTargetsSaved() => _onClassTargetsSaved(event, emit),
        PortfolioCustomProductSaved() => _onCustomProductSaved(event, emit),
        PortfolioResetRequested() => _onResetRequested(event, emit),
        PortfolioReconcileRequested() => _onReconcileRequested(event, emit),
        PortfolioDailyRefreshRequested() => _onDailyRefresh(event, emit),
        PortfolioAssetValuationUpdated() => _onAssetValuationUpdated(
          event,
          emit,
        ),
      };
    });
  }

  Future<void> _onTransactionRecorded(
    TransactionDraft event,
    Emitter<PortfolioState> emit,
  ) async {
    final owner = session.state.ownerId;
    final authenticated = session.state.isAuthenticated;
    final epoch = session.epoch;
    if ((event.originOwnerId != null && event.originOwnerId != owner) ||
        (event.originAuthenticated != null &&
            event.originAuthenticated != authenticated)) {
      return;
    }
    final attempt = event.attemptId ?? newAttemptId();
    final seen = _attemptIds.putIfAbsent(owner, () => <String>{});
    if (session.activeOwners.contains(owner) || seen.contains(attempt)) return;
    if (event.expectedRevision != null &&
        event.expectedRevision != session.state.snapshot.revision) {
      seen.add(attempt);
      session.drafts[owner] = event;
      emit(
        session.state.copyWith(
          transactionAttemptId: attempt,
          transactionStatus: PortfolioTransactionStatus.rejected,
          transactionError:
              'A carteira mudou. Revise a movimentação novamente.',
        ),
      );
      return;
    }
    if (session.unresolvedOwners.contains(owner) ||
        session.state.readFailed ||
        session.state.summary == null) {
      session.unresolvedOwners.add(owner);
      session.drafts[owner] = event;
      emit(
        session.state.copyWith(
          transactionAttemptId: attempt,
          transactionStatus: PortfolioTransactionStatus.uncertain,
          transactionError: 'Atualize e confira o extrato antes de registrar.',
        ),
      );
      return;
    }
    session.activeOwners.add(owner);
    seen.add(attempt);
    session.drafts[owner] = event;
    var previousSnapshot = session.state.snapshot;
    emit(
      session.state.copyWith(
        transactionAttemptId: attempt,
        transactionStatus: PortfolioTransactionStatus.pending,
        clearTransactionError: true,
        clearUndo: true,
        clearFeedback: true,
      ),
    );
    bool sameContext() => epoch == session.epoch && !emit.isDone;
    try {
      final product = event.newCustomProduct;
      if (product != null &&
          !previousSnapshot.customProducts.any((p) => p.id == product.id)) {
        final saved = await _portfolioRepository.upsertCustomProduct(
          ownerId: owner,
          isAuthenticated: authenticated,
          product: product,
        );
        if (!sameContext()) return;
        final confirmed = saved.dataOrNull;
        if (confirmed == null) {
          final failure = saved.failureOrNull!;
          final uncertain = failure is NetworkFailure;
          if (uncertain) session.unresolvedOwners.add(owner);
          emit(
            session.state.copyWith(
              transactionStatus: uncertain
                  ? PortfolioTransactionStatus.uncertain
                  : PortfolioTransactionStatus.rejected,
              transactionError: failure.message,
              readFailed: uncertain,
            ),
          );
          return;
        }
        session.writeVersion++;
        previousSnapshot = quotes.apply(confirmed, session.state.liveQuotes);
        emit(
          session.state.copyWith(
            snapshot: previousSnapshot,
            summary: _valuationService.computeSummary(previousSnapshot),
            lastReadAt: DateTime.now(),
          ),
        );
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
          session.drafts.remove(owner);
          if (!sameContext()) {
            session.unresolvedOwners.add(owner);
            return;
          }
          session.writeVersion++;
          final enriched = quotes.apply(
            outcome.snapshot,
            session.state.liveQuotes,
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
              PortfolioQuotes.isListedQuoteAsset(event.assetClass, ticker) &&
              (event.type == TransactionType.compra ||
                  event.type == TransactionType.aporte);
          if (shouldHydrate) {
            quotes.knownListedTickers.add(ticker);
            session.add(
              PortfolioListedAssetsHydrationRequested([ticker], epoch: epoch),
            );
          }
          emit(
            session.state.copyWith(
              hydratingTickers: shouldHydrate
                  ? {...session.state.hydratingTickers, ticker}
                  : session.state.hydratingTickers,
              status: outcome.refreshRequired
                  ? PortfolioLoadStatus.failure
                  : PortfolioLoadStatus.ready,
              readFailed: outcome.refreshRequired,
              snapshot: enriched,
              summary: _valuationService.computeSummary(enriched),
              lastReadAt: outcome.refreshRequired ? null : DateTime.now(),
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
                  [400, 401, 403, 409, 422].contains(failure.statusCode));
          if (!rejected) session.unresolvedOwners.add(owner);
          if (!sameContext()) return;
          emit(
            session.state.copyWith(
              transactionStatus: rejected
                  ? PortfolioTransactionStatus.rejected
                  : PortfolioTransactionStatus.uncertain,
              transactionError: failure.message,
              readFailed:
                  session.state.readFailed ||
                  (failure is ServerFailure && failure.statusCode == 409),
            ),
          );
        },
      );
    } catch (_) {
      session.unresolvedOwners.add(owner);
      if (sameContext()) {
        emit(
          session.state.copyWith(
            transactionStatus: PortfolioTransactionStatus.uncertain,
            transactionError: 'Resultado inconclusivo. Confira o extrato antes de registrar novamente.',
          ),
        );
      }
    } finally {
      session.activeOwners.remove(owner);
      if (!sameContext() &&
          session.state.ownerId == owner &&
          session.state.isAuthenticated == authenticated &&
          !emit.isDone) {
        emit(
          session.state.copyWith(
            transactionStatus: PortfolioTransactionStatus.uncertain,
            transactionError:
                'Atualize e confira o extrato antes de registrar novamente.',
          ),
        );
      }
    }
  }

  Future<void> _onTransactionAmended(
    TransactionAmendment event,
    Emitter<PortfolioState> emit,
  ) async {
    final owner = session.state.ownerId;
    final epoch = session.epoch;
    final attempt = event.attemptId;
    final seen = _attemptIds.putIfAbsent(owner, () => <String>{});
    if (event.originOwnerId != owner ||
        !session.state.isAuthenticated ||
        session.activeOwners.contains(owner) ||
        !seen.add(attempt)) {
      return;
    }
    void refuse(String message, {bool uncertain = false, bool stale = false}) {
      if (uncertain) session.unresolvedOwners.add(owner);
      if (epoch != session.epoch || emit.isDone) return;
      emit(
        session.state.copyWith(
          transactionAttemptId: attempt,
          transactionStatus: uncertain
              ? PortfolioTransactionStatus.uncertain
              : PortfolioTransactionStatus.rejected,
          transactionError: message,
          readFailed: session.state.readFailed || stale,
        ),
      );
    }

    if (session.unresolvedOwners.contains(owner) ||
        session.state.readFailed ||
        session.state.summary == null) {
      return refuse(CntFailureCopy.uncertainAmendment, uncertain: true);
    }
    if (event.expectedRevision != session.state.snapshot.revision) {
      return refuse(CntFailureCopy.changed);
    }
    session.activeOwners.add(owner);
    emit(
      session.state.copyWith(
        transactionAttemptId: attempt,
        transactionStatus: PortfolioTransactionStatus.pending,
        clearTransactionError: true,
        clearUndo: true,
        clearFeedback: true,
      ),
    );
    try {
      final result = await _portfolioRepository.amendTransaction(
        ownerId: owner,
        transactionId: event.transactionId,
        correction: event.correction,
        expectedRevision: event.expectedRevision,
      );
      result.fold(
        onSuccess: (confirmed) {
          if (epoch != session.epoch || emit.isDone) {
            session.unresolvedOwners.add(owner);
            return;
          }
          session.writeVersion++;
          final book = confirmed == null
              ? null
              : quotes.apply(confirmed, session.state.liveQuotes);
          emit(
            session.state.copyWith(
              status: book == null
                  ? PortfolioLoadStatus.failure
                  : PortfolioLoadStatus.ready,
              readFailed: book == null,
              snapshot: book,
              summary: book == null
                  ? null
                  : _valuationService.computeSummary(book),
              transactionStatus: PortfolioTransactionStatus.confirmed,
              feedbackMessage: amendedMessage(
                event.correction == null ? 'delete' : 'edit',
              ),
              clearTransactionError: true,
              clearError: true,
            ),
          );
        },
        onFailure: (failure) {
          final status = failure is ServerFailure ? failure.statusCode : null;
          refuse(
            failure.message,
            uncertain: status == null,
            // The book on screen is not the one on the server.
            stale: const [404, 409, 428].contains(status),
          );
        },
      );
    } catch (_) {
      refuse(CntFailureCopy.uncertainAmendment, uncertain: true);
    } finally {
      session.activeOwners.remove(owner);
      if (epoch != session.epoch &&
          session.state.ownerId == owner &&
          !emit.isDone) {
        emit(
          session.state.copyWith(
            transactionStatus: PortfolioTransactionStatus.uncertain,
            transactionError: CntFailureCopy.uncertainAmendment,
          ),
        );
      }
    }
  }

  Future<void> _onUndoLastTransaction(
    PortfolioUndoLastTransactionRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    final prev = session.state.undoSnapshot;
    final txId = session.state.undoTransactionId;
    if (prev == null ||
        txId == null ||
        (event.transactionId != null && event.transactionId != txId) ||
        session.state.transactionStatus == PortfolioTransactionStatus.pending) {
      return;
    }
    final epoch = session.epoch;
    final owner = session.state.ownerId;
    final authenticated = session.state.isAuthenticated;
    session.activeOwners.add(owner);
    emit(
      session.state.copyWith(
        clearUndo: true,
        transactionStatus: PortfolioTransactionStatus.pending,
      ),
    );

    final result = await _portfolioRepository.restoreSnapshot(
      ownerId: owner,
      isAuthenticated: authenticated,
      previousSnapshot: prev,
      transactionIdToRemove: txId,
      expectedRevision: session.state.snapshot.revision,
    );
    session.activeOwners.remove(owner);
    if (epoch != session.epoch || emit.isDone) {
      session.unresolvedOwners.add(owner);
      if (session.state.ownerId == owner && !emit.isDone) {
        emit(
          session.state.copyWith(
            transactionStatus: PortfolioTransactionStatus.uncertain,
          ),
        );
      }
      return;
    }

    result.fold(
      onSuccess: (restored) {
        session.writeVersion++;
        final summary = _valuationService.computeSummary(restored);
        emit(
          session.state.copyWith(
            status: PortfolioLoadStatus.ready,
            readFailed: false,
            snapshot: restored,
            summary: summary,
            lastReadAt: DateTime.now(),
            clearUndo: true,
            transactionStatus: PortfolioTransactionStatus.idle,
            feedbackMessage: 'Movimentação desfeita.',
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        session.unresolvedOwners.add(owner);
        emit(
          session.state.copyWith(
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
    if (session.state.savingTargets) return;
    final version = session.state.snapshot.targetRevision;
    final epoch = session.epoch;
    emit(
      session.state.copyWith(
        savingTargets: true,
        clearError: true,
        clearFeedback: true,
      ),
    );
    final result = await _saveClassTargetsUseCase(
      ownerId: session.state.ownerId,
      isAuthenticated: session.state.isAuthenticated,
      targets: event.targets,
      targetRevision: version,
    );

    if (epoch != session.epoch || emit.isDone) return;
    result.fold(
      onSuccess: (savedTargets) {
        session.writeVersion++;
        final updatedSnapshot = session.state.snapshot.copyWith(
          classTargets: savedTargets,
          targetRevision: session.state.isAuthenticated ? version + 1 : version,
        );
        final summary = _valuationService.computeSummary(updatedSnapshot);
        emit(
          session.state.copyWith(
            snapshot: updatedSnapshot,
            summary: summary,
            savingTargets: false,
            feedbackMessage: 'Metas salvas',
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          session.state.copyWith(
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
    final epoch = session.epoch;
    final result = await _portfolioRepository.upsertCustomProduct(
      ownerId: session.state.ownerId,
      isAuthenticated: session.state.isAuthenticated,
      product: event.product,
    );

    if (epoch != session.epoch || emit.isDone) return;
    result.fold(
      onSuccess: (snapshot) {
        session.writeVersion++;
        final enriched = quotes.apply(snapshot, session.state.liveQuotes);
        final saved = snapshot.customProducts.firstWhere(
          (p) => p.id == event.product.id,
        );
        emit(
          session.state.copyWith(
            snapshot: enriched,
            summary: _valuationService.computeSummary(enriched),
            lastReadAt: DateTime.now(),
            feedbackMessage: 'Produto "${saved.name}" salvo.',
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          session.state.copyWith(
            errorMessage: failure.message,
            readFailed: failure is NetworkFailure ? true : null,
          ),
        );
      },
    );
  }

  Future<void> _onResetRequested(
    PortfolioResetRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    final epoch = session.epoch;
    final restore = session.state.snapshot.restoreId != null;
    final preview =
        session.state.snapshot.restoreId ?? session.state.snapshot.resetPreview;
    final revision = session.state.snapshot.revision;
    if (event.preview != preview) {
      emit(
        session.state.copyWith(
          errorMessage:
              'A carteira mudou. Confira a nova prévia antes de confirmar.',
        ),
      );
      return;
    }
    if (preview == null ||
        revision == null ||
        !session.state.isAuthenticated ||
        session.state.readFailed ||
        session.state.readInProgress ||
        session.state.transactionStatus == PortfolioTransactionStatus.pending ||
        session.state.transactionStatus ==
            PortfolioTransactionStatus.uncertain ||
        event.confirmPhrase != (restore ? 'RESTAURAR' : 'ZERAR')) {
      return;
    }
    emit(
      session.state.copyWith(
        status: PortfolioLoadStatus.refreshing,
        clearError: true,
        clearFeedback: true,
      ),
    );

    final result = await _portfolioRepository.resetPortfolio(
      ownerId: session.state.ownerId,
      isAuthenticated: session.state.isAuthenticated,
      confirmPhrase: event.confirmPhrase,
      preview: preview,
      revision: revision,
    );

    if (epoch != session.epoch || emit.isDone) return;
    result.fold(
      onSuccess: (resetRes) {
        session.writeVersion++;
        emit(
          session.state.copyWith(
            status: PortfolioLoadStatus.refreshing,
            readInProgress: true,
            clearUndo: true,
            lastResetBackupJson: resetRes.backupJson,
            feedbackMessage: restore
                ? 'Carteira restaurada.'
                : 'Carteira zerada. Cópia privada confirmada.',
            clearError: true,
          ),
        );
        session.add(
          PortfolioSubscriptionRequested(
            ownerId: session.state.ownerId,
            isAuthenticated: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          session.state.copyWith(
            status: PortfolioLoadStatus.ready,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }

  bool _needsDailyRefresh(String today) {
    final report = session.state.snapshot.managementReturns.daily;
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
    final owner = session.state.ownerId;
    final revision = session.writeVersion;
    final today = portfolioDayInBrasilia(DateTime.now());
    final original = session.state.snapshot;
    bool current() =>
        !emit.isDone &&
        !session.isClosed() &&
        event.epoch == session.epoch &&
        session.state.ownerId == owner &&
        session.state.isAuthenticated &&
        owner != 'guest' &&
        owner.trim().isNotEmpty &&
        revision == session.writeVersion &&
        session.state.status == PortfolioLoadStatus.ready &&
        !session.state.readFailed &&
        !session.state.readInProgress &&
        !session.activeOwners.contains(owner) &&
        !session.unresolvedOwners.contains(owner) &&
        session.state.transactionStatus != PortfolioTransactionStatus.pending &&
        session.state.transactionStatus !=
            PortfolioTransactionStatus.uncertain &&
        session.state.snapshot.revision == original.revision &&
        session.state.snapshot.importEpoch == original.importEpoch &&
        session.state.snapshot.restoreId == original.restoreId &&
        session.state.snapshot.targetRevision == original.targetRevision &&
        _needsDailyRefresh(today);

    if (!current() ||
        original.transactions.isEmpty ||
        original.transactions.any((t) => t.ownerId != owner)) {
      return;
    }
    try {
      if (!await _commands.reserveDaily(owner, today) || !current()) return;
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
      session.writeVersion++;
      final enriched = quotes.apply(next, session.state.liveQuotes);
      emit(
        session.state.copyWith(
          snapshot: enriched,
          summary: _valuationService.computeSummary(enriched),
          lastReadAt: DateTime.now(),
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
    final epoch = session.epoch;
    final revision = session.writeVersion;
    emit(
      session.state.copyWith(
        status: PortfolioLoadStatus.refreshing,
        clearError: true,
        clearFeedback: true,
      ),
    );

    final result = await _portfolioRepository.reconcilePortfolio(
      ownerId: session.state.ownerId,
      isAuthenticated: session.state.isAuthenticated,
    );

    if (epoch != session.epoch || emit.isDone) return;
    if (revision != session.writeVersion) {
      // A confirmed write landed meanwhile and owns the snapshot now. Release
      // the rail this pass lit, or it stays on and holds back live quotes.
      if (session.state.status == PortfolioLoadStatus.refreshing) {
        emit(session.state.copyWith(status: PortfolioLoadStatus.ready));
      }
      return;
    }
    result.fold(
      onSuccess: (rawSnapshot) {
        session.writeVersion++;
        final enriched = quotes.apply(rawSnapshot, session.state.liveQuotes);
        final summary = _valuationService.computeSummary(enriched);
        emit(
          session.state.copyWith(
            status: PortfolioLoadStatus.ready,
            snapshot: enriched,
            readFailed: false,
            summary: summary,
            lastReadAt: DateTime.now(),
            feedbackMessage: event.silent ? null : 'Consolidação recalculada com curvas de Renda Fixa, Tesouro e histórico completo.',
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          session.state.copyWith(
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
    final epoch = session.epoch;
    emit(
      session.state.copyWith(
        status: PortfolioLoadStatus.refreshing,
        clearError: true,
        clearFeedback: true,
      ),
    );

    final result = await _portfolioRepository.updateAssetValuation(
      ownerId: session.state.ownerId,
      isAuthenticated: session.state.isAuthenticated,
      ticker: event.ticker,
      manualBalanceBrl: event.manualBalanceBrl,
      yieldCurve: event.yieldCurve,
      name: event.name,
      clearManualBalance: event.clearManualBalance,
    );

    if (epoch != session.epoch || emit.isDone) return;
    result.fold(
      onSuccess: (rawSnapshot) {
        session.writeVersion++;
        final enriched = quotes.apply(rawSnapshot, session.state.liveQuotes);
        final summary = _valuationService.computeSummary(enriched);
        emit(
          session.state.copyWith(
            status: PortfolioLoadStatus.ready,
            snapshot: enriched,
            summary: summary,
            lastReadAt: DateTime.now(),
            feedbackMessage:
                'Saldo/curva de ${event.ticker.toUpperCase()} atualizado.',
            clearError: true,
          ),
        );
      },
      onFailure: (failure) {
        emit(
          session.state.copyWith(
            status: PortfolioLoadStatus.ready,
            errorMessage: failure.message,
          ),
        );
      },
    );
  }
}
