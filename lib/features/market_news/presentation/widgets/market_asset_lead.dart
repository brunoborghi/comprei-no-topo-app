import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

PortfolioAssetEntity? _owned(PortfolioView view, String? ticker) {
  if (ticker == null) return null;
  final wanted = ticker.toUpperCase();
  for (final asset in view.snapshot.assets) {
    if (asset.quantity > 0 && asset.ticker.toUpperCase() == wanted) {
      return asset;
    }
  }
  return null;
}

/// A frase do ativo selecionado no Mercado, com o intervalo até o bloco
/// seguinte. Só se refaz quando o texto muda: a cotação ao vivo não a move, nem
/// ela move o gráfico.
class MarketAssetLead extends StatelessWidget {
  const MarketAssetLead(this.ticker, {super.key});

  /// Nulo quando a tela não deve ter frase.
  final String? ticker;

  /// A máxima de 52 semanas não entra: `LiveQuoteEntity` ainda não a traz, e
  /// `marketLead` fica com a reserva, o peso na carteira.
  CntReadout _lead(PortfolioView view) => switch (_owned(view, ticker)) {
    final asset? => marketLead(
      ticker: asset.ticker,
      weightPct: asset.weightPct,
    ),
    null => CntReadout.none,
  };

  @override
  Widget build(BuildContext context) =>
      BlocSelector<PortfolioFeed, PortfolioView, CntReadout>(
        selector: _lead,
        builder: (context, lead) =>
            _spaced(context, CntLeadLine.optional(lead)),
      );
}

/// O caminho do ativo selecionado para o Raio-X, se ele está na carteira.
class MarketAssetPath extends StatelessWidget {
  const MarketAssetPath(this.ticker, {super.key});

  final String? ticker;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<PortfolioFeed, PortfolioView, CntPath?>(
        selector: (view) => ownedAssetPath(_owned(view, ticker)?.ticker),
        builder: (context, path) =>
            _spaced(context, CntPathList.optional(context, [?path])),
      );
}

Widget _spaced(BuildContext context, Widget? child) => child == null
    ? const SizedBox.shrink()
    : Padding(
        padding: EdgeInsets.only(bottom: context.cntDensity.sectionGap),
        child: child,
      );
