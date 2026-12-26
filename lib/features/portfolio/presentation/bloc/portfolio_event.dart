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
  const PortfolioLiveQuotesRequested();
}

final class PortfolioTransactionRecorded extends PortfolioCommand {
  const PortfolioTransactionRecorded({
    required this.date,
    required this.type,
    required this.ticker,
    required this.assetName,
    required this.assetClass,
    required this.sector,
    required this.currency,
    required this.quantity,
    required this.unitPrice,
    required this.totalBrl,
    required this.feesBrl,
    required this.notes,
    this.fxRate = 1.0,
    this.customProductId,
    this.yieldCurve,
    this.attemptId,
    this.originOwnerId,
    this.originAuthenticated,
    this.newCustomProduct,
  });

  final String date;
  final TransactionType type;
  final String ticker;
  final String assetName;
  final AssetClass assetClass;
  final String sector;
  final CurrencyCode currency;
  final double quantity;
  final double unitPrice;
  final double totalBrl;
  final double feesBrl;
  final String notes;
  final double fxRate;
  final String? customProductId;
  final YieldCurveConfig? yieldCurve;
  final String? attemptId;
  final String? originOwnerId;
  final bool? originAuthenticated;
  final CustomProductEntity? newCustomProduct;

  @override
  List<Object?> get props => [
    date,
    type,
    ticker,
    assetName,
    assetClass,
    sector,
    currency,
    quantity,
    unitPrice,
    totalBrl,
    feesBrl,
    notes,
    fxRate,
    customProductId,
    yieldCurve,
    attemptId,
    originOwnerId,
    originAuthenticated,
    newCustomProduct,
  ];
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
