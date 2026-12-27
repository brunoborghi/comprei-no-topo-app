part of 'live_market_page.dart';

extension _Mobile on _LiveMarketViewState {
  Future<void> _openMobileIndicatorsSheet(
    BuildContext context,
    LiveMarketBloc bloc,
  ) async {
    _updateView(() => _modalOverlayOpen = true);
    try {
      await showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        useSafeArea: true,
        backgroundColor: context.cnt.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (sheetCtx) => CntBottomSheetContainer(
          minBottomPadding: 12,
          child: BlocProvider.value(
            value: bloc,
            child: BlocBuilder<LiveMarketBloc, LiveMarketState>(
              builder: (ctx, st) {
                final c = ctx.cnt;
                final t = ctx.cntText;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Indicadores Técnicos', style: t.sectionTitle),
                          IconButton(
                            onPressed: () => Navigator.of(sheetCtx).pop(),
                            icon: Icon(
                              LucideIcons.x,
                              size: 18,
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final def in _LiveMarketViewState._indicatorDefs)
                            CntFilterChip(
                              label: def.label,
                              dotColor:
                                  CntColors.tvIndicatorDotColors[def.key] ??
                                  c.primary,
                              selected: _isIndicatorActive(
                                st.indicators,
                                def.key,
                              ),
                              onTap: () =>
                                  bloc.add(LiveMarketIndicatorToggled(def.key)),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
    } finally {
      if (mounted) _updateView(() => _modalOverlayOpen = false);
    }
  }

  Future<void> _openMobileDrawingsSheet(
    BuildContext context,
    LiveMarketBloc bloc,
  ) async {
    _updateView(() => _modalOverlayOpen = true);
    try {
      await showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        useSafeArea: true,
        backgroundColor: context.cnt.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (sheetCtx) => CntBottomSheetContainer(
          minBottomPadding: 12,
          child: BlocProvider.value(
            value: bloc,
            child: BlocBuilder<LiveMarketBloc, LiveMarketState>(
              builder: (ctx, st) {
                final c = ctx.cnt;
                final t = ctx.cntText;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Ferramentas de Desenho', style: t.sectionTitle),
                          IconButton(
                            onPressed: () => Navigator.of(sheetCtx).pop(),
                            icon: Icon(
                              LucideIcons.x,
                              size: 18,
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          CntFilterChip(
                            label: 'Suporte / Resist.',
                            icon: LucideIcons.minus,
                            selected: st.drawTool == CntTvDrawTool.horizontal,
                            onTap: () {
                              bloc.add(
                                LiveMarketDrawToolChanged(
                                  st.drawTool == CntTvDrawTool.horizontal
                                      ? CntTvDrawTool.cursor
                                      : CntTvDrawTool.horizontal,
                                ),
                              );
                              Navigator.of(sheetCtx).pop();
                            },
                          ),
                          CntFilterChip(
                            label: 'Tendência',
                            icon: LucideIcons.trendingUp,
                            selected: st.drawTool == CntTvDrawTool.trendline,
                            onTap: () {
                              bloc.add(
                                LiveMarketDrawToolChanged(
                                  st.drawTool == CntTvDrawTool.trendline
                                      ? CntTvDrawTool.cursor
                                      : CntTvDrawTool.trendline,
                                ),
                              );
                              Navigator.of(sheetCtx).pop();
                            },
                          ),
                          if (st.activeDrawings.isNotEmpty)
                            CntFilterChip(
                              label: 'Limpar (${st.activeDrawings.length})',
                              icon: LucideIcons.trash2,
                              selected: false,
                              onTap: () {
                                bloc.add(const LiveMarketDrawingsCleared());
                                Navigator.of(sheetCtx).pop();
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
    } finally {
      if (mounted) _updateView(() => _modalOverlayOpen = false);
    }
  }
}
