import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_skeleton.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_skeleton.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/live_market_page.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_issues_page.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/pages/admin_panel_page.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_report_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart';
import 'package:material_ui/material_ui.dart';

import 'explore_pilot.dart';

class LoadingPagePreview extends StatelessWidget {
  const LoadingPagePreview({super.key, required this.destination});
  final AppDestination destination;

  static const _chartHeight = 360.0;

  @override
  Widget build(BuildContext context) {
    Widget section(Widget child) => SingleChildScrollView(
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 680 ? 16 : 24),
      child: child,
    );
    return AppShell(
      currentIndex: destination.index,
      isAdmin: true,
      onSelectDestination: (_) {},
      body: switch (destination) {
        AppDestination.visaoGeral => section(
          const ExecutiveKpiStrip(summary: null, assetCount: 0),
        ),
        AppDestination.bussola => section(
          const InsightSkeleton(InsightTab.achados),
        ),
        AppDestination.ativos => section(const AssetPositionRow(byClass: true)),
        AppDestination.extrato || AppDestination.proventos => section(
          CntMetric(
            loadingArea: SkeletonArea.ledger,
            label: 'Recebido em ${DateTime.now().year}',
            value: null,
          ),
        ),
        AppDestination.risco => section(const RiskKpiStrip()),
        AppDestination.pendencias => section(const IssuesLoading()),
        AppDestination.mercado => section(
          const SizedBox(
            height: _chartHeight,
            child: MarketChartLoadingLayout(),
          ),
        ),
        AppDestination.noticias => section(const FocusIndicatorGrid()),
        AppDestination.explorar => const ExplorePilot(mode: PilotMode.loading),
        AppDestination.fire => section(const FireKpiStrip()),
        AppDestination.travessia => section(const JourneySkeleton()),
        AppDestination.ir => section(const TaxPeriodCard()),
        AppDestination.administracao => section(
          const AdminStatusCard(checkingAccess: true),
        ),
      },
    );
  }
}
