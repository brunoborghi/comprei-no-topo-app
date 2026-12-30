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
