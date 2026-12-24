import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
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
      body: SecurityRaioXPane(asset: asset, embedInDrawer: true),
    );
    return;
  }
  await Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      builder: (ctx) => Scaffold(
        backgroundColor: ctx.cnt.canvas,
        body: SafeArea(
          child: SecurityRaioXPane(asset: asset, showBackHeader: true),
        ),
      ),
    ),
  );
}
