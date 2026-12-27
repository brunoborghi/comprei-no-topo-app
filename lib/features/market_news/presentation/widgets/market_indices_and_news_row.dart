import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_overview_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Section 4: Pulso de Mercado & Focus BCB (5 cols) + Últimas Notícias e Fatos Relevantes (7 cols)
/// (1:1 with `MarketIndicesAndNewsRow` in `OverviewWidgets.tsx`).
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
  final bool isWide, pendingPortfolio, quotesPending;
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

  void _loadNews() {
    if (widget.news == null) {
      _bloc?.add(OverviewNewsRequested(widget.portfolioTickers));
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
    );
    final newsCard = _RecentNewsPreviewCard(
      news: widget.news ?? state.news?.dataOrNull ?? const [],
      loading: _bloc != null && widget.news == null && state.news == null,
    );
    final isWide = widget.isWide;

    if (isWide) {
      return CntEqualHeightRow(
        gap: 32,
        flexes: const [5, 7],
        children: [indicesCard, newsCard],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        indicesCard,
        Divider(height: 40, color: context.cnt.borderSubtle),
        newsCard,
      ],
    );
  }
}

class _MarketPulseFocusCard extends StatelessWidget {
  const _MarketPulseFocusCard({
    required this.liveQuotes,
    required this.focusIndicators,
    required this.loadingFocus,
    required this.loadingQuotes,
  });

  final Map<String, LiveQuoteEntity> liveQuotes;
  final List<FocusIndicatorEntity> focusIndicators;
  final bool loadingFocus, loadingQuotes;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    final ibov = liveQuotes['^BVSP'];
    final usd = liveQuotes['USDBRL=X'];
    final sp500 = liveQuotes['^GSPC'];
    final ifix =
        liveQuotes['IFIX.SA'] ?? liveQuotes['IFIX'] ?? liveQuotes['^IFIX'];

    final indices = [
      (
        label: 'IBOVESPA',
        value: ibov != null ? CntFormat.points(ibov.price) : '—',
        change: ibov?.changePct,
      ),
      (
        label: 'Dólar (USD/BRL)',
        value: usd != null ? AppFormatters.brl(usd.price) : '—',
        change: usd?.changePct,
      ),
      (
        label: 'S&P 500',
        value: sp500 != null ? CntFormat.points(sp500.price) : '—',
        change: sp500?.changePct,
      ),
      (
        label: 'IFIX',
        value:
            ifix != null && CntFormat.isPlausibleMarketPrice('IFIX', ifix.price)
            ? CntFormat.points(ifix.price)
            : '—',
        change:
            ifix != null && CntFormat.isPlausibleMarketPrice('IFIX', ifix.price)
            ? ifix.changePct
            : null,
      ),
    ];

    return CntSectionCard(
      embedded: true,
      title: 'Pulso de Mercado & Focus BCB',
      subtitle: 'Referências macro e índices globais',
      action: CntActionLink(
        label: 'Gráficos',
        onTap: () => context.go(AppDestination.mercado.path),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntEqualHeightRow(
            gap: 10,
            children: [
              _IndexMiniTile(loading: loadingQuotes, item: indices[0]),
              _IndexMiniTile(loading: loadingQuotes, item: indices[1]),
            ],
          ),
          const SizedBox(height: 10),
          CntEqualHeightRow(
            gap: 10,
            children: [
              _IndexMiniTile(loading: loadingQuotes, item: indices[2]),
              _IndexMiniTile(loading: loadingQuotes, item: indices[3]),
            ],
          ),
          const SizedBox(height: 14),
          CntPressable(
            onTap: () => context.go(PanoramaSection.focus.path),
            borderRadius: CntRadius.panels,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: c.elevated.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Wrap(
                spacing: 10,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.landmark, size: 15, color: c.primary),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Boletim Focus BCB',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (loadingFocus)
                    const SizedBox(
                      width: 160,
                      child: CntAreaSkeleton.custom(
                        label: 'Carregando Focus',
                        child: CntBone(1, 14),
                      ),
                    )
                  else
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: [
                        Text(
                          _focusLabel('Selic'),
                          style: CntTheme.monoNum(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.info,
                          ),
                        ),
                        Text(
                          _focusLabel('IPCA'),
                          style: CntTheme.monoNum(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.warning,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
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

class _IndexMiniTile extends StatelessWidget {
  const _IndexMiniTile({required this.item, required this.loading});
  final bool loading;

  final ({String label, String value, double? change}) item;

  @override
  Widget build(BuildContext context) {
    final change = item.change;

    final symbol = switch (item.label.toUpperCase()) {
      'IBOV' || 'IBOVESPA' => '^BVSP',
      'S&P 500' => '^GSPC',
      'DÓLAR' || 'USD/BRL' || 'DÓLAR (USD/BRL)' => 'USDBRL=X',
      'IFIX' => 'IFIX.SA',
      'BTC' || 'BITCOIN' => 'BTC-USD',
      _ => item.label,
    };

    return CntPressable(
      borderRadius: CntRadius.panels,
      haptic: CntHapticLevel.light,
      onTap: () => context.go(
        '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(symbol)}',
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: CntMetric(
          tone: CntCardTone.inset,
          label: item.label,
          value: loading && item.value == '—' ? null : Text(item.value),
          caption: change == null
              ? (loading
                    ? const CntSkeleton(height: 12, width: 44)
                    : const Text('—'))
              : CntMetricChange(
                  change: change,
                  child: Text(AppFormatters.percent(change)),
                ),
        ),
      ),
    );
  }
}

class _RecentNewsPreviewCard extends StatelessWidget {
  const _RecentNewsPreviewCard({required this.news, required this.loading});

  final List<NewsItemEntity> news;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    final t = context.cntText;
    final isMobile = MediaQuery.sizeOf(context).width < 768;
    final headlines = news.take(4).toList(growable: false);

    return CntSectionCard(
      embedded: true,
      title: 'Últimas Notícias e Fatos Relevantes',
      subtitle: 'Monitoramento contínuo da sua carteira e macroeconomia',
      action: CntActionLink(
        label: 'Notícias',
        onTap: () => context.go(AppDestination.noticias.path),
      ),
      loadingPlaceholder: loading
          ? Column(
              spacing: 16,
              children: [
                for (var i = 0; i < 4; i++)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      const Row(
                        spacing: 12,
                        children: [
                          SizedBox(width: 56, child: CntBone(1, 16)),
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
      child: headlines.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Nenhuma notícia disponível no momento.',
                style: TextStyle(fontSize: 13, color: c.textSecondary),
              ),
            )
          : Column(
              children: [
                for (var i = 0; i < headlines.length; i++)
                  CntDataRow(
                    inset: 12,
                    divider: i < headlines.length - 1,
                    onTap: () => context.go(AppDestination.noticias.path),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 5,
                      children: [
                        Text(
                          headlines[i].title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodySemiBold.copyWith(height: 1.35),
                        ),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          children: [
                            if (headlines[i].category.isNotEmpty)
                              Text(
                                headlines[i].category,
                                style: t.labelSemiBold.copyWith(
                                  color: c.accent,
                                ),
                              ),
                            Text(
                              '${headlines[i].publisher} · ${CntFormat.dateTimeBr(headlines[i].publishedAt)}',
                              style: t.micro,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
