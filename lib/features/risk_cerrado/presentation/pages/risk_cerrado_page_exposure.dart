part of 'risk_cerrado_page.dart';

extension _Exposure on _RiskCerradoViewState {
  String _shortClassLabel(AssetClass cls) {
    return switch (cls) {
      AssetClass.etfs => 'ETFs',
      AssetClass.acoesBr => 'Ações',
      AssetClass.fiis => 'FIIs',
      AssetClass.fundosListados => 'F. List.',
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
      subtitle: 'Peso de cada posição em relação à maior',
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
                      Expanded(child: _RiskAsset(row)),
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

  /// Largura em que a grade de [classes] mostra o número em cada célula. Abaixo
  /// dela, vale a lista de pares. A grade é o triângulo: uma coluna a menos.
  double _matrixWidth(int classes) =>
      120 + CntSize.touch * math.max(0, classes - 1);

  /// As classes com algum par. As outras só trariam traços.
  List<int> _compared(RiskMetricsSummary summary) => [
    for (final (i, row) in summary.correlationMatrix.indexed)
      if (row.indexed.any((cell) => cell.$1 != i && cell.$2 != null)) i,
  ];

  Widget _correlation(BuildContext context, RiskMetricsSummary summary) {
    final classes = summary.correlationClasses;
    final matrix = summary.correlationMatrix;
    final closest = summary.closestPair;
    final shown = _compared(summary);
    final left = [
      for (final (i, cls) in classes.indexed)
        if (!shown.contains(i)) cls.label,
    ];
    return CntSectionCard(
      title: 'Correlação entre classes',
      subtitle: closest == null
          ? 'Ainda não há duas classes com 12 meses em comum para comparar.'
          : 'Maior correlação: ${classes[closest.left].label} e ${classes[closest.right].label}, ${CntFormat.decimal(closest.value, decimals: 2)}',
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
                                .scale(_matrixWidth(shown.length))
                        ? CntCorrelationLayout.list
                        : CntCorrelationLayout.grid,
                  ),
                ),
                if (left.isNotEmpty)
                  CntReadingWidth(
                    child: Text(
                      'Sem 12 meses em comum com outra classe: ${left.join(', ')}.',
                      style: context.cntText.caption,
                    ),
                  ),
              ],
            ),
    );
  }
}
