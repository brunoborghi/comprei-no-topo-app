import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_filters.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_intelligence_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/dados_de_mercado_widgets.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _NewsMainTab { noticias, focus, tesouro, fluxo, calendario }

/// Notícias Reais, Boletim Focus BCB & Calendário (`noticias`) aligned 1:1 with
/// `openspec/_web_ref/src/views/NoticiasFocusView.tsx`.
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
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final t = context.cntText;
      final c = context.cnt;
      if (indicators.isEmpty) {
        return CntAreaSkeleton.custom(
          label: 'Carregando Boletim Focus',
          child: Column(
            spacing: 20,
            children: [
              for (var i = 0; i < 4; i++)
                const Row(
                  spacing: 12,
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
              entry.year: _formatFocusValue(entry.value, indicator.unit),
          },
      ];
      final years = rows.expand((row) => row.keys).toSet().toList()..sort();
      final asTable = width >= 200 + years.length * 100;
      Widget columns(Widget name, Map<String, String>? row) => Row(
        children: [
          Expanded(flex: 2, child: name),
          for (final year in years)
            Expanded(
              child: Text(
                row == null ? year : row[year] ?? '—',
                textAlign: TextAlign.right,
                style: row == null
                    ? CntTableHeader.style(context)
                    : t.tableValue,
              ),
            ),
          const SizedBox(width: 26),
        ],
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (asTable)
            CntTableHeader(
              inset: 12,
              child: columns(const Text('Indicador'), null),
            ),
          for (final (i, indicator) in indicators.indexed)
            Builder(
              builder: (context) {
                final selected = i == selectedIndex;
                final name = Text(
                  indicator.name,
                  style: t.bodySemiBold.copyWith(
                    color: selected ? c.accent : c.textPrimary,
                  ),
                );
                return Semantics(
                  selected: selected,
                  child: CntDataRow(
                    inset: 12,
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
                            padding: const EdgeInsets.only(right: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 8,
                              children: [
                                name,
                                Wrap(
                                  spacing: 14,
                                  runSpacing: 8,
                                  children: [
                                    for (final entry in rows[i].entries)
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(entry.key, style: t.micro),
                                          Text(
                                            entry.value,
                                            style: t.labelSemiBold,
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        Icon(
                          selected
                              ? LucideIcons.check
                              : LucideIcons.chartColumn,
                          size: 16,
                          color: selected ? c.accent : c.textSecondary,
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

class NewsFocusPage extends StatelessWidget {
  const NewsFocusPage({super.key, this.openCalendar = false});
  final bool openCalendar;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NewsFocusBloc>(
          create: (context) {
            final tickers = context
                .read<PortfolioBloc>()
                .state
                .snapshot
                .assets
                .map((a) => a.ticker)
                .toList(growable: false);
            return getIt<NewsFocusBloc>()
              ..add(NewsFocusLoaded(portfolioTickers: tickers));
          },
        ),
        BlocProvider<MarketIntelligenceCubit>(
          create: (_) => getIt<MarketIntelligenceCubit>()..loadAll(),
        ),
      ],
      child: _NewsFocusView(openCalendar: openCalendar),
    );
  }
}

class _NewsFocusView extends StatefulWidget {
  const _NewsFocusView({required this.openCalendar});
  final bool openCalendar;

  @override
  State<_NewsFocusView> createState() => _NewsFocusViewState();
}

class _NewsFocusViewState extends State<_NewsFocusView> {
  String _newsQuery = '', _calQuery = '';

  final TextEditingController _newsSearchCtrl = TextEditingController();
  final TextEditingController _calSearchCtrl = TextEditingController();

  late _NewsMainTab _tab = widget.openCalendar
      ? _NewsMainTab.calendario
      : _NewsMainTab.noticias;
  @override
  void didUpdateWidget(covariant _NewsFocusView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.openCalendar != widget.openCalendar) {
      _tab = widget.openCalendar
          ? _NewsMainTab.calendario
          : _NewsMainTab.noticias;
    }
  }

  int _selectedFocusIndex = 0;

  @override
  void dispose() {
    _newsSearchCtrl.dispose();
    _calSearchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 768;

    return BlocListener<PortfolioBloc, PortfolioState>(
      listenWhen: (prev, next) =>
          prev.snapshot.assets.map((a) => a.ticker).join(',') !=
          next.snapshot.assets.map((a) => a.ticker).join(','),
      listener: (context, portfolio) {
        final tickers = portfolio.snapshot.assets
            .map((a) => a.ticker)
            .toList(growable: false);
        context.read<NewsFocusBloc>().add(
          NewsFocusLoaded(portfolioTickers: tickers),
        );
      },
      child: BlocBuilder<NewsFocusBloc, NewsFocusState>(
        builder: (context, state) {
          final newsQ = _newsQuery.trim().toLowerCase();
          final filteredNews = newsQ.isEmpty
              ? state.visibleNews
              : state.visibleNews
                    .where(
                      (n) =>
                          n.title.toLowerCase().contains(newsQ) ||
                          n.publisher.toLowerCase().contains(newsQ) ||
                          n.relatedTickers.any(
                            (t) => t.toLowerCase().contains(newsQ),
                          ),
                    )
                    .toList();

          final calQ = _calQuery.trim().toLowerCase();
          final filteredEvents = calQ.isEmpty
              ? state.visibleEvents
              : state.visibleEvents
                    .where(
                      (e) =>
                          _calendarTitle(e.title)
                              .toLowerCase()
                              .contains(calQ) ||
                          _eventDate(e.date).contains(calQ) ||
                          e.title.toLowerCase().contains(calQ) ||
                          e.category.toLowerCase().contains(calQ) ||
                          (e.ticker ?? '').toLowerCase().contains(calQ),
                    )
                    .toList();

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 24 : 16,
              vertical: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    CntUnderlineTabs<_NewsMainTab>(
                      wrap: true,
                      expand: !isWide,
                      selected: _tab,
                      onChanged: (t) => setState(() => _tab = t),
                      items: const [
                        (
                          id: _NewsMainTab.noticias,
                          label: 'Notícias',
                          count: null,
                        ),
                        (
                          id: _NewsMainTab.focus,
                          label: 'Boletim Focus BCB',
                          count: null,
                        ),
                        (
                          id: _NewsMainTab.tesouro,
                          label: 'Tesouro',
                          count: null,
                        ),
                        (
                          id: _NewsMainTab.fluxo,
                          label: 'Fluxo B3',
                          count: null,
                        ),
                        (
                          id: _NewsMainTab.calendario,
                          label: 'Calendário de Mercado',
                          count: null,
                        ),
                      ],
                    ),
                    if (_tab == _NewsMainTab.noticias ||
                        _tab == _NewsMainTab.calendario)
                      _feedStatus(
                        context,
                        state,
                        filteredNews.length,
                        filteredEvents.length,
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                Visibility(
                  visible: _tab == _NewsMainTab.noticias,
                  maintainState: true,
                  child: _buildNewsTab(context, state, filteredNews),
                ),
                if (_tab == _NewsMainTab.focus)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildFocusTab(context, state),
                      Divider(height: 40, color: context.cnt.borderSubtle),
                      const BcbMacroAndEttjSection(),
                    ],
                  )
                else if (_tab == _NewsMainTab.tesouro)
                  const TreasuryAndInvestorFlowTab(
                    section: TreasuryFlowSection.treasury,
                  )
                else if (_tab == _NewsMainTab.fluxo)
                  const TreasuryAndInvestorFlowTab(
                    section: TreasuryFlowSection.flow,
                  )
                else if (_tab == _NewsMainTab.calendario)
                  _buildCalendarTab(context, state, filteredEvents),
                Divider(height: 40, color: context.cnt.borderSubtle),
                // AI DAILY BRIEFING (Cloud Run /api/ai/market-briefing)
                AiMarketBriefingCard(
                  headlines: state.allNews
                      .map((n) => n.title)
                      .toList(growable: false),
                  focusIndicators: state.focusIndicators,
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _feedStatus(
    BuildContext context,
    NewsFocusState state,
    int newsCount,
    int eventCount,
  ) {
    final calendar = _tab == _NewsMainTab.calendario;
    final busy = calendar
        ? state.calendarPending
        : state.status == NewsFocusStatus.loading;
    final showCount = calendar
        ? (!state.calendarPending && !state.calendarFailed) || eventCount > 0
        : state.status == NewsFocusStatus.ready || newsCount > 0;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        if (showCount)
          Text(
            calendar ? 'Eventos: $eventCount' : 'Resultados: $newsCount',
            style: context.cntText.labelSemiBold,
          ),
        TextButton.icon(
          onPressed: busy
              ? null
              : () {
                  context.read<NewsFocusBloc>().add(
                    NewsFocusLoaded(
                      portfolioTickers: context
                          .read<PortfolioBloc>()
                          .state
                          .snapshot
                          .assets
                          .map((a) => a.ticker)
                          .toList(growable: false),
                    ),
                  );
                },
          icon: const Icon(LucideIcons.refreshCw, size: 15),
          label: const Text('Atualizar'),
        ),
      ],
    );
  }

  Widget _buildNewsTab(
    BuildContext context,
    NewsFocusState state,
    List<NewsItemEntity> items,
  ) {
    final c = context.cnt;
    final bloc = context.read<NewsFocusBloc>();

    final notices = [
      if (state.allNews is FeedItems && (state.allNews as FeedItems).partial)
        'Cobertura parcial das manchetes disponíveis.',
      if (state.portfolioTickers.length > 105)
        'Cobertura personalizada limitada a 105 ativos.',
    ];
    return CntSectionCard(
      embedded: true,
      subtitle: notices.isEmpty ? null : notices.join(' '),
      child: CntSearchRegion(
        query: _newsQuery,
        children: [
          PortfolioFilters(
            area: FilterArea.news,
            controller: _newsSearchCtrl,
            applied: PortfolioCriteria(
              flags: {if (state.onlyPortfolio) PortfolioFlag.mine},
            ),
            onSearch: (q) => setState(() => _newsQuery = q),
            onApply: (next, q) {
              setState(() => _newsQuery = q);
              final mine = next.flags.contains(PortfolioFlag.mine);
              if (mine != state.onlyPortfolio) {
                bloc.add(NewsPortfolioOnlyToggled(mine));
              }
            },
          ),
          const SizedBox(height: 14),
          if (state.status == NewsFocusStatus.failure)
            CntLoadFailure(
              subject: 'as notícias',
              stale: state.allNews.isNotEmpty,
              onRetry: () => bloc.add(
                NewsFocusLoaded(portfolioTickers: state.portfolioTickers),
              ),
            ),
          if ((state.status == NewsFocusStatus.initial ||
                  state.status == NewsFocusStatus.loading) &&
              state.allNews.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: CntAreaSkeleton(
                area: SkeletonArea.news,
                label: 'Carregando notícias',
              ),
            )
          else if (items.isEmpty && state.status != NewsFocusStatus.failure)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Text(
                state.onlyPortfolio || _newsQuery.trim().isNotEmpty
                    ? 'Nenhuma notícia encontrada para os filtros selecionados.'
                    : 'Nenhuma notícia disponível no momento.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textSecondary),
              ),
            )
          else if (items.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.status == NewsFocusStatus.loading)
                  const CntRefreshMark(),
                CntPagedList<NewsItemEntity>(
                  items: items,
                  filterKey: '${state.onlyPortfolio}|$_newsQuery',
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (_, item, i) => CntDataRow(
                    divider: i < items.length - 1,
                    child: _NewsItemCard(item: item, featured: i == 0),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildFocusTab(BuildContext context, NewsFocusState state) {
    final c = context.cnt;
    final indicators = state.focusIndicators;
    final loading =
        (state.focusPending || state.status == NewsFocusStatus.initial) &&
        indicators.isEmpty;
    if (state.focusFailed && indicators.isEmpty) {
      return CntLoadFailure(
        subject: 'o Boletim Focus',
        onRetry: () => context.read<NewsFocusBloc>().add(
          NewsFocusLoaded(portfolioTickers: state.portfolioTickers),
        ),
      );
    }
    final safeIdx = indicators.isEmpty
        ? 0
        : _selectedFocusIndex.clamp(0, indicators.length - 1);
    final selected = indicators.isEmpty ? null : indicators[safeIdx];
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CntSectionCard(
              embedded: true,
              title: 'Projeções do Boletim Focus',
              subtitle: loading
                  ? "Consultando boletim…"
                  : _focusMetaLabel(state),
              action: TextButton.icon(
                onPressed: state.focusPending
                    ? null
                    : () {
                        final tickers = context
                            .read<PortfolioBloc>()
                            .state
                            .snapshot
                            .assets
                            .map((a) => a.ticker)
                            .toList(growable: false);
                        context.read<NewsFocusBloc>().add(
                          NewsFocusLoaded(portfolioTickers: tickers),
                        );
                      },
                icon: const Icon(LucideIcons.refreshCw, size: 14),
                label: const Text('Atualizar'),
              ),
              child: selected == null && !loading
                  ? Text(
                      "Nenhuma projeção disponível no boletim recebido.",
                      style: TextStyle(color: c.textSecondary),
                    )
                  : state.focusPending
                  ? const CntRefreshMark(
                      child: Text(
                        'Selecione um indicador para comparar as projeções por ano.',
                      ),
                    )
                  : state.focusFailed
                  ? CntLoadFailure(
                      subject: 'o Boletim Focus',
                      stale: true,
                      onRetry: () => context.read<NewsFocusBloc>().add(
                        NewsFocusLoaded(
                          portfolioTickers: state.portfolioTickers,
                        ),
                      ),
                    )
                  : const Text(
                      'Selecione um indicador para comparar as projeções por ano.',
                    ),
            ),
            const SizedBox(height: 12),
            if (loading || selected != null)
              FocusIndicatorGrid(
                indicators: indicators,
                selectedIndex: safeIdx,
                onSelect: (i) => setState(() => _selectedFocusIndex = i),
              ),
            const SizedBox(height: 24),
            if (loading || selected != null)
              CntSectionCard(
                embedded: true,
                title: selected == null
                    ? 'Projeções anuais'
                    : 'Projeções anuais · ${selected.name}',
                subtitle: 'Medianas do mesmo boletim por ano de referência',
                loadingPlaceholder: loading ? const CntBone(1, 225) : null,
                child: selected == null
                    ? const SizedBox.shrink()
                    : selected.visibleHorizons.length > 1 &&
                          selected.visibleHorizons.every((h) => h.value >= 0)
                    ? CntFundamentalsBarChart(
                        data: [
                          for (final h in selected.visibleHorizons)
                            FundamentalBarItem(
                              label: h.year,
                              primaryValue: h.value,
                            ),
                        ],
                        primaryLabel: selected.name,
                        valueSuffix: selected.unit,
                        height: 225,
                      )
                    : Column(
                        children: [
                          for (final h in selected.visibleHorizons)
                            Text(
                              '${h.year} · ${_formatFocusValue(h.value, selected.unit)}',
                            ),
                        ],
                      ),
              ),
            if (selected != null && selected.weekly.isNotEmpty) ...[
              const SizedBox(height: 16),
              CntSectionCard(
                embedded: true,
                title: 'Histórico semanal',
                subtitle: selected.name,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in selected.weekly.entries)
                      TextButton.icon(
                        icon: const Icon(LucideIcons.calendar, size: 16),
                        label: Text(entry.key),
                        onPressed: entry.value.isEmpty
                            ? null
                            : () => showCntRightDrawer<void>(
                                context: context,
                                title: 'Histórico semanal · ${entry.key}',
                                subtitle: selected.name,
                                scrollBody: false,
                                body: ListView.separated(
                                  itemCount: entry.value.length,
                                  separatorBuilder: (_, _) =>
                                      const Divider(height: 1),
                                  itemBuilder: (context, i) {
                                    final p =
                                        entry.value[entry.value.length - i - 1];
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      child: Wrap(
                                        alignment: WrapAlignment.spaceBetween,
                                        spacing: 8,
                                        children: [
                                          Text(CntFormat.dateBr(p.date)),
                                          Text(
                                            _formatFocusValue(
                                              p.median,
                                              selected.unit,
                                            ),
                                            style:
                                                context.cntText.labelSemiBold,
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildCalendarTab(
    BuildContext context,
    NewsFocusState state,
    List<MarketEventEntity> events,
  ) {
    final c = context.cnt;
    final bloc = context.read<NewsFocusBloc>();

    return CntSectionCard(
      embedded: true,
      subtitle: [
        'Do mês anterior aos próximos 3 meses',
        if (state.allEvents is FeedItems &&
            (state.allEvents as FeedItems).partial)
          'Cobertura parcial por fonte',
        if (state.portfolioTickers.length > 105) 'Até 105 ativos consultados',
      ].join(' · '),
      child: CntSearchRegion(
        query: _calQuery,
        children: [
          PortfolioFilters(
            area: FilterArea.calendar,
            controller: _calSearchCtrl,
            applied: PortfolioCriteria(
              category: state.selectedEventCategory,
              flags: {if (state.calendarOnlyPortfolio) PortfolioFlag.mine},
            ),
            onSearch: (q) => setState(() => _calQuery = q),
            onApply: (next, q) {
              setState(() => _calQuery = q);
              final mine = next.flags.contains(PortfolioFlag.mine);
              if (mine != state.calendarOnlyPortfolio) {
                bloc.add(NewsCalendarPortfolioOnlyToggled(mine));
              }
              if (next.category != state.selectedEventCategory) {
                bloc.add(NewsCalendarCategoryChanged(next.category));
              }
            },
          ),
          const SizedBox(height: 14),
          if (state.calendarFailed)
            CntLoadFailure(
              subject: 'o calendário',
              stale: state.allEvents.isNotEmpty,
              onRetry: () => bloc.add(
                NewsFocusLoaded(portfolioTickers: state.portfolioTickers),
              ),
            ),
          if (state.calendarPending && state.allEvents.isNotEmpty)
            const CntRefreshMark(),
          if ((state.calendarPending ||
                  state.status == NewsFocusStatus.initial) &&
              state.allEvents.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: CntAreaSkeleton(
                area: SkeletonArea.calendar,
                label: 'Carregando calendário',
              ),
            )
          else if (events.isEmpty && !state.calendarFailed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Text(
                'Nenhum evento encontrado.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textSecondary),
              ),
            )
          else if (events.isNotEmpty)
            CntPagedList<MarketEventEntity>(
              items: events,
              filterKey:
                  '${state.calendarOnlyPortfolio}|${state.selectedEventCategory}|$_calQuery',
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, e, i) {
                return CntDataRow(
                  divider: i < events.length - 1,
                  onTap: () => _details(context, _calendarTitle(e.title), [
                    'Data · ${_eventDate(e.date)}',
                    'Tipo · ${e.category}',
                    if (e.source != null) 'Fonte · ${e.source}',
                    if (e.confirmation != null)
                      'Confirmação · ${const {'scheduled': 'agendado', 'estimated': 'estimativa'}[e.confirmation] ?? 'a confirmar'}',
                    if (e.recordDate != null)
                      'Direito · ${_eventDate(e.recordDate!)}',
                    if (e.exDate != null) 'Data ex · ${_eventDate(e.exDate!)}',
                    if (e.paymentDate != null)
                      'Pagamento · ${_eventDate(e.paymentDate!)}',
                    if (e.ticker?.isNotEmpty == true)
                      'Ativo · ${CntFormat.friendlyTicker(e.ticker!)}',
                    switch (e.category) {
                      'Datas-Com' => 'A data-com indica a data de referência do direito ao provento. O pagamento pode ocorrer em outro dia.',
                      'Copom' => 'Reunião de política monetária do Banco Central do Brasil.',
                      'Fed' =>
                        'Agenda de política monetária dos Estados Unidos.',
                      'Balanços' => 'Previsão de divulgação de resultados. A empresa pode alterar a data.',
                      _ => 'Consulte a fonte oficial para confirmar a programação.',
                    },
                  ], ticker: e.ticker),
                  child: Row(
                    children: [
                      _CalendarDate(date: _eventDate(e.date)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _calendarTitle(e.title),
                              style: context.cntText.bodySemiBold,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              [
                                if (e.ticker?.isNotEmpty == true)
                                  CntFormat.friendlyTicker(e.ticker!),
                                e.ticker?.isNotEmpty != true &&
                                        e.confirmation == null
                                    ? 'Tipo · ${e.category}'
                                    : e.category,
                                if (e.confirmation != null)
                                  const {
                                        'scheduled': 'Agendado',
                                        'estimated': 'Estimativa',
                                      }[e.confirmation] ??
                                      'A confirmar',
                              ].join(' · '),
                              style: context.cntText.label,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        LucideIcons.chevronRight,
                        size: 16,
                        color: c.textSecondary,
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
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

class _CalendarDate extends StatelessWidget {
  const _CalendarDate({required this.date});
  final String date;
  @override
  Widget build(BuildContext context) {
    final t = context.cntText, c = context.cnt;
    final parts = date.split('/');
    return SizedBox(
      width: MediaQuery.textScalerOf(context).scale(64),
      child: parts.length != 3
          ? Text(date, style: t.micro, textAlign: TextAlign.center)
          : Semantics(
              label: date,
              excludeSemantics: true,
              child: Column(
                children: [
                  Text(
                    '${parts[0]}/${parts[1]}',
                    style: t.bodySemiBold.copyWith(color: c.accent),
                  ),
                  Text(parts[2], style: t.micro),
                ],
              ),
            ),
    );
  }
}

String _eventDate(String input) {
  final value = input.trim();
  final parsed = DateTime.tryParse(value);
  if (parsed == null ||
      value.length < 10 ||
      parsed.toIso8601String().substring(0, 10) != value.substring(0, 10)) {
    return 'Data a confirmar';
  }
  return CntFormat.dateBr(value);
}

void _details(
  BuildContext context,
  String title,
  List<String> lines, {
  String? ticker,
  String? link,
}) {
  showCntRightDrawer<void>(
    context: context,
    title: 'Detalhes',
    closeLabel: 'Fechar detalhes',
    useRootNavigator: false,
    body: Builder(
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: sheet.cntText.sectionTitle),
          const SizedBox(height: 12),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(line),
            ),
          if (ticker != null && ticker.trim().isNotEmpty)
            OutlinedButton(
              onPressed: () {
                Navigator.pop(sheet);
                context.go(
                  '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(ticker)}',
                );
              },
              child: Text('Ver ${CntFormat.friendlyTicker(ticker)} no mercado'),
            ),
          if (link != null) ...[
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => openExternalArticle(sheet, link),
              icon: const Icon(LucideIcons.externalLink, size: 16),
              label: const Text('Ler na fonte'),
            ),
          ],
        ],
      ),
    ),
  );
}

class _NewsItemCard extends StatelessWidget {
  const _NewsItemCard({required this.item, required this.featured});
  final bool featured;

  final NewsItemEntity item;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final hasLink =
        item.link.trim().startsWith('http://') ||
        item.link.trim().startsWith('https://');

    final headline = CntPressable(
      pressedScale: 1,
      borderRadius: CntRadius.controls,
      haptic: CntHapticLevel.light,
      onTap: () => _details(context, item.title, [
        item.publisher,
        item.publishedAt == null
            ? 'Publicação sem data informada'
            : CntFormat.dateTimeBr(item.publishedAt),
        item.category,
        if (item.relatedTickers.isNotEmpty)
          'Ativos relacionados · ${item.relatedTickers.join(', ')}',
        if (item.language != null) 'Idioma · ${item.language}',
        if (item.collectedAt != null)
          'Coleta · ${CntFormat.dateTimeBr(item.collectedAt)}',
        if (!hasLink) 'Link da publicação indisponível.',
      ], link: hasLink ? item.link : null),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(
            item.title,
            style: featured
                ? t.sectionTitle.copyWith(
                    fontSize: 20,
                    letterSpacing: -.45,
                    height: 1.28,
                  )
                : t.bodySemiBold.copyWith(fontSize: 16, height: 1.35),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(item.publisher, style: t.labelSemiBold),
              Text(
                item.publishedAt == null
                    ? 'Data não informada'
                    : CntFormat.dateTimeBr(item.publishedAt),
                style: t.label,
              ),
              if (item.category.trim().isNotEmpty)
                Text(item.category, style: t.micro),
            ],
          ),
        ],
      ),
    );
    if (item.relatedTickers.isEmpty && !hasLink) return headline;
    final actions = Wrap(
      spacing: 4,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final ticker in item.relatedTickers.take(4))
          TextButton(
            onPressed: () => context.go(
              '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(ticker)}',
            ),
            style: TextButton.styleFrom(
              foregroundColor: c.accent,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Text(
              CntFormat.friendlyTicker(ticker),
              style: t.labelSemiBold.copyWith(color: c.accent),
            ),
          ),
        if (hasLink)
          TextButton.icon(
            onPressed: () {
              CntHaptics.light();
              openExternalArticle(context, item.link);
            },
            iconAlignment: IconAlignment.end,
            icon: const Icon(LucideIcons.externalLink, size: 15),
            label: const Text('Ler matéria'),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < MediaQuery.textScalerOf(context).scale(820)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [headline, actions],
          );
        }
        return Row(
          spacing: 24,
          children: [
            Expanded(child: headline),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * .38),
              child: actions,
            ),
          ],
        );
      },
    );
  }
}

String _calendarTitle(String title) {
  return title.replaceAll(
    RegExp(r'\bDividend\b', caseSensitive: false),
    'Dividendo',
  );
}

String _formatFocusValue(double value, String unit) {
  final trimmed = unit.trim();
  if (trimmed == 'R\$' || trimmed.startsWith('R\$')) {
    return CntFormat.brl(value);
  }
  return '${CntFormat.decimal(value, decimals: 2)}$unit';
}
