import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter/widgets.dart';

/// The caller owns the route and its back stack. The app supplies the
/// transaction sheet and the asset pane without exposing their internals.
final class AssetDestinations {
  const AssetDestinations({
    required this.compose,
    required this.details,
    required this.amend,
    this.planStatement,
  });

  final Future<void> Function(
    BuildContext, {
    required String initialTicker,
    required AssetClass initialAssetClass,
  })
  compose;

  final Widget Function({
    required PortfolioAssetEntity asset,
    required bool marketOnly,
    required bool embedInDrawer,
    required bool showBackHeader,
    required VoidCallback onAlert,
    required VoidCallback onChart,
  })
  details;

  /// Corrigir e excluir uma movimentação do livro, para o rodapé do detalhe.
  final Widget Function({required String transactionId}) amend;

  /// Extrato da previdência em PDF. Nulo onde o fluxo não existe, como no
  /// catálogo.
  final Future<void> Function(BuildContext)? planStatement;
}
