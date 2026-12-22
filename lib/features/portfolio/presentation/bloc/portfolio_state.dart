import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:equatable/equatable.dart';

enum PortfolioLoadStatus { initial, loading, ready, refreshing, failure }

final class PortfolioState extends Equatable {
  const PortfolioState({
    this.status = PortfolioLoadStatus.initial,
    this.ownerId = 'guest',
    this.isAuthenticated = false,
    this.snapshot = const PortfolioSnapshot(),
    this.summary,
    this.liveQuotes = const {},
    this.isLiveMarketConnected = false,
    this.lastQuotesUpdatedAt,
    this.undoSnapshot,
    this.undoTransactionId,
    this.feedbackMessage,
    this.errorMessage,
    this.lastResetBackupJson,
    this.hydratingTickers = const {},
  });

  final PortfolioLoadStatus status;
  final String ownerId;
  final bool isAuthenticated;
  final PortfolioSnapshot snapshot;
  final PortfolioSummaryEntity? summary;
  final Map<String, LiveQuoteEntity> liveQuotes;
  final bool isLiveMarketConnected;
  final DateTime? lastQuotesUpdatedAt;
  final PortfolioSnapshot? undoSnapshot;
  final String? undoTransactionId;
  final String? feedbackMessage;
  final String? errorMessage;
  final String? lastResetBackupJson;
  final Set<String> hydratingTickers;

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
      undoSnapshot: clearUndo ? null : (undoSnapshot ?? this.undoSnapshot),
      undoTransactionId:
          clearUndo ? null : (undoTransactionId ?? this.undoTransactionId),
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastResetBackupJson: clearResetBackup
          ? null
          : (lastResetBackupJson ?? this.lastResetBackupJson),
      hydratingTickers: hydratingTickers ?? this.hydratingTickers,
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
        undoSnapshot,
        undoTransactionId,
        feedbackMessage,
        errorMessage,
        lastResetBackupJson,
        hydratingTickers,
      ];
}
