import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_market_data.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_asset_list.dart';
import 'package:material_ui/material_ui.dart';

export 'explore_asset_list.dart';

/// Busca, filtros e a lista de ativos do catálogo.
class ExploreScreener extends StatefulWidget {
  const ExploreScreener({
    super.key,
    required this.items,
    required this.toolbar,
    this.query = "",
    this.hasMore = false,
    this.onLoadMore,
    required this.loading,
    required this.failed,
    required this.filterKey,
    required this.onRetry,
    required this.compared,
    required this.onCompare,
    required this.onChart,
    required this.onAlert,
    required this.onRecord,
    this.onClear,
    this.onVisible,
    this.onDetail,
  });
  final List<Security> items;
  final Widget toolbar;
  final String query;
  final bool hasMore;
  final VoidCallback? onLoadMore;
  final bool loading, failed;
  final String filterKey;
  final VoidCallback onRetry;
  final VoidCallback? onClear;
  final List<String> compared;
  final ValueChanged<Security> onCompare, onChart, onAlert, onRecord;
  final ValueChanged<List<Security>>? onVisible;
  final ValueChanged<Security>? onDetail;

  @override
  State<ExploreScreener> createState() => _ExploreScreenerState();
}

class _ExploreScreenerState extends State<ExploreScreener> {
  static final _columns = [
    for (final column in MarketColumn.values.skip(1))
      ExploreColumn.market(column, flex: column == MarketColumn.price ? 4 : 3),
  ];

  /// O esqueleto e a lista ficam em lugares diferentes de [CntQueryPanel].
  final _list = GlobalKey();
  MarketColumn _sort = MarketColumn.dy;
  bool _ascending = false;

  void _order(MarketColumn column) => setState(() {
    _ascending = _sort == column ? !_ascending : column.startsAscending;
    _sort = column;
  });

  @override
  Widget build(BuildContext context) {
    final items = [...widget.items]
      ..sort((a, b) => _sort.compare(a, b, _ascending));
    final count = items.length;
    final summary = widget.loading && items.isEmpty
        ? 'Buscando ativos…'
        : widget.failed
        ? 'Consulta indisponível'
        : widget.hasMore
        ? count == 1
              ? '1 ativo carregado'
              : '$count ativos carregados'
        : count == 1
        ? '1 ativo encontrado'
        : '$count ativos encontrados';
    return CntSearchRegion(
      query: widget.query,
      children: [
        widget.toolbar,
        const SizedBox(height: CntSpace.x4),
        Semantics(
          liveRegion: true,
          child: Text(summary, style: context.cntText.labelStrong),
        ),
        const SizedBox(height: CntSpace.x2),
        CntCardSurface(
          padding: const EdgeInsets.all(CntSpace.x4),
          child: CntQueryPanel(
            loading: widget.loading,
            failed: widget.failed,
            hasData: items.isNotEmpty,
            onRetry: widget.onRetry,
            onClear: widget.onClear,
            child: ExploreAssetList(
              key: _list,
              items: items,
              columns: _columns,
              sort: _sort,
              ascending: _ascending,
              onSort: _order,
              filterKey: widget.filterKey,
              loading: widget.loading,
              loadingLabel: 'Buscando ativos',
              compared: widget.compared,
              onCompare: widget.onCompare,
              onOpen: widget.onDetail,
              onVisible: widget.onVisible,
              actionsFor: (asset) => {
                if (widget.onDetail case final open?)
                  ExploreAction.details: () => open(asset),
                ExploreAction.chart: () => widget.onChart(asset),
                ExploreAction.alert: () => widget.onAlert(asset),
                ExploreAction.record: () => widget.onRecord(asset),
              },
            ),
          ),
        ),
        if (widget.hasMore) ...[
          const SizedBox(height: CntSpace.x2),
          Center(
            child: CntButton.ghost(
              label: 'Carregar mais ativos',
              onPressed: widget.loading ? null : widget.onLoadMore,
            ),
          ),
        ],
      ],
    );
  }
}
