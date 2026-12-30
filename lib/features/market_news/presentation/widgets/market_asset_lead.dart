import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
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

  /// Só o peso na carteira. A máxima de 52 semanas entra quando a cotação a trouxer
  /// (`LiveQuoteEntity`), com a mudança da Brapi.
  CntReadout _lead(PortfolioView view) => switch (_owned(view, ticker)) {
    final asset? => marketLead(
      ticker: asset.ticker,
      weightPct: asset.weightPct,
    ),
    null => CntReadout.none,
  };

  @override
  Widget build(BuildContext context) =>
      BlocSelector<
        PortfolioFeed,
        PortfolioView,
        ({CntReadout lead, bool waiting})
      >(
        selector: (view) => (
          lead: _lead(view),
          waiting:
              ticker != null && view.pending && view.snapshot.assets.isEmpty,
        ),
        builder: (context, state) => _spaced(
          context,
          state.waiting
              ? CntLeadLine.waiting()
              : CntLeadLine.optional(state.lead),
        ),
      );
}

/// O caminho do ativo selecionado para o Raio-X, se ele está na carteira.
class MarketAssetPath extends StatelessWidget {
  /// O bloco de caminhos, com o intervalo até o seguinte.
  const MarketAssetPath(this.ticker, {super.key}) : _inline = false;

  /// Só o link, ao lado da busca, para o gráfico não perder altura.
  const MarketAssetPath.inline(this.ticker, {super.key}) : _inline = true;

  final String? ticker;
  final bool _inline;

  /// Se a janela comporta o link na linha da busca. Texto grande pede mais.
  static bool fitsBesideSearch(BuildContext context) =>
      MediaQuery.sizeOf(context).width >=
      MediaQuery.textScalerOf(context)
          .scale(CntBreakpoint.desktop.min)
          .clamp(CntBreakpoint.desktop.min, double.infinity);

  @override
  Widget build(BuildContext context) =>
      BlocSelector<PortfolioFeed, PortfolioView, CntPath?>(
        selector: (view) => ownedAssetPath(_owned(view, ticker)?.ticker),
        builder: (context, path) => _inline
            ? _link(context, path)
            : _spaced(context, switch (CntPathList.optional(context, [?path])) {
                final paths? => CntReadingWidth(child: paths),
                null => null,
              }),
      );

  Widget _link(BuildContext context, CntPath? path) {
    final onTap = path == null
        ? null
        : CntPathOpener.actionOf(context, path.target);
    return path == null || onTap == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsetsDirectional.only(start: CntSpace.x4),
            child: CntActionLink(label: path.text, onTap: onTap),
          );
  }
}

Widget _spaced(BuildContext context, Widget? child) => child == null
    ? const SizedBox.shrink()
    : Padding(
        padding: EdgeInsets.only(bottom: context.cntDensity.sectionGap),
        child: child,
      );
