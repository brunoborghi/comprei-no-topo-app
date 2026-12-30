import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/trade_mark.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter/widgets.dart';

/// Destinations owned by the application, including routes opened in overlays.
/// Recebe os movimentos do titular, o preço médio e a etiqueta de cada um. O
/// preço médio é nulo com valores ocultos.
typedef TradesBuilder = Widget Function(
  BuildContext context,
  List<TradeMark> trades,
  double? averagePrice,
  Widget Function(BuildContext context, TradeMark mark)? label,
);

/// A manchete do resumo do dia que o cartão de [MarketActions.briefing] mostra,
/// ou nulo quando ele fica sem resumo. Sobe do cartão até a página.
class BriefingHeadlineChanged extends Notification {
  const BriefingHeadlineChanged(this.headline);

  final String? headline;
}

class MarketActions extends InheritedWidget {
  const MarketActions({
    super.key,
    required this.compose,
    required this.openDetails,
    required this.briefing,
    this.trades,
    required super.child,
  });

  final Future<void> Function(
    BuildContext, {
    required String initialTicker,
    AssetClass? initialAssetClass,
  })
  compose;
  final Future<void> Function(
    BuildContext, {
    required String ticker,
    PortfolioAssetEntity? position,
    double? price,
  })
  openDetails;
  final Widget Function({
    required List<String> headlines,
    required List<FocusIndicatorEntity> focusIndicators,
  })
  briefing;

  /// As compras, vendas e proventos do titular em [symbol], e o preço médio
  /// dele. O Mercado não lê a carteira por conta própria. Sem isto, o gráfico
  /// não tem marcadores.
  final Widget Function({
    required String symbol,
    required TradesBuilder builder,
  })?
  trades;

  static MarketActions of(BuildContext context) {
    final actions = context.dependOnInheritedWidgetOfExactType<MarketActions>();
    if (actions == null) {
      throw StateError('MarketActions ausente na composição.');
    }
    return actions;
  }

  @override
  bool updateShouldNotify(MarketActions oldWidget) =>
      compose != oldWidget.compose ||
      openDetails != oldWidget.openDetails ||
      briefing != oldWidget.briefing ||
      trades != oldWidget.trades;
}
