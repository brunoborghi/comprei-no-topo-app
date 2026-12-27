part of 'dados_de_mercado_widgets.dart';

/// 4 taxas ao vivo BCB SGS + Curva de Juros ETTJ (`Pré`, `IPCA+`, `Inflação Implícita`)
/// para a aba Boletim Focus BCB.
class BcbMacroAndEttjSection extends StatelessWidget {
  const BcbMacroAndEttjSection({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    Widget rateGrid(List<Widget> rates) => LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        if (width >= 780) return CntEqualHeightRow(gap: 20, children: rates);
        if (width < 304) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 18,
            children: rates,
          );
        }
        return Column(
          spacing: 18,
          children: [
            CntEqualHeightRow(gap: 12, children: rates.take(2).toList()),
            CntEqualHeightRow(gap: 12, children: rates.skip(2).toList()),
          ],
        );
      },
    );
    return BlocBuilder<MarketSeriesBloc, MarketSeriesState>(
      builder: (context, state) {
        final macro = state.macro;
        if (macro == null && !state.waitingFor(MarketSection.macro)) {
          return CntLoadFailure(
            subject: 'as taxas oficiais',
            onRetry: () => context.read<MarketSeriesBloc>().add(
              const MarketSeriesRequested(MarketSection.macro),
            ),
          );
        }

        final rates = macro?.currentRates;
        final rateCards = [
          _MacroRateTile(
            label: 'Meta Selic',
            source: macro?.rateSources['selicPct'],
            value: rates == null
                ? null
                : rates.selicPct == null
                ? 'N/D'
                : '${rates.selicPct!.toStringAsFixed(2).replaceAll('.', ',')}% a.a.',
            accent: c.primary,
          ),
          _MacroRateTile(
            label: 'CDI Anualizado',
            source: macro?.rateSources['cdiPct'],
            value: rates == null
                ? null
                : rates.cdiPct == null
                ? 'N/D'
                : '${rates.cdiPct!.toStringAsFixed(2).replaceAll('.', ',')}% a.a.',
            accent: c.benchmarkColor('cdi'),
          ),
          _MacroRateTile(
            label: 'IPCA 12 meses',
            source: macro?.rateSources['ipca12mPct'],
            value: rates == null
                ? null
                : rates.ipca12mPct == null
                ? 'N/D'
                : '${rates.ipca12mPct!.toStringAsFixed(2).replaceAll('.', ',')}%',
            accent: c.benchmarkColor('ipca'),
          ),
          _MacroRateTile(
            label: 'Dólar PTAX',
            source: macro?.rateSources['usdBrl'],
            value: rates == null
                ? null
                : rates.usdBrl == null
                ? 'N/D'
                : AppFormatters.brl(rates.usdBrl!),
            accent: c.benchmarkColor('sp500'),
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.waitingFor(MarketSection.macro))
              const CntRefreshMark()
            else if (state.macroFailed)
              CntLoadFailure(
                subject: 'as taxas oficiais',
                stale: true,
                onRetry: () => context.read<MarketSeriesBloc>().add(
                  const MarketSeriesRequested(MarketSection.macro),
                ),
              ),
            CntSectionCard(
              embedded: true,
              title: 'Indicadores macroeconômicos',
              subtitle: macro == null
                  ? 'Consultando taxas e curva de juros…'
                  : macro.source == 'reference'
                  ? 'Dados ilustrativos · série de referência'
                  : '${formatMarketSourceLabel(macro.source)}${macro.referenceDate.isNotEmpty ? ' · Ref. ${CntFormat.dateBr(macro.referenceDate)}' : ''} · Pode incluir valores de referência',
              action: TextButton.icon(
                onPressed: state.waitingFor(MarketSection.macro)
                    ? null
                    : () => context.read<MarketSeriesBloc>().add(
                        const MarketSeriesRequested(MarketSection.macro),
                      ),
                icon: const Icon(LucideIcons.refreshCw, size: 14),
                label: const Text('Atualizar taxas'),
              ),
              child: rateGrid(rateCards),
            ),
            if (macro == null || macro.yieldCurves.isNotEmpty) ...[
              const SizedBox(height: 28),
              CntSectionCard(
                embedded: true,
                title: 'Curva de Juros ETTJ',
                subtitle: 'Prefixado, juro real e inflação implícita por prazo. A curva pode incluir valores de referência.',
                loadingPlaceholder: macro == null
                    ? const CntBone(1, 260)
                    : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (macro != null)
                      CntYieldCurveChart(
                        data: [
                          for (final point in macro.yieldCurves)
                            (
                              label:
                                  "${point.label} · ${point.provenance['referenceDate'] ?? 'N/D'}",
                              pre: point.preRatePct,
                              real: point.ipcaRealRatePct,
                              implied: point.impliedInflationPct,
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ] else
              const Padding(
                padding: EdgeInsets.only(top: 14),
                child: Text(
                  'Curva de juros indisponível para esta referência.',
                ),
              ),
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
    this.source,
  });

  final String label;
  final String? value;
  final Color accent;
  final Object? source;

  @override
  Widget build(BuildContext context) => CntMetric(
    label: label,
    valueColor: accent,
    value: value == null ? null : Text(value!),
    caption: switch (source) {
      final Map data => Tooltip(
        message: "Fonte: ${data['source'] ?? 'não informada'}",
        child: Text(formatRateSource(data)),
      ),
      _ => null,
    },
  );
}

String formatRateSource(Map<dynamic, dynamic> data) {
  final quality = switch (data['state']) {
    'observed' => 'Observado',
    'stale' => 'Desatualizado',
    'reference' => 'Referência',
    'missing' || 'unavailable' => 'Indisponível',
    'estimated' => 'Estimado',
    _ => 'Sem confirmação',
  };
  return [
    quality,
    if (data['referenceDate'] != null) CntFormat.dateBr(data['referenceDate']),
  ].join(' · ');
}
