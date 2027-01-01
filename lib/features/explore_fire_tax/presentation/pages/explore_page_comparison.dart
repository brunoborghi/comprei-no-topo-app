part of 'explore_page.dart';

class _ComparisonTab extends StatelessWidget {
  const _ComparisonTab({
    required this.state,
    required this.comparison,
    required this.showMissing,
    required this.onToggleMissing,
    required this.initialMetric,
    required this.onMetricChanged,
    required this.onToggle,
    required this.onDetail,
    required this.onSearchCatalog,
  });
  final ExploreState state;
  final ComparisonState comparison;
  final bool showMissing;
  final VoidCallback onToggleMissing;
  final String? initialMetric;
  final ValueChanged<String> onMetricChanged, onToggle, onSearchCatalog;
  final ValueChanged<Security> onDetail;

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<ExploreCatalogBloc>();
    final items = comparison.compareSecurities;
    final waiting = state.isLoading && state.allCatalogItems.isEmpty;
    if (state.errorMessage != null && state.allCatalogItems.isEmpty) {
      return CntArrangeInert(
        child: CntLoadFailure(
          subject: 'os ativos para comparação',
          cause: state.errorMessage,
          onRetry: () => catalog.add(const PoolRequested(reload: true)),
        ),
      );
    }
    final metrics = _ComparisonMetrics.from(
      comparison,
      showMissing: showMissing,
      settings: context.settings,
    );
    final pool = [
      for (final s in state.allCatalogItems)
        if (!comparison.compareTickers.contains(s.ticker)) s,
    ];
    final blocks = {
      ExploreBlock.assets: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.cntDensity.sectionGap,
        children: [
          CntSectionCard(
            embedded: true,
            title: 'Comparar até 4 ativos',
            child: CntPending(
              loading: waiting,
              label: 'Carregando comparador',
              placeholder: _ComparisonSkeleton(comparison.compareTickers),
              child: _chosen(context, catalog, items, metrics, pool),
            ),
          ),
          if (!waiting && items.isEmpty)
            const CntEmptyState(
              title: 'Nenhum ativo na comparação',
              message: 'Adicione de 1 a 4 ativos. Pesquise por código, nome ou setor.',
            ),
        ],
      ),
      if (!waiting && items.isNotEmpty) ...{
        ExploreBlock.indicators: _indicators(context, items, metrics),
        ExploreBlock.fundamentals: CntSectionCard(
          title: 'DY e ROE',
          child: items.length < 2
              ? const CntEmptyState(
                  kind: CntEmptyKind.unavailable,
                  size: CntStateSize.inline,
                  title: 'O gráfico precisa de dois ativos',
                )
              : metrics.chart.every((i) => i.values.every((v) => v == null))
              ? const CntEmptyState(
                  kind: CntEmptyKind.unavailable,
                  size: CntStateSize.inline,
                  title: 'Nenhum destes ativos tem DY ou ROE',
                )
              : CntFundamentalsBarChart.compare(
                  assets: [for (final item in items) item.ticker],
                  indicators: metrics.chart,
                  valueSuffix: '%',
                ),
        ),
      },
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntArrangeInert(
          child: OpeningLine(
            waiting ? CntReadout.none : metrics.lead,
            loading: waiting && comparison.compareTickers.length > 1,
          ),
        ),
        CntArrangeBlocks(
          surface: _ExploreSubTab.comparador.surface,
          blocks: blocks,
        ),
      ],
    );
  }

  Widget _chosen(
    BuildContext context,
    ExploreCatalogBloc catalog,
    List<Security> items,
    _ComparisonMetrics metrics,
    List<Security> pool,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x3,
    children: [
      for (final ticker in comparison.compareTickers)
        if (!items.any((s) => s.ticker == ticker))
          CntNotice(
            type: CntNoticeType.warning,
            size: CntNoticeSize.sm,
            message: '$ticker não está no catálogo carregado.',
            action: CntButton.ghost(
              label: 'Remover',
              size: CntControlSize.sm,
              onPressed: () => onToggle(ticker),
            ),
          ),
      if (state.isLoading || comparison.comparing) const CntRefreshMark(),
      if (state.errorMessage != null)
        CntLoadFailure(
          subject: 'o catálogo',
          stale: true,
          onRetry: () => catalog.add(const PoolRequested(reload: true)),
        ),
      _ComparisonGrid(
        children: [
          for (final s in items)
            _ComparedAssetCard(
              key: ValueKey(s.ticker),
              security: s,
              wins: metrics.wins[s.ticker] ?? 0,
              showHighlights: metrics.hasHighlights,
              onDetail: () => onDetail(s),
              onRemove: () => onToggle(s.ticker),
            ),
          if (comparison.compareTickers.length < CompareSecurities.maximum)
            _AddComparisonAsset(
              key: const ValueKey('adicionar'),
              count: comparison.compareTickers.length,
              pool: pool,
              loading: state.isLoading,
              onAdd: onToggle,
              onSearchCatalog: onSearchCatalog,
            ),
        ],
      ),
    ],
  );

  Widget _indicators(
    BuildContext context,
    List<Security> items,
    _ComparisonMetrics metrics,
  ) => CntSectionCard(
    title: 'Indicadores',
    subtitle:
        '${metrics.filled} de ${metrics.total} com dados · destaque só na '
        'mesma classe',
    action: Wrap(
      spacing: CntSpace.x1,
      children: [
        if (metrics.filled < metrics.total)
          CntButton.ghost(
            label: showMissing
                ? 'Ocultar indisponíveis'
                : 'Mostrar indisponíveis',
            size: CntControlSize.sm,
            onPressed: onToggleMissing,
          ),
        CntButton.ghost(
          label: 'Atualizar indicadores',
          size: CntControlSize.sm,
          onPressed: comparison.comparing
              ? null
              : () => context.read<ExploreComparisonBloc>().add(
                  const ComparisonRefreshed(),
                ),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        if (!metrics.sameCurrency)
          const CntNotice(
            type: CntNoticeType.info,
            size: CntNoticeSize.sm,
            message:
                'Moedas diferentes. A comparação omite valores monetários.',
          ),
        if (metrics.rows.isEmpty)
          const CntEmptyState(
            kind: CntEmptyKind.unavailable,
            size: CntStateSize.inline,
            title: 'Nenhum indicador disponível',
          )
        else
          AssetComparison(
            tickers: [for (final item in items) item.ticker],
            rows: metrics.rows,
            initialMetric: initialMetric,
            onMetricChanged: onMetricChanged,
          ),
      ],
    ),
  );
}
