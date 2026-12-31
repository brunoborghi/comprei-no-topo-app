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
    this.currency = CurrencyCode.brl,
    this.externalId,
    this.eventFactor,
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
  final CurrencyCode currency;
  final String? externalId;
  final double? eventFactor;
  final DateTime createdAt;
  final DateTime updatedAt;

  DateTime? get parsedDate => DateTime.tryParse(date);

  /// O ajuste de cotas que um plano grava ao trocar de perfil. O saldo não muda:
  /// só a quantidade, porque cada perfil tem a sua cota.
  bool get isProfileSwitch =>
      group == TransactionGroup.eventoCorporativo &&
      (type == TransactionType.grupamento ||
          type == TransactionType.desdobramento) &&
      (externalId?.endsWith(':troca') ?? false);

  /// O nome mostrado à pessoa. O contrato continua com o do tipo.
  String get label => isProfileSwitch ? 'Troca de perfil' : type.label;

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
        currency,
        externalId,
        eventFactor,
        createdAt,
        updatedAt,
      ];
}
