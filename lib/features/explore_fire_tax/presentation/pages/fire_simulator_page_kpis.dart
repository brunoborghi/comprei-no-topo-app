part of 'fire_simulator_page.dart';

typedef FireKpis = ({
  double fireNumberBrl,
  double progressPct,
  String baseTimeLabel,
  String optimisticTimeLabel,
  String? baseMonth,
  String? optimisticMonth,
  double finalMonthlyIncome,
});

class FireKpiStrip extends StatelessWidget {
  const FireKpiStrip({super.key, this.data, this.years = 30});

  final int years;

  /// Nulo enquanto a carteira carrega.
  final FireKpis? data;

  @override
  Widget build(BuildContext context) {
    final data = this.data;
    Widget arrival(String? month, String otherwise) => month == null
        ? Text(otherwise)
        : CntMaskedValue('Em $month', placeholder: 'Data oculta');

    return CntStatStrip(
      minItemWidth: 200,
      children: [
        CntMetric(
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
        CntMetric(
          label: CntTerm.prazoIndependencia.label,
          term: CntTerm.prazoIndependencia,
          value: data == null ? null : _FireDeadline(data.baseTimeLabel),
          caption: arrival(data?.baseMonth, 'Cenário base'),
        ),
        CntMetric(
          label: 'Prazo otimista',
          term: CntTerm.cenarios,
          value: data == null ? null : _FireDeadline(data.optimisticTimeLabel),
          caption: arrival(data?.optimisticMonth, 'Retorno +2 p.p. ao ano'),
        ),
        CntMetric(
          label: 'Renda passiva estimada ($years anos)',
          term: CntTerm.rendaPossivel,
          value: data == null
              ? null
              : CntMaskedValue(
                  '${CntFormat.brl(data.finalMonthlyIncome)}/mês',
                  placeholder: r'R$ •••/mês',
                ),
          caption: const Text('Cenário base, valores de hoje'),
        ),
      ],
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
