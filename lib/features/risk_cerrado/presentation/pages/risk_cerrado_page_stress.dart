part of 'risk_cerrado_page.dart';

class _RiskObservations extends StatelessWidget {
  const _RiskObservations({
    required this.summary,
    required this.open,
    required this.onToggle,
  });
  final RiskMetricsSummary summary;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final report = summary.report;
    final rows = report?.rows ?? const <RiskRow>[];
    String period(String? value) => CntFormat.monthKey(value ?? '—');

    String metric(RiskMetric? m, {bool percent = false}) {
      final value = PortfolioRiskMetrics.read(m);
      final text = value == null
          ? '—'
          : percent
          ? CntFormat.percent(value.toDouble(), decimals: 2)
          : CntFormat.decimal(value.toDouble(), decimals: 2);
      final n = m?.n ?? 0;
      return '$text · $n ${n == 1 ? 'mês' : 'meses'}';
    }

    return _RiskDetails(
      title: 'Amostras por classe e ativo',
      label: 'amostras',
      subtitle: report == null
          ? 'Sem série mensal verificada.'
          : '${period(report.from)} a ${period(report.through)} · ${rows.length} ${rows.length == 1 ? 'série' : 'séries'}',
      onToggle: report == null ? null : onToggle,
      open: open,
      child: !open
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Oscilação anual, retorno pelo risco (comparado ao CDI) e reação à bolsa (comparada ao Ibovespa). Cada indicador precisa de pelo menos 12 meses em comum.',
                ),
                for (final row in rows)
                  CntDataRow(
                    onTap: () => showCntRightDrawer<void>(
                      context: context,
                      title: row.key.toString(),
                      subtitle:
                          'Oscilação anual · ${metric(row.volatility, percent: true)}',
                      body: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final k in ['sharpe', 'beta'])
                            ListTile(
                              title: Text(
                                (k == 'beta'
                                        ? 'Reação à bolsa · '
                                        : 'Retorno pelo risco · ') +
                                    metric(row.metric(k)),
                              ),
                              subtitle: Text(
                                RiskMetricsSummary.sampleCaption(row.metric(k)),
                              ),
                            ),
                          if (row.scope == 'instrument')
                            for (final p
                                in (report?.pairs ?? const <RiskPair>[]).where(
                                  (p) =>
                                      p.scope == 'instrument' &&
                                      p.left != p.right &&
                                      (p.left == row.key || p.right == row.key),
                                ))
                              ListTile(
                                title: Text(
                                  'Correlação com ${p.left == row.key ? p.right : p.left} · ${metric(p.correlation)}',
                                ),
                                subtitle: Text(
                                  RiskMetricsSummary.sampleCaption(
                                    p.correlation,
                                  ),
                                ),
                              ),
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                row.key.toString(),
                                style: context.cntText.labelSemiBold,
                              ),
                              Text(
                                'Oscilação anual · ${metric(row.volatility, percent: true)}',
                                style: context.cntText.label,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 16,
                          color: context.cnt.textSecondary,
                        ),
                      ],
                    ),
                  ),
                if (report?.revision != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: SelectableText(
                      'Revisão · ${report!.revision}',
                      style: context.cntText.micro,
                    ),
                  ),
                if ((report?.omittedInstruments ?? 0) > 0)
                  Text(
                    'Limite de 20 ativos. Fora da matriz · ${report!.omittedInstruments}',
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
    Widget metric(String title, double amount, {Color? color}) => CntMetric(
      label: title,
      valueColor: color ?? c.textPrimary,
      value: CntMaskedValue(AppFormatters.brl(amount), placeholder: r'R$ •••'),
    );
    return CntSectionCard(
      embedded: true,
      title: 'Simulador de estresse',
      subtitle: 'Cenários hipotéticos sobre o saldo atual. As demais classes permanecem constantes.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final scenario in _StressScenario.values)
                CntFilterChip(
                  label: scenario.label,
                  selected: this.scenario == scenario,
                  onTap: () => onScenarioChanged(scenario),
                ),
            ],
          ),
          const SizedBox(height: 26),
          CntMetricGrid(
            minWidth: 220,
            children: [
              metric('Saldo exposto', simulation.exposed),
              metric(
                'Impacto estimado',
                simulation.impact,
                color: simulation.impact < 0 ? c.negative : null,
              ),
              metric(
                'Patrimônio pós-choque',
                simulation.projected,
                color: c.primary,
              ),
            ],
          ),
          if (totalBalanceBrl > 0) ...[
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: Row(
                children: [
                  if (fraction > 0)
                    Expanded(
                      flex: (fraction * 10000).round().clamp(1, 10000),
                      child: ColoredBox(
                        color: c.primary,
                        child: const SizedBox(height: 10),
                      ),
                    ),
                  if (fraction < 1)
                    Expanded(
                      flex: ((1 - fraction) * 10000).round().clamp(1, 10000),
                      child: ColoredBox(
                        color: c.negative,
                        child: const SizedBox(height: 10),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Saldo restante · ${CntFormat.percent(fraction * 100, decimals: 2)}   /   Perda · ${CntFormat.percent((1 - fraction) * 100, decimals: 2)}',
              style: t.label,
            ),
          ],

          const SizedBox(height: 26),
          Text('Como o cenário é calculado', style: t.bodySemiBold),
          const SizedBox(height: 6),
          Text(
            fixed
                ? 'Alta de 2 pontos percentuais nas taxas de Tesouro e renda fixa. O preço varia aproximadamente −2% × duração modificada. A duração assumida só se aplica à parcela sem duração observada.'
                : 'A queda incide igualmente sobre ações brasileiras, ETFs, FIIs, BDRs, ações dos EUA e cripto. Sem ajuste por beta ou câmbio.',
            style: t.label,
          ),
          if (fixed) ...[
            const SizedBox(height: 14),
            Text(
              'Duração assumida · ${CntFormat.decimal(duration, decimals: 1)} anos',
              style: t.labelSemiBold,
            ),
            CntSlider(
              min: 0,
              max: 10,
              divisions: 20,
              semanticFormatterCallback: (v) =>
                  '${CntFormat.decimal(v, decimals: 1)} anos',
              value: duration,
              onChanged: onDurationChanged,
            ),
            const SizedBox(height: 10),
            Text(
              simulation.exposed > 0
                  ? 'Cobertura de duração observada · ${CntFormat.percent(100 * simulation.covered / simulation.exposed, decimals: 1)}'
                  : 'Sem exposição a juros',
            ),
            if (simulation.covered > 0)
              Text(
                'Impacto na parcela coberta · ${AppFormatters.brl(simulation.observedImpact)}',
                style: t.labelSemiBold,
              ),
            for (final r in summary.report?.rates ?? const <RateExposure>[])
              _RateExposure(rate: r),
          ],
          if (simulation.exposed == 0)
            const Text('Sem posições nas classes afetadas por este cenário.'),
        ],
      ),
    );
  }
}
