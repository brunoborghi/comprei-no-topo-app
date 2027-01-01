part of 'explore_page.dart';

extension _Screener on _ExploreViewState {
  void _openChart(Security asset) => _openTickerChart(asset.ticker);

  void _openTickerChart(String ticker) => leaveTo(
    GoRouter.of(context),
    '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(ticker)}',
  );

  void _toggle(String ticker) =>
      context.read<ExploreComparisonBloc>().add(ComparisonToggled(ticker));

  Widget _buildList(
    ExploreList list,
    List<String> tickers, {
    bool funds = false,
  }) => ExploreScreener(
    list: list,
    funds: funds,
    controller: funds ? _fundSearch : _searchCtrl,
    onRequest: context.read<ExploreCatalogBloc>().add,
    compared: tickers,
    onDetail: _detail,
    onCompare: (asset) => _toggle(asset.ticker),
    onChart: _openChart,
    onRecord: (asset) => context.read<AssetDestinations>().compose(
      context,
      initialTicker: asset.ticker,
      initialAssetClass: asset.assetClass,
    ),
    onAlert: (asset) => _prepareAlert(asset.ticker),
  );
}
