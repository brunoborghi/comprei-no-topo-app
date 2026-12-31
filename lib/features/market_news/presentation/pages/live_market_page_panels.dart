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

  /// O volume é barra; o resto, linha.
  static CntLegendMark _mark(String key) =>
      key == 'volume' ? CntLegendMark.square : CntLegendMark.line;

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
                  spacing: CntSpace.x3,
                  children: [
                    // O traço que a série tem no gráfico.
                    ExcludeSemantics(
                      child: CustomPaint(
                        size: CntLegendMarkPainter.sizeOf(_mark(def.key)),
                        painter: CntLegendMarkPainter(
                          CntLegendItem(
                            label: def.label,
                            color:
                                context.cntChart.indicatorDot(def.key) ??
                                context.cnt.primary,
                            mark: _mark(def.key),
                          ),
                        ),
                      ),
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
    final market = _marketOf(state);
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

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (market != MarketKind.b3) ...[
                Text('Atualizar o preço a cada', style: t.bodyStrong),
                const SizedBox(height: CntSpace.x2),
                CntSegmentedTabs<int>(
                  expand: true,
                  selected: _refreshSeconds(market),
                  items: [
                    for (final seconds in _refreshOptions(market))
                      (id: seconds, label: '$seconds s'),
                  ],
                  onChanged: (seconds) =>
                      change(() => _chosenSeconds = seconds),
                ),
                const SizedBox(height: CntSpace.x3),
              ],
              Wrap(
                spacing: CntSpace.x2,
                runSpacing: CntSpace.x2,
                children: [
                  CntButton.secondary(
                    label: _isAutoRefreshPaused ? 'Retomar' : 'Pausar',
                    icon: _isAutoRefreshPaused
                        ? LucideIcons.play
                        : LucideIcons.pause,
                    onPressed: () => change(
                      () => _isAutoRefreshPaused = !_isAutoRefreshPaused,
                    ),
                  ),
                  CntButton.secondary(
                    label: 'Atualizar agora',
                    icon: CntIcons.refresh,
                    onPressed: () {
                      Navigator.of(context).pop();
                      bloc.add(
                        LiveMarketSymbolRequested(
                          symbol: bloc.state.symbol,
                          timeframe: bloc.state.timeframe,
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: CntSpace.x6),
              Text('Sobre esta cotação', style: t.bodyStrong),
              const SizedBox(height: CntSpace.x1),
              CntKeyValueList(
                children: [
                  for (final (name, value) in origin)
                    CntKeyValue(label: name, value: Text(value)),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
