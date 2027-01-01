part of 'dados_de_mercado_widgets.dart';

/// 4 taxas ao vivo BCB SGS + Curva de juros (`Pré`, `IPCA+`, `Inflação Implícita`)
/// para a aba Boletim Focus BCB.
class BcbMacroAndEttjSection extends StatelessWidget {
  const BcbMacroAndEttjSection({super.key});

  static final _surface = panoramaSurface(PanoramaSection.indicadores);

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
                child: macro == null
                    ? const SizedBox.shrink()
                    : _YieldCurve(macro.yieldCurves),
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
            PanoramaBlocks(
              surface: _surface,
              supportFirst: true,
              support: (id: PanoramaBlock.rates, child: indicators),
              main: (id: PanoramaBlock.curve, child: curve),
            ),
          ],
        );
      },
    );
  }
}

/// A taxa prefixada de cada prazo, com o juro real e a inflação implícita só onde
/// a fonte os trouxe. O prazo sem eles fica sem ponto, e não em zero.
class _YieldCurve extends StatelessWidget {
  const _YieldCurve(this.points);
  final List<YieldCurvePointEntity> points;

  static final _tenor = RegExp(r'^\d+\s*[ma]$', caseSensitive: false);

  /// A fonte dá o nome do contrato ("DI1F28"). O eixo mostra o prazo, e o
  /// contrato fica na leitura do ponto.
  static String _term(YieldCurvePointEntity point) {
    final label = point.label.trim();
    if (_tenor.hasMatch(label)) return label;
    return [
      point.maturityMonths < 1 ? '<1M' : '${point.maturityMonths}m',
      if (label.isNotEmpty) label,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final days = {
      for (final point in points) point.provenance['referenceDate'],
    };
    final states = {for (final point in points) point.provenance['state']};
    final sources = {
      for (final point in points)
        if (point.provenance['source'] case final String source)
          formatMarketSourceLabel(source),
    };
    // Um pregão só: a data vale para a curva inteira.
    final day = days.length == 1 ? days.single : null;
    final retained = states.contains('retained');
    final missing = points
        .where(
          (point) =>
              point.ipcaRealRatePct == null ||
              point.impliedInflationPct == null,
        )
        .length;
    return MarketSourceLine(
      [
        states.contains('reference')
            ? 'Dados ilustrativos · série de referência'
            : sources.isEmpty
            ? 'Fonte não informada'
            : sources.join(' e '),
        if (day != null && !retained) 'Ref. ${CntFormat.dateBr(day)}',
      ].join(' · '),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.cntDensity.titleGap,
        children: [
          if (retained)
            CntFreshness.stale(
              day == null ? 'a última leitura' : CntFormat.dateBr(day),
              detail: 'A fonte não respondeu. Esta é a última curva lida.',
            ),
          CntYieldCurveChart(
            data: [
              for (final point in points)
                (
                  label: day != null
                      ? _term(point)
                      : '${_term(point)} · ${CntFormat.dateBr(point.provenance['referenceDate'])}',
                  pre: point.preRatePct,
                  real: point.ipcaRealRatePct,
                  implied: point.impliedInflationPct,
                ),
            ],
          ),
          if (missing > 0)
            CntReadingWidth(
              child: Text(
                missing == points.length
                    ? 'Sem juro real e inflação implícita nesta referência.'
                    : 'Sem juro real ou inflação implícita em ${CntFormat.plural(missing, 'prazo', 'prazos')}: nesses, a linha se interrompe.',
                style: context.cntText.caption.copyWith(
                  color: context.cnt.textSecondary,
                ),
              ),
            ),
        ],
      ),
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
