import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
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
      final loading = indicators.isEmpty;
      final c = context.cnt;
      final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
      final count = loading ? 4 : indicators.length;
      final safeIdx = loading ? -1 : selectedIndex;
      final isRowGrid = width >= 900 && width >= count * 210;
      final isTwoCols = width >= 540;
      Widget buildFocusCard(int i) {
        return CntPressable(
          borderRadius: CntRadius.cards,
          haptic: CntHapticLevel.selection,
          onTap: loading ? null : () => onSelect?.call(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: EdgeInsets.all(context.cntDensity.cardPadding),
            decoration: CntCardSurface.decoration(c, selected: i == safeIdx),
            child: loading
                ? const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CntBone(.6, 18),
                      SizedBox(height: 8),
                      CntBone(.9, 36),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        indicators[i].name,
                        style: context.cntText.bodySemiBold.copyWith(
                          color: i == safeIdx ? c.primary : c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          for (final horizon in indicators[i].visibleHorizons)
                            SizedBox(
                              width: MediaQuery.textScalerOf(context).scale(78),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    horizon.year,
                                    style: context.cntText.micro,
                                  ),
                                  Text(
                                    _formatFocusValue(
                                      horizon.value,
                                      indicators[i].unit,
                                    ),
                                    style: context.cntText.tableValue.copyWith(
                                      fontSize: 17,
                                      color:
                                          horizon.year ==
                                              indicators[i]
                                                  .visibleHorizons
                                                  .first
                                                  .year
                                          ? c.textPrimary
                                          : c.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
          ),
        );
      }

      final grid = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isRowGrid)
            CntEqualHeightRow(
              gap: 12,
              children: [for (var i = 0; i < count; i++) buildFocusCard(i)],
            )
          else if (isTwoCols)
            Column(
              spacing: 12,
              children: [
                for (var i = 0; i < count; i += 2)
                  CntEqualHeightRow(
                    gap: 12,
                    children: [
                      buildFocusCard(i),
                      if (i + 1 < count)
                        buildFocusCard(i + 1)
                      else
                        const SizedBox.shrink(),
                    ],
                  ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < count; i++) ...[
                  buildFocusCard(i),
                  if (i < count - 1) const SizedBox(height: 10),
                ],
              ],
            ),
        ],
      );
      return loading
          ? CntAreaSkeleton.custom(
              label: 'Carregando Boletim Focus',
              child: grid,
            )
          : grid;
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
            padding: EdgeInsets.all(isWide ? 24 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // SUB-NAVIGATION TABS
                CntUnderlineTabs<_NewsMainTab>(
                  wrap: true,
                  selected: _tab,
                  onChanged: (t) => setState(() => _tab = t),
                  items: const [
                    (id: _NewsMainTab.noticias, label: 'Notícias', count: null),
                    (
                      id: _NewsMainTab.focus,
                      label: 'Boletim Focus BCB',
                      count: null,
                    ),
                    (id: _NewsMainTab.tesouro, label: 'Tesouro', count: null),
                    (id: _NewsMainTab.fluxo, label: 'Fluxo B3', count: null),
                    (
                      id: _NewsMainTab.calendario,
                      label: 'Calendário de Mercado',
                      count: null,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Visibility(
                  visible: _tab == _NewsMainTab.noticias,
                  maintainState: true,
                  child: _buildNewsTab(context, state, filteredNews),
                ),
                if (_tab == _NewsMainTab.focus)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const BcbMacroAndEttjSection(),
                      const SizedBox(height: 16),
                      _buildFocusTab(context, state),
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
                const SizedBox(height: 18),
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

  Widget _buildNewsTab(
    BuildContext context,
    NewsFocusState state,
    List<NewsItemEntity> items,
  ) {
    final c = context.cnt;
    final bloc = context.read<NewsFocusBloc>();

    return CntSectionCard(
      title: 'Notícias do mercado',
      subtitle:
          '${state.status == NewsFocusStatus.ready || items.isNotEmpty ? "Resultados: ${items.length} · " : ""}${state.allNews is FeedItems && (state.allNews as FeedItems).partial ? "Cobertura parcial · consulta limitada às manchetes disponíveis." : "Consulte a publicação e os ativos relacionados a cada notícia."}${state.portfolioTickers.length > 105 ? ' Cobertura personalizada limitada a 105 ativos.' : ''}',
      action: OutlinedButton.icon(
        onPressed: state.status == NewsFocusStatus.loading
            ? null
            : () {
                final tickers = context
                    .read<PortfolioBloc>()
                    .state
                    .snapshot
                    .assets
                    .map((a) => a.ticker)
                    .toList(growable: false);
                bloc.add(NewsFocusLoaded(portfolioTickers: tickers));
              },
        icon: const Icon(LucideIcons.refreshCw, size: 14),
        label: const Text('Atualizar'),
      ),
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
                    child: _NewsItemCard(item: item),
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
              title: 'Boletim Focus BCB',
              subtitle: loading
                  ? "Consultando boletim…"
                  : _focusMetaLabel(state),
              action: OutlinedButton.icon(
                onPressed: () {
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
            const SizedBox(height: 16),
            if (loading || selected != null)
              CntSectionCard(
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
                title: 'Histórico semanal',
                subtitle: selected.name,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in selected.weekly.entries)
                      OutlinedButton.icon(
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
      title: 'Agenda de mercado',
      action: OutlinedButton.icon(
        onPressed: state.calendarPending
            ? null
            : () => bloc.add(
                NewsFocusLoaded(portfolioTickers: state.portfolioTickers),
              ),
        icon: const Icon(LucideIcons.refreshCw, size: 14),
        label: const Text('Atualizar'),
      ),
      subtitle:
          '${(!state.calendarPending && !state.calendarFailed) || events.isNotEmpty ? "Eventos: ${events.length} · " : ""}Do mês anterior aos próximos 3 meses${state.allEvents is FeedItems && (state.allEvents as FeedItems).partial ? " · Cobertura parcial por fonte" : ""}${state.portfolioTickers.length > 105 ? ' · Até 105 ativos consultados' : ''}',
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
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: c.primarySoft,
                          borderRadius: CntRadius.panels,
                        ),
                        child: Icon(
                          LucideIcons.calendar,
                          size: 18,
                          color: c.accent,
                        ),
                      ),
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
                              '${_eventDate(e.date)} · ${e.category}${e.ticker?.isNotEmpty == true ? ' · ${CntFormat.friendlyTicker(e.ticker!)}' : ''}',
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
  const _NewsItemCard({required this.item});

  final NewsItemEntity item;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final hasLink =
        item.link.trim().startsWith('http://') ||
        item.link.trim().startsWith('https://');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CntPressable(
          borderRadius: BorderRadius.circular(8),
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
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              item.title,
              style: t.bodySemiBold.copyWith(height: 1.35),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(item.publisher, style: t.labelSemiBold),
            Text(
              item.publishedAt == null
                  ? 'Data não informada'
                  : CntFormat.dateTimeBr(item.publishedAt),
              style: t.micro,
            ),
            if (item.category.isNotEmpty) Text(item.category, style: t.micro),
            for (final ticker in item.relatedTickers.take(4))
              CntPressable(
                borderRadius: BorderRadius.circular(6),
                haptic: CntHapticLevel.light,
                onTap: () => context.go(
                  '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(ticker)}',
                ),
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  constraints: const BoxConstraints(
                    minHeight: 32,
                    minWidth: 44,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    CntFormat.friendlyTicker(ticker),
                    style: t.labelSemiBold.copyWith(color: c.accent),
                  ),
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

String _formatFocusValue(double value, String unit) {
  final trimmed = unit.trim();
  if (trimmed == 'R\$' || trimmed.startsWith('R\$')) {
    return CntFormat.brl(value);
  }
  return '${CntFormat.decimal(value, decimals: 2)}$unit';
}
