import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/transaction_amendment.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/transaction_draft.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:equatable/equatable.dart';

sealed class PortfolioEvent extends Equatable {
  const PortfolioEvent();

  @override
  List<Object?> get props => [];
}

sealed class PortfolioCommand extends PortfolioEvent {
  const PortfolioCommand();
}

final class PortfolioSubscriptionRequested extends PortfolioEvent {
  const PortfolioSubscriptionRequested({
    required this.ownerId,
    required this.isAuthenticated,
    this.clearOnly = false,
  });

  final String ownerId;
  final bool isAuthenticated;
  final bool clearOnly;

  @override
  List<Object?> get props => [ownerId, isAuthenticated, clearOnly];
}

final class PortfolioLiveQuotesRequested extends PortfolioEvent {
  const PortfolioLiveQuotesRequested({this.markets, this.symbols = const []});

  /// Só os ativos e índices destes mercados. Nulo pede todos.
  final Set<MarketKind>? markets;

  /// Símbolos pedidos junto com a carteira e os índices de referência.
  final List<String> symbols;

  @override
  List<Object?> get props => [markets, symbols];
}

final class PortfolioTransactionRecorded extends PortfolioCommand {
  const PortfolioTransactionRecorded(this.draft);
  final TransactionDraft draft;

  @override
  List<Object?> get props => [draft];
}

/// Corrects or removes a transaction recorded before.
final class PortfolioTransactionAmended extends PortfolioCommand {
  const PortfolioTransactionAmended(this.amendment);
  final TransactionAmendment amendment;

  @override
  List<Object?> get props => [amendment];
}

final class PortfolioUndoLastTransactionRequested extends PortfolioCommand {
  const PortfolioUndoLastTransactionRequested({this.transactionId});

  final String? transactionId;

  @override
  List<Object?> get props => [transactionId];
}

final class PortfolioClassTargetsSaved extends PortfolioCommand {
  const PortfolioClassTargetsSaved(this.targets);

  final Map<AssetClass, double> targets;

  @override
  List<Object?> get props => [targets];
}

final class PortfolioCustomProductSaved extends PortfolioCommand {
  const PortfolioCustomProductSaved(this.product);

  final CustomProductEntity product;

  @override
  List<Object?> get props => [product];
}

final class PortfolioFeedbackCleared extends PortfolioEvent {
  const PortfolioFeedbackCleared();
}

final class PortfolioResetRequested extends PortfolioCommand {
  const PortfolioResetRequested({required this.confirmPhrase, this.preview});

  final String? preview;

  final String confirmPhrase;

  @override
  List<Object?> get props => [confirmPhrase, preview];
}

final class PortfolioReconcileRequested extends PortfolioCommand {
  const PortfolioReconcileRequested({this.silent = false});

  final bool silent;

  @override
  List<Object?> get props => [silent];
}

final class PortfolioListedAssetsHydrationRequested extends PortfolioEvent {
  const PortfolioListedAssetsHydrationRequested(this.tickers, {this.epoch});

  final int? epoch;

  final List<String> tickers;

  @override
  List<Object?> get props => [tickers, epoch];
}

final class PortfolioAssetValuationUpdated extends PortfolioCommand {
  const PortfolioAssetValuationUpdated({
    required this.ticker,
    this.manualBalanceBrl,
    this.yieldCurve,
    this.name,
    this.clearManualBalance = false,
  });

  final String ticker;
  final double? manualBalanceBrl;
  final YieldCurveConfig? yieldCurve;
  final String? name;
  final bool clearManualBalance;

  @override
  List<Object?> get props => [
    ticker,
    manualBalanceBrl,
    yieldCurve,
    name,
    clearManualBalance,
  ];
}

/// Scheduled after the initial authenticated read. Never requested by a widget.
final class PortfolioDailyRefreshRequested extends PortfolioCommand {
  const PortfolioDailyRefreshRequested(this.epoch);

  final int epoch;

  @override
  List<Object?> get props => [epoch];
}
