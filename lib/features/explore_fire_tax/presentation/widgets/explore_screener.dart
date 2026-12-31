import 'package:comprei_no_topo_app/core/presentation/cubit/page_size_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_market_data.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_asset_list.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_filters.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/opening_line.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

export 'explore_asset_list.dart';

/// A frase de abertura, a busca, os filtros e a lista de uma aba de Explorar.
/// Não filtra nem ordena os mercados do buscador: cada mudança é um [onRequest].
class ExploreScreener extends StatefulWidget {
  const ExploreScreener({
    super.key,
    required this.list,
    required this.controller,
    required this.onRequest,
    required this.compared,
    required this.onCompare,
    required this.onChart,
    required this.onAlert,
    required this.onRecord,
    this.onDetail,
    this.funds = false,
    this.filtersOpen = false,
  });

  final ExploreList list;
  final TextEditingController controller;
  final ValueChanged<CatalogRequested> onRequest;
  final List<String> compared;
  final ValueChanged<Security> onCompare, onChart, onAlert, onRecord;
  final ValueChanged<Security>? onDetail;

  /// A aba de fundos imobiliários, com a classe fixa.
  final bool funds;
  final bool filtersOpen;

  /// As classes da busca. As três primeiras com indicadores.
  static const classes = [
    AssetClass.acoesBr,
    AssetClass.fiis,
    AssetClass.fundosListados,
    AssetClass.stocksEua,
    null,
  ];

  @override
  State<ExploreScreener> createState() => _ExploreScreenerState();
}

class _ExploreScreenerState extends State<ExploreScreener> {
  /// O esqueleto e a lista ficam em lugares diferentes de [CntQueryPanel].
  final _list = GlobalKey();
  int? _pageSize;

  void _ask({
    ExploreCriteria? criteria,
    int? page,
    int? pageSize,
    bool append = false,
    Duration waited = Duration.zero,
  }) => widget.onRequest(
    CatalogRequested(
      criteria: criteria,
      page: page,
      pageSize: pageSize,
      append: append,
      waited: waited,
      funds: widget.funds,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Outra tela também muda os itens por página.
    final size = watchPageSize(context);
    final changed = _pageSize != null && _pageSize != size;
    _pageSize = size;
    if (!changed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.list.status != ExploreStatus.idle) {
        _ask(pageSize: size);
      }
    });
  }

  void _clear() {
    widget.controller.clear();
    _ask(criteria: widget.list.criteria.cleared);
  }

  void _order(MarketColumn column) {
    final sort = widget.list.criteria.sort;
    final same = MarketColumn.of(sort) == column;
    _ask(
      criteria: widget.list.criteria.sortedBy(
        column.sortBy(
          ascending: same ? sort.descending : column.startsAscending,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.list;
    final criteria = list.criteria;
    final market = criteria.market;
    final sort = MarketColumn.of(criteria.sort);
    final ascending = !criteria.sort.descending;
    // O catálogo não ordena, e a lista dele já está toda aqui.
    final items = market != null
        ? list.items
        : ([...list.items]..sort((a, b) => sort.compare(a, b, ascending)));

    CntReadout lead(int count) => widget.funds
        ? fundsLead(count: count, total: count, sortedBy: sort.inSentence)
        : exploreLead(
            count: count,
            sortedBy: sort.inSentence,
            hasMore: market == null && list.hasMore,
          );
    final region = CntSearchRegion(
      query: criteria.query,
      children: [
        _toolbar(context),
        const SizedBox(height: CntSpace.x4),
        CntCardSurface(child: _results(context, items, sort, ascending)),
        if (market == null && list.hasMore) ...[
          const SizedBox(height: CntSpace.x2),
          Center(
            child: CntButton.ghost(
              label: 'Carregar mais ativos',
              onPressed: list.loading ? null : () => _ask(append: true),
            ),
          ),
        ],
      ],
    );
    // Fora da região: ela guarda a altura da busca até o fim da tela.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OpeningLine(
          // Sem busca nem filtro, a lista vazia já diz o que houve.
          list.waiting ||
                  list.failed && !list.appending ||
                  items.isEmpty && !criteria.narrowed
              ? CntReadout.none
              : lead(market == null ? items.length : list.total),
          loading: list.waiting,
          tallest: lead(999),
        ),
        region,
      ],
    );
  }

  Widget _toolbar(BuildContext context) {
    final list = widget.list;
    final criteria = list.criteria;
    final market = criteria.market;
    final hint = widget.funds
        ? 'Código ou nome do fundo'
        : 'Ativo, empresa ou setor';
    final typed = market == ScreenerMarket.fundosListados;
    final sectors = {...list.sectors, ?criteria.sector}.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        if (market == null)
          CntSearchField(
            controller: widget.controller,
            hint: hint,
            onChanged: (text) => _ask(criteria: criteria.withQuery(text)),
          )
        else
          ExploreFilters(
            // Outro mercado tem outros limites: o rascunho não passa para ele.
            key: ValueKey(market),
            controller: widget.controller,
            applied: criteria,
            market: market,
            placeholder: hint,
            initiallyOpen: widget.filtersOpen,
            onSearch: (text) => _ask(
              criteria: criteria.withQuery(text),
              waited: CntMotion.debounce,
            ),
            onApply: (next) => _ask(criteria: next),
          ),
        Wrap(
          spacing: CntSpace.x2,
          runSpacing: CntSpace.x1,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (!widget.funds)
              for (final option in ExploreScreener.classes)
                CntFilterChip(
                  label: option?.label ?? 'Todas',
                  radio: true,
                  selected: criteria.assetClass == option,
                  onTap: () => _ask(criteria: criteria.inClass(option)),
                ),
            if (market != null && sectors.isNotEmpty)
              CntFilterMenu<String?>(
                tooltip: typed ? 'Filtrar por tipo' : 'Filtrar por setor',
                icon: LucideIcons.layers,
                active: criteria.sector != null,
                selected: criteria.sector,
                options: {
                  null: typed ? 'Todos os tipos' : 'Todos os setores',
                  for (final sector in sectors) sector: sector,
                },
                onSelected: (sector) =>
                    _ask(criteria: criteria.withSector(sector)),
              ),
            CntIconButton(
              tooltip: widget.funds ? 'Atualizar fundos' : 'Atualizar ativos',
              icon: LucideIcons.refreshCw,
              onPressed: list.loading ? null : _ask,
            ),
          ],
        ),
        if (market == null)
          CntReadingWidth(
            child: Text(
              'Filtros por indicador: em Ações BR, FIIs e Fundos Listados.',
              style: context.cntText.caption,
            ),
          ),
        if (list.gap != ExploreGap.none)
          CntNotice(
            type: CntNoticeType.warning,
            size: CntNoticeSize.sm,
            message: list.gap == ExploreGap.partial
                ? 'Lista incompleta. Refine a busca.'
                : 'A lista mudou desde a consulta.',
            action: list.gap == ExploreGap.partial
                ? null
                : CntButton.ghost(
                    label: 'Atualizar lista',
                    size: CntControlSize.sm,
                    onPressed: list.loading ? null : _ask,
                  ),
          ),
      ],
    );
  }

  Widget _results(
    BuildContext context,
    List<Security> items,
    MarketColumn sort,
    bool ascending,
  ) {
    final list = widget.list;
    final criteria = list.criteria;
    final market = criteria.market;
    if (list.status == ExploreStatus.ready &&
        items.isEmpty &&
        market != null &&
        !widget.funds &&
        criteria.query.isNotEmpty) {
      return CntEmptyState(
        kind: CntEmptyKind.filtered,
        title: 'Nenhum ativo atende a esses critérios',
        message: 'A busca olhou só em ${criteria.assetClass!.label}.',
        onAction: _clear,
        secondaryLabel: 'Buscar em todas as classes',
        onSecondary: () => _ask(criteria: criteria.inClass(null)),
      );
    }
    final paged = MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min;
    if (market != null &&
        !paged &&
        list.page > 1 &&
        list.status == ExploreStatus.ready &&
        items.length <= list.pageSize) {
      // A janela estreitou no meio das páginas: o celular rola desde a primeira.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ask(page: 1);
      });
    }
    // Quem alarga a janela depois de rolar vê a última página trazida.
    final first = (list.page - 1) * list.pageSize;
    final rows = market != null && paged && items.length > list.pageSize
        ? items.sublist(first.clamp(0, items.length - 1))
        : items;
    return CntQueryPanel(
      loading: list.waiting || list.loading && !list.appending,
      // Com a lista vencida à vista, o aviso acima já diz o que houve.
      failed:
          list.failed &&
          !list.appending &&
          (items.isEmpty || list.gap != ExploreGap.expired),
      hasData: items.isNotEmpty,
      onRetry: _ask,
      onClear: criteria.narrowed ? _clear : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExploreAssetList(
            key: _list,
            items: rows,
            columns: MarketColumn.forMarket(market),
            pinned: {
              for (final key in criteria.limits.keys)
                MarketColumn.of(ScreenerSort.metric(key)),
            },
            sort: sort,
            ascending: ascending,
            onSort: _order,
            filterKey: '${criteria.hashCode}|${paged ? list.page : 1}',
            pageSize: market == null
                ? null
                : paged
                ? rows.length.clamp(1, ScreenerQuery.maxLimit)
                : list.pageSize,
            note: market == null
                ? 'Travessão: indicador indisponível. A ordenação considera só os ativos já carregados.'
                : 'Travessão: indicador indisponível.',
            loading: list.waiting,
            compared: widget.compared,
            onCompare: widget.onCompare,
            onOpen: widget.onDetail,
            // No celular, o lote seguinte vem quando o último aparece.
            onVisible: market == null || paged
                ? null
                : (visible) {
                    if (list.hasMore && visible.length >= items.length) {
                      _ask(append: true);
                    }
                  },
            actionsFor: (asset) => {
              if (widget.onDetail case final open?)
                ExploreAction.details: () => open(asset),
              ExploreAction.chart: () => widget.onChart(asset),
              ExploreAction.alert: () => widget.onAlert(asset),
              ExploreAction.record: () => widget.onRecord(asset),
            },
          ),
          if (market != null && paged && items.isNotEmpty)
            CntPager(
              page: list.page,
              totalPages: (list.total / list.pageSize).ceil(),
              totalItems: list.total,
              pageSize: list.pageSize,
              onPageChanged: (page) => _ask(page: page),
              onPageSizeChanged: (size) {
                final saved = context.read<PageSizeCubit?>();
                saved == null ? _ask(pageSize: size) : saved.setPageSize(size);
              },
            ),
          if (list.appending && list.loading)
            const CntRefreshMark(label: 'Carregando mais ativos')
          else if (list.appending && list.failed)
            CntLoadFailure(
              subject: 'os próximos ativos',
              stale: true,
              onRetry: _ask,
            ),
        ],
      ),
    );
  }
}
