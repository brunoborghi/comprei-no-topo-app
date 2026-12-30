part of 'fire_simulator_page.dart';

class _FireIncome extends StatelessWidget {
  const _FireIncome(this.income, {required this.loading});

  final FireIncome? income;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final income = this.income;
    final received = income?.receivedBrl, announced = income?.announcedBrl;
    final taxes = income?.estimatedTaxCount;
    return CntSectionCard(
      embedded: true,
      title: 'Renda da carteira',
      subtitle: loading
          ? null
          : received == null && announced == null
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
            maxItemWidth: CntStatStrip.itemMax,
            children: [
              for (final (label, value) in [
                ('Recebido em 12 meses', received),
                ('A receber', announced),
              ])
                CntMetric(
                  label: label,
                  value: loading
                      ? null
                      : value == null
                      ? const Text('Indisponível')
                      : CntAmount(value),
                ),
            ],
          ),
          Text(
            'Proventos a receber não entram no saldo inicial.',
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
                    body: _FireIncomeDetails(income),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FireIncomeDetails extends StatelessWidget {
  const _FireIncomeDetails(this.income);

  final FireIncome income;

  @override
  Widget build(BuildContext context) {
    final FireIncome(:fromExclusive, :through, :origins, :unresolved) = income;
    final rows = [
      if (fromExclusive != null && through != null)
        (
          'Período',
          '${CntFormat.dateBr(fromExclusive)} a ${CntFormat.dateBr(through)}',
        ),
      if (origins.isNotEmpty) ('Fontes', origins.join(', ')),
      if (unresolved != null) ('Pendências', '$unresolved'),
      if (income.estimatedTaxCount case final count?)
        (
          'Imposto estimado',
          'Em ${CntFormat.plural(count, 'parcela', 'parcelas')}',
        ),
      for (final reference in income.fxReferences) ('Câmbio', reference),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        if (rows.isNotEmpty)
          CntKeyValueList(
            children: [
              for (final (label, value) in rows)
                CntKeyValue(label: label, value: Text(value)),
            ],
          ),
        Text(
          'Os valores a receber são separados dos recebidos.',
          style: context.cntText.body,
        ),
      ],
    );
  }
}
