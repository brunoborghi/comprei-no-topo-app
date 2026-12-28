part of 'fire_simulator_page.dart';

class _FireResult extends StatelessWidget {
  const _FireResult({required this.outcome, required this.masked});

  final _FireOutcome outcome;
  final bool masked;

  @override
  Widget build(BuildContext context) => CntSectionCard(
    embedded: true,
    title: 'Resultado em ${outcome.lastYear}',
    subtitle: 'Estimativa',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntStatStrip(
          minItemWidth: 200,
          children: [
            for (final scenario in outcome.scenarios)
              CntMetric(
                label: '${scenario.name} · ${scenario.rate}',
                value: CntAmount(scenario.balanceBrl),
                caption: _FireDeadline(scenario.deadline),
              ),
          ],
        ),
        const SizedBox(height: CntSpace.x8),
        Semantics(
          header: true,
          child: Text(_origin, style: context.cntText.bodyStrong),
        ),
        const SizedBox(height: CntSpace.x3),
        CntWaterfall(
          title: _origin,
          masked: masked,
          steps: [
            CntWaterfallStep('Saldo inicial', outcome.startBrl),
            CntWaterfallStep('Aportes', outcome.investedBrl),
            CntWaterfallStep('Rendimento', outcome.yieldBrl),
            CntWaterfallStep.total('Saldo em ${outcome.lastYear}'),
          ],
        ),
        const SizedBox(height: CntSpace.x3),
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
                body: Text(_premises, style: context.cntText.body),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  static const _origin = 'Composição do saldo · cenário base';

  static const _premises =
      'Patrimônio alvo = renda mensal × 12 ÷ taxa de retirada. A renda passiva estimada aplica a mesma taxa ao saldo final e divide por 12.\n\nOs valores são de hoje. O retorno real anual vira uma taxa mensal equivalente. O aporte entra no fim de cada mês. O gráfico mostra um ponto por ano e o prazo é calculado mês a mês.\n\nOs cenários variam o retorno em 2 pontos percentuais. O saldo continua crescendo depois de alcançar o patrimônio alvo. Não há saques, impostos, custos ou variação das taxas ao longo do tempo. A simulação não garante renda nem mede a duração do patrimônio após as retiradas.';
}
