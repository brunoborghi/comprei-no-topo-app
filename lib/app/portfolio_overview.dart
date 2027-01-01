import 'package:comprei_no_topo_app/app/insights/findings.dart';
import 'package:comprei_no_topo_app/app/overview_income.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_recall_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_recall_slot.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_indices_and_news_row.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_overview_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Connects the market panel to the current portfolio without sharing BLoCs
/// between the two presentations.
class AppPortfolioOverview extends StatefulWidget {
  const AppPortfolioOverview({super.key, this.now = DateTime.now});

  final DateTime Function() now;

  @override
  State<AppPortfolioOverview> createState() => _AppPortfolioOverviewState();
}

class _AppPortfolioOverviewState extends State<AppPortfolioOverview> {
  final _income = OverviewIncomeReader();

  @override
  Widget build(BuildContext context) {
    final alerts = context.select<PriceAlertsBloc, List<PriceAlertEntity>>(
      (bloc) => bloc.state.alerts,
    );
    return PortfolioOverviewPage(
      incomeFor: (state) => _income.read(state.snapshot, state.ownerId),
      recall: getIt.isRegistered<JourneyRecallCubit>()
          ? JourneyRecallSlot(
              now: widget.now,
              onOpen: ({required closing}) => context.go(
                closing
                    ? JourneyTab.habits.path
                    : AppDestination.travessia.path,
              ),
            )
          : null,
      finding: OverviewFindingSlot(
        onOpen: () => context.go(InsightTab.achados.path),
      ),
      activeAlertTickersFor: (owner) => List.unmodifiable(
        alerts
            .where((alert) => alert.active && alert.ownerId == owner)
            .map((alert) => alert.ticker),
      ),
      marketPanel:
          ({required state, required pendingPortfolio, required isWide}) =>
              MarketIndicesAndNewsRow(
                key: ValueKey(('news', state.ownerId)),
                pendingPortfolio: pendingPortfolio,
                quotesPending: !state.quotesSettled,
                liveQuotes: state.liveQuotes,
                portfolioTickers: state.snapshot.assets.map(
                  (asset) => asset.ticker,
                ),
                isWide: isWide,
                repository: getIt.isRegistered<LiveMarketRepository>()
                    ? getIt<LiveMarketRepository>()
                    : null,
              ),
    );
  }
}
