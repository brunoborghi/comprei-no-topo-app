import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/open_portfolio_position.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/position_trades.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:flutter/widgets.dart';

class AppMarketActions extends StatelessWidget {
  const AppMarketActions({super.key, required this.child});

  final Widget child;

  static Future<void> _openDetails(
    BuildContext context, {
    required String ticker,
    PortfolioAssetEntity? position,
    double? price,
  }) => openPortfolioPosition(
    context,
    position ?? marketReferenceAsset(ticker, price: price),
  );

  @override
  Widget build(BuildContext context) => MarketActions(
    compose: QuickComposerSheet.show,
    openDetails: _openDetails,
    briefing: AiMarketBriefingCard.new,
    trades: PositionTrades.new,
    child: child,
  );
}
