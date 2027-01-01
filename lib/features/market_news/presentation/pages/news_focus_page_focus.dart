part of 'news_focus_page.dart';

class FocusIndicatorGrid extends StatelessWidget {
  const FocusIndicatorGrid({
    super.key,
    this.indicators = const [],
    this.selectedIndex = 0,
    this.onSelect,
  });
  final List<FocusIndicatorEntity> indicators;
  final int selectedIndex;
  final ValueChanged<int>? onSelect;

  /// Largura em que os anos ainda cabem em colunas, com texto a 100%.
  static double tableWidth(int years) => 200 + years * 100;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final t = context.cntText;
      final c = context.cnt;
      if (indicators.isEmpty) {
        return CntAreaSkeleton.custom(
          label: 'Carregando Boletim Focus',
          child: Column(
            spacing: CntSpace.x5,
            children: [
              for (var i = 0; i < 4; i++)
                const Row(
                  spacing: CntSpace.x3,
                  children: [
                    Expanded(flex: 2, child: CntBone(.7, 15)),
                    Expanded(child: CntBone(.85, 16)),
                    Expanded(child: CntBone(.85, 16)),
                    Expanded(child: CntBone(.85, 16)),
                    Expanded(child: CntBone(.85, 16)),
                  ],
                ),
            ],
          ),
        );
      }
      final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
      final rows = [
        for (final indicator in indicators)
          {
            for (final entry in indicator.visibleHorizons)
              entry.year: formatFocusValue(entry.value, indicator.unit),
          },
      ];
      final years = rows.expand((row) => row.keys).toSet().toList()..sort();
      final asTable = width >= tableWidth(years.length);
      Widget columns(Widget name, Map<String, String>? row) => Row(
        children: [
          Expanded(flex: 2, child: name),
          for (final year in years)
            Expanded(
              child: row != null && row[year] == null
                  ? Text(
                      CntFormat.missing,
                      textAlign: TextAlign.right,
                      semanticsLabel: 'Sem projeção para $year',
                      style: t.bodyStrong.copyWith(color: c.textTertiary),
                    )
                  : Text(
                      row == null ? year : row[year]!,
                      textAlign: TextAlign.right,
                      style: row == null
                          ? CntTableHeader.style(context)
                          : t.bodyStrong,
                    ),
            ),
          const SizedBox(width: CntSpace.x6),
        ],
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (asTable)
            CntTableHeader(
              inset: CntSpace.x3,
              child: columns(const Text('Indicador'), null),
            ),
          for (final (i, indicator) in indicators.indexed)
            Builder(
              builder: (context) {
                final selected = i == selectedIndex;
                final name = Text(
                  indicator.name,
                  style: t.bodyStrong.copyWith(
                    color: selected ? c.focus : c.textPrimary,
                  ),
                );
                return Semantics(
                  selected: selected,
                  child: CntDataRow(
                    inset: CntSpace.x3,
                    arrow: false,
                    divider: false,
                    selected: selected,
                    onTap: onSelect == null ? null : () => onSelect!(i),
                    child: Stack(
                      alignment: Alignment.centerRight,
                      children: [
                        if (asTable)
                          columns(name, rows[i])
                        else
                          Padding(
                            padding: const EdgeInsets.only(right: CntSpace.x6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: CntSpace.x2,
                              children: [
                                name,
                                Wrap(
                                  spacing: CntSpace.x4,
                                  runSpacing: CntSpace.x2,
                                  children: [
                                    for (final entry in rows[i].entries)
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            entry.key,
                                            style: t.caption.copyWith(
                                              color: c.textSecondary,
                                            ),
                                          ),
                                          Text(
                                            entry.value,
                                            style: t.bodyStrong,
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        Icon(
                          selected ? LucideIcons.check : LucideIcons.chartArea,
                          size: CntSize.iconSm,
                          color: selected ? c.focus : c.textSecondary,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      );
    },
  );
}

extension _Focus on _NewsFocusViewState {
  Widget _buildFocusTab(BuildContext context, NewsFocusState state) {
    final indicators = state.focusIndicators;
    final loading =
        (state.focusPending || state.status == NewsFocusStatus.initial) &&
        indicators.isEmpty;
    if (state.focusFailed && indicators.isEmpty) {
      return CntLoadFailure(
        subject: 'o Boletim Focus',
        onRetry: () => _reload(context),
      );
    }
    final index = indicators.indexWhere(
      (item) => item.name == _selectedIndicator,
    );
    final safeIdx = index < 0 ? 0 : index;
    final selected = indicators.isEmpty ? null : indicators[safeIdx];
    final source = MarketSourceLine(
      loading ? 'Consultando boletim…' : _focusMetaLabel(state),
      child: selected == null && !loading
          ? const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              title: 'Boletim sem projeções',
              message: 'Nenhuma projeção disponível no boletim recebido.',
            )
          : state.focusFailed && !state.focusPending
          ? CntLoadFailure(
              subject: 'o Boletim Focus',
              stale: true,
              staleSince: marketReadAt(state.focusUpdatedAt),
              onRetry: () => _reload(context),
            )
          : null,
    );
    final table = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        CntSectionCard(
          embedded: true,
          title: 'Projeções do Boletim Focus',
          // Com o subtítulo, o título começa no alto, como os dos gráficos.
          subtitle: selected == null && !loading
              ? null
              : 'Selecione um indicador para comparar as projeções por ano.',
          minInlineWidth: CntPageScaffold.asideMax,
          action: CntButton.ghost(
            label: 'Atualizar',
            icon: CntIcons.refresh,
            size: CntControlSize.sm,
            onPressed: state.focusPending ? null : () => _reload(context),
          ),
          child: state.focusPending ? CntRefreshMark(child: source) : source,
        ),
        if (loading || selected != null)
          FocusIndicatorGrid(
            indicators: indicators,
            selectedIndex: safeIdx,
            onSelect: (i) =>
                _update(() => _selectedIndicator = indicators[i].name),
          ),
      ],
    );
    if (selected == null && !loading) return table;
    final years = {
      for (final indicator in indicators)
        for (final entry in indicator.visibleHorizons) entry.year,
    };
    return PanoramaBlocks(
      surface: _surface,
      supportFirst: true,
      // Ao lado só quando a tabela continua em colunas.
      minSupport: FocusIndicatorGrid.tableWidth(years.length),
      support: (id: PanoramaBlock.projections, child: table),
      main: (
        id: PanoramaBlock.charts,
        child: selected == null
            ? const CntAreaSkeleton.custom(
                label: 'Carregando projeções anuais',
                child: CntBone(1, 225),
              )
            : FocusCharts(
                indicator: selected,
                selectedYear: _focusYear,
                onYearChanged: (year) => _update(() => _focusYear = year),
              ),
      ),
    );
  }

  String _focusMetaLabel(NewsFocusState state) {
    final origin = state.focusSource.trim().isEmpty
        ? 'Fonte não informada'
        : formatMarketSourceLabel(state.focusSource.trim());
    final when = DateTime.tryParse(state.focusUpdatedAt) == null
        ? 'horário indisponível'
        : CntFormat.dateTimeBr(state.focusUpdatedAt);
    return state.focusSource == 'reference'
        ? 'Projeções ilustrativas · série de referência'
        : '$origin · Consulta em $when. O conjunto pode incluir valores de referência.';
  }
}
