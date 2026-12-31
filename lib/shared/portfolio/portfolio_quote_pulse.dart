import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_refresh.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/quote_markets.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Pede as cotações da carteira e dos índices enquanto a tela está à vista, só
/// dos mercados abertos e no intervalo de cada um.
///
/// Para em segundo plano e quando [TickerMode] está desligado, e na volta lê só
/// o que venceu. A primeira carga é da própria carteira.
class PortfolioQuotePulse extends StatefulWidget {
  const PortfolioQuotePulse({
    super.key,
    this.symbols = const [],
    required this.child,
  });

  /// Símbolos da tela que entram no mesmo pedido.
  final List<String> symbols;
  final Widget child;

  @override
  State<PortfolioQuotePulse> createState() => _PortfolioQuotePulseState();
}

class _PortfolioQuotePulseState
    extends VisibleRefreshState<PortfolioQuotePulse> {
  @override
  Duration get refreshInterval => platform.settings.b3Refresh;

  @override
  Map<MarketKind, Duration> get refreshIntervals => {
    for (final market in QuoteMarkets.of(
      context.read<PortfolioFeed>().state.snapshot.assets,
      widget.symbols,
    ))
      market: platform.settings.refreshOf(market),
  };

  @override
  void requestRefresh() =>
      context.read<PortfolioRefresh>().requestQuotes(symbols: widget.symbols);

  @override
  void refreshMarkets(Set<MarketKind> due) => context
      .read<PortfolioRefresh>()
      .requestQuotes(markets: due, symbols: widget.symbols);

  /// `ScreenReload` já pede as cotações depois de reler a carteira.
  @override
  void screenRefreshRequested() {}

  @override
  Widget build(BuildContext context) => widget.child;
}
