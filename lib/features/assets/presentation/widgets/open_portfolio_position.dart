import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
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

/// Um ativo fora da carteira, para o Raio-X. O nome, a classe e os números
/// chegam do perfil da API que ele carrega. Quem já os tem, do catálogo ou do
/// buscador, informa aqui. Sem preço, a cotação fica em zero e aparece como "—".
PortfolioAssetEntity marketReferenceAsset(
  String ticker, {
  double? price,
  String? name,
  AssetClass? assetClass,
  String? sector,
}) {
  final now = DateTime.now().toUtc();
  final isUsd = assetClass == AssetClass.stocksEua;
  return PortfolioAssetEntity(
    id: 'explore_$ticker',
    ownerId: 'explore',
    ticker: ticker,
    name: name ?? ticker,
    assetClass: assetClass ?? AssetClass.acoesBr,
    sector: sector ?? 'Mercado',
    currency: isUsd ? CurrencyCode.usd : CurrencyCode.brl,
    quantity: 0,
    avgPrice: 0,
    currentPrice: price ?? 0,
    fxRate: isUsd ? 0 : 1.0,
    balanceBrl: 0,
    investedBrl: 0,
    weightPct: 0,
    createdAt: now,
    updatedAt: now,
  );
}
