part of 'dados_de_mercado_widgets.dart';

/// 4 taxas ao vivo BCB SGS + Curva de juros (`Pré`, `IPCA+`, `Inflação Implícita`)
/// para a aba Boletim Focus BCB.
class BcbMacroAndEttjSection extends StatelessWidget {
  const BcbMacroAndEttjSection({super.key});

  @override
  Widget build(BuildContext context) {
    Widget rateGrid(List<Widget> rates) => LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        if (width >= 780) {
          return CntEqualHeightRow(gap: CntSpace.x3, children: rates);
        }
        if (width < 304) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x3,
            children: rates,
          );
        }
        return Column(
          spacing: CntSpace.x3,
          children: [
            CntEqualHeightRow(
              gap: CntSpace.x3,
              children: rates.take(2).toList(),
            ),
            CntEqualHeightRow(
              gap: CntSpace.x3,
              children: rates.skip(2).toList(),
            ),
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
                ? CntFormat.missing
                : '${CntFormat.percent(rates.selicPct!)} a.a.',
          ),
          _MacroRateTile(
            label: 'CDI ao ano',
            source: macro?.rateSources['cdiPct'],
            value: rates == null
                ? null
                : rates.cdiPct == null
                ? CntFormat.missing
                : '${CntFormat.percent(rates.cdiPct!)} a.a.',
          ),
          _MacroRateTile(
            label: 'IPCA 12 meses',
            source: macro?.rateSources['ipca12mPct'],
            value: rates == null
                ? null
                : rates.ipca12mPct == null
                ? CntFormat.missing
                : CntFormat.percent(rates.ipca12mPct!),
          ),
          _MacroRateTile(
            label: 'Dólar (Banco Central)',
            source: macro?.rateSources['usdBrl'],
            value: rates == null
                ? null
                : rates.usdBrl == null
                ? CntFormat.missing
                : AppFormatters.brl(rates.usdBrl!),
          ),
        ];

        final indicators = CntSectionCard(
          embedded: true,
          title: 'Indicadores macroeconômicos',
          minInlineWidth: CntPageScaffold.asideMax,
          action: CntButton.ghost(
            label: 'Atualizar taxas',
            icon: CntIcons.refresh,
            size: CntControlSize.sm,
            onPressed: state.waitingFor(MarketSection.macro)
                ? null
                : () => context.read<MarketSeriesBloc>().add(
                    const MarketSeriesRequested(MarketSection.macro),
                  ),
          ),
          child: MarketSourceLine(
            macro == null
                ? 'Consultando taxas e curva de juros…'
                : macro.source == 'reference'
                ? 'Dados ilustrativos · série de referência'
                : '${formatMarketSourceLabel(macro.source)}${macro.referenceDate.isNotEmpty ? ' · Ref. ${CntFormat.dateBr(macro.referenceDate)}' : ''} · Pode incluir valores de referência',
            child: rateGrid(rateCards),
          ),
        );
        final curve = macro == null || macro.yieldCurves.isNotEmpty
            ? CntSectionCard(
                embedded: true,
                title: 'Curva de juros',
                loadingPlaceholder: macro == null
                    ? const CntBone(1, 260)
                    : null,
                child: MarketSourceLine(
                  'Prefixado, juro real e inflação implícita · pode incluir valores de referência',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (macro != null)
                        CntYieldCurveChart(
                          data: [
                            for (final point in macro.yieldCurves)
                              (
                                label:
                                    "${point.label} · ${point.provenance['referenceDate'] == null ? CntFormat.missing : CntFormat.dateBr(point.provenance['referenceDate'])}",
                                pre: point.preRatePct,
                                real: point.ipcaRealRatePct,
                                implied: point.impliedInflationPct,
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              )
            : const CntEmptyState(
                kind: CntEmptyKind.unavailable,
                title: 'Curva de juros indisponível',
                message: 'A fonte não trouxe a curva para esta referência.',
              );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.waitingFor(MarketSection.macro))
              const CntRefreshMark()
            else if (state.macroFailed)
              Padding(
                padding: EdgeInsets.only(bottom: context.cntDensity.titleGap),
                child: CntLoadFailure(
                  subject: 'as taxas oficiais',
                  stale: true,
                  staleSince: marketReadAt(macro?.updatedAt ?? ''),
                  onRetry: () => context.read<MarketSeriesBloc>().add(
                    const MarketSeriesRequested(MarketSection.macro),
                  ),
                ),
              ),
            PanoramaSplit(supportFirst: true, support: indicators, main: curve),
          ],
        );
      },
    );
  }
}

class _MacroRateTile extends StatelessWidget {
  const _MacroRateTile({required this.label, required this.value, this.source});

  final String label;
  final String? value;
  final Object? source;

  @override
  Widget build(BuildContext context) => CntKpiCard(
    tone: CntCardTone.inset,
    label: label,
    value: value == null ? null : Text(value!),
    caption: switch (source) {
      final Map<dynamic, dynamic> data => _freshness(data),
      _ => null,
    },
  );

  /// De quando é a taxa. A fonte fica no tooltip.
  static CntFreshness _freshness(Map<dynamic, dynamic> data) {
    final detail =
        'Fonte: ${formatMarketSourceLabel('${data['source'] ?? ''}')}';
    return data['state'] == 'stale' && data['referenceDate'] != null
        ? CntFreshness.stale(
            CntFormat.dateBr(data['referenceDate']),
            detail: detail,
          )
        : CntFreshness.delayed(formatRateSource(data), detail: detail);
  }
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
