import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:equatable/equatable.dart';

export 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart'
    show PortfolioLoadStatus, PortfolioTransactionStatus;

final class PortfolioState extends Equatable implements PortfolioView {
  const PortfolioState({
    this.status = PortfolioLoadStatus.initial,
    this.ownerId = 'guest',
    this.isAuthenticated = false,
    this.snapshot = const PortfolioSnapshot(),
    this.summary,
    this.liveQuotes = const {},
    this.isLiveMarketConnected = false,
    this.lastQuotesUpdatedAt,
    this.lastReadAt,
    this.undoSnapshot,
    this.undoTransactionId,
    this.feedbackMessage,
    this.errorMessage,
    this.lastResetBackupJson,
    this.hydratingTickers = const {},
    this.transactionStatus = PortfolioTransactionStatus.idle,
    this.transactionAttemptId,
    this.transactionError,
    this.savingTargets = false,
    this.targetsError,
    this.readFailed = false,
    this.readInProgress = false,
    this.quotesSettled = false,
  });

  @override
  final PortfolioLoadStatus status;
  @override
  final String ownerId;
  @override
  final bool isAuthenticated;
  @override
  final PortfolioSnapshot snapshot;
  @override
  final PortfolioSummaryEntity? summary;
  @override
  final Map<String, LiveQuoteEntity> liveQuotes;
  final bool isLiveMarketConnected;
  @override
  final DateTime? lastQuotesUpdatedAt;
  @override
  final DateTime? lastReadAt;
  final PortfolioSnapshot? undoSnapshot;
  final String? undoTransactionId;
  final String? feedbackMessage;
  @override
  final String? errorMessage;
  final String? lastResetBackupJson;
  @override
  final Set<String> hydratingTickers;
  @override
  final PortfolioTransactionStatus transactionStatus;
  @override
  final String? transactionAttemptId;
  @override
  final String? transactionError;
  @override
  final bool savingTargets;
  @override
  final String? targetsError;
  @override
  final bool readFailed;
  @override
  final bool readInProgress;

  /// The first round of quotes for this owner has answered, well or not.
  /// Until then, a missing daily change means "not known yet", not "none".
  final bool quotesSettled;

  bool get canUndo => undoSnapshot != null && undoTransactionId != null;

  PortfolioState copyWith({
    PortfolioLoadStatus? status,
    String? ownerId,
    bool? isAuthenticated,
    PortfolioSnapshot? snapshot,
    PortfolioSummaryEntity? summary,
    Map<String, LiveQuoteEntity>? liveQuotes,
    bool? isLiveMarketConnected,
    DateTime? lastQuotesUpdatedAt,
    DateTime? lastReadAt,
    PortfolioSnapshot? undoSnapshot,
    String? undoTransactionId,
    bool clearUndo = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    String? errorMessage,
    bool clearError = false,
    String? lastResetBackupJson,
    bool clearResetBackup = false,
    Set<String>? hydratingTickers,
    PortfolioTransactionStatus? transactionStatus,
    String? transactionAttemptId,
    String? transactionError,
    bool clearTransactionError = false,
    bool? savingTargets,
    String? targetsError,
    bool? readFailed,
    bool? readInProgress,
    bool? quotesSettled,
  }) {
    return PortfolioState(
      status: status ?? this.status,
      ownerId: ownerId ?? this.ownerId,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      snapshot: snapshot ?? this.snapshot,
      summary: summary ?? this.summary,
      liveQuotes: liveQuotes ?? this.liveQuotes,
      isLiveMarketConnected:
          isLiveMarketConnected ?? this.isLiveMarketConnected,
      lastQuotesUpdatedAt: lastQuotesUpdatedAt ?? this.lastQuotesUpdatedAt,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      undoSnapshot: clearUndo ? null : (undoSnapshot ?? this.undoSnapshot),
      undoTransactionId: clearUndo
          ? null
          : (undoTransactionId ?? this.undoTransactionId),
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastResetBackupJson: clearResetBackup
          ? null
          : (lastResetBackupJson ?? this.lastResetBackupJson),
      hydratingTickers: hydratingTickers ?? this.hydratingTickers,
      transactionStatus: transactionStatus ?? this.transactionStatus,
      transactionAttemptId: transactionAttemptId ?? this.transactionAttemptId,
      transactionError: clearTransactionError
          ? null
          : transactionError ?? this.transactionError,
      savingTargets: savingTargets ?? this.savingTargets,
      targetsError: savingTargets == null ? this.targetsError : targetsError,
      readFailed: readFailed ?? this.readFailed,
      readInProgress: readInProgress ?? this.readInProgress,
      quotesSettled: quotesSettled ?? this.quotesSettled,
    );
  }

  @override
  List<Object?> get props => [
    status,
    ownerId,
    isAuthenticated,
    snapshot,
    summary,
    liveQuotes,
    isLiveMarketConnected,
    lastQuotesUpdatedAt,
    lastReadAt,
    undoSnapshot,
    undoTransactionId,
    feedbackMessage,
    errorMessage,
    lastResetBackupJson,
    hydratingTickers,
    transactionStatus,
    transactionAttemptId,
    transactionError,
    savingTargets,
    targetsError,
    readFailed,
    readInProgress,
    quotesSettled,
  ];
}
