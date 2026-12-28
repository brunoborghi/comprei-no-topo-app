part of 'risk_cerrado_page.dart';

extension _Layout on _RiskCerradoViewState {
  Widget _content(BuildContext context) {
    final t = context.cntText;
    final portfolio = context.select(
      (PortfolioFeed b) => (
        readFailed: b.state.readFailed,
        status: b.state.status,
        readInProgress: b.state.readInProgress,
        empty: b.state.snapshot.assets.isEmpty,
        closed:
            b.state.snapshot.transactions.isNotEmpty ||
            b.state.snapshot.consolidatedHistory.isNotEmpty,
        classTargets: b.state.snapshot.classTargets,
        returnReport: b.state.snapshot.returnReport,
        summary: b.state.summary,
        ownerId: b.state.ownerId,
        isAuthenticated: b.state.isAuthenticated,
      ),
    );
    final failed =
        portfolio.readFailed || portfolio.status == PortfolioLoadStatus.failure;
    final loading =
        portfolio.readInProgress ||
        portfolio.status == PortfolioLoadStatus.loading ||
        portfolio.status == PortfolioLoadStatus.initial ||
        portfolio.status == PortfolioLoadStatus.refreshing;
    Widget recovery(bool stale) => CntLoadFailure(
      subject: 'a carteira',
      stale: stale,
      onRetry: () => context.read<PortfolioRefresh>().retry(
        context.read<PortfolioFeed>().state,
      ),
    );
    final report = context.select((RiskCerradoBloc bloc) => bloc.state.summary);
    final rows = context.select(
      (RiskCerradoBloc bloc) => _tab == _Tab.risk
          ? bloc.state.rows
          : const <CerradoAssetAllocation>[],
    );
    final summary = portfolio.empty && (loading || failed) ? null : report;
    final empty = portfolio.empty && !loading && !failed;
    if (summary == null && failed) {
      return CntPageScaffold(
        status: CntPageStatus.error,
        error: recovery(false),
        body: const [],
      );
    }
    final totalBalanceBrl =
        portfolio.summary?.totalBalanceBrl ??
        summary?.cerradoAllocations.fold<double>(
          0,
          (a, b) => a + b.currentBalanceBrl,
        ) ??
        0.0;
    final masked = context.select<PrivacyCubit, bool>((c) => c.state);
    final targets = _tab == _Tab.targets;
    final current = {
      for (final entry
          in portfolio.summary?.allocations ?? const <ClassAllocationEntry>[])
        entry.assetClass: entry.actualPct,
    };
    // Só metas salvas: a edição em andamento não muda esta comparação.
    final drift = [
      if (portfolio.summary != null && portfolio.classTargets.isNotEmpty)
        for (final cls in AssetClass.values)
          if ((current[cls] ?? 0) != 0 ||
              (portfolio.classTargets[cls] ?? 0) != 0)
            CntDriftItem(
              label: cls.label,
              current: current[cls] ?? 0,
              target: portfolio.classTargets[cls] ?? 0,
            ),
    ];
    // Fica montado nas outras abas, para não perder a edição.
    final goals = _goalsOpened && portfolio.summary != null
        ? ExcludeFocus(
            excluding: masked || !targets,
            child: Offstage(
              offstage: masked || !targets,
              child: CntSectionCard(
                child: LayoutBuilder(
                  builder: (context, box) => widget.allocation.goals(
                    key: ValueKey((
                      portfolio.ownerId,
                      portfolio.isAuthenticated,
                    )),
                    summary: portfolio.summary!,
                    serverTargets: portfolio.classTargets,
                    embedded: true,
                    isDesktop:
                        box.maxWidth >=
                        MediaQuery.textScalerOf(context).scale(975),
                    isWideCards: box.maxWidth >= 1132,
                  ),
                ),
              ),
            ),
          )
        : null;
    return CntPageScaffold(
      controller: _scroll,
      tabs: CntUnderlineTabs<_Tab>.labels(
        expand: false,
        selected: _tab,
        onChanged: _chooseTab,
        items: _riskTabs,
      ),
      controls: summary == null || empty
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CntSpace.x2,
              children: [
                Text('Patrimônio', style: t.label),
                Flexible(
                  child: CntAmount(totalBalanceBrl, size: CntAmountSize.body),
                ),
              ],
            ),
      lead: [
        if (GoRouter.maybeOf(context) != null &&
            context.findAncestorWidgetOfExactType<AppShell>() == null)
          const CntPortfolioBackLinks(),
        if (failed)
          recovery(true)
        else if (loading && summary != null)
          const CntRefreshMark(),
        if (masked)
          const CntNotice(
            type: CntNoticeType.info,
            message: 'Composição, metas, notas e simulações protegidas. Selecione “Mostrar valores” para consultar os detalhes.',
          ),
        if (targets && portfolio.summary == null && summary != null)
          const CntEmptyState(
            kind: CntEmptyKind.unavailable,
            size: CntStateSize.section,
            title: 'O resumo da carteira ainda não está disponível',
          ),
      ],
      // Um só item: a lista descarta o que sai da tela, e as metas em edição
      // não podem sair.
      body: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?goals,
            if (_tab == _Tab.risk && empty)
              portfolio.closed
                  ? const CntClosedPortfolioState()
                  : const CntEmptyPortfolioState(
                      title: 'Ainda não há o que analisar',
                      message: 'Com a primeira posição, você vê onde o dinheiro está concentrado.',
                    )
            else if (_tab == _Tab.risk)
              _riskTab(
                context,
                summary: summary,
                rows: rows,
                masked: masked,
                estimate:
                    summary != null && summary.weightedVolatilityPct == null
                    ? estimateVolatility(portfolio.returnReport)
                    : null,
                drift: drift,
              )
            else if (summary == null)
              CntSectionCard(
                title: switch (_tab) {
                  _Tab.notes => 'Diagrama do Cerrado',
                  _Tab.stress => 'Simulador de estresse',
                  _ => 'Metas de alocação',
                },
                loadingPlaceholder: const CntShapedSkeleton.table(
                  columns: [3, 3, 2],
                ),
                child: const SizedBox.shrink(),
              )
            else if (!masked && _tab == _Tab.stress)
              ValueListenableBuilder(
                valueListenable: _stress,
                builder: (_, selection, _) => _StressTestCard(
                  summary: summary,
                  totalBalanceBrl: totalBalanceBrl,
                  scenario: selection.scenario,
                  duration: selection.duration,
                  onScenarioChanged: (scenario) => _stress.value = (
                    scenario: scenario,
                    duration: _stress.value.duration,
                  ),
                  onDurationChanged: (duration) => _stress.value = (
                    scenario: _stress.value.scenario,
                    duration: duration,
                  ),
                ),
              )
            else if (!masked && _tab == _Tab.notes)
              _CerradoNotes(
                enabled: !failed && !loading,
                contribution: _contribution,
                onContribution: (value) =>
                    _updateView(() => _contribution = value),
                tickerFilter: _tickerFilter,
              ),
          ],
        ),
      ],
    );
  }

  Widget _riskTab(
    BuildContext context, {
    required RiskMetricsSummary? summary,
    required List<CerradoAssetAllocation> rows,
    required bool masked,
    required ManagementVolatility? estimate,
    required List<CntDriftItem> drift,
  }) {
    final gap = context.cntDensity.sectionGap;
    final comparisons = [
      if (!masked && summary != null && rows.isNotEmpty) ...[
        _exposure(context, rows),
        if (drift.isNotEmpty)
          CntSectionCard(
            title: 'Diferença da meta',
            footer: CntButton.quiet(
              label: 'Ver metas',
              size: CntControlSize.sm,
              onPressed: () => _selectTab(_Tab.targets),
            ),
            child: CntDriftChart(items: drift),
          ),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        RiskKpiStrip(summary: summary, estimate: estimate),
        if (comparisons.length == 2)
          LayoutBuilder(
            builder: (context, box) =>
                box.maxWidth >= MediaQuery.textScalerOf(context).scale(900)
                ? CntEqualHeightRow(gap: CntSpace.x6, children: comparisons)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: gap,
                    children: comparisons,
                  ),
          )
        else
          ...comparisons,
        // As seções guardam o lugar enquanto a leitura carrega.
        if (!masked && summary == null) ...[
          const CntSectionCard(
            title: 'Maiores exposições',
            loadingPlaceholder: CntShapedSkeleton.table(columns: [3, 4, 2]),
            child: SizedBox.shrink(),
          ),
          CntSectionCard(
            title: 'Correlação entre classes',
            loadingPlaceholder: CntShapedSkeleton.grid(
              columns: 6,
              rows: 5,
              height: 260,
            ),
            child: const SizedBox.shrink(),
          ),
        ],
        if (!masked && summary != null) ...[
          _correlation(context, summary),
          _RiskObservations(summary: summary),
        ],
      ],
    );
  }
}
