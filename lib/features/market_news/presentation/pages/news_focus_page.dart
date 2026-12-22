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
class NewsFocusPage extends StatelessWidget {
  const NewsFocusPage({super.key});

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
      child: const _NewsFocusView(),
    );
  }
}

class _NewsFocusView extends StatefulWidget {
  const _NewsFocusView();

  @override
  State<_NewsFocusView> createState() => _NewsFocusViewState();
}

class _NewsFocusViewState extends State<_NewsFocusView> {
  static const _eventCategories = ['Balanços', 'Copom', 'Fed', 'Datas-Com'];

  final TextEditingController _newsSearchCtrl = TextEditingController();
  final TextEditingController _calSearchCtrl = TextEditingController();

  _NewsMainTab _tab = _NewsMainTab.noticias;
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
          prev.snapshot.assets.length != next.snapshot.assets.length,
      listener: (context, portfolio) {
        final tickers = portfolio.snapshot.assets
            .map((a) => a.ticker)
            .toList(growable: false);
        if (tickers.isEmpty) return;
        context.read<NewsFocusBloc>().add(
              NewsFocusLoaded(portfolioTickers: tickers),
            );
      },
      child: BlocBuilder<NewsFocusBloc, NewsFocusState>(
      builder: (context, state) {
        final newsQ = _newsSearchCtrl.text.trim().toLowerCase();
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

        final calQ = _calSearchCtrl.text.trim().toLowerCase();
        final filteredEvents = calQ.isEmpty
            ? state.visibleEvents
            : state.visibleEvents
                .where(
                  (e) =>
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
                selected: _tab,
                onChanged: (t) => setState(() => _tab = t),
                items: [
                  (
                    id: _NewsMainTab.noticias,
                    label: 'Notícias',
                    count: state.status == NewsFocusStatus.loading &&
                            state.allNews.isEmpty
                        ? null
                        : filteredNews.length,
                  ),
                  const (
                    id: _NewsMainTab.focus,
                    label: 'Boletim Focus BCB',
                    count: null,
                  ),
                  const (
                    id: _NewsMainTab.tesouro,
                    label: 'Tesouro',
                    count: null,
                  ),
                  const (
                    id: _NewsMainTab.fluxo,
                    label: 'Fluxo B3',
                    count: null,
                  ),
                  (
                    id: _NewsMainTab.calendario,
                    label: 'Calendário de Mercado',
                    count: filteredEvents.length,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (_tab == _NewsMainTab.noticias)
                _buildNewsTab(context, state, filteredNews)
              else if (_tab == _NewsMainTab.focus)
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
              else
                _buildCalendarTab(context, state, filteredEvents),
              const SizedBox(height: 18),
              // AI DAILY BRIEFING (Cloud Run /api/ai/market-briefing)
              AiMarketBriefingCard(
                headlines:
                    state.allNews.map((n) => n.title).toList(growable: false),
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

    final chips = <CntActiveFilterChip>[
      if (state.onlyPortfolio)
        CntActiveFilterChip(
          id: 'mine',
          label: 'Somente minha carteira',
          onRemove: () => bloc.add(const NewsPortfolioOnlyToggled(false)),
        ),
    ];

    return CntSectionCard(
      title: 'Feed de Notícias em Tempo Real',
      subtitle: 'Cobertura de mercado e ativos relacionados à sua carteira',
      action: OutlinedButton.icon(
        onPressed: () {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntFilterBar(
            searchController: _newsSearchCtrl,
            onSearchChanged: (_) => setState(() {}),
            searchPlaceholder: 'Buscar manchete, veículo ou ticker...',
            chips: chips,
            onClearAll: () {
              _newsSearchCtrl.clear();
              bloc.add(const NewsPortfolioOnlyToggled(false));
              setState(() {});
            },
            panelTitle: 'Filtrar notícias',
            panelContent: CntPressable(
              borderRadius: BorderRadius.circular(8),
              haptic: CntHapticLevel.selection,
              onTap: () => bloc.add(
                NewsPortfolioOnlyToggled(!state.onlyPortfolio),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(
                      state.onlyPortfolio
                          ? LucideIcons.checkSquare
                          : LucideIcons.square,
                      size: 16,
                      color: state.onlyPortfolio ? c.primary : c.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Somente ativos da minha carteira',
                      style: TextStyle(fontSize: 12, color: c.textPrimary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (state.status == NewsFocusStatus.loading && items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: CntListSkeleton(label: 'Carregando notícias'),
            )
          else if (state.status == NewsFocusStatus.failure)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Text(
                state.errorMessage ??
                    'Não foi possível carregar as notícias do mercado.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textSecondary),
              ),
            )
          else if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Text(
                state.onlyPortfolio || _newsSearchCtrl.text.trim().isNotEmpty
                    ? 'Nenhuma notícia encontrada para os filtros selecionados.'
                    : 'Nenhuma notícia disponível no momento.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textSecondary),
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.status == NewsFocusStatus.loading)
                  const CntRefreshMark(),
                CntPagedList<NewsItemEntity>(
                  items: items,
                  filterKey: '${state.onlyPortfolio}|${_newsSearchCtrl.text}',
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (_, item, i) => SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _NewsItemCard(item: item),
                        if (i < items.length - 1)
                          Divider(height: 18, color: c.borderSubtle),
                      ],
                    ),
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
    if (state.status == NewsFocusStatus.loading && indicators.isEmpty) {
      return const CntListSkeleton(label: 'Carregando Boletim Focus');
    }
    if (indicators.isEmpty) {
      return CntSectionCard(
        title: 'Boletim Focus BCB',
        subtitle: _focusMetaLabel(state),
        action: OutlinedButton.icon(
          onPressed: () {
            final tickers = context
                .read<PortfolioBloc>()
                .state
                .snapshot
                .assets
                .map((a) => a.ticker)
                .toList(growable: false);
            context
                .read<NewsFocusBloc>()
                .add(NewsFocusLoaded(portfolioTickers: tickers));
          },
          icon: const Icon(LucideIcons.refreshCw, size: 14),
          label: const Text('Atualizar'),
        ),
        child: Text(
          'Sem projeções Focus no snapshot macro atual.',
          style: TextStyle(color: c.textSecondary),
        ),
      );
    }

    final safeIdx = _selectedFocusIndex.clamp(0, indicators.length - 1);
    final selected = indicators[safeIdx];
    final history = _buildFocusHistory(selected);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isRowGrid = width >= 900;
        final isTwoCols = width >= 540;

        Widget buildFocusCard(int i) {
          return CntPressable(
            borderRadius: BorderRadius.circular(14),
            haptic: CntHapticLevel.selection,
            onTap: () => setState(() => _selectedFocusIndex = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: i == safeIdx ? c.primarySoft : c.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: i == safeIdx ? c.primary : c.borderSubtle,
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    indicators[i].name,
                    style: context.cntText.labelSemiBold,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      for (final horizon in indicators[i].visibleHorizons)
                        SizedBox(
                          width: 72,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(horizon.year, style: context.cntText.micro),
                              Text(
                                _formatFocusValue(
                                  horizon.value,
                                  indicators[i].unit,
                                ),
                                style: context.cntText.tableValue.copyWith(
                                  color: horizon.year == '2026'
                                      ? c.textPrimary
                                      : c.info,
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

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CntSectionCard(
              title: 'Boletim Focus BCB',
              subtitle: _focusMetaLabel(state),
              action: OutlinedButton.icon(
                onPressed: () {
                  final tickers = context
                      .read<PortfolioBloc>()
                      .state
                      .snapshot
                      .assets
                      .map((a) => a.ticker)
                      .toList(growable: false);
                  context
                      .read<NewsFocusBloc>()
                      .add(NewsFocusLoaded(portfolioTickers: tickers));
                },
                icon: const Icon(LucideIcons.refreshCw, size: 14),
                label: const Text('Atualizar'),
              ),
              child: const SizedBox.shrink(),
            ),
            const SizedBox(height: 12),
            if (isRowGrid)
              Row(
                children: [
                  for (var i = 0; i < indicators.length; i++) ...[
                    Expanded(child: buildFocusCard(i)),
                    if (i < indicators.length - 1) const SizedBox(width: 12),
                  ],
                ],
              )
            else if (isTwoCols)
              Column(
                children: [
                  for (var i = 0; i < indicators.length; i += 2) ...[
                    Row(
                      children: [
                        Expanded(child: buildFocusCard(i)),
                        const SizedBox(width: 12),
                        if (i + 1 < indicators.length)
                          Expanded(child: buildFocusCard(i + 1))
                        else
                          const Expanded(child: SizedBox.shrink()),
                      ],
                    ),
                    if (i + 2 < indicators.length) const SizedBox(height: 12),
                  ],
                ],
              )
            else
              Column(
                children: [
                  for (var i = 0; i < indicators.length; i++) ...[
                    buildFocusCard(i),
                    if (i < indicators.length - 1) const SizedBox(height: 10),
                  ],
                ],
              ),
            const SizedBox(height: 16),
            CntSectionCard(
              title: 'Evolução Semanal Focus — ${selected.name}',
              subtitle:
                  'Mediana das expectativas de mercado (2026–2029)',
              child: Column(
                children: [
                  CntFocusHistoryChart(
                    data: history,
                    unitSuffix: selected.unit,
                    height: 245,
                  ),
                  const SizedBox(height: 12),
                  Divider(height: 1, color: c.borderSubtle),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _FocusLegendDot(color: c.primary, label: 'Mediana 2026'),
                      _FocusLegendDot(color: c.info, label: 'Mediana 2027'),
                      if (selected.value2028 != null)
                        _FocusLegendDot(
                          color: c.positive,
                          label: 'Mediana 2028',
                        ),
                      if (selected.value2029 != null)
                        _FocusLegendDot(
                          color: c.warning,
                          label: 'Mediana 2029',
                        ),
                    ],
                  ),
                ],
              ),
            ),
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

    final chips = <CntActiveFilterChip>[
      if (state.calendarOnlyPortfolio)
        CntActiveFilterChip(
          id: 'mine',
          label: 'Somente minha carteira',
          onRemove: () =>
              bloc.add(const NewsCalendarPortfolioOnlyToggled(false)),
        ),
      if (state.selectedEventCategory != null)
        CntActiveFilterChip(
          id: 'cat',
          label: 'Tipo: ${state.selectedEventCategory}',
          onRemove: () => bloc.add(const NewsCalendarCategoryChanged(null)),
        ),
    ];

    return CntSectionCard(
      title: 'Calendário de Mercado & Eventos Macro',
      subtitle: 'Datas-com, resultados trimestrais, Copom e FOMC',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntFilterBar(
            searchController: _calSearchCtrl,
            onSearchChanged: (_) => setState(() {}),
            searchPlaceholder: 'Buscar evento, categoria ou ticker...',
            chips: chips,
            onClearAll: () {
              _calSearchCtrl.clear();
              bloc.add(const NewsCalendarCategoryChanged(null));
              setState(() {});
            },
            panelTitle: 'Filtrar calendário',
            panelContent: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                CntPressable(
                  borderRadius: BorderRadius.circular(8),
                  haptic: CntHapticLevel.selection,
                  onTap: () => bloc.add(
                    NewsCalendarPortfolioOnlyToggled(
                      !state.calendarOnlyPortfolio,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          state.calendarOnlyPortfolio
                              ? LucideIcons.checkSquare
                              : LucideIcons.square,
                          size: 16,
                          color: state.calendarOnlyPortfolio
                              ? c.primary
                              : c.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Somente minha carteira',
                          style: TextStyle(fontSize: 12, color: c.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
                _CalendarCategoryChip(
                  label: 'Todos',
                  selected: state.selectedEventCategory == null,
                  onTap: () =>
                      bloc.add(const NewsCalendarCategoryChanged(null)),
                ),
                for (final cat in _eventCategories)
                  _CalendarCategoryChip(
                    label: cat,
                    selected: state.selectedEventCategory == cat,
                    onTap: () => bloc.add(NewsCalendarCategoryChanged(cat)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (state.status == NewsFocusStatus.loading && events.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: CntListSkeleton(label: 'Carregando calendário'),
            )
          else if (events.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Text(
                'Nenhum evento encontrado.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.textSecondary),
              ),
            )
          else
            CntPagedList<MarketEventEntity>(
              items: events,
              filterKey:
                  '${state.calendarOnlyPortfolio}|${state.selectedEventCategory}|${_calSearchCtrl.text}',
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, e, i) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: c.primarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            LucideIcons.calendar,
                            size: 16,
                            color: c.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _calendarTitle(e.title),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${CntFormat.dateBr(e.date)} · ${e.category}${e.ticker != null ? ' · ${CntFormat.friendlyTicker(e.ticker!)}' : ''}',
                                style: context.cntText.label,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (i < events.length - 1)
                      Divider(height: 18, color: c.borderSubtle),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  String _focusMetaLabel(NewsFocusState state) {
    final origin = state.focusSource.trim().isEmpty
        ? 'GET /api/market/macro'
        : state.focusSource.trim();
    final when = state.focusUpdatedAt.trim().isEmpty
        ? 'horário indisponível'
        : CntFormat.dateBr(state.focusUpdatedAt);
    return 'Origem: $origin · Atualizado em $when';
  }

  List<FocusHistoryPoint> _buildFocusHistory(FocusIndicatorEntity ind) {
    if (ind.trend4Weeks.isEmpty) return const [];
    final base26 = ind.value2026;
    const weeks = ['S-3', 'S-2', 'S-1', 'Atual'];
    final deltas = ind.trend4Weeks.length >= 4
        ? ind.trend4Weeks.sublist(ind.trend4Weeks.length - 4)
        : ind.trend4Weeks;
    final labels = weeks.sublist(weeks.length - deltas.length);
    return [
      for (var i = 0; i < deltas.length; i++)
        FocusHistoryPoint(
          label: labels[i],
          value2026: deltas[i],
          value2027: deltas[i] + (ind.value2027 - base26),
          value2028: ind.value2028 == null
              ? null
              : deltas[i] + (ind.value2028! - base26),
          value2029: ind.value2029 == null
              ? null
              : deltas[i] + (ind.value2029! - base26),
        ),
    ];
  }
}

class _NewsItemCard extends StatelessWidget {
  const _NewsItemCard({required this.item});

  final NewsItemEntity item;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final hasLink = item.link.trim().startsWith('http://') ||
        item.link.trim().startsWith('https://');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CntPressable(
          borderRadius: BorderRadius.circular(8),
          haptic: CntHapticLevel.light,
          onTap: hasLink ? () => openExternalArticle(context, item.link) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              item.title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
                height: 1.35,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              item.publisher,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: c.textSecondary,
              ),
            ),
            for (final ticker in item.relatedTickers.take(4))
              CntPressable(
                borderRadius: BorderRadius.circular(6),
                haptic: CntHapticLevel.light,
                onTap: () => context.go(
                  '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(ticker)}',
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    CntFormat.friendlyTicker(ticker),
                    style: CntTheme.monoNum(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.primary,
                    ),
                  ),
                ),
              ),
            if (hasLink)
              CntPressable(
                borderRadius: BorderRadius.circular(6),
                haptic: CntHapticLevel.light,
                onTap: () => openExternalArticle(context, item.link),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Ler matéria',
                        style: t.micro.copyWith(
                          color: c.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        LucideIcons.externalLink,
                        size: 11,
                        color: c.primary,
                      ),
                    ],
                  ),
                ),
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

class _CalendarCategoryChip extends StatelessWidget {
  const _CalendarCategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return CntPressable(
      borderRadius: BorderRadius.circular(999),
      haptic: CntHapticLevel.selection,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.primarySoft : c.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? c.primary.withValues(alpha: 0.45) : c.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: t.micro.copyWith(
            fontWeight: FontWeight.w600,
            color: selected ? c.accent : c.textSecondary,
          ),
        ),
      ),
    );
  }
}

String _formatFocusValue(double value, String unit) {
  final trimmed = unit.trim();
  if (trimmed == 'R\$' || trimmed.startsWith('R\$')) {
    return CntFormat.brl(value);
  }
  return '${CntFormat.decimal(value, decimals: 2)}$unit';
}

class _FocusLegendDot extends StatelessWidget {
  const _FocusLegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: context.cnt.textSecondary),
        ),
      ],
    );
  }
}
