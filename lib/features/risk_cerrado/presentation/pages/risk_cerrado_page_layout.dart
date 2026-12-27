part of 'risk_cerrado_page.dart';

extension _Layout on _RiskCerradoViewState {
  Widget _content(BuildContext context) {
    final c = context.cnt;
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
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: recovery(false),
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final pad = width >= 680 ? 24.0 : 16.0;
        final available =
            (width - 2 * pad) /
            MediaQuery.textScalerOf(context).scale(1).clamp(1, double.infinity);
        final isDesktopTable = available >= 900;
        final divider = Divider(
          height: 40,
          thickness: 1,
          color: c.borderSubtle,
        );
        final comparisons = [
          if (!masked && summary != null && rows.isNotEmpty) ...[
            _exposure(context, rows),
            if (portfolio.summary != null && portfolio.classTargets.isNotEmpty)
              widget.allocation.gaps(
                summary: portfolio.summary!,
                targets: portfolio.classTargets,
                onOpen: () => _selectTab(_Tab.targets),
              ),
          ],
        ];
        return SingleChildScrollView(
          controller: _scroll,
          padding: EdgeInsets.all(pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (GoRouter.maybeOf(context) != null &&
                  context.findAncestorWidgetOfExactType<AppShell>() == null)
                const CntPortfolioBackLinks(),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: 12,
                spacing: 16,
                children: [
                  CntUnderlineTabs<_Tab>(
                    wrap: true,
                    expand: false,
                    selected: _tab,
                    onChanged: _chooseTab,
                    items: _riskTabs,
                  ),
                  if (summary != null && !empty)
                    Wrap(
                      spacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('Patrimônio', style: t.label),
                        CntMaskedValue(
                          AppFormatters.brl(totalBalanceBrl),
                          placeholder: r'R$ •••',
                          style: t.bodySemiBold,
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 24),
              if (failed)
                recovery(true)
              else if (loading && summary != null)
                const CntRefreshMark(),
              if (_goalsOpened && portfolio.summary != null)
                ExcludeFocus(
                  excluding: masked || _tab != _Tab.targets,
                  child: Offstage(
                    offstage: masked || _tab != _Tab.targets,
                    child: widget.allocation.goals(
                      key: ValueKey((
                        portfolio.ownerId,
                        portfolio.isAuthenticated,
                      )),
                      summary: portfolio.summary!,
                      serverTargets: portfolio.classTargets,
                      embedded: true,
                      isDesktop: available >= 975,
                      isWideCards: width >= 1180,
                    ),
                  ),
                ),
              if (masked) ...[
                const CntNotice(
                  type: CntNoticeType.info,
                  message: 'Composição, metas, notas e simulações protegidas. Selecione “Mostrar valores” para consultar os detalhes.',
                ),
                const SizedBox(height: 24),
              ],
              if (_tab == _Tab.targets &&
                  portfolio.summary == null &&
                  summary != null)
                const Text('O resumo da carteira ainda não está disponível.'),
              if (_tab == _Tab.risk && empty)
                portfolio.closed
                    ? const CntClosedPortfolioState()
                    : const CntEmptyPortfolioState(
                        title: 'Ainda não há o que analisar',
                        message: 'Com a primeira posição, você vê onde o dinheiro está concentrado.',
                      )
              else if (_tab == _Tab.risk) ...[
                RiskKpiStrip(
                  summary: summary,
                  estimate:
                      summary != null && summary.weightedVolatilityPct == null
                      ? estimateVolatility(portfolio.returnReport)
                      : null,
                ),
                if (comparisons.isNotEmpty) ...[
                  divider,
                  if (isDesktopTable && comparisons.length == 2)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: comparisons.first),
                        const SizedBox(width: 48),
                        Expanded(child: comparisons.last),
                      ],
                    )
                  else ...[
                    comparisons.first,
                    if (comparisons.length > 1) ...[divider, comparisons.last],
                  ],
                ],
                // The sections below keep their place while the reading
                // loads, so the page does not grow when it arrives.
                if (!masked && summary == null)
                  for (final title in const [
                    'Maiores exposições',
                    'Correlação entre classes',
                  ]) ...[
                    divider,
                    CntSectionCard(
                      embedded: true,
                      title: title,
                      loadingPlaceholder: const Column(
                        spacing: 12,
                        children: [
                          CntBone(1, 20),
                          CntBone(.8, 20),
                          CntBone(.6, 20),
                        ],
                      ),
                      child: const SizedBox.shrink(),
                    ),
                  ],
                if (!masked && summary != null) ...[
                  divider,
                  _buildCorrelationMatrixCard(context, summary),
                  divider,
                  _RiskObservations(
                    summary: summary,
                    open: _samplesOpen,
                    onToggle: () =>
                        _updateView(() => _samplesOpen = !_samplesOpen),
                  ),
                ],
              ] else if (summary == null)
                CntSectionCard(
                  embedded: true,
                  title: switch (_tab) {
                    _Tab.notes => 'Diagrama do Cerrado',
                    _Tab.stress => 'Simulador de estresse',
                    _ => 'Metas de alocação',
                  },
                  loadingPlaceholder: const CntBone(1, 48),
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
                  available: available,
                  enabled: !failed && !loading,
                  contribution: _contributionCtrl,
                  tickerFilter: _tickerFilter,
                ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}
