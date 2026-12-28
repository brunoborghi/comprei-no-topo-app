part of 'fire_simulator_page.dart';

class _FireIncome extends StatelessWidget {
  const _FireIncome(this.income);

  final FireIncome? income;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final income = this.income;
    final received = income?.receivedBrl, announced = income?.announcedBrl;
    final taxes = income?.estimatedTaxCount;
    return CntSectionCard(
      embedded: true,
      title: 'Renda da carteira',
      subtitle: received == null && announced == null
          ? 'Proventos indisponíveis'
          : income?.complete != true || received == null || announced == null
          ? 'Estimado · cobertura parcial'
          : taxes != null && taxes > 0
          ? 'Estimado · impostos previstos'
          : 'Cobertura completa',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          CntStatStrip(
            children: [
              for (final (label, value) in [
                ('Recebido em 12 meses', received),
                ('Anunciado a receber', announced),
              ])
                CntMetric(
                  label: label,
                  value: value == null
                      ? const Text('Indisponível')
                      : CntAmount(value),
                ),
            ],
          ),
          Text(
            'O histórico considera o direito de cada pagamento. Valores anunciados não entram no saldo inicial.',
            style: t.caption,
          ),
          Wrap(
            spacing: CntSpace.x2,
            children: [
              CntActionLink(
                label: 'Ver proventos',
                onTap: () => context.go(AppDestination.proventos.path),
              ),
              if (income != null)
                CntButton.ghost(
                  label: 'Detalhes dos proventos',
                  icon: LucideIcons.info,
                  size: CntControlSize.sm,
                  onPressed: () => showCntRightDrawer<void>(
                    context: context,
                    title: 'Detalhes dos proventos',
                    body: Text(_details(income), style: t.body),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _details(FireIncome income) => [
    if (income.fromExclusive != null && income.through != null)
      '${income.fromExclusive} a ${income.through}',
    if (income.origins.isNotEmpty) 'Fontes · ${income.origins.join(', ')}',
    if (income.unresolved != null) 'Pendências · ${income.unresolved}',
    if (income.estimatedTaxCount case final count?)
      'Imposto estimado em $count parcelas',
    for (final ref in income.fxReferences) 'Câmbio · $ref',
    'Os valores anunciados são separados dos recebidos.',
  ].join('\n');
}
