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
    required this.onChoose,
  });
  final ExploreState state;
  final ComparisonState comparison;
  final bool showMissing;
  final VoidCallback onToggleMissing;
  final String? initialMetric;
  final ValueChanged<String> onMetricChanged, onToggle;
  final ValueChanged<Security> onDetail;
  final ValueChanged<List<Security>> onChoose;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final catalog = context.read<ExploreCatalogBloc>();
    final items = comparison.compareSecurities;
    final waitingForCatalog = state.isLoading && state.allCatalogItems.isEmpty;
    if (state.errorMessage != null && state.allCatalogItems.isEmpty) {
      return CntLoadFailure(
        subject: 'os ativos para comparação',
        onRetry: () => catalog.add(const CatalogRequested()),
      );
    }
    final isMobile =
        MediaQuery.sizeOf(context).width < 1050 ||
        MediaQuery.textScalerOf(context).scale(14) > 16;

    final availableToAdd = state.allCatalogItems
        .where((s) => !comparison.compareTickers.contains(s.ticker))
        .toList(growable: false);

    final metrics = _ComparisonMetrics.from(
      comparison,
      showMissing: showMissing,
    );
    return CntSectionCard(
      embedded: true,
      title: 'Comparar até 4 ativos',
      subtitle: 'Destaques comparam valores da mesma classe. N/D indica dado indisponível. Sem data confirmada, o período fica em branco.',
      child: waitingForCatalog
          ? _ComparisonSkeleton(comparison.compareTickers)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final ticker in comparison.compareTickers.where(
                  (t) => !items.any((s) => s.ticker == t),
                ))
                  TextButton(
                    onPressed: () => onToggle(ticker),
                    child: Text('$ticker indisponível · Remover'),
                  ),
                if (state.isLoading) const CntRefreshMark(),
                if (state.errorMessage != null)
                  CntLoadFailure(
                    subject: 'o catálogo',
                    stale: true,
                    onRetry: () => catalog.add(const CatalogRequested()),
                  ),
                // Selected Asset Cards (Logo + Clickable Ticker + Win Counter + Remove X) + Add Picker
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final s in items)
                      _ComparedAssetCard(
                        security: s,
                        isMobile: isMobile,
                        wins: metrics.wins[s.ticker] ?? 0,
                        showHighlights: metrics.hasHighlights,
                        onDetail: () => onDetail(s),
                        onRemove: () => onToggle(s.ticker),
                      ),
                    if (comparison.compareTickers.length < 4 &&
                        availableToAdd.isNotEmpty)
                      _AddComparisonAsset(
                        count: items.length,
                        isMobile: isMobile,
                        onChoose: state.isLoading
                            ? null
                            : () => onChoose(availableToAdd),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                if (items.isEmpty)
                  Text(
                    'Adicione de 1 a 4 ativos para comparar. Pesquise por ticker, nome ou setor.',
                    style: t.label,
                  )
                else ...[
                  if (comparison.comparing) const CntRefreshMark(),
                  Text(
                    '${metrics.available} de ${metrics.total} indicadores com dados',
                    style: t.bodySemiBold,
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      if (metrics.available < metrics.total)
                        TextButton(
                          onPressed: onToggleMissing,
                          child: Text(
                            showMissing
                                ? 'Ocultar indisponíveis'
                                : 'Mostrar indisponíveis',
                          ),
                        ),
                      TextButton(
                        onPressed: comparison.comparing
                            ? null
                            : () => context.read<ExploreComparisonBloc>().add(
                                const ComparisonRefreshed(),
                              ),
                        child: const Text('Atualizar indicadores'),
                      ),
                    ],
                  ),
                  if (!metrics.sameCurrency)
                    Text(
                      'Moedas diferentes. A comparação omite valores monetários.',
                      style: t.label,
                    ),
                  if (metrics.rows.isNotEmpty)
                    AssetComparison(
                      tickers: [for (final item in items) item.ticker],
                      rows: metrics.rows,
                      initialMetric: initialMetric,
                      onMetricChanged: onMetricChanged,
                    ),
                  const SizedBox(height: 20),
                  Text(
                    'Rendimento em 12 meses e ROE (%)',
                    style: t.bodySemiBold,
                  ),
                  const SizedBox(height: 8),
                  if (metrics.chart.length < 2 ||
                      metrics.chart.length != items.length)
                    Text(
                      'O gráfico precisa de dois ativos com rendimento e ROE.',
                      style: t.label,
                    ),
                  if (metrics.chart.length >= 2)
                    CntFundamentalsBarChart.compare(
                      assets: [for (final item in metrics.chart) item.label],
                      indicators: [
                        (
                          label: 'Rendimento',
                          values: [
                            for (final item in metrics.chart) item.primaryValue,
                          ],
                        ),
                        (
                          label: 'ROE',
                          values: [
                            for (final item in metrics.chart)
                              item.secondaryValue,
                          ],
                        ),
                      ],
                      valueSuffix: '%',
                      height: 200,
                    ),
                ],
              ],
            ),
    );
  }
}
