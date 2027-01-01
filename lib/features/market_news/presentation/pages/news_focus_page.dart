import 'dart:async';

import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/leave_to.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_host.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_series_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/market_news_surfaces.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/calendar_event_labels.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/dados_de_mercado_widgets.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/focus_charts.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_actions.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/panorama_blocks.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/panorama_lead.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/news/news_labels.dart';
import 'package:comprei_no_topo_app/shared/news/news_views.dart';
import 'package:comprei_no_topo_app/shared/portfolio/calendar_categories.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_filters.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'news_focus_page_calendar.dart';
part 'news_focus_page_focus.dart';
part 'news_focus_page_news.dart';

class NewsFocusPage extends StatelessWidget {
  const NewsFocusPage({
    super.key,
    this.initialSection = PanoramaSection.noticias,
    this.initialTicker,
  });
  final PanoramaSection initialSection;

  /// Abre as notícias já buscando por este ativo.
  final String? initialTicker;

  /// O endereço não diz a aba: vale a primeira da ordem da pessoa.
  bool _unnamed(BuildContext context) =>
      initialSection == PanoramaSection.noticias &&
      initialTicker == null &&
      // Aberta por cima da moldura, a página não tem endereço próprio.
      ModalRoute.settingsOf(context) is Page &&
      GoRouter.maybeOf(context) != null &&
      !GoRouterState.of(context).uri.queryParameters.containsKey('tab');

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
            final bloc = ScreenFactory.newsFocusBloc();
            if (initialTicker case final ticker?) {
              bloc.add(NewsTickerRequested(ticker));
            }
            return bloc..add(
              NewsFocusLoaded(portfolioTickers: tickers, sections: const {}),
            );
          },
        ),
        BlocProvider<MarketSeriesBloc>(
          create: (_) => ScreenFactory.marketSeriesBloc(),
        ),
      ],
      child: BlocListener<PortfolioFeed, PortfolioView>(
        listenWhen: (prev, next) =>
            prev.snapshot.assets.map((a) => a.ticker).join(',') !=
            next.snapshot.assets.map((a) => a.ticker).join(','),
        listener: (context, portfolio) => context.read<NewsFocusBloc>().add(
          NewsFocusLoaded(
            portfolioTickers: portfolio.snapshot.assets
                .map((a) => a.ticker)
                .toList(growable: false),
            sections: const {},
          ),
        ),
        child: NewsFocusView(
          initialSection: _unnamed(context) ? null : initialSection,
          initialTicker: initialTicker,
        ),
      ),
    );
  }
}

/// O Panorama com os blocs que já existem acima dele. O app usa [NewsFocusPage],
/// que os cria e acompanha a carteira.
class NewsFocusView extends StatefulWidget {
  const NewsFocusView({
    super.key,
    required this.initialSection,
    this.initialTicker,
  });

  /// Nula, a da primeira aba na ordem da pessoa.
  final PanoramaSection? initialSection;
  final String? initialTicker;

  @override
  State<NewsFocusView> createState() => _NewsFocusViewState();
}

class _NewsFocusViewState extends VisibleScreenState<NewsFocusView> {
  String _newsQuery = '', _calQuery = '';

  final TextEditingController _newsSearchCtrl = TextEditingController();
  final TextEditingController _calSearchCtrl = TextEditingController();

  late PanoramaSection _section;
  PanoramaSection _economy = PanoramaSection.focus;
  PanoramaSection _market = PanoramaSection.tesouro;

  PanoramaTab get _tab => switch (_section) {
    PanoramaSection.noticias => PanoramaTab.noticias,
    PanoramaSection.focus ||
    PanoramaSection.indicadores => PanoramaTab.economia,
    PanoramaSection.tesouro || PanoramaSection.fluxo => PanoramaTab.mercados,
    PanoramaSection.calendario => PanoramaTab.calendario,
  };

  @override
  void initState() {
    super.initState();
    ScreenRefresh.instance.addListener(_refreshTab);
    _searchTicker();
  }

  @override
  void visibilityChanged() {}

  RemoteSettings? _platform;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final before = _platform, now = _platform = context.settings;
    if (before == null) {
      _activate(widget.initialSection ?? firstPanoramaTab(context).opening);
      return;
    }
    // Religada pelo administrador, a aba pede o que ainda falta.
    if (now.newsEnabled != before.newsEnabled ||
        now.aiEnabled != before.aiEnabled) {
      _ask(_tab);
    }
    // Sem a IA, o resumo sai da tela, e a manchete dele sai da frase.
    if (before.aiEnabled && !now.aiEnabled) {
      scheduleMicrotask(() {
        if (mounted) _briefingHeadline.value = null;
      });
    }
  }

  /// Puxar a página relê tudo o que a aba mostra, sem a guarda.
  void _refreshTab() {
    if (screenVisible) _ask(_tab, again: true);
  }

  void _searchTicker() {
    if (widget.initialTicker case final ticker?) {
      _newsSearchCtrl.text = _newsQuery = ticker;
    }
  }

  @override
  void didUpdateWidget(covariant NewsFocusView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSection != widget.initialSection) {
      _activate(widget.initialSection ?? firstPanoramaTab(context).opening);
    }
    if (oldWidget.initialTicker != widget.initialTicker) {
      _searchTicker();
      if (widget.initialTicker case final ticker?) {
        context.read<NewsFocusBloc>().add(NewsTickerRequested(ticker));
      }
    }
  }

  void _activate(PanoramaSection section) {
    _section = section;
    _surface = panoramaSurface(section);
    if (_tab == PanoramaTab.economia) _economy = section;
    if (_tab == PanoramaTab.mercados) _market = section;
    _ask(_tab);
  }

  /// Pede o que a aba mostra. Sem [again], os blocs ignoram o que já foi aberto.
  void _ask(PanoramaTab tab, {bool again = false}) {
    void news(NewsSection section) => context.read<NewsFocusBloc>().add(
      again ? NewsSectionRequested(section) : NewsSectionOpened(section),
    );
    void series(MarketSection section) => context.read<MarketSeriesBloc>().add(
      again
          ? MarketSeriesRequested(section)
          : MarketSeriesRequested.opened(section),
    );
    switch (tab) {
      case PanoramaTab.noticias:
        final platform = context.settingsNow;
        if (platform.newsEnabled) news(NewsSection.feed);
        // O resumo do dia, nesta aba, usa as projeções.
        if (platform.aiEnabled) news(NewsSection.focus);
      case PanoramaTab.economia:
        news(NewsSection.focus);
        series(MarketSection.macro);
      case PanoramaTab.mercados:
        series(MarketSection.treasury);
        series(MarketSection.flow);
      case PanoramaTab.calendario:
        news(NewsSection.calendar);
    }
  }

  void _select(PanoramaSection section) {
    if (section == _section) return;
    setState(() => _activate(section));
    // The calendar can also open as a standalone command over another route.
    final router = GoRouter.maybeOf(context);
    if (router?.routeInformationProvider.value.uri.path ==
        AppDestination.noticias.path) {
      router!.go(
        section == PanoramaSection.noticias ? newsPath(context) : section.path,
      );
    }
  }

  static final _newsSurface = panoramaSurface(PanoramaSection.noticias);

  /// O modo Organizar é o da seção aberta.
  CntArrangeSurface _surface = _newsSurface;

  /// Tesouro e Fluxo são o mesmo conteúdo: a categoria escolhida fica.
  final _marketTab = GlobalKey();

  /// Do resumo do dia à vista no cartão.
  final _briefingHeadline = ValueNotifier<String?>(null);

  String? _selectedIndicator;
  String? _focusYear;

  /// As seções em outros arquivos mudam o estado por aqui.
  void _update(VoidCallback change) => setState(change);

  @override
  void dispose() {
    ScreenRefresh.instance.removeListener(_refreshTab);
    _newsSearchCtrl.dispose();
    _calSearchCtrl.dispose();
    _briefingHeadline.dispose();
    super.dispose();
  }

  /// Repete a consulta da seção aberta.
  void _reload(BuildContext context) {
    final news = context.read<NewsFocusBloc>();
    final series = context.read<MarketSeriesBloc>();
    switch (_section) {
      case PanoramaSection.noticias:
        if (context.settingsNow.newsEnabled) {
          news.add(const NewsSectionRequested(NewsSection.feed));
        }
      case PanoramaSection.focus:
        news.add(const NewsSectionRequested(NewsSection.focus));
      case PanoramaSection.calendario:
        news.add(const NewsSectionRequested(NewsSection.calendar));
      case PanoramaSection.indicadores:
        series.add(const MarketSeriesRequested(MarketSection.macro));
      case PanoramaSection.tesouro:
        series.add(const MarketSeriesRequested(MarketSection.treasury));
      case PanoramaSection.fluxo:
        series.add(const MarketSeriesRequested(MarketSection.flow));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min;

    return BlocBuilder<NewsFocusBloc, NewsFocusState>(
      builder: (context, state) {
        final news = _matchingNews(state, _newsQuery);
        final events = _matchingEvents(state, _calQuery);
        final feed =
            _tab == PanoramaTab.noticias || _tab == PanoramaTab.calendario;
        final platform = context.settings;
        final newsOff = _tab == PanoramaTab.noticias && !platform.newsEnabled;
        final newsTab = _buildNewsTab(context, state, news);
        return CntArrangeHost(
          surface: _surface,
          child: CntPageScaffold(
            notice: CntOfflineNotice(onRetry: () => _reload(context)),
            tabs: CntUnderlineTabs<PanoramaTab>.labels(
              expand: !isWide,
              selected: _tab,
              onChanged: (tab) => _select(switch (tab) {
                PanoramaTab.noticias => PanoramaSection.noticias,
                PanoramaTab.economia => _economy,
                PanoramaTab.mercados => _market,
                PanoramaTab.calendario => PanoramaSection.calendario,
              }),
              items: [
                for (final tab in PanoramaTab.values)
                  (id: tab, label: tab.label),
              ],
              order: (surface: panoramaTabs, idOf: (tab) => tab.name),
            ),
            controls: feed && !newsOff
                ? CntArrangeInert(
                    child: _feedStatus(
                      context,
                      state,
                      news.length,
                      events.length,
                    ),
                  )
                : null,
            // Uma seção só: em lista, a página das notícias e o resumo gerado se
            // perderiam ao sair da tela. Por isso a frase abre a seção, e não
            // `lead`: entrando e saindo dali, ela trocaria a seção de lugar.
            body: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Sem notícias, não há o que contar: fica só a manchete da IA.
                  if (feed)
                    CntArrangeInert(
                      child: ValueListenableBuilder(
                        valueListenable: _briefingHeadline,
                        builder: (_, headline, lead) =>
                            newsOff && headline == null
                            ? const SizedBox.shrink()
                            : lead!,
                        child: PanoramaLead(
                          _section,
                          briefingHeadline: _briefingHeadline,
                        ),
                      ),
                    ),
                  Visibility(
                    key: const ValueKey('noticias'),
                    visible: _tab == PanoramaTab.noticias,
                    maintainState: true,
                    child: !platform.aiEnabled
                        ? CntArrangeBlocks(
                            surface: _newsSurface,
                            blocks: {PanoramaBlock.list: newsTab},
                          )
                        : PanoramaBlocks(
                            surface: _newsSurface,
                            main: (id: PanoramaBlock.list, child: newsTab),
                            support: (
                              id: PanoramaBlock.briefing,
                              child:
                                  NotificationListener<BriefingHeadlineChanged>(
                                    onNotification: (briefing) {
                                      _briefingHeadline.value =
                                          briefing.headline;
                                      return true;
                                    },
                                    child: MarketActions.of(context).briefing(
                                      headlines: [
                                        if (platform.newsEnabled)
                                          for (final item in state.allNews)
                                            item.title,
                                      ],
                                      focusIndicators: state.focusIndicators,
                                    ),
                                  ),
                            ),
                          ),
                  ),
                  if (!feed)
                    CntArrangeInert(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: CntSegmentedTabs<PanoramaSection>(
                              items: [
                                for (final section
                                    in _tab == PanoramaTab.economia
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
                          PanoramaLead(
                            _section,
                            briefingHeadline: _briefingHeadline,
                          ),
                        ],
                      ),
                    ),
                  switch (_section) {
                    PanoramaSection.noticias => const SizedBox.shrink(),
                    PanoramaSection.focus => _buildFocusTab(context, state),
                    PanoramaSection.indicadores =>
                      const BcbMacroAndEttjSection(),
                    PanoramaSection.tesouro => _only(
                      PanoramaBlock.treasury,
                      TreasuryAndInvestorFlowTab(
                        key: _marketTab,
                        section: TreasuryFlowSection.treasury,
                      ),
                    ),
                    PanoramaSection.fluxo => _only(
                      PanoramaBlock.flow,
                      TreasuryAndInvestorFlowTab(
                        key: _marketTab,
                        section: TreasuryFlowSection.flow,
                      ),
                    ),
                    PanoramaSection.calendario => _only(
                      PanoramaBlock.agenda,
                      _buildCalendarTab(context, state, events),
                    ),
                  },
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _only(String id, Widget child) => CntArrangeBlocks(
    key: ValueKey(id),
    surface: _surface,
    blocks: {id: child},
  );

  Widget _feedStatus(
    BuildContext context,
    NewsFocusState state,
    int newsCount,
    int eventCount,
  ) {
    final calendar = _tab == PanoramaTab.calendario;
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
          onPressed: busy ? null : () => _reload(context),
        ),
      ],
    );
  }
}

void _openInMarket(BuildContext context, String ticker) => leaveTo(
  GoRouter.of(context),
  '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(ticker)}',
);

void _details(
  BuildContext context,
  String title,
  List<(String, String)> rows, {
  String? note,
  String? ticker,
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
            CntReadingWidth(
              child: Text(
                note,
                style: sheet.cntText.body.copyWith(
                  color: sheet.cnt.textSecondary,
                ),
              ),
            ),
          if (ticker != null && ticker.trim().isNotEmpty)
            CntButton.secondary(
              label: 'Ver ${CntFormat.friendlyTicker(ticker)} no mercado',
              expand: true,
              onPressed: () => _openInMarket(context, ticker),
            ),
        ],
      ),
    ),
  );
}
