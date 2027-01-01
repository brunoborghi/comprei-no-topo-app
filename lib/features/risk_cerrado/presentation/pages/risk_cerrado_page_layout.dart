part of 'risk_cerrado_page.dart';

extension _Layout on _RiskCerradoViewState {
  Widget _content(BuildContext context) {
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
        drawdown: _tab == RiskTab.risk
            ? RiskDrawdownView.of(b.state.snapshot, b.state.summary)
            : null,
        goalPath: RiskReading.goal(
          b.state.summary,
          b.state.snapshot.classTargets,
        ),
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
    final report = context.select((RiskCerradoBloc bloc) => bloc.state.summary);
    final reading = context.select(
      (RiskCerradoBloc bloc) => (
        lead: RiskReading.lead(bloc.state.summary),
        position: RiskReading.position(bloc.state.summary),
      ),
    );
    final rows = context.select(
      (RiskCerradoBloc bloc) => _tab == RiskTab.risk
          ? bloc.state.rows
          : const <CerradoAssetAllocation>[],
    );
    final summary = portfolio.empty && (loading || failed) ? null : report;
    final empty = portfolio.empty && !loading && !failed;
    if (summary == null && failed) {
      return const CntPageScaffold(
        status: CntPageStatus.error,
        error: PortfolioReadFailure(size: CntStateSize.page),
        body: [],
      );
    }
    final totalBalanceBrl =
        portfolio.summary?.totalBalanceBrl ??
        summary?.cerradoAllocations.fold<double>(
          0,
          (a, b) => a + b.currentBalanceBrl,
        ) ??
        0.0;
    final targets = _tab == RiskTab.targets;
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
    final goals = _goalsOpened && portfolio.summary != null && !empty
        ? CntSectionCard(
            key: _goals,
            child: widget.allocation.goals(
              key: ValueKey((portfolio.ownerId, portfolio.isAuthenticated)),
              summary: portfolio.summary!,
              serverTargets: portfolio.classTargets,
              footer: _goalsFooter,
            ),
          )
        : null;
    final notesEditing =
        context.select(
          (RiskCerradoBloc bloc) => bloc.state.dirty || bloc.state.saving,
        ) &&
        summary != null &&
        !empty;
    // O rodapé aparece na aba em edição. Com as duas edições abertas, ele traz as
    // ações das duas, e a da aba vem primeiro.
    Widget? actions(Widget? goalsFooter) {
      final edits = [
        if (goals != null && goalsFooter != null)
          (tab: RiskTab.targets, actions: goalsFooter),
        if (notesEditing)
          (
            tab: RiskTab.notes,
            actions: _NotesActions(
              enabled: !failed && !loading,
              showFailure: _tab != RiskTab.notes,
            ),
          ),
      ];
      final own = edits.where((edit) => edit.tab == _tab).firstOrNull;
      if (own == null) return null;
      return edits.length == 1
          ? own.actions
          : _BothEdits(edits: [own, ...edits.where((edit) => edit != own)]);
    }

    // No modo Organizar, a barra dele é a única com ações.
    final arranging = context.select<ArrangeHub?, bool>(
      (hub) =>
          hub != null &&
          hub.state.active &&
          hub.state.host?.surface.id ==
              riskSurfaceOf(_tab, RiskGrid.standard).id,
    );
    final strip = RiskKpiStrip(
      summary: summary,
      estimate: summary != null && summary.weightedVolatilityPct == null
          ? estimateVolatility(portfolio.returnReport)
          : null,
    );
    final exposure = _tab == RiskTab.risk && !empty
        ? portfolioExposureSlot(
            portfolio.isAuthenticated ? portfolio.ownerId : null,
            waiting: summary == null,
          )
        : null;
    final paired = summary == null || (rows.isNotEmpty && drift.isNotEmpty);
    final classes = summary == null ? 0 : _compared(summary).length;
    final window = MediaQuery.sizeOf(context).width;
    final scaler = MediaQuery.textScalerOf(context);
    final cardPadding = context.cntDensity.cardPadding;
    final paths = summary == null || _tab != RiskTab.risk
        ? null
        : CntPathList.optional(context, [
            ?riskInsightPath(CntInsightSignals.of(context)),
            ?portfolio.goalPath,
            ?crossingsPath(CntJourneySignals.crossingsOf(context)),
            ?reading.position,
          ]);
    return LayoutBuilder(
      builder: (context, box) {
        final area = box.maxWidth - 2 * CntPageScaffold.marginFor(window);
        final grid = RiskGrid.of(
          window: window,
          area: area,
          scaler: scaler,
          cardPadding: cardPadding,
          classes: classes,
          paired: paired,
        );
        final blocks = switch (_tab) {
          _ when empty => const <String, Widget>{},
          RiskTab.risk => _riskBlocks(
            context,
            area: area,
            summary: summary,
            rows: rows,
            strip: strip,
            drift: drift,
            drawdown: portfolio.drawdown,
            paths: paths,
            exposure: exposure,
          ),
          RiskTab.targets => {
            RiskBlock.goals: ?goals ?? (summary == null ? _waitingTab() : null),
          },
          RiskTab.notes => {
            RiskBlock.notes: summary == null
                ? _waitingTab()
                : _CerradoNotes(
                    enabled: !failed && !loading,
                    contribution: _contribution,
                    onContribution: (value) =>
                        _updateView(() => _contribution = value),
                    tickerFilter: _tickerFilter,
                  ),
          },
          RiskTab.stress => {
            RiskBlock.stress: summary == null
                ? _waitingTab()
                : ValueListenableBuilder(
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
                  ),
          },
        };
        return Stack(
          fit: StackFit.passthrough,
          children: [
            ValueListenableBuilder(
              valueListenable: _goalsFooter,
              builder: (context, footer, _) => CntPageScaffold(
                notice: PortfolioReadNotice(failed: failed),
                controller: _scroll,
                footer: arranging ? null : actions(footer),
                tabs: CntUnderlineTabs<RiskTab>.labels(
                  expand: false,
                  selected: _tab,
                  onChanged: _chooseTab,
                  order: _tabOrder,
                  items: [
                    for (final tab in RiskTab.values)
                      (id: tab, label: tab.label),
                  ],
                ),
                lead: [
                  if (_tab == RiskTab.risk && !empty)
                    if (summary == null)
                      CntLeadLine.waiting()
                    else
                      ?CntLeadLine.optional(reading.lead),
                  if (GoRouter.maybeOf(context) != null &&
                      context.findAncestorWidgetOfExactType<AppShell>() == null)
                    const CntPortfolioBackLinks(),
                  if (!failed && loading && summary != null)
                    const CntRefreshMark(),
                  if (targets &&
                      portfolio.summary == null &&
                      summary != null &&
                      !empty)
                    const CntEmptyState(
                      kind: CntEmptyKind.unavailable,
                      size: CntStateSize.section,
                      title: 'O resumo da carteira ainda não está disponível',
                    ),
                  if (arranging && _tab == RiskTab.risk)
                    CntArrangeLive(child: _KpiOrder(strip)),
                ],
                arrange: empty ? null : riskSurfaceOf(_tab, grid),
                blocks: blocks,
                body: [
                  if (empty)
                    portfolio.closed
                        ? const CntClosedPortfolioState()
                        : const CntEmptyPortfolioState(
                            title: 'Ainda não há o que analisar',
                            message: 'Com a primeira posição, você vê onde o dinheiro está concentrado.',
                          ),
                ],
              ),
            ),
            // Nas outras abas as metas seguem montadas, sem aparecer e com a
            // altura livre, para não perder a edição.
            if (goals != null && !targets)
              ExcludeFocus(
                child: Offstage(
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minHeight: 0,
                    maxHeight: double.infinity,
                    child: goals,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// A aba guarda o lugar enquanto a leitura carrega.
  Widget _waitingTab() => CntSectionCard(
    title: switch (_tab) {
      RiskTab.notes => 'Diagrama do Cerrado',
      RiskTab.stress => 'Simulador de estresse',
      _ => 'Metas de alocação',
    },
    loadingPlaceholder: switch (_tab) {
      RiskTab.notes => const CntShapedSkeleton.table(columns: [3, 4, 4, 2, 3]),
      RiskTab.stress => const Column(
        mainAxisSize: MainAxisSize.min,
        spacing: CntSpace.x6,
        children: [
          CntShapedSkeleton.table(columns: [1, 1, 1], rows: 2),
          CntBone(1, CntSize.progress),
        ],
      ),
      _ => const Column(
        mainAxisSize: MainAxisSize.min,
        spacing: CntSpace.x5,
        children: [
          CntBone(1, CntSize.progress),
          CntShapedSkeleton.table(columns: [4, 2, 5, 2, 3]),
        ],
      ),
    },
    child: const SizedBox.shrink(),
  );

  /// Os blocos da aba Risco, por id. Sem [summary], os esqueletos guardam os
  /// lugares.
  Map<String, Widget> _riskBlocks(
    BuildContext context, {
    required double area,
    required RiskMetricsSummary? summary,
    required List<CerradoAssetAllocation> rows,
    required RiskKpiStrip strip,
    required RiskDrawdownView? drawdown,
    required List<CntDriftItem> drift,
    required CntPathList? paths,
    required Widget? exposure,
  }) {
    Widget waiting(String title, Widget placeholder) => CntSectionCard(
      title: title,
      loadingPlaceholder: placeholder,
      child: const SizedBox.shrink(),
    );
    return {
      RiskBlock.drawdown: ?summary == null
          ? waiting(CntTerm.quedaMaxima.label, const CntShapedSkeleton.curve())
          : drawdown == null
          ? null
          : RiskDrawdownCard(drawdown),
      RiskBlock.kpis: strip,
      RiskBlock.paths: ?paths == null ? null : CntReadingWidth(child: paths),
      RiskBlock.largest: ?summary == null
          ? waiting(
              'Maiores exposições',
              const CntShapedSkeleton.table(columns: [3, 4, 2]),
            )
          : rows.isEmpty
          ? null
          : _exposure(context, rows),
      RiskBlock.drift: ?summary == null
          ? waiting(
              CntTerm.desvioDaMeta.label,
              const CntShapedSkeleton.table(columns: [2, 4, 2]),
            )
          : rows.isEmpty || drift.isEmpty
          ? null
          : CntSectionCard(
              title: CntTerm.desvioDaMeta.label,
              footer: CntButton.quiet(
                label: 'Ver metas',
                size: CntControlSize.sm,
                onPressed: () => _selectTab(RiskTab.targets),
              ),
              child: CntDriftChart(
                title: '${CntTerm.desvioDaMeta.label} por classe',
                items: drift,
              ),
            ),
      RiskBlock.exposure: ?exposure,
      RiskBlock.correlation: summary == null
          ? waiting(
              'Correlação entre classes',
              CntShapedSkeleton.grid(columns: 6, rows: 5, height: 260),
            )
          : _correlation(context, summary),
      RiskBlock.samples: summary == null
          ? waiting(
              'Amostras por classe e ativo',
              const CntShapedSkeleton.table(columns: [3, 2]),
            )
          // Fechada ao lado de outro bloco, deixaria um card vazio.
          : LayoutBuilder(
              key: const ValueKey('grade'),
              builder: (_, slot) => _RiskObservations(
                summary: summary,
                open: slot.maxWidth < area - 1,
              ),
            ),
    };
  }
}
