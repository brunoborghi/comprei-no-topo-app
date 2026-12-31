import 'package:comprei_no_topo_app/core/config/remote_defaults/platform_defaults.dart';

import '../../portfolio/application/transaction_draft.dart';
import '../../portfolio/domain/entities/custom_product_entity.dart';
import '../../portfolio/domain/entities/portfolio_asset_entity.dart';
import '../../portfolio/domain/entities/portfolio_enums.dart';
import '../../portfolio/domain/entities/yield_curve_config.dart';
import '../domain/services/order_amounts.dart';

enum OrderField { ticker, quantity, price, institution, rate, total, fees }

enum OrderIssue {
  missingTicker,
  missingProduct,
  positiveQuantity,
  positivePrice,
  invalidQuantity,
  invalidPrice,
  invalidTotal,
  invalidFees,
  missingInstitution,
  invalidRate,
}

/// A single immutable interpretation of the inputs, bound to one ledger read.
final class PrepareAssetOrder {
  const PrepareAssetOrder({
    required this.owner,
    required this.authenticated,
    required this.revision,
    required this.date,
    required this.ticker,
    required this.name,
    required this.type,
    required this.assetClass,
    required this.currency,
    required this.quantityText,
    required this.priceText,
    required this.totalText,
    required this.feesText,
    required this.notes,
    required this.productId,
    required this.category,
    required this.institution,
    required this.curveType,
    required this.rateText,
    this.cdiReferencePct = PlatformDefaults.cdiFallbackPct,
    this.ipcaReferencePct = PlatformDefaults.ipcaFallbackPct,
  });
  final String owner,
      date,
      ticker,
      name,
      quantityText,
      priceText,
      totalText,
      feesText,
      notes,
      category,
      institution,
      rateText;

  /// As referências da curva de um produto sem código.
  final double cdiReferencePct, ipcaReferencePct;
  final bool authenticated;
  final int? revision;
  final TransactionType type;
  final AssetClass assetClass;
  final CurrencyCode currency;
  final String? productId;
  final YieldCurveType curveType;

  bool get custom => assetClass == AssetClass.previdenciaOutros;
  bool get sale => !custom && type == TransactionType.venda;
  bool get trade => !custom && (sale || type == TransactionType.compra);
  String get symbol => ticker.trim().toUpperCase();
  double? get total => OrderAmounts.brl(totalText);
  double? get fees => feesText.trim().isEmpty ? 0 : OrderAmounts.brl(feesText);
  double? get quantity => OrderAmounts.number(quantityText);
  double? get price => OrderAmounts.number(priceText);
  double? get rate => OrderAmounts.number(rateText);
  String get automaticTotal =>
      OrderAmounts.gross(quantityText, priceText, currency);

  OrderIssue? validate(OrderField field) => switch (field) {
    OrderField.ticker when symbol.isEmpty =>
      custom ? OrderIssue.missingProduct : OrderIssue.missingTicker,
    OrderField.quantity when trade && (quantity ?? 0) <= 0 =>
      OrderIssue.positiveQuantity,
    OrderField.price when trade && (price ?? 0) <= 0 =>
      OrderIssue.positivePrice,
    OrderField.quantity
        when !custom && quantityText.isNotEmpty && quantity == null =>
      OrderIssue.invalidQuantity,
    OrderField.price when !custom && priceText.isNotEmpty && price == null =>
      OrderIssue.invalidPrice,
    OrderField.total when (total ?? 0) <= 0 => OrderIssue.invalidTotal,
    OrderField.fees when fees == null => OrderIssue.invalidFees,
    OrderField.institution
        when custom && productId == null && institution.trim().isEmpty =>
      OrderIssue.missingInstitution,
    OrderField.rate when custom && rate == null => OrderIssue.invalidRate,
    _ => null,
  };

  bool opensPosition(List<PortfolioAssetEntity> assets) =>
      (custom ||
          type == TransactionType.compra ||
          type == TransactionType.aporte) &&
      !assets.any(
        (a) =>
            a.ticker.toUpperCase() == symbol &&
            a.assetClass == assetClass &&
            a.quantity > 0,
      );

  TransactionDraft confirm({
    required String attemptId,
    required DateTime now,
    String? pendingProductId,
  }) {
    if (OrderField.values.any((field) => validate(field) != null)) {
      throw StateError('Ordem inválida.');
    }
    final assetName = name.trim().isEmpty ? symbol : name.trim();
    final id = custom
        ? productId ?? pendingProductId ?? 'prod_${now.microsecondsSinceEpoch}'
        : null;
    final product = custom && productId == null
        ? CustomProductEntity(
            id: id!,
            ownerId: owner,
            code: symbol,
            name: assetName,
            category: category,
            institution: institution.trim(),
            curveType: curveType,
            rateValue: rate!,
            notes: notes.trim(),
            createdAt: now,
            updatedAt: now,
          )
        : null;
    return TransactionDraft(
      attemptId: attemptId,
      originOwnerId: owner,
      originAuthenticated: authenticated,
      expectedRevision: revision,
      newCustomProduct: product,
      date: date.trim(),
      type: custom ? TransactionType.aporte : type,
      ticker: symbol,
      assetName: assetName,
      assetClass: assetClass,
      sector: custom ? 'Previdência Privada' : 'Geral',
      currency: custom ? CurrencyCode.brl : currency,
      quantity: custom ? 1 : quantity ?? 0,
      unitPrice: custom ? total! : price ?? 0,
      totalBrl: total!,
      feesBrl: fees!,
      notes: notes.trim(),
      customProductId: id,
      yieldCurve: custom
          ? YieldCurveConfig(
              curveType: curveType,
              rateValue: rate!,
              cdiReferencePct: cdiReferencePct,
              ipcaReferencePct: ipcaReferencePct,
            )
          : null,
    );
  }
}
