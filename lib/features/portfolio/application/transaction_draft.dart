import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:equatable/equatable.dart';

final class TransactionDraft extends Equatable {
  const TransactionDraft({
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
    this.expectedRevision,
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

  /// Ledger revision reviewed by the investor, independent of quotes and targets.
  final int? expectedRevision;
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
    expectedRevision,
    originOwnerId,
    originAuthenticated,
    newCustomProduct,
  ];
}
