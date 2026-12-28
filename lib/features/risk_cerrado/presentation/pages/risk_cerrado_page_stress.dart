part of 'risk_cerrado_page.dart';

class _RiskObservations extends StatelessWidget {
  const _RiskObservations({required this.summary});
  final RiskMetricsSummary summary;

  @override
  Widget build(BuildContext context) {
    final report = summary.report;
    final rows = report?.rows ?? const <RiskRow>[];
    String period(String? value) =>
        CntFormat.monthKey(value ?? CntFormat.missing);

    String metric(RiskMetric? m, {bool percent = false}) {
      final value = PortfolioRiskMetrics.read(m);
      final text = value == null
          ? CntFormat.missing
          : percent
          ? CntFormat.percent(value.toDouble(), decimals: 2)
          : CntFormat.decimal(value.toDouble(), decimals: 2);
      final n = m?.n ?? 0;
      return '$text · ${CntFormat.plural(n, 'mês', 'meses')}';
    }

    void open(RiskRow row) {
      final samples = [
        for (final k in ['sharpe', 'beta'])
          (
            title:
                (k == 'beta' ? 'Reação à bolsa · ' : 'Retorno pelo risco · ') +
                metric(row.metric(k)),
            note: RiskMetricsSummary.sampleCaption(row.metric(k)),
          ),
        if (row.scope == 'instrument')
          for (final p in (report?.pairs ?? const <RiskPair>[]).where(
            (p) =>
                p.scope == 'instrument' &&
                p.left != p.right &&
                (p.left == row.key || p.right == row.key),
          ))
            (
              title:
                  'Correlação com ${p.left == row.key ? p.right : p.left} · ${metric(p.correlation)}',
              note: RiskMetricsSummary.sampleCaption(p.correlation),
            ),
      ];
      showCntRightDrawer<void>(
        context: context,
        title: row.key.toString(),
        subtitle: 'Oscilação anual · ${metric(row.volatility, percent: true)}',
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, sample) in samples.indexed)
              CntDataRow(
                divider: i < samples.length - 1,
                child: CntRecord(
                  title: Text(sample.title),
                  subtitle: Text(sample.note),
                ),
              ),
          ],
        ),
      );
    }

    final t = context.cntText;
    final series = CntFormat.plural(rows.length, 'série', 'séries');
    return CntSectionCard(
      title: 'Amostras por classe e ativo',
      collapsible: report != null,
      initiallyExpanded: false,
      rememberAs: 'risco-amostras',
      subtitle: report == null
          ? 'Sem série mensal verificada.'
          : '${period(report.from)} a ${period(report.through)} · $series',
      child: report == null
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x3,
              children: [
                Text(
                  'Oscilação anual, retorno pelo risco (comparado ao CDI) e reação à bolsa (comparada ao Ibovespa). Cada indicador precisa de pelo menos 12 meses em comum.',
                  style: t.label,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, row) in rows.indexed)
                      CntDataRow(
                        divider: i < rows.length - 1,
                        onTap: () => open(row),
                        child: CntRecord(
                          title: Text(row.key.toString()),
                          subtitle: Text(
                            'Oscilação anual · ${metric(row.volatility, percent: true)}',
                          ),
                          trailing: const CntIcon(
                            LucideIcons.chevronRight,
                            size: CntIconSize.sm,
                            tone: CntTone.neutral,
                          ),
                        ),
                      ),
                  ],
                ),
                if (report.revision != null)
                  SelectableText(
                    'Revisão · ${report.revision}',
                    style: t.caption,
                  ),
                if ((report.omittedInstruments ?? 0) > 0)
                  Text(
                    'Limite de 20 ativos. Fora da matriz · ${report.omittedInstruments}',
                    style: t.label,
                  ),
              ],
            ),
    );
  }
}

class _StressTestCard extends StatelessWidget {
  const _StressTestCard({
    required this.summary,
    required this.totalBalanceBrl,
    required this.scenario,
    required this.duration,
    required this.onScenarioChanged,
    required this.onDurationChanged,
  });
  final RiskMetricsSummary summary;
  final double totalBalanceBrl, duration;
  final _StressScenario scenario;
  final ValueChanged<_StressScenario> onScenarioChanged;
  final ValueChanged<double> onDurationChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final fixed = scenario == _StressScenario.selicShock;
    final simulation = RiskCerradoService.simulate(
      rows: summary.cerradoAllocations,
      total: totalBalanceBrl,
      equityShock: scenario.equityShock,
      duration: fixed ? duration : null,
      rates: summary.report?.rates ?? const [],
    );
    final fraction = totalBalanceBrl > 0
        ? simulation.projected / totalBalanceBrl
        : 0.0;
    Widget metric(String title, double amount, {CntTone? tone}) => CntMetric(
      label: title,
      valueTone: tone,
      value: CntAmount(amount, tone: tone == CntTone.negative),
    );
    final rates = summary.report?.rates ?? const <RateExposure>[];
    return CntSectionCard(
      title: 'Simulador de estresse',
      subtitle: 'Cenários hipotéticos sobre o saldo atual. As demais classes permanecem constantes.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x6,
        children: [
          CntChoiceChips<_StressScenario>(
            label: 'Cenário',
            value: scenario,
            options: {for (final s in _StressScenario.values) s: s.label},
            onChanged: onScenarioChanged,
          ),
          if (fixed)
            CntSliderField(
              label: 'Duração assumida',
              min: 0,
              max: 10,
              divisions: 20,
              value: duration,
              format: (v) => '${CntFormat.decimal(v, decimals: 1)} anos',
              onChangeEnd: onDurationChanged,
            ),
          CntStatStrip(
            minItemWidth: 200,
            children: [
              metric('Saldo exposto', simulation.exposed),
              metric(
                'Impacto estimado',
                simulation.impact,
                tone: simulation.impact < 0 ? CntTone.negative : null,
              ),
              metric('Patrimônio pós-choque', simulation.projected),
            ],
          ),
          if (simulation.exposed == 0)
            const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              size: CntStateSize.inline,
              title: 'Sem posições nas classes afetadas por este cenário',
            )
          else if (totalBalanceBrl > 0)
            CntSplitBar(
              private: false,
              parts: [
                CntSplitPart(
                  label: 'Saldo restante',
                  value: fraction,
                  color: c.primary,
                  text: CntFormat.percent(fraction * 100, decimals: 2),
                ),
                CntSplitPart(
                  label: 'Perda',
                  value: math.max(0, 1 - fraction),
                  color: c.negative,
                  text: CntFormat.percent((1 - fraction) * 100, decimals: 2),
                ),
              ],
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x1_5,
            children: [
              Text('Como o cenário é calculado', style: t.bodyStrong),
              Text(
                fixed
                    ? 'Alta de 2 pontos percentuais nas taxas de Tesouro e renda fixa. O preço varia aproximadamente −2% × duração modificada. A duração assumida só se aplica à parcela sem duração observada.'
                    : 'A queda incide igualmente sobre ações brasileiras, ETFs, FIIs, BDRs, ações dos EUA e cripto. Sem ajuste por beta ou câmbio.',
                style: t.label,
              ),
            ],
          ),
          if (fixed)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CntKeyValueList(
                  children: [
                    CntKeyValue(
                      label: 'Cobertura de duração observada',
                      value: Text(
                        simulation.exposed > 0
                            ? CntFormat.percent(
                                100 * simulation.covered / simulation.exposed,
                                decimals: 1,
                              )
                            : 'Sem exposição a juros',
                      ),
                    ),
                    if (simulation.covered > 0)
                      CntKeyValue(
                        label: 'Impacto na parcela coberta',
                        value: CntAmount(simulation.observedImpact),
                      ),
                  ],
                ),
                for (final (i, rate) in rates.indexed)
                  CntDataRow(
                    divider: i < rates.length - 1,
                    child: CntRecord(
                      title: Text(rate.key.toString()),
                      subtitle: Text(_rateDetails(rate)),
                      trailing:
                          rate.duration != null && rate.impact200Bp != null
                          ? Text(
                              'Choque de +2 p.p. · ${CntFormat.percent(-2 * rate.duration!, decimals: 2)}',
                            )
                          : null,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

String _rateDetails(RateExposure rate) {
  final indexer = rate.indexer;
  final curve = YieldCurveType.values
      .where((type) => type.contractValue == indexer)
      .firstOrNull;
  final duration = rate.duration;
  return [
    curve?.label ?? indexer ?? 'Indexador não informado',
    if (rate.maturity != null)
      'Vencimento em ${CntFormat.dateBr(rate.maturity!)}'
    else
      'Vencimento não informado',
    if (duration != null)
      'Duração de ${CntFormat.decimal(duration, decimals: 2)} anos'
    else
      'Sem duração observada',
    ?rate.vertex,
    ?rate.source,
  ].join(' · ');
}
