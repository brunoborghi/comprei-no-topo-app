part of 'explore_page.dart';

extension _Headers on _ExploreViewState {
  Widget _buildTableHeader(
    BuildContext context, {
    required List<
      ({
        int flex,
        String label,
        bool alignRight,
        _SortColumn? sort,
        CntTerm? term,
      })
    >
    columns,
    required double trailingWidth,
  }) {
    final style = CntTableHeader.style(context);
    return CntTableHeader(
      child: Row(
        children: [
          for (final col in columns)
            Expanded(
              flex: col.flex,
              child: col.sort == null
                  ? Row(
                      children: [
                        if (col.term case final term?) CntTermHelpButton(term),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              col.label,
                              textAlign: col.alignRight
                                  ? TextAlign.right
                                  : TextAlign.left,
                              style: style,
                            ),
                          ),
                        ),
                      ],
                    )
                  : CntSortHeading(
                      inset: 10,
                      label: col.label,
                      term: col.term,
                      active: _sortColumn == col.sort,
                      ascending: _sortAsc,
                      right: col.alignRight,
                      onPressed: () => _toggleSort(col.sort!),
                    ),
            ),
          const SizedBox(width: 12),
          SizedBox(
            width: trailingWidth,
            child: Text('Ações', textAlign: TextAlign.center, style: style),
          ),
        ],
      ),
    );
  }
}

class _ExploreTabs extends StatelessWidget {
  const _ExploreTabs({
    required this.width,
    required this.selected,
    required this.onChanged,
    required this.comparedCount,
  });
  final double width;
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

    return CntUnderlineTabs<_ExploreSubTab>(
      expand: false,
      wrap: false,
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
          label: width < 768 ? 'Buscar' : 'Buscar ativos',
          count: null,
        ),
        (
          id: _ExploreSubTab.fiis,
          label: width < 768 ? 'FIIs' : 'Fundos imobiliários',
          count: null,
        ),
        (
          id: _ExploreSubTab.comparador,
          label: width < 768 ? 'Comparar' : 'Comparador',
          count: comparedCount,
        ),
        (
          id: _ExploreSubTab.alertas,
          label: width < 768 ? 'Alertas' : 'Alertas de preço',
          count: alertsBadge,
        ),
      ],
    );
  }
}
