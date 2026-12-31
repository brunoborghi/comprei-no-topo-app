import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';

/// Os mercados que as cotações da carteira acompanham.
abstract final class QuoteMarkets {
  /// Os índices de referência, pedidos junto com a carteira.
  static const benchmarks = ['^BVSP', 'USDBRL=X', '^GSPC', 'IFIX.SA'];

  /// Um código cripto sem `-USD` parece ação dos EUA: a classe decide.
  static MarketKind ofAsset(PortfolioAssetEntity asset) =>
      asset.assetClass == AssetClass.cripto
      ? MarketKind.crypto
      : MarketKind.of(asset.ticker);

  static Set<MarketKind> of(
    Iterable<PortfolioAssetEntity> assets, [
    Iterable<String> symbols = const [],
  ]) => {
    for (final symbol in benchmarks) MarketKind.of(symbol),
    for (final symbol in symbols) MarketKind.of(symbol),
    // Renda fixa e produtos próprios não têm cotação. As outras classes já
    // estão nos índices de referência.
    if (assets.any((asset) => ofAsset(asset) == MarketKind.crypto))
      MarketKind.crypto,
  };
}
