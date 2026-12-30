import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'portfolio_quotes.dart';
import 'portfolio_session.dart';

/// What the app says once a correction or a removal is confirmed.
String? amendedMessage(String? action) => switch (action) {
  'edit' => 'Movimentação corrigida.',
  'delete' => 'Movimentação excluída.',
  _ => null,
};

/// O extrato da previdência confirmado por uma leitura, inclusive quando a
/// resposta se perdeu e a tela já fechou.
String? planMessage(String? action) => switch (action) {
  'plan_statement' => 'Extrato da previdência gravado.',
  'plan_revert' => 'Migração da previdência desfeita.',
  _ => null,
};

final class PortfolioReader {
  PortfolioReader(
    this.session,
    this.quotes,
    this._portfolioRepository,
    this._valuationService,
    this._commands,
  );
  final PortfolioSession session;
  final PortfolioQuotes quotes;
  final PortfolioRepository _portfolioRepository;
  final PortfolioValuationService _valuationService;
  final PortfolioCommandCoordinator _commands;
  Future<void> subscribe(
    PortfolioSubscriptionRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    final switched =
        session.state.ownerId != event.ownerId ||
        session.state.isAuthenticated != event.isAuthenticated ||
        event.clearOnly;
    if (switched) {
      session.epoch++;
      quotes.reset();
      emit(
        PortfolioState(
          ownerId: event.ownerId,
          isAuthenticated: event.isAuthenticated,
          status: PortfolioLoadStatus.loading,
          readInProgress: !event.clearOnly,
          transactionStatus: session.activeOwners.contains(event.ownerId)
              ? PortfolioTransactionStatus.pending
              : session.unresolvedOwners.contains(event.ownerId)
              ? PortfolioTransactionStatus.uncertain
              : PortfolioTransactionStatus.idle,
        ),
      );
    } else {
      emit(
        session.state.copyWith(
          status: session.state.summary == null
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
    final epoch = session.epoch;
    final pending = _commands.pending(event.ownerId);
    if (pending != null) await pending;
    if (emit.isDone || epoch != session.epoch) return;
    final revision = session.writeVersion;
    var firstResponse = true;

    await emit.forEach<PortfolioSnapshot>(
      _portfolioRepository.watchPortfolio(
        ownerId: event.ownerId,
        isAuthenticated: event.isAuthenticated,
      ),
      onData: (rawSnapshot) {
        if (epoch != session.epoch) return session.state;
        // A GET begun before a confirmed write must not replace its ledger
        // with an older snapshot. A subsequent explicit read can recover it.
        if (firstResponse && revision != session.writeVersion) {
          firstResponse = false;
          return session.state.copyWith(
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
            !session.isClosed()) {
          session.add(PortfolioDailyRefreshRequested(epoch));
        }
        firstResponse = false;
        final resolved =
            !session.activeOwners.contains(event.ownerId) &&
            session.unresolvedOwners.remove(event.ownerId);
        final recovery = rawSnapshot.recoveredOperation;
        final amended = amendedMessage(recovery);
        final recovered = amended != null || recovery == 'add';
        final rejected =
            resolved ||
            const ['expired', 'cancelled', 'superseded'].contains(recovery);
        if (recovery != 'edit' && recovered || recovery == 'superseded') {
          session.drafts.remove(event.ownerId);
        }
        final enriched = quotes.apply(rawSnapshot, session.state.liveQuotes);
        final summary = _valuationService.computeSummary(enriched);

        final hydrating = quotes.observe(rawSnapshot);

        return session.state.copyWith(
          status: PortfolioLoadStatus.ready,
          snapshot: enriched,
          summary: summary,
          lastReadAt: DateTime.now(),
          hydratingTickers: hydrating,
          readFailed: false,
          readInProgress: false,
          transactionStatus: recovered
              ? PortfolioTransactionStatus.confirmed
              : rejected
              ? PortfolioTransactionStatus.rejected
              : null,
          clearTransactionError: recovered,
          feedbackMessage: amended ?? planMessage(recovery),
          transactionError: !recovered && rejected
              ? 'Extrato atualizado. Confira as movimentações antes de uma nova tentativa.'
              : null,
          clearError: true,
        );
      },
      onError: (_, _) => session.state.copyWith(
        status: PortfolioLoadStatus.failure,
        readFailed: true,
        readInProgress: false,
        // Each surface shows its own failure and retry. A message here would
        // also open a snack bar over the same screen.
      ),
    );
  }
}
