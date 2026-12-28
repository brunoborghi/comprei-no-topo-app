import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_series_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/dados_de_mercado_widgets.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/focus_charts.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_filters.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _NewsMainTab { noticias, economia, mercados, calendario }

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
                    color: selected ? c.accent : c.textPrimary,
                  ),
                );
                return Semantics(
                  selected: selected,
                  child: CntDataRow(
                    inset: CntSpace.x3,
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
  const NewsFocusPage({
    super.key,
    this.initialSection = PanoramaSection.noticias,
  });
  final PanoramaSection initialSection;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NewsFocusBloc>(
          create: (context) {
            final tickers = context
                .read<PortfolioFeed>()
                .state
                .snapshot
                .assets
                .map((a) => a.ticker)
                .toList(growable: false);
            return ScreenFactory.newsFocusBloc()
              ..add(NewsFocusLoaded(portfolioTickers: tickers));
          },
        ),
        BlocProvider<MarketSeriesBloc>(
          create: (_) =>
              ScreenFactory.marketSeriesBloc()
                ..add(const MarketSeriesRequested.all()),
        ),
      ],
      child: _NewsFocusView(initialSection: initialSection),
    );
  }
}

class _NewsFocusView extends StatefulWidget {
  const _NewsFocusView({required this.initialSection});
  final PanoramaSection initialSection;

  @override
  State<_NewsFocusView> createState() => _NewsFocusViewState();
}

class _NewsFocusViewState extends State<_NewsFocusView> {
  String _newsQuery = '', _calQuery = '';

  final TextEditingController _newsSearchCtrl = TextEditingController();
  final TextEditingController _calSearchCtrl = TextEditingController();

  late PanoramaSection _section;
  PanoramaSection _economy = PanoramaSection.focus;
  PanoramaSection _market = PanoramaSection.tesouro;

  _NewsMainTab get _tab => switch (_section) {
    PanoramaSection.noticias => _NewsMainTab.noticias,
    PanoramaSection.focus ||
    PanoramaSection.indicadores => _NewsMainTab.economia,
    PanoramaSection.tesouro || PanoramaSection.fluxo => _NewsMainTab.mercados,
    PanoramaSection.calendario => _NewsMainTab.calendario,
  };

  @override
  void initState() {
    super.initState();
    _activate(widget.initialSection);
  }

  @override
  void didUpdateWidget(covariant _NewsFocusView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSection != widget.initialSection) {
      _activate(widget.initialSection);
    }
  }

  void _activate(PanoramaSection section) {
    _section = section;
    if (_tab == _NewsMainTab.economia) _economy = section;
    if (_tab == _NewsMainTab.mercados) _market = section;
  }

  void _select(PanoramaSection section) {
    if (section == _section) return;
    setState(() => _activate(section));
    // The calendar can also open as a standalone command over another route.
    final router = GoRouter.maybeOf(context);
    if (router?.routeInformationProvider.value.uri.path ==
        AppDestination.noticias.path) {
      router!.go(section.path);
    }
  }

  String? _selectedIndicator;
  String? _focusYear;

  @override
  void dispose() {
    _newsSearchCtrl.dispose();
    _calSearchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min;

    return BlocListener<PortfolioFeed, PortfolioView>(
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
              horizontal: isWide ? CntSpace.x6 : CntSpace.x4,
              vertical: CntSpace.x4,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: CntSpace.x3,
                  runSpacing: CntSpace.x1,
                  children: [
                    CntUnderlineTabs<_NewsMainTab>.labels(
                      expand: !isWide,
                      selected: _tab,
                      onChanged: (tab) => _select(switch (tab) {
                        _NewsMainTab.noticias => PanoramaSection.noticias,
                        _NewsMainTab.economia => _economy,
                        _NewsMainTab.mercados => _market,
                        _NewsMainTab.calendario => PanoramaSection.calendario,
                      }),
                      items: const [
                        (id: _NewsMainTab.noticias, label: 'Notícias'),
                        (id: _NewsMainTab.economia, label: 'Economia'),
                        (id: _NewsMainTab.mercados, label: 'Tesouro e B3'),
                        (id: _NewsMainTab.calendario, label: 'Calendário'),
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
                const SizedBox(height: CntSpace.x5),

                Visibility(
                  visible: _tab == _NewsMainTab.noticias,
                  maintainState: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildNewsTab(context, state, filteredNews),
                      SizedBox(height: context.cntDensity.sectionGap),
                      MarketActions.of(context).briefing(
                        headlines: state.allNews
                            .map((n) => n.title)
                            .toList(growable: false),
                        focusIndicators: state.focusIndicators,
                      ),
                    ],
                  ),
                ),
                if (_tab == _NewsMainTab.economia ||
                    _tab == _NewsMainTab.mercados) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: CntSegmentedTabs<PanoramaSection>(
                      items: [
                        for (final section
                            in _tab == _NewsMainTab.economia
                                ? const [
                                    PanoramaSection.focus,
                                    PanoramaSection.indicadores,
                                  ]
                                : const [
                                    PanoramaSection.tesouro,
                                    PanoramaSection.fluxo,
                                  ])
                          (id: section, label: section.label),
                      ],
                      selected: _section,
                      onChanged: _select,
                    ),
                  ),
                  const SizedBox(height: CntSpace.x5),
                ],
                if (_section == PanoramaSection.focus)
                  _buildFocusTab(context, state)
                else if (_section == PanoramaSection.indicadores)
                  const BcbMacroAndEttjSection()
                else if (_tab == _NewsMainTab.mercados)
                  TreasuryAndInvestorFlowTab(
                    section: _section == PanoramaSection.tesouro
                        ? TreasuryFlowSection.treasury
                        : TreasuryFlowSection.flow,
                  )
                else if (_section == PanoramaSection.calendario)
                  _buildCalendarTab(context, state, filteredEvents),
                const SizedBox(height: CntSpace.x6),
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
      spacing: CntSpace.x2,
      children: [
        if (showCount)
          Text(
            calendar ? 'Eventos: $eventCount' : 'Resultados: $newsCount',
            style: context.cntText.labelStrong,
          ),
        CntButton.ghost(
          label: 'Atualizar',
          icon: CntIcons.refresh,
          size: CntControlSize.sm,
          onPressed: busy
              ? null
              : () => context.read<NewsFocusBloc>().add(
                  NewsSectionRequested(
                    calendar ? NewsSection.calendar : NewsSection.feed,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildNewsTab(
    BuildContext context,
    NewsFocusState state,
    List<NewsItemEntity> items,
  ) {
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
          const SizedBox(height: CntSpace.x4),
          if (state.status == NewsFocusStatus.failure)
            CntLoadFailure(
              subject: 'as notícias',
              stale: state.allNews.isNotEmpty,
              onRetry: () =>
                  bloc.add(const NewsSectionRequested(NewsSection.feed)),
            ),
          if ((state.status == NewsFocusStatus.initial ||
                  state.status == NewsFocusStatus.loading) &&
              state.allNews.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: CntSpace.x4),
              child: CntAreaSkeleton(
                area: SkeletonArea.news,
                label: 'Carregando notícias',
              ),
            )
          else if (items.isEmpty && state.status != NewsFocusStatus.failure)
            state.onlyPortfolio || _newsQuery.trim().isNotEmpty
                ? CntEmptyState(
                    kind: CntEmptyKind.filtered,
                    title: 'Nada nestes filtros',
                    message: 'Nenhuma notícia encontrada para os filtros selecionados.',
                    onAction: () {
                      _newsSearchCtrl.clear();
                      setState(() => _newsQuery = '');
                      if (state.onlyPortfolio) {
                        bloc.add(const NewsPortfolioOnlyToggled(false));
                      }
                    },
                  )
                : const CntEmptyState(
                    kind: CntEmptyKind.unavailable,
                    title: 'Sem notícias agora',
                    message: 'Nenhuma notícia disponível no momento.',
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
                  itemBuilder: (_, item, i) {
                    final news = _NewsItem(
                      item: item,
                      featured: i == 0,
                      owned: state.portfolioTickers,
                    );
                    return i == 0
                        ? Padding(
                            padding: const EdgeInsets.only(bottom: CntSpace.x2),
                            child: CntCardSurface(child: news),
                          )
                        : CntDataRow(
                            divider: i < items.length - 1,
                            child: news,
                          );
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildFocusTab(BuildContext context, NewsFocusState state) {
    final indicators = state.focusIndicators;
    final loading =
        (state.focusPending || state.status == NewsFocusStatus.initial) &&
        indicators.isEmpty;
    if (state.focusFailed && indicators.isEmpty) {
      return CntLoadFailure(
        subject: 'o Boletim Focus',
        onRetry: () => context.read<NewsFocusBloc>().add(
          const NewsSectionRequested(NewsSection.focus),
        ),
      );
    }
    final index = indicators.indexWhere(
      (item) => item.name == _selectedIndicator,
    );
    final safeIdx = index < 0 ? 0 : index;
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
              action: CntButton.ghost(
                label: 'Atualizar',
                icon: CntIcons.refresh,
                size: CntControlSize.sm,
                onPressed: state.focusPending
                    ? null
                    : () => context.read<NewsFocusBloc>().add(
                        const NewsSectionRequested(NewsSection.focus),
                      ),
              ),
              child: selected == null && !loading
                  ? const CntEmptyState(
                      kind: CntEmptyKind.unavailable,
                      title: 'Boletim sem projeções',
                      message:
                          'Nenhuma projeção disponível no boletim recebido.',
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
                        const NewsSectionRequested(NewsSection.focus),
                      ),
                    )
                  : const Text(
                      'Selecione um indicador para comparar as projeções por ano.',
                    ),
            ),
            const SizedBox(height: CntSpace.x3),
            if (loading || selected != null)
              FocusIndicatorGrid(
                indicators: indicators,
                selectedIndex: safeIdx,
                onSelect: (i) =>
                    setState(() => _selectedIndicator = indicators[i].name),
              ),
            if (loading || selected != null) ...[
              SizedBox(height: context.cntDensity.sectionGap),
              if (selected == null)
                const CntAreaSkeleton.custom(
                  label: 'Carregando projeções anuais',
                  child: CntBone(1, 225),
                )
              else
                FocusCharts(
                  indicator: selected,
                  selectedYear: _focusYear,
                  onYearChanged: (year) => setState(() => _focusYear = year),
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
    final c = context.cnt, t = context.cntText;
    final bloc = context.read<NewsFocusBloc>();

    final calendarFiltered =
        state.calendarOnlyPortfolio ||
        state.selectedEventCategory != null ||
        _calQuery.trim().isNotEmpty;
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
          const SizedBox(height: CntSpace.x4),
          if (state.calendarFailed)
            CntLoadFailure(
              subject: 'o calendário',
              stale: state.allEvents.isNotEmpty,
              onRetry: () =>
                  bloc.add(const NewsSectionRequested(NewsSection.calendar)),
            ),
          if (state.calendarPending && state.allEvents.isNotEmpty)
            const CntRefreshMark(),
          if ((state.calendarPending ||
                  state.status == NewsFocusStatus.initial) &&
              state.allEvents.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: CntSpace.x4),
              child: CntAreaSkeleton(
                area: SkeletonArea.calendar,
                label: 'Carregando calendário',
              ),
            )
          else if (events.isEmpty && !state.calendarFailed)
            calendarFiltered
                ? CntEmptyState(
                    kind: CntEmptyKind.filtered,
                    title: 'Nada nestes filtros',
                    message: 'Nenhum evento encontrado.',
                    onAction: () {
                      _calSearchCtrl.clear();
                      setState(() => _calQuery = '');
                      if (state.calendarOnlyPortfolio) {
                        bloc.add(const NewsCalendarPortfolioOnlyToggled(false));
                      }
                      if (state.selectedEventCategory != null) {
                        bloc.add(const NewsCalendarCategoryChanged(null));
                      }
                    },
                  )
                : const CntEmptyState(
                    kind: CntEmptyKind.unavailable,
                    title: 'Agenda vazia',
                    message: 'Nenhum evento encontrado.',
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
                  inset: CntSpace.x3,
                  divider: i < events.length - 1,
                  onTap: () => _details(
                    context,
                    _calendarTitle(e.title),
                    [
                      ('Data', _eventDate(e.date)),
                      ('Tipo', e.category),
                      if (e.source != null) ('Fonte', e.source!),
                      if (e.confirmation != null)
                        ('Confirmação', _confirmation(e.confirmation!)),
                      if (e.recordDate != null)
                        ('Direito', _eventDate(e.recordDate!)),
                      if (e.exDate != null) ('Data ex', _eventDate(e.exDate!)),
                      if (e.paymentDate != null)
                        ('Pagamento', _eventDate(e.paymentDate!)),
                      if (e.ticker?.isNotEmpty == true)
                        ('Ativo', CntFormat.friendlyTicker(e.ticker!)),
                    ],
                    note: switch (e.category) {
                      'Datas-Com' => 'A data-com indica a data de referência do direito ao provento. O pagamento pode ocorrer em outro dia.',
                      'Copom' => 'Reunião de política monetária do Banco Central do Brasil.',
                      'Fed' =>
                        'Agenda de política monetária dos Estados Unidos.',
                      'Balanços' => 'Previsão de divulgação de resultados. A empresa pode alterar a data.',
                      _ => 'Consulte a fonte oficial para confirmar a programação.',
                    },
                    ticker: e.ticker,
                  ),
                  child: Row(
                    spacing: CntSpace.x3,
                    children: [
                      _CalendarDate(e.date),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: CntSpace.x0_5,
                          children: [
                            Text(_calendarTitle(e.title), style: t.bodyStrong),
                            Text(
                              [
                                if (_parseDate(e.date) == null)
                                  'Data a confirmar',
                                if (e.ticker?.isNotEmpty == true)
                                  CntFormat.friendlyTicker(e.ticker!),
                                e.category,
                                if (e.confirmation != null)
                                  _confirmation(e.confirmation!),
                              ].join(' · '),
                              style: t.caption.copyWith(color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        CntIcons.expand,
                        size: CntSize.iconSm,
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

/// O dia e o mês num quadrado. O ano, a leitura de tela e os detalhes dizem.
class _CalendarDate extends StatelessWidget {
  const _CalendarDate(this.date);
  final String date;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, c = context.cnt;
    final day = _parseDate(date);
    final side = MediaQuery.textScalerOf(context).scale(CntSize.touch);
    return Semantics(
      label: _eventDate(date),
      excludeSemantics: true,
      child: Container(
        width: side,
        height: side,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.elevated,
          borderRadius: CntRadius.controls,
          border: c.highContrast ? Border.all(color: c.borderStrong) : null,
        ),
        child: day == null
            ? Icon(CntIcons.date, size: CntSize.iconMd, color: c.textSecondary)
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${day.day}'.padLeft(2, '0'),
                      style: t.kpiSm.copyWith(height: 1.1),
                    ),
                    Text(
                      CntFormat.month(day).split('/').first,
                      style: t.overline.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

DateTime? _parseDate(String input) {
  final value = input.trim();
  final parsed = DateTime.tryParse(value);
  return parsed == null ||
          value.length < 10 ||
          parsed.toIso8601String().substring(0, 10) != value.substring(0, 10)
      ? null
      : parsed;
}

String _eventDate(String input) => _parseDate(input) == null
    ? 'Data a confirmar'
    : CntFormat.dateBr(input.trim());

String _confirmation(String value) => switch (value) {
  'scheduled' => 'Agendado',
  'estimated' => 'Estimativa',
  _ => 'A confirmar',
};

void _openInMarket(BuildContext context, String ticker) => context.go(
  '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(ticker)}',
);

void _details(
  BuildContext context,
  String title,
  List<(String, String)> rows, {
  String? note,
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
        spacing: CntSpace.x4,
        children: [
          Text(title, style: sheet.cntText.sectionTitle),
          CntKeyValueList(
            children: [
              for (final (name, value) in rows)
                CntKeyValue(label: name, value: Text(value)),
            ],
          ),
          if (note != null)
            Text(
              note,
              style: sheet.cntText.body.copyWith(
                color: sheet.cnt.textSecondary,
              ),
            ),
          if (ticker != null && ticker.trim().isNotEmpty)
            CntButton.secondary(
              label: 'Ver ${CntFormat.friendlyTicker(ticker)} no mercado',
              expand: true,
              onPressed: () {
                Navigator.pop(sheet);
                _openInMarket(context, ticker);
              },
            ),
          if (link != null)
            CntButton(
              label: 'Ler na fonte',
              trailingIcon: CntIcons.openElsewhere,
              expand: true,
              onPressed: () => openExternalArticle(sheet, link),
            ),
        ],
      ),
    ),
  );
}

class _NewsItem extends StatelessWidget {
  const _NewsItem({
    required this.item,
    required this.featured,
    required this.owned,
  });

  final NewsItemEntity item;

  /// A primeira da lista, em card e com título de página.
  final bool featured;

  /// Códigos da carteira, para destacar os que a notícia cita.
  final List<String> owned;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final link = item.link.trim();
    final hasLink = link.startsWith('http://') || link.startsWith('https://');
    final published = item.publishedAt == null
        ? null
        : CntFormat.dateTimeBr(item.publishedAt);

    final headline = CntPressable(
      pressedScale: 1,
      borderRadius: CntRadius.controls,
      haptic: CntHapticLevel.light,
      onTap: () => _details(
        context,
        item.title,
        [
          ('Veículo', item.publisher),
          ('Publicação', published ?? 'Publicação sem data informada'),
          if (item.category.trim().isNotEmpty) ('Assunto', item.category),
          if (item.relatedTickers.isNotEmpty)
            ('Ativos relacionados', item.relatedTickers.join(', ')),
          if (item.language != null) ('Idioma', item.language!),
          if (item.collectedAt != null)
            ('Coleta', CntFormat.dateTimeBr(item.collectedAt)),
        ],
        note: hasLink ? null : 'Link da publicação indisponível.',
        link: hasLink ? item.link : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: CntSpace.x1_5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x1,
          children: [
            featured
                ? MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: CntTextStyles.displayScaler(context),
                    ),
                    child: Text(
                      item.title,
                      style: t.pageTitle.atSize(CntSpace.x6),
                    ),
                  )
                : Text(item.title, style: t.bodyStrong),
            Text(
              [
                item.publisher,
                published ?? 'Data não informada',
                if (item.category.trim().isNotEmpty) item.category,
              ].join(' · '),
              style: t.caption.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
    final mine = {for (final ticker in owned) ticker.toUpperCase()};
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x2,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              headline,
              if (item.relatedTickers.isNotEmpty)
                Wrap(
                  spacing: CntSpace.x2,
                  children: [
                    for (final ticker in item.relatedTickers.take(4))
                      Semantics(
                        button: true,
                        child: CntTapTarget(
                          alignment: Alignment.centerLeft,
                          onTap: () => _openInMarket(context, ticker),
                          builder: (_, states) => CntFocusRing(
                            focused: states.contains(WidgetState.focused),
                            child: CntBadge(
                              CntFormat.friendlyTicker(ticker),
                              tone: mine.contains(ticker.toUpperCase())
                                  ? CntTone.brand
                                  : CntTone.neutral,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        if (hasLink)
          CntIconButton(
            icon: CntIcons.openElsewhere,
            tooltip: 'Ler na fonte',
            onPressed: () => openExternalArticle(context, item.link),
          ),
      ],
    );
  }
}

String _calendarTitle(String title) {
  return title.replaceAll(
    RegExp(r'\bDividend\b', caseSensitive: false),
    'Dividendo',
  );
}
