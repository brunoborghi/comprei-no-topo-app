part of 'explore_page.dart';

extension _Screener on _ExploreViewState {
  void _openChart(Security asset) => context.go(
    '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(asset.ticker)}',
  );

  void _toggle(String ticker) =>
      context.read<ExploreComparisonBloc>().add(ComparisonToggled(ticker));

  Widget _buildScreenerTab(
    BuildContext context,
    ExploreState state,
    List<String> tickers,
  ) {
    final catalog = context.read<ExploreCatalogBloc>();
    void clear() {
      _searchCtrl.clear();
      catalog.add(
        CatalogRequested(
          clearClass: true,
          query: '',
          minDy: 0,
          maxPvp: 50,
          maxPl: 50,
          minRoe: 0,
        ),
      );
    }

    return ExploreScreener(
      query: state.query,
      items: state.filteredItems,
      loading: state.isLoading,
      failed: state.errorMessage != null,
      filterKey:
          '${state.selectedClass}|${state.query}|${state.minDy}|${state.maxPvp}|${state.maxPl}|${state.minRoe}',
      compared: tickers,
      hasMore: state.catalogStatus == 'continue',
      onLoadMore: () => catalog.add(const CatalogRequested(append: true)),
      onRetry: () => catalog.add(const CatalogRequested()),
      onClear: state.hasCriteria || state.query.isNotEmpty ? clear : null,
      onVisible: (visible) => catalog.add(VisibleProfilesRequested(visible)),
      onDetail: _detail,
      onCompare: (asset) => _toggle(asset.ticker),
      onChart: _openChart,
      onRecord: (asset) => context.read<AssetDestinations>().compose(
        context,
        initialTicker: asset.ticker,
        initialAssetClass: asset.assetClass,
      ),
      onAlert: (asset) => _prepareAlert(asset.ticker),
      toolbar: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExploreFilters(
            controller: _searchCtrl,
            applied: state,
            onSearch: (q) => catalog.add(CatalogRequested(query: q)),
            onApply: (next) {
              final changed = next.selectedClass != state.selectedClass;
              catalog.add(
                CatalogRequested(
                  assetClass: changed ? next.selectedClass : null,
                  clearClass: changed && next.selectedClass == null,
                  query: next.query == state.query ? null : next.query,
                  minDy: next.minDy,
                  maxPvp: next.maxPvp,
                  maxPl: next.maxPl,
                  minRoe: next.minRoe,
                ),
              );
            },
          ),
          if (state.catalogStatus == "continue")
            const Text('Há mais ativos para carregar.'),
          if (state.catalogStatus == "partial")
            const Text('Lista incompleta. Refine a busca.'),
          if (state.catalogStatus == "expired")
            const Text('A lista mudou. Atualize a busca.'),
        ],
      ),
    );
  }
}
