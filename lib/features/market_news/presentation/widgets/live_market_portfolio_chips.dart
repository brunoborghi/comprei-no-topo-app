import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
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
  });

  final String selectedSymbol;
  final ValueChanged<String> onSelectSymbol;
  final DateTime? nowUtc;

  @override
  State<LiveMarketPortfolioChips> createState() =>
      _LiveMarketPortfolioChipsState();
}

class _LiveMarketPortfolioChipsState extends State<LiveMarketPortfolioChips> {
  AssetClass? _classFilter;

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

        if (listed.isEmpty) return const SizedBox.shrink();

        final classes = {for (final asset in listed) asset.assetClass}
            .toList(growable: false);

        final filtered = _classFilter == null
            ? listed
            : listed
                  .where((asset) => asset.assetClass == _classFilter)
                  .toList(growable: false);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Classe', style: context.cntText.micro),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                CntFilterChip(
                  label: 'Todas',
                  selected: _classFilter == null,
                  onTap: () => setState(() => _classFilter = null),
                ),
                for (final assetClass in classes)
                  CntFilterChip(
                    label: assetClass.label,
                    selected: _classFilter == assetClass,
                    onTap: () {
                      final next = listed
                          .where((asset) => asset.assetClass == assetClass)
                          .toList(growable: false);
                      setState(() => _classFilter = assetClass);
                      final selected = widget.selectedSymbol.toUpperCase();
                      final stillVisible = next.any(
                        (asset) => asset.ticker.toUpperCase() == selected,
                      );
                      if (!stillVisible && next.isNotEmpty) {
                        widget.onSelectSymbol(next.first.ticker);
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Carteira', style: context.cntText.micro),
            const SizedBox(height: 8),
            MarketQuoteStrip(
              quotes: [
                for (final asset in filtered)
                  (ticker: asset.ticker, change: asset.dailyChangePct),
              ],
              selectedSymbol: widget.selectedSymbol,
              nowUtc: widget.nowUtc ?? DateTime.now().toUtc(),
              onSelectSymbol: widget.onSelectSymbol,
            ),
          ],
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
  });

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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.primarySoft : c.elevated.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? c.primary : c.borderSubtle),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ticker,
              style: t.micro.copyWith(
                fontWeight: FontWeight.w700,
                color: selected ? c.accent : c.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              change == null ? '—' : AppFormatters.percent(change!),
              style: t.micro.copyWith(
                fontWeight: FontWeight.w700,
                color: change == null
                    ? c.textSecondary
                    : change! >= 0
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
