import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';

enum PortfolioLoadStatus { initial, loading, ready, refreshing, failure }

enum PortfolioTransactionStatus {
  idle,
  pending,
  confirmed,
  rejected,
  uncertain,
}

/// Public read contract. Undo, backup contents and BLoC events stay private.
abstract interface class PortfolioView {
  PortfolioLoadStatus get status;
  String get ownerId;
  bool get isAuthenticated;
  PortfolioSnapshot get snapshot;
  PortfolioSummaryEntity? get summary;
  Map<String, LiveQuoteEntity> get liveQuotes;
  DateTime? get lastQuotesUpdatedAt;

  /// Quando a carteira à vista foi lida. A hora das cotações é outra.
  DateTime? get lastReadAt;
  String? get errorMessage;
  Set<String> get hydratingTickers;
  PortfolioTransactionStatus get transactionStatus;
  String? get transactionAttemptId;
  String? get transactionError;
  bool get savingTargets;
  String? get targetsError;
  bool get readFailed;
  bool get readInProgress;
}

abstract interface class PortfolioRefresh {
  void retry(PortfolioView origin);
  void reloadAfterImport(PortfolioView origin);

  /// Todas as cotações ou só as de [markets]. [symbols] entram no mesmo pedido.
  void requestQuotes({Set<MarketKind>? markets, List<String> symbols});
}
