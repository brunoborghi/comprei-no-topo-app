part of 'fire_simulator_page.dart';

class _FireProjection extends StatelessWidget {
  const _FireProjection({
    super.key,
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
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: CntSegmentedTabs<int>(
            selected: years,
            expand: MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min,
            items: [
              for (final n in [10, 20, 30, 40]) (id: n, label: '$n anos'),
            ],
            onChanged: onYears,
          ),
        ),
        if (masked && !loading)
          _MaskedProjection(outcome.points, scenarios: compare)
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

/// Só a forma das curvas. A meta e o ponto da chegada dizem o prazo, que
/// continua coberto com os valores ocultos.
class _MaskedProjection extends StatelessWidget {
  const _MaskedProjection(this.points, {required this.scenarios});

  final List<FireChartPoint> points;
  final bool scenarios;

  @override
  Widget build(BuildContext context) {
    final color = context.cnt.primary;
    return CntChartFrame(
      title: 'Projeção do patrimônio',
      masked: true,
      format: CntFormat.brl,
      axisPrefix: r'R$ ',
      labels: [for (final point in points) point.yearLabel],
      marks: const [CntStartMark('Hoje')],
      series: [
        CntSeries(
          'Base',
          color,
          (i) => points[i].baseBrl,
          dash: CntChartTheme.projectionDash,
        ),
        if (scenarios) ...[
          CntSeries(
            'Otimista',
            color,
            (i) => points[i].optimisticBrl,
            form: CntSeriesForm.band,
          ),
          CntSeries(
            'Conservador',
            color,
            (i) => points[i].conservativeBrl,
            form: CntSeriesForm.band,
          ),
        ],
      ],
    );
  }
}
