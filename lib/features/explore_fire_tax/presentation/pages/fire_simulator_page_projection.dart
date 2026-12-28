part of 'fire_simulator_page.dart';

class _FireProjection extends StatelessWidget {
  const _FireProjection({
    required this.outcome,
    required this.years,
    required this.loading,
    required this.masked,
    required this.compare,
    required this.onYears,
  });

  final _FireOutcome outcome;
  final int years;
  final bool loading, masked, compare;
  final ValueChanged<int> onYears;

  @override
  Widget build(BuildContext context) => CntSectionCard(
    embedded: true,
    title: 'Projeção do patrimônio',
    subtitle: 'Escolha o prazo para comparar o saldo com o valor necessário.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        CntSegmentedTabs<int>(
          selected: years,
          expand: true,
          items: [
            for (final n in [10, 20, 30, 40]) (id: n, label: '$n anos'),
          ],
          onChanged: onYears,
        ),
        // A curva e o ano da chegada revelam o tamanho da carteira.
        if (masked && !loading)
          Text(
            'Projeção protegida. Selecione “Mostrar valores” para ver o gráfico.',
            style: context.cntText.body,
          )
        else
          CntFireProjectionChart(
            key: ValueKey(years),
            data: outcome.points,
            fireTargetBrl: outcome.neededBrl,
            isMasked: masked,
            showScenarios: compare,
            loading: loading,
          ),
      ],
    ),
  );
}
