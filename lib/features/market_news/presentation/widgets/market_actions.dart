import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter/widgets.dart';

/// Destinations owned by the application, including routes opened in overlays.
class MarketActions extends InheritedWidget {
  const MarketActions({
    super.key,
    required this.compose,
    required this.openDetails,
    required this.briefing,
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
      briefing != oldWidget.briefing;
}
