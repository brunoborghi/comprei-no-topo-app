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
        drawdown: _tab == _Tab.risk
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
      (RiskCerradoBloc bloc) => _tab == _Tab.risk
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
    final goals = _goalsOpened && portfolio.summary != null && !empty
        ? ExcludeFocus(
            excluding: !targets,
            child: Offstage(
              offstage: !targets,
              child: CntSectionCard(
                child: widget.allocation.goals(
                  key: ValueKey((portfolio.ownerId, portfolio.isAuthenticated)),
                  summary: portfolio.summary!,
                  serverTargets: portfolio.classTargets,
                  footer: _goalsFooter,
                ),
              ),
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
          (tab: _Tab.targets, actions: goalsFooter),
        if (notesEditing)
          (
            tab: _Tab.notes,
            actions: _NotesActions(
              enabled: !failed && !loading,
              showFailure: _tab != _Tab.notes,
            ),
          ),
      ];
      final own = edits.where((edit) => edit.tab == _tab).firstOrNull;
      if (own == null) return null;
      return edits.length == 1
          ? own.actions
          : _BothEdits(edits: [own, ...edits.where((edit) => edit != own)]);
    }

    return ValueListenableBuilder(
      valueListenable: _goalsFooter,
      builder: (context, footer, _) => CntPageScaffold(
        notice: PortfolioReadNotice(failed: failed),
        controller: _scroll,
        footer: actions(footer),
        tabs: CntUnderlineTabs<_Tab>.labels(
          expand: false,
          selected: _tab,
          onChanged: _chooseTab,
          items: _riskTabs,
        ),
        lead: [
          if (_tab == _Tab.risk && !empty)
            if (summary == null)
              CntLeadLine.waiting()
            else
              ?CntLeadLine.optional(reading.lead),
          if (GoRouter.maybeOf(context) != null &&
              context.findAncestorWidgetOfExactType<AppShell>() == null)
            const CntPortfolioBackLinks(),
          if (!failed && loading && summary != null) const CntRefreshMark(),
          if (targets && portfolio.summary == null && summary != null && !empty)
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
            key: _body,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?goals,
              if (empty)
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
                  estimate:
                      summary != null && summary.weightedVolatilityPct == null
                      ? estimateVolatility(portfolio.returnReport)
                      : null,
                  drift: drift,
                  drawdown: portfolio.drawdown,
                  ownerId: portfolio.isAuthenticated ? portfolio.ownerId : null,
                  paths: summary == null
                      ? null
                      : CntPathList.optional(context, [
                          ?riskInsightPath(CntInsightSignals.of(context)),
                          ?portfolio.goalPath,
                          ?crossingsPath(
                            CntJourneySignals.crossingsOf(context),
                          ),
                          ?reading.position,
                        ]),
                )
              else if (summary == null)
                CntSectionCard(
                  title: switch (_tab) {
                    _Tab.notes => 'Diagrama do Cerrado',
                    _Tab.stress => 'Simulador de estresse',
                    _ => 'Metas de alocação',
                  },
                  loadingPlaceholder: switch (_tab) {
                    _Tab.notes => const CntShapedSkeleton.table(
                      columns: [3, 4, 4, 2, 3],
                    ),
                    _Tab.stress => const Column(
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
                )
              else if (_tab == _Tab.stress)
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
              else if (_tab == _Tab.notes)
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
      ),
    );
  }

  Widget _riskTab(
    BuildContext context, {
    required RiskMetricsSummary? summary,
    required List<CerradoAssetAllocation> rows,
    required ManagementVolatility? estimate,
    required List<CntDriftItem> drift,
    required RiskDrawdownView? drawdown,
    required CntPathList? paths,
    required String? ownerId,
  }) {
    Widget waiting(String title, Widget placeholder) => CntSectionCard(
      title: title,
      loadingPlaceholder: placeholder,
      child: const SizedBox.shrink(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.cntDensity.sectionGap,
      children: [
        if (summary == null)
          waiting(CntTerm.quedaMaxima.label, const CntShapedSkeleton.curve())
        else if (drawdown != null)
          RiskDrawdownCard(drawdown),
        RiskKpiStrip(
          key: const ValueKey('indicadores'),
          summary: summary,
          estimate: estimate,
        ),
        // Com chave, a grade abaixo continua a mesma quando ele entra ou sai.
        if (paths != null)
          CntReadingWidth(key: const ValueKey('caminhos'), child: paths),
        if (summary == null)
          // As seções guardam o lugar enquanto a leitura carrega.
          _riskGrid(
            context,
            classes: 0,
            exposure: waiting(
              'Maiores exposições',
              const CntShapedSkeleton.table(columns: [3, 4, 2]),
            ),
            drift: waiting(
              CntTerm.desvioDaMeta.label,
              const CntShapedSkeleton.table(columns: [2, 4, 2]),
            ),
            portfolioExposure: portfolioExposureSlot(ownerId, waiting: true),
            correlation: waiting(
              'Correlação entre classes',
              CntShapedSkeleton.grid(columns: 6, rows: 5, height: 260),
            ),
            observations: ({required open}) => waiting(
              'Amostras por classe e ativo',
              const CntShapedSkeleton.table(columns: [3, 2]),
            ),
          )
        else
          _riskGrid(
            context,
            classes: _compared(summary).length,
            exposure: rows.isEmpty ? null : _exposure(context, rows),
            drift: rows.isEmpty || drift.isEmpty
                ? null
                : CntSectionCard(
                    title: CntTerm.desvioDaMeta.label,
                    footer: CntButton.quiet(
                      label: 'Ver metas',
                      size: CntControlSize.sm,
                      onPressed: () => _selectTab(_Tab.targets),
                    ),
                    child: CntDriftChart(
                      title: '${CntTerm.desvioDaMeta.label} por classe',
                      items: drift,
                    ),
                  ),
            portfolioExposure: portfolioExposureSlot(ownerId),
            correlation: _correlation(context, summary),
            observations: ({required open}) =>
                _RiskObservations(summary: summary, open: open),
          ),
      ],
    );
  }

  /// Quatro blocos em até três colunas, ou cinco com [portfolioExposure]. Em
  /// duas, a coluna tem a largura em que a correlação de [classes] cabe em grade.
  /// Em três, a da grade inteira. Antes disso, só os dois primeiros, mais
  /// estreitos, dividem a linha.
  Widget _riskGrid(
    BuildContext context, {
    required int classes,
    required Widget? exposure,
    required Widget? drift,
    required Widget? portfolioExposure,
    required Widget correlation,
    required Widget Function({required bool open}) observations,
  }) {
    // Meia área de 900: o que exposições e desvio pedem para ficar em par.
    const pair = 438.0;
    final padding = context.cntDensity.cardPadding * 2;
    final legible = math.max(pair, _matrixWidth(classes) + padding);
    // O tamanho em que `CntCorrelationMatrix` para de crescer.
    final whole = math.max(pair, 136 + 66.0 * (classes - 1) + padding);
    return LayoutBuilder(
      key: const ValueKey('grade'),
      builder: (context, box) {
        int fit(double least, int most) => CntFlowGrid.columnsFor(
          box.maxWidth,
          minItemWidth: MediaQuery.textScalerOf(context).scale(least),
          maxColumns: most,
        );
        final three = fit(whole, 3) == 3;
        final columns = three ? 3 : fit(legible, 2);
        final first = [
          if (exposure != null)
            KeyedSubtree(key: const ValueKey('exposicoes'), child: exposure),
          if (drift != null)
            KeyedSubtree(key: const ValueKey('desvio'), child: drift),
        ];
        final real = switch (portfolioExposure) {
          final child? => KeyedSubtree(
            key: const ValueKey('exposicao-real'),
            child: child,
          ),
          null => null,
        };
        // Em duas colunas, a exposição real toma a linha: é mais alta que a
        // correlação e deixaria um vazio ao lado.
        final split = columns == 2 && first.length == 2 && real != null;
        final count = split ? 2 : first.length + (real == null ? 0 : 1) + 2;
        final pairOfFirst = CntFlowGrid(
          key: const ValueKey('par'),
          minItemWidth: pair,
          children: first,
        );
        final rest = [
          KeyedSubtree(key: const ValueKey('correlacao'), child: correlation),
          KeyedSubtree(
            key: const ValueKey('amostras'),
            // Fechada ao lado da grade, deixaria um card vazio.
            child: observations(open: columns > 1 && count % columns != 1),
          ),
        ];
        return CntFlowGrid(
          minItemWidth: three ? whole : legible,
          maxColumns: split ? 1 : (three ? 3 : 2),
          fillLastRow: true,
          children: [
            if (split || (columns == 1 && first.length == 2))
              pairOfFirst
            else
              ...first,
            ?real,
            if (split)
              CntFlowGrid(
                key: const ValueKey('resto'),
                minItemWidth: legible,
                maxColumns: 2,
                children: rest,
              )
            else
              ...rest,
          ],
        );
      },
    );
  }
}
