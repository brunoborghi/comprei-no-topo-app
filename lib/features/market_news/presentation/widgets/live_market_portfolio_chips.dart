import 'package:comprei_no_topo_app/core/pagination/cnt_paged_collection.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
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
  });

  final String selectedSymbol;
  final ValueChanged<String> onSelectSymbol;

  @override
  State<LiveMarketPortfolioChips> createState() =>
      _LiveMarketPortfolioChipsState();
}

class _LiveMarketPortfolioChipsState extends State<LiveMarketPortfolioChips> {
  AssetClass? _classFilter;
  int _page = 1;
  int _loadedLots = 1;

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
        final listed = state.snapshot.assets.where((asset) {
          return !asset.isCustomCurveAsset &&
              CntLiveMarketHelpers.isExchangeTradedAsset(
                ticker: asset.ticker,
                assetClass: asset.assetClass.label,
              );
        }).toList(growable: false);

        if (listed.isEmpty) return const SizedBox.shrink();

        final classes = {
          for (final asset in listed) asset.assetClass,
        }.toList(growable: false);

        final filtered = _classFilter == null
            ? listed
            : listed
                .where((asset) => asset.assetClass == _classFilter)
                .toList(growable: false);

        final collection = CntPagedCollection<PortfolioAssetEntity>(
          items: filtered,
          page: _page,
          filterKey: _classFilter?.name ?? 'all',
        );
        final isDesktop =
            MediaQuery.sizeOf(context).width >= AppLayoutTokens.tabletMinWidth;
        final visible = isDesktop
            ? collection.pageItems
            : collection.visibleLots(_loadedLots);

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
                  onTap: () => setState(() {
                    _classFilter = null;
                    _page = 1;
                    _loadedLots = 1;
                  }),
                ),
                for (final assetClass in classes)
                  CntFilterChip(
                    label: assetClass.label,
                    selected: _classFilter == assetClass,
                    onTap: () {
                      final next = listed
                          .where((asset) => asset.assetClass == assetClass)
                          .toList(growable: false);
                      setState(() {
                        _classFilter = assetClass;
                        _page = 1;
                        _loadedLots = 1;
                      });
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
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < visible.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    _QuoteChip(
                      asset: visible[i],
                      quote: _quoteFor(state.liveQuotes, visible[i].ticker),
                      selected: widget.selectedSymbol.toUpperCase() ==
                          visible[i].ticker.toUpperCase(),
                      onTap: () => widget.onSelectSymbol(visible[i].ticker),
                    ),
                  ],
                ],
              ),
            ),
            if (isDesktop && collection.totalPages > 1)
              CntPager(
                page: collection.safePage,
                totalPages: collection.totalPages,
                totalItems: collection.total,
                onPageChanged: (page) => setState(() => _page = page),
              )
            else if (visible.length < collection.total)
              TextButton(
                onPressed: () => setState(() => _loadedLots += 1),
                child: const Text('Carregar mais'),
              ),
          ],
        );
      },
    );
  }

  LiveQuoteEntity? _quoteFor(
    Map<String, LiveQuoteEntity> quotes,
    String ticker,
  ) {
    final key = ticker.trim().toUpperCase();
    return quotes[key] ?? quotes['$key.SA'];
  }
}

class _QuoteChip extends StatelessWidget {
  const _QuoteChip({
    required this.asset,
    required this.quote,
    required this.selected,
    required this.onTap,
  });

  final PortfolioAssetEntity asset;
  final LiveQuoteEntity? quote;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final price = quote?.price ?? asset.currentPrice;
    final change = quote?.changePct ?? asset.effectiveDailyChangePct;
    final priceLabel = asset.currency == CurrencyCode.usd
        ? AppFormatters.usd(price)
        : AppFormatters.brl(price);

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
              asset.ticker,
              style: t.micro.copyWith(
                fontWeight: FontWeight.w700,
                color: selected ? c.accent : c.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              priceLabel,
              style: t.micro.copyWith(
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              AppFormatters.percent(change),
              style: t.micro.copyWith(
                fontWeight: FontWeight.w700,
                color: change >= 0 ? c.positive : c.negative,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
