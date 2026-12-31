part of 'risk_cerrado_page.dart';

class _RiskObservations extends StatelessWidget {
  const _RiskObservations({required this.summary, required this.open});
  final RiskMetricsSummary summary;

  /// Sempre à vista, sem abrir e fechar.
  final bool open;

  @override
  Widget build(BuildContext context) {
    final report = summary.report;
    final rows = report?.rows ?? const <RiskRow>[];
    String period(String? value) =>
        CntFormat.monthKey(value ?? CntFormat.missing);

    String number(RiskMetric? m, {bool percent = false}) {
      final value = PortfolioRiskMetrics.read(m);
      return value == null
          ? CntFormat.missing
          : percent
          ? CntFormat.percent(value.toDouble(), decimals: 2)
          : CntFormat.decimal(value.toDouble(), decimals: 2);
    }

    String months(RiskMetric? m) => [
      CntFormat.plural(m?.n ?? 0, 'mês', 'meses'),
      if (m?.estimatedN case final count? when count > 0)
        CntFormat.plural(count, 'estimado', 'estimados'),
    ].join(' · ');
    String metric(RiskMetric? m, {bool percent = false}) =>
        '${number(m, percent: percent)} · ${months(m)}';

    void open(RiskRow row) {
      final samples = [
        for (final k in ['sharpe', 'beta'])
          (
            title:
                '${(k == 'beta' ? CntTerm.reacaoBolsa : CntTerm.retornoPeloRisco).label} · ${metric(row.metric(k))}',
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
        subtitle:
            '${CntTerm.oscilacao.label} · ${metric(row.volatility, percent: true)}',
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

    if (report == null) {
      return const CntSectionCard(
        title: 'Amostras por classe e ativo',
        child: CntEmptyState(
          kind: CntEmptyKind.unavailable,
          size: CntStateSize.inline,
          title: 'Sem série mensal verificada',
        ),
      );
    }
    final t = context.cntText;
    final series = CntFormat.plural(rows.length, 'série', 'séries');
    Widget list(BuildContext context, BoxConstraints box) {
      final wide = box.maxWidth >= MediaQuery.textScalerOf(context).scale(860);
      return CntPagedList<RiskRow>(
        items: rows,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        header: wide
            ? CntTableHeader(
                child: _sampleColumns(
                  name: const Text('Classe ou ativo'),
                  volatility: Text(CntTerm.oscilacao.label),
                  sharpe: Text(CntTerm.retornoPeloRisco.label),
                  beta: Text(CntTerm.reacaoBolsa.label),
                  months: const Text('Amostra'),
                ),
              )
            : null,
        itemBuilder: (_, row, i) {
          final name = Text(row.key.toString());
          return CntDataRow(
            divider: i < rows.length - 1,
            onTap: () => open(row),
            arrow: false,
            child: wide
                ? DefaultTextStyle.merge(
                    style: t.body,
                    child: _sampleColumns(
                      name: DefaultTextStyle.merge(
                        style: t.bodyStrong,
                        child: name,
                      ),
                      volatility: Text(number(row.volatility, percent: true)),
                      sharpe: Text(number(row.metric('sharpe'))),
                      beta: Text(number(row.metric('beta'))),
                      months: Text(months(row.volatility)),
                      action: const _OpenMark(),
                    ),
                  )
                : CntRecord(
                    title: name,
                    subtitle: Text(
                      '${CntTerm.oscilacao.label} · ${metric(row.volatility, percent: true)}',
                    ),
                    trailing: const _OpenMark(),
                  ),
          );
        },
      );
    }

    return CntSectionCard(
      title: 'Amostras por classe e ativo',
      collapsible: !this.open,
      initiallyExpanded: false,
      rememberAs: 'risco-amostras',
      subtitle: '${period(report.from)} a ${period(report.through)} · $series',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          CntReadingWidth(
            child: Text(
              'Sharpe contra o CDI e Beta contra o Ibovespa, com 12 meses em comum ou mais.',
              style: t.label,
            ),
          ),
          LayoutBuilder(builder: list),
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

class _OpenMark extends StatelessWidget {
  const _OpenMark();

  @override
  Widget build(BuildContext context) => const CntIcon(
    LucideIcons.chevronRight,
    size: CntIconSize.sm,
    tone: CntTone.neutral,
  );
}

/// Colunas da tabela de amostras.
Widget _sampleColumns({
  required Widget name,
  required Widget volatility,
  required Widget sharpe,
  required Widget beta,
  required Widget months,
  Widget? action,
}) {
  Widget end(Widget child) => Expanded(
    flex: 2,
    child: Align(alignment: Alignment.centerRight, child: child),
  );
  return Row(
    spacing: CntSpace.x5,
    children: [
      Expanded(flex: 3, child: name),
      end(volatility),
      end(sharpe),
      end(beta),
      end(months),
      SizedBox(width: CntSize.iconSm, child: action),
    ],
  );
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
    final exposed = simulation.exposed > 0;
    Widget metric(
      String title,
      double amount, {
      CntTone? tone,
      Widget? caption,
    }) => CntMetric(
      label: title,
      valueTone: tone,
      value: CntAmount(amount, tone: tone == CntTone.negative),
      caption: caption,
    );
    final rates = summary.report?.rates ?? const <RateExposure>[];
    final result = Column(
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
        // Sem exposição não há resultado: só o motivo.
        if (!exposed)
          const CntEmptyState(
            kind: CntEmptyKind.unavailable,
            size: CntStateSize.inline,
            title: 'Sem posições nas classes afetadas por este cenário',
          )
        else ...[
          CntStatStrip(
            minItemWidth: 200,
            maxItemWidth: CntStatStrip.itemMax,
            children: [
              metric('Patrimônio pós-choque', simulation.projected),
              metric(
                'Impacto estimado',
                simulation.impact,
                tone: simulation.impact < 0 ? CntTone.negative : null,
                caption: fraction < 1 && totalBalanceBrl > 0
                    ? Text(
                        '${CntFormat.percent((fraction - 1) * 100, decimals: 2)} da carteira',
                      )
                    : null,
              ),
              metric('Saldo exposto', simulation.exposed),
            ],
          ),
          if (totalBalanceBrl > 0)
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
        ],
        if (fixed && rates.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, rate) in rates.indexed)
                CntDataRow(
                  divider: i < rates.length - 1,
                  child: CntRecord(
                    title: Text(rate.key.toString()),
                    subtitle: Text(_rateDetails(rate)),
                    trailing: rate.duration != null && rate.impact200Bp != null
                        ? Text(
                            'Choque de +2 p.p. · ${CntFormat.percent(-2 * rate.duration!, decimals: 2)}',
                          )
                        : null,
                  ),
                ),
            ],
          ),
      ],
    );
    final method = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x5,
      children: [
        CntReadingWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x1_5,
            children: [
              Text('Metodologia', style: t.bodyStrong),
              Text(
                fixed
                    ? 'Alta de 2 pontos percentuais nas taxas de Tesouro e renda fixa. O preço varia aproximadamente −2% × duração modificada. A duração assumida só se aplica à parcela sem duração observada.'
                    : 'A queda incide igualmente sobre ações brasileiras, ETFs, FIIs, fundos listados, BDRs, ações dos EUA e cripto. Sem ajuste por beta ou câmbio.',
                style: t.label,
              ),
            ],
          ),
        ),
        if (fixed && exposed)
          CntKeyValueList(
            children: [
              CntKeyValue(
                label: 'Cobertura de duração observada',
                value: Text(
                  CntFormat.percent(
                    100 * simulation.covered / simulation.exposed,
                    decimals: 1,
                  ),
                ),
              ),
              if (simulation.covered > 0)
                CntKeyValue(
                  label: 'Impacto na parcela coberta',
                  value: CntAmount(simulation.observedImpact),
                ),
            ],
          ),
      ],
    );
    return CntSectionCard(
      title: 'Simulador de estresse',
      subtitle: 'Cenários hipotéticos sobre o saldo atual. As demais classes não mudam.',
      child: LayoutBuilder(
        builder: (context, box) {
          // A coluna estreita é um terço, com o mínimo da coluna lateral.
          final beside =
              box.maxWidth >=
              MediaQuery.textScalerOf(context)
                  .scale(CntPageScaffold.asideMin * 3 + CntSpace.x8);
          Widget part(int flex, Widget child) => Flexible(
            flex: beside ? flex : 0,
            fit: beside ? FlexFit.tight : FlexFit.loose,
            child: child,
          );
          // A mesma árvore nas duas formas: a duração em ajuste não se perde.
          return Flex(
            direction: beside ? Axis.horizontal : Axis.vertical,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: beside
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.stretch,
            spacing: beside ? CntSpace.x8 : CntSpace.x6,
            children: [part(2, result), part(1, method)],
          );
        },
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
