import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_quote_tile.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_overview_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// "Mercado hoje", com o Boletim Focus, e "Últimas notícias". Lado a lado, em 5
/// e 7 partes, só quando a própria área permite.
class MarketIndicesAndNewsRow extends StatefulWidget {
  const MarketIndicesAndNewsRow({
    super.key,
    required this.liveQuotes,
    required this.isWide,
    this.news,
    this.repository,
    this.portfolioTickers = const [],
    this.pendingPortfolio = false,
    this.quotesPending = false,
    this.focusIndicators,
  });

  final Map<String, LiveQuoteEntity> liveQuotes;

  /// A tela aceita os dois lado a lado. Numa área estreita, empilham assim mesmo.
  final bool isWide;
  final bool pendingPortfolio, quotesPending;
  final List<NewsItemEntity>? news;
  final LiveMarketRepository? repository;
  final Iterable<String> portfolioTickers;
  final List<FocusIndicatorEntity>? focusIndicators;

  @override
  State<MarketIndicesAndNewsRow> createState() =>
      _MarketIndicesAndNewsRowState();
}

class _MarketIndicesAndNewsRowState extends State<MarketIndicesAndNewsRow> {
  MarketOverviewBloc? _bloc;

  @override
  void initState() {
    super.initState();
    final repository = widget.repository;
    if (repository == null) return;
    _bloc = MarketOverviewBloc(repository);
    if (widget.focusIndicators == null) {
      _bloc!.add(const OverviewFocusRequested());
    }
    if (!widget.pendingPortfolio) _loadNews();
  }

  @override
  void didUpdateWidget(covariant MarketIndicesAndNewsRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pendingPortfolio && !widget.pendingPortfolio) _loadNews();
  }

  void _loadNews({bool retry = false}) {
    if (widget.news == null) {
      _bloc?.add(OverviewNewsRequested(widget.portfolioTickers, retry: retry));
    }
  }

  @override
  void dispose() {
    _bloc?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = _bloc;
    if (bloc == null) return _panel(context, const MarketOverviewState());
    return BlocBuilder<MarketOverviewBloc, MarketOverviewState>(
      bloc: bloc,
      builder: _panel,
    );
  }

  Widget _panel(BuildContext context, MarketOverviewState state) {
    final indicesCard = _MarketPulseFocusCard(
      liveQuotes: widget.liveQuotes,
      focusIndicators:
          widget.focusIndicators ??
          state.focus?.dataOrNull?.indicators ??
          const [],
      loadingFocus:
          _bloc != null &&
          widget.focusIndicators == null &&
          state.focus == null,
      loadingQuotes: widget.pendingPortfolio || widget.quotesPending,
      onRetryFocus:
          widget.focusIndicators == null && (state.focus?.isErr ?? false)
          ? () => _bloc?.add(const OverviewFocusRequested(retry: true))
          : null,
    );
    final newsCard = _RecentNewsPreviewCard(
      news: widget.news ?? state.news?.dataOrNull ?? const [],
      loading: _bloc != null && widget.news == null && state.news == null,
      onRetry: widget.news == null && (state.news?.isErr ?? false)
          ? () => _loadNews(retry: true)
          : null,
    );
    // Abaixo disto, um dos dois ficaria mais estreito que a coluna lateral.
    final least = MediaQuery.textScalerOf(context)
        .scale(CntPageScaffold.asideMin * 12 / 5 + CntSpace.x8);
    return LayoutBuilder(
      builder: (context, box) => widget.isWide && box.maxWidth >= least
          ? CntEqualHeightRow(
              gap: CntSpace.x8,
              flexes: const [5, 7],
              children: [indicesCard, newsCard],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: context.cntDensity.sectionGap,
              children: [indicesCard, newsCard],
            ),
    );
  }
}

class _MarketPulseFocusCard extends StatelessWidget {
  const _MarketPulseFocusCard({
    required this.liveQuotes,
    required this.focusIndicators,
    required this.loadingFocus,
    required this.loadingQuotes,
    this.onRetryFocus,
  });

  final Map<String, LiveQuoteEntity> liveQuotes;
  final List<FocusIndicatorEntity> focusIndicators;
  final bool loadingFocus, loadingQuotes;

  /// A leitura do Focus falhou.
  final VoidCallback? onRetryFocus;

  @override
  Widget build(BuildContext context) {
    final ifix =
        liveQuotes['IFIX.SA'] ?? liveQuotes['IFIX'] ?? liveQuotes['^IFIX'];
    Widget tile(
      String label,
      String symbol,
      LiveQuoteEntity? quote,
      String Function(double) format,
    ) => CntQuoteTile(
      label: label,
      price: quote?.price,
      format: format,
      change: quote?.changePct,
      loading: loadingQuotes && quote == null,
      onTap: () => context.go(
        '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(symbol)}',
      ),
    );
    final tiles = [
      tile('Ibovespa', '^BVSP', liveQuotes['^BVSP'], CntFormat.points),
      tile('Dólar', 'USDBRL=X', liveQuotes['USDBRL=X'], CntFormat.brl),
      tile('S&P 500', '^GSPC', liveQuotes['^GSPC'], CntFormat.points),
      tile(
        'IFIX',
        'IFIX.SA',
        ifix != null && CntFormat.isPlausibleMarketPrice('IFIX', ifix.price)
            ? ifix
            : null,
        CntFormat.points,
      ),
    ];
    final focus = [_focusLabel('Selic'), _focusLabel('IPCA')];

    return CntSectionCard(
      embedded: true,
      title: 'Mercado hoje',
      action: CntActionLink(
        label: 'Gráficos',
        onTap: () => context.go(AppDestination.mercado.path),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final pair in [tiles.take(2), tiles.skip(2)]) ...[
            CntEqualHeightRow(gap: CntSpace.x2, children: pair.toList()),
            const SizedBox(height: CntSpace.x2),
          ],
          if (onRetryFocus case final retry?)
            CntLoadFailure(
              subject: 'o Boletim Focus',
              size: CntStateSize.inline,
              onRetry: retry,
            )
          else
            CntPending(
              loading: loadingFocus,
              label: 'Carregando Focus',
              placeholder: const CntBone(1, CntSize.touch),
              child: CntLinkCard(
                icon: LucideIcons.landmark,
                title: 'Boletim Focus',
                subtitle: focus.join(' · '),
                flat: true,
                onTap: () => context.go(PanoramaSection.focus.path),
              ),
            ),
        ],
      ),
    );
  }

  String _focusLabel(String needle) {
    for (final row in focusIndicators) {
      if (row.name.toLowerCase().contains(needle.toLowerCase()) &&
          row.visibleHorizons.isNotEmpty) {
        return '$needle ${row.visibleHorizons.first.year}: ${CntFormat.percent(row.visibleHorizons.first.value)}';
      }
    }
    return '$needle —';
  }
}

class _RecentNewsPreviewCard extends StatelessWidget {
  const _RecentNewsPreviewCard({
    required this.news,
    required this.loading,
    this.onRetry,
  });

  final List<NewsItemEntity> news;
  final bool loading;

  /// A leitura falhou: não é uma lista vazia.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    final t = context.cntText;
    final isMobile =
        MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min;
    final headlines = news.take(4).toList(growable: false);

    return CntSectionCard(
      embedded: true,
      title: 'Últimas notícias',
      action: CntActionLink(
        label: 'Notícias',
        onTap: () => context.go(AppDestination.noticias.path),
      ),
      loadingPlaceholder: loading
          ? Column(
              spacing: CntSpace.x4,
              children: [
                for (var i = 0; i < 4; i++)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: CntSpace.x2,
                    children: [
                      const Row(
                        spacing: CntSpace.x3,
                        children: [
                          SizedBox(width: CntSpace.x12, child: CntBone(1, 16)),
                          Expanded(child: CntBone(.48, 12)),
                        ],
                      ),
                      const CntBone(.96, 15),
                      if (isMobile) const CntBone(.66, 15),
                    ],
                  ),
              ],
            )
          : null,
      child: onRetry != null
          ? CntLoadFailure(subject: 'as notícias', onRetry: onRetry!)
          : headlines.isEmpty
          ? const CntEmptyState(
              kind: CntEmptyKind.unavailable,
              title: 'Sem notícias agora',
              message: 'Nenhuma notícia disponível no momento.',
            )
          : Column(
              children: [
                for (var i = 0; i < headlines.length; i++)
                  CntDataRow(
                    inset: CntSpace.x3,
                    divider: i < headlines.length - 1,
                    onTap: () => context.go(AppDestination.noticias.path),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: CntSpace.x1,
                      children: [
                        Text(
                          headlines[i].title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodyStrong,
                        ),
                        Text(
                          [
                            headlines[i].publisher,
                            CntFormat.dateTimeBr(headlines[i].publishedAt),
                            if (headlines[i].category.isNotEmpty)
                              headlines[i].category,
                          ].join(' · '),
                          style: t.caption.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
