part of 'risk_cerrado_page.dart';

extension _Exposure on _RiskCerradoViewState {
  String _shortClassLabel(AssetClass cls) {
    return switch (cls) {
      AssetClass.etfs => 'ETFs',
      AssetClass.acoesBr => 'Ações',
      AssetClass.fiis => 'FIIs',
      AssetClass.bdrs => 'BDRs',
      AssetClass.stocksEua => 'EUA',
      AssetClass.cripto => 'Cripto',
      AssetClass.tesouro => 'Tesouro',
      AssetClass.rendaFixa => 'RF',
      AssetClass.previdenciaOutros => 'Prev.',
    };
  }

  Widget _exposure(BuildContext context, List<CerradoAssetAllocation> rows) {
    final largest = [...rows]
      ..sort((a, b) => b.currentBalanceBrl.compareTo(a.currentBalanceBrl));
    final c = context.cnt, t = context.cntText;
    final top = largest.first.currentWeightPct;
    final shown = largest.take(5).toList();
    return CntSectionCard(
      title: 'Maiores exposições',
      subtitle: 'Peso na carteira · barras em relação à maior posição',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in shown.indexed)
            CntDataRow(
              divider: i < shown.length - 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CntSpace.x2,
                children: [
                  Row(
                    spacing: CntSpace.x3,
                    children: [
                      Expanded(
                        child: CntAssetCell(
                          ticker: row.ticker,
                          name: row.assetClass.label,
                          accentColor: c.assetClassColor(row.assetClass.label),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            CntFormat.percent(
                              row.currentWeightPct,
                              decimals: 1,
                            ),
                            style: t.bodyStrong,
                          ),
                          CntAmount(
                            row.currentBalanceBrl,
                            size: CntAmountSize.caption,
                          ),
                        ],
                      ),
                    ],
                  ),
                  CntProgress.weight(
                    row.currentWeightPct,
                    max: top,
                    text:
                        '${CntFormat.percent(row.currentWeightPct, decimals: 1)} da carteira',
                    color: c.assetClassColor(row.assetClass.label),
                    mini: true,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _correlation(BuildContext context, RiskMetricsSummary summary) {
    final classes = summary.correlationClasses;
    final matrix = summary.correlationMatrix;
    final closest = summary.closestPair;
    bool compared(int a) => [
      for (var b = 0; b < classes.length; b++)
        if (b != a) matrix[a][b],
    ].any((value) => value != null);
    // Uma classe sem nenhum par só traria traços.
    final shown = [
      for (var i = 0; i < classes.length; i++)
        if (compared(i)) i,
    ];
    final left = [
      for (var i = 0; i < classes.length; i++)
        if (!compared(i)) classes[i].label,
    ];
    return CntSectionCard(
      title: 'Correlação entre classes',
      subtitle: closest == null
          ? 'Ainda não há duas classes com 12 meses em comum para comparar.'
          : '${classes[closest.left].label} e ${classes[closest.right].label} foram as classes que mais andaram juntas: ${CntFormat.decimal(closest.value, decimals: 2)}. Em 1,00, subiriam e cairiam sempre juntas.',
      child: closest == null
          ? const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: 'Sem pares para comparar',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x3,
              children: [
                LayoutBuilder(
                  builder: (context, box) => CntCorrelationMatrix(
                    labels: [for (final i in shown) classes[i].label],
                    shortLabels: [
                      for (final i in shown) _shortClassLabel(classes[i]),
                    ],
                    matrix: [
                      for (final a in shown)
                        [for (final b in shown) matrix[a][b]],
                    ],
                    pairNote: (a, b) => RiskMetricsSummary.sampleCaption(
                      summary.pair(shown[a], shown[b]),
                    ),
                    // Com a célula pequena, o número não cabe.
                    layout:
                        box.maxWidth <
                            MediaQuery.textScalerOf(context)
                                .scale(120 + CntSize.touch * shown.length)
                        ? CntCorrelationLayout.list
                        : CntCorrelationLayout.grid,
                  ),
                ),
                if (left.isNotEmpty)
                  Text(
                    'Sem 12 meses em comum com outra classe: ${left.join(', ')}.',
                    style: context.cntText.caption,
                  ),
              ],
            ),
    );
  }
}
