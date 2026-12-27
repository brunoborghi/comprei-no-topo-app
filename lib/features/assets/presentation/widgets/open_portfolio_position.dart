import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:material_ui/material_ui.dart';

import 'security_raiox_pane.dart';

/// Keep the originating list mounted, including its filter and scroll state.
Future<void> openPortfolioPosition(
  BuildContext context,
  PortfolioAssetEntity asset, {
  String? subtitle,
}) async {
  if (MediaQuery.sizeOf(context).width >= 768) {
    await showCntRightDrawer<void>(
      context: context,
      title: asset.ticker,
      subtitle: subtitle ?? asset.name,
      scrollBody: false,
      body: SecurityRaioXPane(
        asset: asset,
        marketOnly: asset.ownerId == 'explore',
        embedInDrawer: true,
      ),
    );
    return;
  }
  await Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      builder: (ctx) => Scaffold(
        backgroundColor: ctx.cnt.canvas,
        body: SafeArea(
          // The pushed route sits outside the shell, so it owns its rail.
          child: CntLoadingHost(
            child: SecurityRaioXPane(
              asset: asset,
              marketOnly: asset.ownerId == 'explore',
              showBackHeader: true,
            ),
          ),
        ),
      ),
    ),
  );
}

PortfolioAssetEntity marketReferenceAsset(String ticker, {double? price}) {
  final catalogMatch = ExploreCatalogService.catalog
      .where((s) => s.ticker.toUpperCase() == ticker.toUpperCase())
      .firstOrNull;
  final now = DateTime.now().toUtc();
  final isUsd = catalogMatch?.assetClass == AssetClass.stocksEua;
  return PortfolioAssetEntity(
    id: 'explore_$ticker',
    ownerId: 'explore',
    ticker: ticker,
    name: catalogMatch?.name ?? ticker,
    assetClass: catalogMatch?.assetClass ?? AssetClass.acoesBr,
    sector: catalogMatch?.sector ?? 'Mercado',
    currency: isUsd ? CurrencyCode.usd : CurrencyCode.brl,
    quantity: 0,
    avgPrice: 0,
    currentPrice: price ?? catalogMatch?.price ?? 0,
    fxRate: isUsd ? 0 : 1.0,
    balanceBrl: 0,
    investedBrl: 0,
    weightPct: 0,
    dy12m: catalogMatch?.dyPct,
    createdAt: now,
    updatedAt: now,
  );
}
