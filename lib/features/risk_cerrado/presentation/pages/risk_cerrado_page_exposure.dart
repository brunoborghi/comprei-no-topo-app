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
    final c = context.cnt;
    final t = context.cntText;
    final maxWeight = largest.first.currentWeightPct;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Maiores exposições', style: t.sectionTitle),
          ),
        ),
        Text(
          'Peso na carteira · barras em relação à maior posição',
          style: t.label,
        ),
        const SizedBox(height: 12),
        for (final row in largest.take(5))
          Builder(
            builder: (context) {
              final color =
                  CntColors.assetClassColors[row.assetClass.label] ?? c.primary;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    CntAssetMonogram(
                      ticker: row.ticker,
                      accentColor: color,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(row.ticker, style: t.bodySemiBold),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                AppFormatters.brl(row.currentBalanceBrl),
                                style: t.label,
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Semantics(
                            label: row.assetClass.label,
                            excludeSemantics: true,
                            child: LinearProgressIndicator(
                              value: maxWeight > 0
                                  ? (row.currentWeightPct / maxWeight).clamp(
                                      0,
                                      1,
                                    )
                                  : 0,
                              color: color,
                              backgroundColor: c.elevated,
                              minHeight: 4,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.textScalerOf(context).scale(66),
                      child: Text(
                        CntFormat.percent(row.currentWeightPct, decimals: 1),
                        textAlign: TextAlign.end,
                        style: t.tableValue,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildCorrelationMatrixCard(
    BuildContext context,
    RiskMetricsSummary summary,
  ) {
    final c = context.cnt;
    final t = context.cntText;
    final classes = summary.correlationClasses;
    final matrix = summary.correlationMatrix;
    final isMobile = MediaQuery.sizeOf(context).width < 768;

    final pairs = [
      for (var i = 0; i < classes.length; i++)
        for (var j = i + 1; j < classes.length; j++)
          if (matrix[i][j] != null) (i, j),
    ];
    final open = _matrixOpen ?? pairs.isNotEmpty;
    return _RiskDetails(
      title: 'Correlação entre classes',
      label: 'matriz',
      subtitle: pairs.isEmpty
          ? 'Sem correlações disponíveis entre classes diferentes. São necessários pelo menos 12 meses em comum.'
          : '${pairs.length} ${pairs.length == 1 ? "par disponível" : "pares disponíveis"} · Retornos mensais em reais pelo método Dietz modificado.',
      open: open,
      onToggle: classes.isEmpty
          ? null
          : () => _updateView(() => _matrixOpen = !open),
      child: !open || classes.isEmpty
          ? const SizedBox.shrink()
          : LayoutBuilder(
              builder: (context, constraints) {
                final minTableWidth =
                    (isMobile ? 64.0 : 120.0) + (classes.length * 70.0);
                final tableWidth = math.max(
                  constraints.maxWidth,
                  minTableWidth,
                );

                final pair =
                    _pair ??
                    pairs.firstOrNull ??
                    (0, classes.length > 1 ? 1 : 0);
                final coefficient = matrix[pair.$1][pair.$2];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${classes[pair.$1].label} × ${classes[pair.$2].label} · ${coefficient == null ? '—' : CntFormat.decimal(coefficient, decimals: 2)}',
                      style: t.bodySemiBold,
                    ),
                    Text(
                      RiskMetricsSummary.sampleCaption(
                        summary.pair(pair.$1, pair.$2),
                      ),
                    ),
                    Text(
                      'Selecione um par para ver a amostra de retornos mensais em reais (Dietz modificado).',
                      style: t.label,
                    ),
                    const SizedBox(height: 14),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: tableWidth,
                        child: Table(
                          defaultVerticalAlignment:
                              TableCellVerticalAlignment.middle,
                          columnWidths: {
                            0: FlexColumnWidth(isMobile ? 1.35 : 1.8),
                            for (var i = 0; i < classes.length; i++)
                              i + 1: const FlexColumnWidth(1.0),
                          },
                          children: [
                            TableRow(
                              decoration: CntTableHeader.surface(context),
                              children: [
                                const SizedBox(height: 44),
                                for (final cls in classes)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: Text(
                                      _shortClassLabel(cls),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: t.micro.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            for (var r = 0; r < classes.length; r++)
                              TableRow(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 2,
                                    ),
                                    child: Text(
                                      isMobile
                                          ? _shortClassLabel(classes[r])
                                          : classes[r].label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: t.labelSemiBold,
                                    ),
                                  ),
                                  for (var col = 0; col < classes.length; col++)
                                    () {
                                      final corr = matrix[r][col];
                                      final Color bg;
                                      final Color fg;
                                      if (corr == null || corr >= 0.99) {
                                        bg = c.elevated;
                                        fg = c.textSecondary;
                                      } else if (corr >= 0.70) {
                                        bg = c.warningSoft;
                                        fg = c.warning;
                                      } else if (corr >= 0.40) {
                                        bg = c.primarySoft;
                                        fg = c.textPrimary;
                                      } else if (corr >= 0.10) {
                                        bg = c.elevated.withValues(alpha: 0.5);
                                        fg = c.textSecondary;
                                      } else {
                                        bg = c.positiveSoft;
                                        fg = c.positive;
                                      }
                                      return CntPressable(
                                        onTap: () =>
                                            _updateView(() => _pair = (r, col)),
                                        child: Container(
                                          height: 42,
                                          margin: const EdgeInsets.all(2.5),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: bg,
                                            border: pair == (r, col)
                                                ? Border.all(
                                                    color: c.primary,
                                                    width: 2,
                                                  )
                                                : null,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            corr == null
                                                ? '—'
                                                : CntFormat.decimal(
                                                    corr,
                                                    decimals: 2,
                                                  ),
                                            style: t.micro.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: fg,
                                            ),
                                          ),
                                        ),
                                      );
                                    }(),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
