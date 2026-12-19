import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:equatable/equatable.dart';

/// Domain representation of `/users/{userId}/transactions/{transactionId}` from
/// `openspec/contracts/firestore-contract.json`.
final class PortfolioTransactionEntity extends Equatable {
  const PortfolioTransactionEntity({
    required this.id,
    required this.ownerId,
    required this.date,
    required this.group,
    required this.type,
    required this.assetClass,
    required this.totalBrl,
    required this.feesBrl,
    required this.status,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.ticker,
    this.quantity,
    this.unitPrice,
    this.customProductId,
    this.yieldCurve,
  });

  final String id;
  final String ownerId;

  /// ISO date string `YYYY-MM-DD`.
  final String date;
  final TransactionGroup group;
  final TransactionType type;
  final String? ticker;
  final AssetClass assetClass;
  final double? quantity;
  final double? unitPrice;
  final double totalBrl;
  final double feesBrl;
  final String status;
  final String notes;
  final String? customProductId;
  final YieldCurveConfig? yieldCurve;
  final DateTime createdAt;
  final DateTime updatedAt;

  DateTime? get parsedDate => DateTime.tryParse(date);

  @override
  List<Object?> get props => [
        id,
        ownerId,
        date,
        group,
        type,
        ticker,
        assetClass,
        quantity,
        unitPrice,
        totalBrl,
        feesBrl,
        status,
        notes,
        customProductId,
        yieldCurve,
        createdAt,
        updatedAt,
      ];
}
