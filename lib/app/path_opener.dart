import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/navigation/leave_to.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/open_portfolio_position.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Leva um caminho ao destino. Outra tela fecha o Raio-X e o que mais estiver
/// por cima; o Raio-X abre sobre a tela atual, que fica como estava.
void openPath(GoRouter router, CntPathTarget target) {
  final navigator = router.routerDelegate.navigatorKey.currentState;
  if (navigator == null) return;
  switch (target) {
    case CntHereTarget(:final onOpen):
      onOpen();
    case final CntDestinationTarget target:
      leaveTo(router, target.location);
    case CntAssetTarget(:final ticker):
      final key = ticker.toUpperCase();
      final owned = navigator.context
          .read<PortfolioFeed>()
          .state
          .snapshot
          .assets
          .where((asset) => asset.ticker.toUpperCase() == key)
          .firstOrNull;
      openPortfolioPosition(
        navigator.context,
        owned ?? marketReferenceAsset(ticker),
      );
  }
}
