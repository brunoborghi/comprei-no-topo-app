import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/features/assets/domain/entities/reference_securities.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_route.dart';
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
  if (MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min) {
    await showCntRightDrawer<void>(
      context: context,
      title: 'Raio-X',
      subtitle: subtitle,
      size: CntPanelSize.lg,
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
    CntPageRoute<void>(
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
  final catalogMatch = referenceSecurities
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
