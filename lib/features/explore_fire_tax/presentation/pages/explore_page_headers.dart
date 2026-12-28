part of 'explore_page.dart';

class _ExploreTabs extends StatelessWidget {
  const _ExploreTabs({
    required this.selected,
    required this.onChanged,
    required this.comparedCount,
  });
  final _ExploreSubTab selected;
  final ValueChanged<_ExploreSubTab> onChanged;
  final int comparedCount;

  @override
  Widget build(BuildContext context) {
    final alertsBadge = context.select<PriceAlertsBloc, int>((bloc) {
      final state = bloc.state;
      return state.triggeredCount > 0
          ? state.triggeredCount
          : state.alerts.length;
    });
    final narrow = MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min;

    return CntUnderlineTabs<_ExploreSubTab>(
      expand: false,
      selected: selected,
      onChanged: (t) {
        onChanged(t);
        final state = context.read<ExploreCatalogBloc>().state;
        if (t == _ExploreSubTab.fiis &&
            state.fiiItems.isEmpty &&
            state.fiiStatus.isEmpty &&
            !state.loadingFiis) {
          context.read<ExploreCatalogBloc>().add(FundsRequested());
        }
      },
      items: [
        (
          id: _ExploreSubTab.buscador,
          label: narrow ? 'Buscar' : 'Buscar ativos',
          count: null,
        ),
        (
          id: _ExploreSubTab.fiis,
          label: narrow ? 'FIIs' : 'Fundos imobiliários',
          count: null,
        ),
        (
          id: _ExploreSubTab.comparador,
          label: narrow ? 'Comparar' : 'Comparador',
          count: comparedCount,
        ),
        (
          id: _ExploreSubTab.alertas,
          label: narrow ? 'Alertas' : 'Alertas de preço',
          count: alertsBadge,
        ),
      ],
    );
  }
}
