part of 'dados_de_mercado_widgets.dart';

/// 4 taxas ao vivo BCB SGS + Curva de Juros ETTJ (`Pré`, `IPCA+`, `Inflação Implícita`)
/// para a aba Boletim Focus BCB.
class BcbMacroAndEttjSection extends StatelessWidget {
  const BcbMacroAndEttjSection({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final isDesktop = MediaQuery.sizeOf(context).width >= 900;

    return BlocBuilder<MarketIntelligenceCubit, MarketIntelligenceState>(
      builder: (context, state) {
        final macro = state.macro;
        if (state.loading && macro == null) {
          return CntSectionCard(
            title: 'Taxas Oficiais BCB SGS & Curva ETTJ',
            subtitle: 'Carregando séries oficiais do Banco Central...',
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: CntListSkeleton(label: 'Carregando taxas oficiais'),
            ),
          );
        }

        if (macro == null) {
          return const SizedBox.shrink();
        }

        final rates = macro.currentRates;
        final rateCards = [
          _MacroRateTile(
            label: 'Meta Selic',
            value: '${rates.selicPct.toStringAsFixed(2).replaceAll('.', ',')}% a.a.',
            accent: c.primary,
          ),
          _MacroRateTile(
            label: 'CDI Anualizado',
            value: '${rates.cdiPct.toStringAsFixed(2).replaceAll('.', ',')}% a.a.',
            accent: c.benchmarkColor('cdi'),
          ),
          _MacroRateTile(
            label: 'IPCA 12 meses',
            value: '${rates.ipca12mPct.toStringAsFixed(2).replaceAll('.', ',')}%',
            accent: c.benchmarkColor('ipca'),
          ),
          _MacroRateTile(
            label: 'Dólar PTAX',
            value: AppFormatters.brl(rates.usdBrl),
            accent: c.benchmarkColor('sp500'),
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CntSectionCard(
              title: 'Taxas Oficiais BCB SGS',
              subtitle:
                  '${formatMarketSourceLabel(macro.source)}${macro.referenceDate.isNotEmpty ? ' · Ref. ${macro.referenceDate}' : ''}',
              action: OutlinedButton.icon(
                onPressed: state.loading
                    ? null
                    : () => context.read<MarketIntelligenceCubit>().loadAll(),
                icon: const Icon(LucideIcons.refreshCw, size: 14),
                label: const Text('Atualizar'),
              ),
              child: isDesktop
                  ? CntEqualHeightRow(gap: 12, children: rateCards)
                  : Column(
                      children: [
                        CntEqualHeightRow(
                          gap: 10,
                          children: [rateCards[0], rateCards[1]],
                        ),
                        const SizedBox(height: 10),
                        CntEqualHeightRow(
                          gap: 10,
                          children: [rateCards[2], rateCards[3]],
                        ),
                      ],
                    ),
            ),
            if (macro.yieldCurves.isNotEmpty) ...[
              const SizedBox(height: 16),
              CntSectionCard(
                title: 'Curva de Juros ETTJ',
                subtitle: 'Prefixado, Juro Real (IPCA+) e Inflação Implícita por vértice',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 14,
                      runSpacing: 6,
                      children: [
                        _ChartLegendChip(
                          color: c.primary,
                          label: 'Pré (% a.a.)',
                        ),
                        _ChartLegendChip(
                          color: c.benchmarkColor('cdi'),
                          label: 'IPCA+ (% a.a.)',
                        ),
                        _ChartLegendChip(
                          color: c.benchmarkColor('ipca'),
                          label: 'Inflação Implícita (%)',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    RepaintBoundary(
                      child: SizedBox(
                        height: 230,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10, right: 12),
                          child: LineChart(
                            LineChartData(
                              borderData: FlBorderData(show: false),
                              gridData: FlGridData(
                                show: true,
                                drawVerticalLine: false,
                                getDrawingHorizontalLine: (_) => FlLine(
                                  color: c.borderSubtle,
                                  strokeWidth: 1,
                                  dashArray: const [3, 4],
                                ),
                              ),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 44,
                                    getTitlesWidget: (v, _) => Text(
                                      '${v.toStringAsFixed(1)}%',
                                      style: CntTheme.monoNum(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: c.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    interval: 1,
                                    reservedSize: 24,
                                    getTitlesWidget: (v, _) {
                                      final idx = v.round();
                                      if (idx < 0 ||
                                          idx >= macro.yieldCurves.length) {
                                        return const SizedBox.shrink();
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          macro.yieldCurves[idx].label,
                                          style: t.micro.copyWith(
                                            color: c.textSecondary,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              lineBarsData: [
                                LineChartBarData(
                                  isCurved: true,
                                  color: c.primary,
                                  barWidth: 2.3,
                                  dotData: const FlDotData(show: false),
                                  spots: [
                                    for (var i = 0;
                                        i < macro.yieldCurves.length;
                                        i++)
                                      FlSpot(
                                        i.toDouble(),
                                        macro.yieldCurves[i].preRatePct,
                                      ),
                                  ],
                                ),
                                LineChartBarData(
                                  isCurved: true,
                                  color: c.benchmarkColor('cdi'),
                                  barWidth: 2.2,
                                  dotData: const FlDotData(show: false),
                                  spots: [
                                    for (var i = 0;
                                        i < macro.yieldCurves.length;
                                        i++)
                                      FlSpot(
                                        i.toDouble(),
                                        macro.yieldCurves[i].ipcaRealRatePct,
                                      ),
                                  ],
                                ),
                                LineChartBarData(
                                  isCurved: true,
                                  color: c.benchmarkColor('ipca'),
                                  barWidth: 1.8,
                                  dashArray: const [5, 4],
                                  dotData: const FlDotData(show: false),
                                  spots: [
                                    for (var i = 0;
                                        i < macro.yieldCurves.length;
                                        i++)
                                      FlSpot(
                                        i.toDouble(),
                                        macro.yieldCurves[i]
                                            .impliedInflationPct,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            duration: Duration.zero,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}


class _MacroRateTile extends StatelessWidget {
  const _MacroRateTile({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.micro.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: CntTheme.monoNum(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

