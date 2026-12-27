part of 'live_market_page.dart';

/// Side panels of the chart: a sheet on phones, the right panel elsewhere.
extension _Panels on _LiveMarketViewState {
  Future<void> _openPanel(
    BuildContext context, {
    required String title,
    required Widget body,
  }) async {
    // Keeps the web chart from taking the pointer behind the panel.
    _updateView(() => _modalOverlayOpen = true);
    try {
      await showCntRightDrawer<void>(
        context: context,
        title: title,
        body: body,
      );
    } finally {
      if (mounted) _updateView(() => _modalOverlayOpen = false);
    }
  }

  Future<void> _openIndicators(BuildContext context, LiveMarketBloc bloc) =>
      _openPanel(
        context,
        title: 'Indicadores',
        body: BlocBuilder<LiveMarketBloc, LiveMarketState>(
          bloc: bloc,
          buildWhen: (a, b) => a.indicators != b.indicators,
          builder: (context, state) => Column(
            children: [
              for (final def in _LiveMarketViewState._indicatorDefs)
                Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            CntColors.tvIndicatorDotColors[def.key] ??
                            context.cnt.primary,
                      ),
                      child: const SizedBox.square(dimension: 10),
                    ),
                    Expanded(
                      child: CntPreferenceSwitch(
                        title: def.label,
                        subtitle: def.detail,
                        value: _isIndicatorActive(state.indicators, def.key),
                        onChanged: (_) =>
                            bloc.add(LiveMarketIndicatorToggled(def.key)),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      );

  Future<void> _openChartOptions(
    BuildContext context,
    LiveMarketState state,
    List<(String, String)> origin,
  ) {
    final bloc = this.context.read<LiveMarketBloc>();
    final phone =
        MediaQuery.sizeOf(context).width < AppLayoutTokens.tabletMinWidth;
    return _openPanel(
      context,
      title: 'Opções do gráfico',
      body: StatefulBuilder(
        builder: (context, refresh) {
          final t = context.cntText;
          void change(VoidCallback update) {
            _updateView(update);
            refresh(() {});
          }

          void draw(CntTvDrawTool tool) {
            Navigator.of(context).pop();
            bloc.add(
              LiveMarketDrawToolChanged(
                bloc.state.drawTool == tool ? CntTvDrawTool.cursor : tool,
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Atualizar o preço a cada', style: t.bodySemiBold),
              const SizedBox(height: 8),
              CntSegmentedTabs<int>(
                expand: true,
                selected: _refreshIntervalSec,
                items: const [
                  (id: 15, label: '15 segundos'),
                  (id: 30, label: '30 segundos'),
                ],
                onChanged: (sec) => change(() => _refreshIntervalSec = sec),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => change(
                      () => _isAutoRefreshPaused = !_isAutoRefreshPaused,
                    ),
                    icon: Icon(
                      _isAutoRefreshPaused
                          ? LucideIcons.play
                          : LucideIcons.pause,
                      size: 14,
                    ),
                    label: Text(_isAutoRefreshPaused ? 'Retomar' : 'Pausar'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      bloc.add(
                        LiveMarketSymbolRequested(
                          symbol: bloc.state.symbol,
                          timeframe: bloc.state.timeframe,
                        ),
                      );
                    },
                    icon: const Icon(LucideIcons.refreshCw, size: 14),
                    label: const Text('Atualizar agora'),
                  ),
                ],
              ),
              if (phone) ...[
                const SizedBox(height: 24),
                Text('Desenhar e ampliar', style: t.bodySemiBold),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    CntFilterChip(
                      label: 'Linha horizontal',
                      icon: LucideIcons.minus,
                      selected: state.drawTool == CntTvDrawTool.horizontal,
                      onTap: () => draw(CntTvDrawTool.horizontal),
                    ),
                    CntFilterChip(
                      label: 'Linha de tendência',
                      icon: LucideIcons.trendingUp,
                      selected: state.drawTool == CntTvDrawTool.trendline,
                      onTap: () => draw(CntTvDrawTool.trendline),
                    ),
                    if (state.activeDrawings.isNotEmpty)
                      CntFilterChip(
                        label: 'Limpar (${state.activeDrawings.length})',
                        icon: LucideIcons.trash2,
                        selected: false,
                        onTap: () {
                          Navigator.of(context).pop();
                          bloc.add(const LiveMarketDrawingsCleared());
                        },
                      ),
                    CntFilterChip(
                      label: _isFullscreen
                          ? 'Sair da tela cheia'
                          : 'Tela cheia',
                      icon: _isFullscreen
                          ? LucideIcons.minimize2
                          : LucideIcons.maximize2,
                      selected: false,
                      onTap: () {
                        Navigator.of(context).pop();
                        _updateView(() => _isFullscreen = !_isFullscreen);
                      },
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              Text('Sobre esta cotação', style: t.bodySemiBold),
              for (final (name, value) in origin)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      Text(name, style: t.label),
                      Text(value, style: t.labelSemiBold),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
