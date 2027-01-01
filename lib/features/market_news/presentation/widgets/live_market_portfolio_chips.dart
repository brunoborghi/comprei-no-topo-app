import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_quote_tile.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/quote_session.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/quote_markets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class LiveMarketPortfolioChips extends StatefulWidget {
  const LiveMarketPortfolioChips({
    super.key,
    required this.selectedSymbol,
    required this.onSelectSymbol,
    this.nowUtc,
    this.chart,
  });

  final String selectedSymbol;
  final ValueChanged<String> onSelectSymbol;
  final DateTime? nowUtc;

  /// On wide screens the portfolio is a watchlist beside the chart.
  final Widget? chart;

  static bool _listed(PortfolioAssetEntity asset) =>
      !asset.isCustomCurveAsset &&
      CntLiveMarketHelpers.isExchangeTradedAsset(
        ticker: asset.ticker,
        assetClass: asset.assetClass.label,
      );

  static bool _waiting(PortfolioView state) =>
      state.snapshot.assets.isEmpty &&
      (state.status == PortfolioLoadStatus.initial ||
          state.status == PortfolioLoadStatus.loading);

  /// Na montagem: há ativo de bolsa, ou a carteira ainda está em leitura.
  static bool hasContent(BuildContext context) =>
      context.select<PortfolioFeed, bool>(
        (feed) =>
            _waiting(feed.state) || feed.state.snapshot.assets.any(_listed),
      );

  @override
  State<LiveMarketPortfolioChips> createState() =>
      _LiveMarketPortfolioChipsState();
}

class _LiveMarketPortfolioChipsState extends State<LiveMarketPortfolioChips> {
  AssetClass? _classFilter;
  final _watchlistScroll = ScrollController();

  @override
  void dispose() {
    _watchlistScroll.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PortfolioRefresh>().requestQuotes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessions = context.watch<SettingsCubit?>()?.state.sessions;
    return BlocBuilder<PortfolioFeed, PortfolioView>(
      buildWhen: (prev, next) =>
          prev.status != next.status ||
          prev.snapshot.assets != next.snapshot.assets ||
          prev.liveQuotes != next.liveQuotes,
      builder: (context, state) {
        final listed = state.snapshot.assets
            .where(LiveMarketPortfolioChips._listed)
            .toList(growable: false);

        final chart = widget.chart;
        // Carteira ainda em leitura não é carteira vazia: a lista guarda o lugar,
        // e o gráfico não muda de largura quando ela chega.
        final waiting = LiveMarketPortfolioChips._waiting(state);
        if (listed.isEmpty && !waiting) {
          return chart ?? const SizedBox.shrink();
        }

        final classes = {for (final asset in listed) asset.assetClass};
        final selectedClass = classes.contains(_classFilter)
            ? _classFilter
            : null;
        final filtered = listed
            .where(
              (a) => selectedClass == null || a.assetClass == selectedClass,
            )
            .toList(growable: false);
        final now = widget.nowUtc ?? DateTime.now().toUtc();
        bool closedNow(PortfolioAssetEntity asset) =>
            QuoteSessionClock.forMarket(
              QuoteMarkets.ofAsset(asset),
              now,
              sessions: sessions,
            ) ==
            QuoteSession.closed;
        void selectClass(AssetClass? next) {
          setState(() => _classFilter = next);
          if (_watchlistScroll.hasClients) _watchlistScroll.jumpTo(0);
          if (next == null) return;
          final matches = listed.where((asset) => asset.assetClass == next);
          if (!matches.any(
            (a) =>
                a.ticker.toUpperCase() == widget.selectedSymbol.toUpperCase(),
          )) {
            widget.onSelectSymbol(matches.first.ticker);
          }
        }

        final heading = Text('Carteira', style: context.cntText.sectionTitle);
        return LayoutBuilder(
          builder: (context, box) {
            final scaler = MediaQuery.textScalerOf(context);
            final least = BoxConstraints(minHeight: box.minHeight);
            // A regra da coluna lateral do andaime de página.
            if (chart != null &&
                MediaQuery.sizeOf(context).width >= CntBreakpoint.desktop.min &&
                scaler.scale(1) <= 1.3) {
              final side = (box.maxWidth * .29).clamp(
                CntPageScaffold.asideMin,
                CntPageScaffold.asideMax,
              );
              // O gráfico dá a altura, e a lista rola dentro dela.
              return Stack(
                children: [
                  ConstrainedBox(
                    constraints: least,
                    child: Padding(
                      padding: EdgeInsets.only(right: side + CntSpace.x8),
                      child: chart,
                    ),
                  ),
                  Positioned(
                    key: const Key('live-market-watchlist'),
                    top: 0,
                    right: 0,
                    bottom: 0,
                    width: side,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: CntSpace.x2,
                          runSpacing: CntSpace.x1,
                          children: [
                            heading,
                            if (!waiting)
                              CntFilterMenu<AssetClass?>(
                                tooltip: 'Filtrar carteira por classe',
                                compact: true,
                                options: {
                                  null: 'Todas as classes',
                                  for (final assetClass in classes)
                                    assetClass: assetClass.label,
                                },
                                selected: selectedClass,
                                active: selectedClass != null,
                                onSelected: selectClass,
                              ),
                          ],
                        ),
                        const SizedBox(height: CntSpace.x2),
                        Expanded(
                          child: waiting
                              ? const _WatchlistSkeleton()
                              : Scrollbar(
                                  controller: _watchlistScroll,
                                  child: ListView.builder(
                                    controller: _watchlistScroll,
                                    padding: const EdgeInsets.only(
                                      right: CntSpace.x2,
                                    ),
                                    itemCount: filtered.length,
                                    itemBuilder: (_, i) {
                                      final asset = filtered[i];
                                      return CntQuoteTile.row(
                                        label: asset.ticker,
                                        name: asset.name == asset.ticker
                                            ? null
                                            : asset.name,
                                        price: asset.currentPrice > 0
                                            ? asset.currentPrice
                                            : null,
                                        format:
                                            asset.currency == CurrencyCode.usd
                                            ? CntFormat.usd
                                            : CntFormat.brl,
                                        change: asset.dailyChangePct,
                                        freshness: closedNow(asset)
                                            ? const CntFreshness.closed(
                                                label: 'Fechado',
                                                detail:
                                                    'Fora do pregão. A variação é a '
                                                    'do último.',
                                              )
                                            : null,
                                        selected:
                                            widget.selectedSymbol
                                                .toUpperCase() ==
                                            asset.ticker.toUpperCase(),
                                        onTap: () =>
                                            widget.onSelectSymbol(asset.ticker),
                                      );
                                    },
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (chart != null) ...[
                  ConstrainedBox(constraints: least, child: chart),
                  const CntDivider(gap: CntSpace.x6),
                ],
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: CntSpace.x3,
                  runSpacing: CntSpace.x1,
                  children: [
                    heading,
                    if (!waiting)
                      CntUnderlineTabs<AssetClass?>.labels(
                        items: [
                          (id: null, label: 'Todas'),
                          for (final assetClass in classes)
                            (id: assetClass, label: assetClass.label),
                        ],
                        selected: selectedClass,
                        onChanged: selectClass,
                      ),
                  ],
                ),
                const SizedBox(height: CntSpace.x2),
                if (waiting)
                  const _WatchlistSkeleton(rows: 1)
                else
                  MarketQuoteStrip(
                    quotes: [
                      for (final asset in filtered)
                        (ticker: asset.ticker, change: asset.dailyChangePct),
                    ],
                    selectedSymbol: widget.selectedSymbol,
                    nowUtc: now,
                    closed: {
                      for (final asset in filtered)
                        if (closedNow(asset)) asset.ticker,
                    },
                    onSelectSymbol: widget.onSelectSymbol,
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

/// O lugar da lista enquanto a carteira é lida pela primeira vez.
class _WatchlistSkeleton extends StatelessWidget {
  const _WatchlistSkeleton({this.rows = 6});
  final int rows;

  @override
  Widget build(BuildContext context) => CntAreaSkeleton.custom(
    label: 'Carregando carteira',
    child: ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (var i = 0; i < rows; i++)
          SizedBox(
            height: context.cntDensity.rowMinHeight,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: CntSpace.x2),
              child: CntBone(1, double.infinity),
            ),
          ),
      ],
    ),
  );
}

class MarketQuoteStrip extends StatelessWidget {
  const MarketQuoteStrip({
    super.key,
    required this.quotes,
    required this.selectedSymbol,
    required this.nowUtc,
    this.closed,
    required this.onSelectSymbol,
  });

  final List<({String ticker, double? change})> quotes;
  final String selectedSymbol;
  final DateTime nowUtc;

  /// Os ativos fora do pregão. Nulo, vale a regra local do código de cada um.
  final Set<String>? closed;
  final ValueChanged<String> onSelectSymbol;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final closed = [
      for (final quote in quotes)
        if (this.closed?.contains(quote.ticker) ??
            QuoteSessionClock.forTicker(quote.ticker, nowUtc) ==
                QuoteSession.closed)
          quote.ticker,
    ];
    final chips = Wrap(
      spacing: CntSpace.x2,
      runSpacing: CntSpace.x2,
      children: [
        for (final quote in quotes)
          CntQuoteTile.chip(
            label: quote.ticker,
            change: quote.change,
            selected:
                selectedSymbol.toUpperCase() == quote.ticker.toUpperCase(),
            onTap: () => onSelectSymbol(quote.ticker),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x1,
      children: [
        // O chip só tem código e variação: de que pregão ela é vem antes.
        Text(
          closed.isEmpty
              ? 'Variação do dia'
              : closed.length == quotes.length
              ? 'Mercado fechado · variação do último pregão'
              : 'Variação do dia · fora do pregão: '
                    '${closed.take(3).join(', ')}'
                    '${closed.length > 3 ? ' e mais ${closed.length - 3}' : ''}',
          style: t.caption.copyWith(color: c.textSecondary),
        ),
        if (MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min)
          chips
        else
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: chips),
      ],
    );
  }
}
