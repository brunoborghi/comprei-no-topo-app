part of 'fire_simulator_page.dart';

class _FireResult extends StatelessWidget {
  const _FireResult({required this.outcome, required this.loading});

  final _FireOutcome outcome;
  final bool loading;

  @override
  Widget build(BuildContext context) => CntSectionCard(
    embedded: true,
    title: 'Resultado em ${outcome.lastYear}',
    subtitle: 'Estimativa',
    child: CntStatStrip(
      minItemWidth: 200,
      maxItemWidth: CntStatStrip.itemMax,
      children: [
        for (final scenario in outcome.scenarios)
          CntMetric(
            label: '${scenario.name} · ${scenario.rate}',
            value: loading ? null : CntAmount(scenario.balanceBrl),
            caption: loading ? null : _FireDeadline(scenario.deadline),
          ),
      ],
    ),
  );
}

class _FireComposition extends StatelessWidget {
  const _FireComposition({
    required this.outcome,
    required this.loading,
    required this.masked,
  });

  final _FireOutcome outcome;
  final bool loading, masked;

  static const _title = 'Composição do saldo · cenário base';

  @override
  Widget build(BuildContext context) => CntSectionCard(
    embedded: true,
    title: _title,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        CntWaterfall(
          title: _title,
          masked: masked,
          loading: loading,
          steps: [
            CntWaterfallStep('Saldo inicial', outcome.startBrl),
            CntWaterfallStep('Aportes', outcome.investedBrl),
            CntWaterfallStep('Rendimento', outcome.yieldBrl),
            CntWaterfallStep.total('Saldo em ${outcome.lastYear}'),
          ],
        ),
        Wrap(
          spacing: CntSpace.x2,
          children: [
            CntButton.ghost(
              label: 'Cenários',
              icon: LucideIcons.circleQuestionMark,
              size: CntControlSize.sm,
              onPressed: () => showCntTermHelp(context, CntTerm.cenarios),
            ),
            CntButton.ghost(
              label: 'Premissas do cálculo',
              icon: LucideIcons.info,
              size: CntControlSize.sm,
              onPressed: () => showCntRightDrawer<void>(
                context: context,
                title: 'Premissas do cálculo',
                body: const _FirePremises(),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _FirePremises extends StatelessWidget {
  const _FirePremises();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x4,
    children: [
      CntKeyValueList(
        children: [
          for (final (label, value) in const [
            ('Patrimônio alvo', 'Renda mensal × 12 ÷ taxa de retirada'),
            ('Renda passiva estimada', 'Saldo final × taxa de retirada ÷ 12'),
            ('Valores', 'De hoje, descontada a inflação'),
            ('Retorno', 'Taxa mensal equivalente ao retorno real anual'),
            ('Aporte', 'No fim de cada mês'),
            ('Gráfico', 'Um ponto por ano'),
            ('Prazo', 'Calculado mês a mês'),
            ('Cenários', 'Retorno 2 p.p. abaixo e acima do base'),
          ])
            CntKeyValue(
              label: label,
              value: Text(value),
              kind: CntKeyValueKind.stacked,
            ),
        ],
      ),
      CntReadingWidth(
        child: Text(
          'O saldo continua crescendo depois de alcançar o patrimônio alvo. Não há saques, impostos, custos ou variação das taxas ao longo do tempo. A simulação não garante renda nem mede a duração do patrimônio após as retiradas.',
          style: context.cntText.body,
        ),
      ),
    ],
  );
}
