import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/quote_session.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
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
      context.read<PortfolioBloc>().add(const PortfolioLiveQuotesRequested());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PortfolioBloc, PortfolioState>(
      buildWhen: (prev, next) =>
          prev.snapshot.assets != next.snapshot.assets ||
          prev.liveQuotes != next.liveQuotes,
      builder: (context, state) {
        final listed = state.snapshot.assets
            .where((asset) {
              return !asset.isCustomCurveAsset &&
                  CntLiveMarketHelpers.isExchangeTradedAsset(
                    ticker: asset.ticker,
                    assetClass: asset.assetClass.label,
                  );
            })
            .toList(growable: false);

        final chart = widget.chart;
        if (listed.isEmpty) return chart ?? const SizedBox.shrink();

        final classes = {for (final asset in listed) asset.assetClass};
        final selectedClass = classes.contains(_classFilter)
            ? _classFilter
            : null;
        final filtered = listed
            .where(
              (a) => selectedClass == null || a.assetClass == selectedClass,
            )
            .toList(growable: false);
        final quotes = [
          for (final asset in filtered)
            (ticker: asset.ticker, change: asset.dailyChangePct),
        ];
        final now = widget.nowUtc ?? DateTime.now().toUtc();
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
            if (chart != null && box.maxWidth >= scaler.scale(1130)) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: chart),
                  const SizedBox(width: 28),
                  SizedBox(
                    key: const Key('live-market-watchlist'),
                    width: scaler.scale(266),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            heading,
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
                        const SizedBox(height: 10),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 660),
                          child: Scrollbar(
                            controller: _watchlistScroll,
                            child: ListView.builder(
                              controller: _watchlistScroll,
                              padding: const EdgeInsets.only(right: 10),
                              shrinkWrap: true,
                              itemCount: quotes.length,
                              itemBuilder: (_, i) {
                                final quote = quotes[i];
                                return _QuoteChip(
                                  ticker: quote.ticker,
                                  change: quote.change,
                                  selected:
                                      widget.selectedSymbol.toUpperCase() ==
                                      quote.ticker.toUpperCase(),
                                  nowUtc: now,
                                  expanded: true,
                                  onTap: () =>
                                      widget.onSelectSymbol(quote.ticker),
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
                  chart,
                  Divider(height: 40, color: context.cnt.borderSubtle),
                ],
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    heading,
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
                const SizedBox(height: 10),
                MarketQuoteStrip(
                  quotes: quotes,
                  selectedSymbol: widget.selectedSymbol,
                  nowUtc: now,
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

class MarketQuoteStrip extends StatelessWidget {
  const MarketQuoteStrip({
    super.key,
    required this.quotes,
    required this.selectedSymbol,
    required this.nowUtc,
    required this.onSelectSymbol,
  });

  final List<({String ticker, double? change})> quotes;
  final String selectedSymbol;
  final DateTime nowUtc;
  final ValueChanged<String> onSelectSymbol;

  @override
  Widget build(BuildContext context) {
    final chips = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final quote in quotes)
          _QuoteChip(
            ticker: quote.ticker,
            change: quote.change,
            selected:
                selectedSymbol.toUpperCase() == quote.ticker.toUpperCase(),
            nowUtc: nowUtc,
            onTap: () => onSelectSymbol(quote.ticker),
          ),
      ],
    );
    if (MediaQuery.sizeOf(context).width >= AppLayoutTokens.tabletMinWidth) {
      return chips;
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: chips,
    );
  }
}

class _QuoteChip extends StatelessWidget {
  const _QuoteChip({
    required this.ticker,
    required this.change,
    required this.selected,
    required this.nowUtc,
    required this.onTap,
    this.expanded = false,
  });

  final bool expanded;
  final String ticker;
  final double? change;
  final bool selected;
  final DateTime nowUtc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final session = QuoteSessionClock.forTicker(ticker, nowUtc);

    return CntPressable(
      borderRadius: BorderRadius.circular(8),
      haptic: CntHapticLevel.selection,
      onTap: onTap,
      selected: selected,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? c.primarySoft
              : expanded
              ? null
              : c.fieldWell,
          borderRadius: BorderRadius.circular(8),
          border: c.highContrast
              ? Border.all(color: selected ? c.primary : c.borderStrong)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              fit: expanded ? FlexFit.tight : FlexFit.loose,
              child: Text(
                ticker,
                style: t.labelSemiBold.copyWith(
                  color: selected ? c.accent : c.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              change == null ? '—' : AppFormatters.percent(change!),
              style: t.labelSemiBold.copyWith(
                color: change == null || change == 0
                    ? c.textSecondary
                    : change! > 0
                    ? c.positive
                    : c.negative,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              QuoteSessionClock.label(session),
              style: t.micro.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
