import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter/widgets.dart';

/// A tese de um ativo da carteira. Nulo, o bloco não existe.
typedef ThesisBuilder = Widget? Function(
  BuildContext context, {
  required PortfolioAssetEntity asset,
});

/// O resumo do último balanço de uma ação. Nulo, o bloco não existe.
typedef EarningsNoteBuilder = Widget? Function(
  BuildContext context, {
  required PortfolioAssetEntity asset,
});

/// O que a compra digitada muda na carteira. Nulo, o painel não existe.
typedef PurchasePreviewBuilder = Widget? Function(
  BuildContext context, {
  required String ticker,
  required AssetClass assetClass,
  required double quantity,
  required double priceBrl,
  required double price,
  required CurrencyCode currency,
});

/// As peças da Bússola que o Raio-X e o registro mostram. O app fornece; as duas
/// telas não conhecem a Bússola.
///
/// Os três ficam juntos porque dois têm a mesma assinatura: soltos, um tomaria o
/// lugar do outro no `Provider`.
final class AssetInsightBuilders {
  const AssetInsightBuilders({
    required this.thesis,
    required this.earningsNote,
    required this.purchasePreview,
  });

  final ThesisBuilder thesis;
  final EarningsNoteBuilder earningsNote;
  final PurchasePreviewBuilder purchasePreview;
}
