import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_route.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_tops_reading.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// O ativo de uma peça da Travessia. Um já vendido pode não vir na carteira: a
/// identidade sai da última compra, sem posição nem preço. Nulo quando
/// ninguém o conhece.
PortfolioAssetEntity? journeyAsset(PortfolioSnapshot snapshot, String ticker) {
  final key = journeyTicker(ticker);
  final positions = snapshot.assets.where(
    (asset) => journeyTicker(asset.ticker) == key,
  );
  final owned =
      positions.where((asset) => asset.quantity > 0).firstOrNull ??
      positions.firstOrNull;
  if (owned != null) return owned;
  PortfolioTransactionEntity? last;
  for (final tx in snapshot.transactions) {
    if (tx.type == TransactionType.compra &&
        journeyTicker(tx.ticker) == key &&
        (last == null || tx.date.compareTo(last.date) > 0)) {
      last = tx;
    }
  }
  if (last == null) return null;
  return PortfolioAssetEntity(
    id: 'journey_$key',
    ownerId: last.ownerId,
    ticker: key,
    name: key,
    assetClass: last.assetClass,
    sector: '',
    currency: last.currency,
    quantity: 0,
    avgPrice: 0,
    currentPrice: 0,
    fxRate: 0,
    balanceBrl: 0,
    investedBrl: 0,
    createdAt: last.createdAt,
    updatedAt: last.updatedAt,
  );
}

/// Abre o Raio-X sobre a Travessia. Sem posição, é uma consulta de mercado.
void openJourneyAsset(BuildContext context, String ticker) {
  final asset = journeyAsset(
    context.read<PortfolioFeed>().state.snapshot,
    ticker,
  );
  if (asset == null) return;
  final drawer = MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min;
  final router = GoRouter.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final query = Uri.encodeComponent(asset.ticker);
  void leave(String path) {
    navigator.pop();
    router.go(path);
  }

  final pane = context.read<AssetDestinations>().details(
    asset: asset,
    marketOnly: asset.quantity <= 0,
    embedInDrawer: drawer,
    showBackHeader: !drawer,
    onChart: () => leave('${AppDestination.mercado.path}?symbol=$query'),
    onAlert: () =>
        leave('${AppDestination.explorar.path}?tab=alertas&ticker=$query'),
  );
  if (drawer) {
    showCntRightDrawer<void>(
      context: context,
      title: asset.ticker,
      subtitle: asset.assetClass.label,
      scrollBody: false,
      body: pane,
    );
  } else {
    navigator.push(
      CntPageRoute<void>(
        builder: (context) => Scaffold(
          backgroundColor: context.cnt.canvas,
          body: SafeArea(child: pane),
        ),
      ),
    );
  }
}
