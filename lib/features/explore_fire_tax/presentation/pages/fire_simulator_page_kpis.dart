part of 'fire_simulator_page.dart';

typedef FireKpis = ({
  double fireNumberBrl,
  double progressPct,
  String optimisticTimeLabel,
  String? optimisticMonth,
  double finalMonthlyIncome,
});

class FireKpiStrip extends StatelessWidget {
  const FireKpiStrip({super.key, this.data, this.years = 30});

  final int years;

  /// Nulo enquanto a carteira carrega.
  final FireKpis? data;

  static const _itemMin = 200.0;

  @override
  Widget build(BuildContext context) {
    final data = this.data;
    final phone = context.arrangeForm == CntLayoutForm.phone;
    final items = {
      FireKpi.target: CntMetric(
        label: CntTerm.valorNecessario.label,
        term: CntTerm.valorNecessario,
        value: data == null ? null : CntAmount(data.fireNumberBrl),
        caption: data == null
            ? null
            : Text(
                '${CntFormat.percent(data.progressPct, decimals: 1)} alcançado',
                maxLines: 2,
              ),
      ),
      FireKpi.optimistic: CntMetric(
        label: 'Prazo otimista',
        term: CntTerm.cenarios,
        value: data == null ? null : _FireDeadline(data.optimisticTimeLabel),
        caption: switch (data?.optimisticMonth) {
          null => const Text('Retorno +2 p.p. ao ano'),
          final month => CntMaskedValue(
            'Em $month',
            placeholder: 'Data oculta',
          ),
        },
      ),
      FireKpi.income: CntMetric(
        label: 'Renda passiva estimada ($years anos)',
        term: CntTerm.rendaPossivel,
        value: data == null ? null : CntAmount(data.finalMonthlyIncome),
        caption: const Text('Por mês, no cenário base'),
      ),
    };
    return CntArrangeCells(
      surface: fireKpis,
      cells: items,
      resting: (order) => CntStatStrip(
        minItemWidth: _itemMin,
        maxItemWidth: CntStatStrip.itemMax,
        children: [for (final id in order) items[id]!],
      ),
      arranging: (cells) => phone
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x2,
              children: cells,
            )
          : CntFlowGrid(
              minItemWidth: _itemMin,
              gap: CntSpace.x2,
              rowGap: CntSpace.x2,
              children: cells,
            ),
    );
  }
}

/// O prazo revela o tamanho da carteira, por isso também fica oculto.
class _FireDeadline extends StatelessWidget {
  const _FireDeadline(this.value);

  final String value;

  @override
  Widget build(BuildContext context) =>
      context.select((PrivacyCubit c) => c.state)
      ? const Text('••• anos', semanticsLabel: 'Prazo protegido')
      : Text(value);
}
