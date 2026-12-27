import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/allocation_goals_card.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart';
import 'package:flutter/widgets.dart';

class AppRiskCerradoPage extends StatelessWidget {
  const AppRiskCerradoPage({super.key, this.openTargets = false});

  final bool openTargets;

  @override
  Widget build(BuildContext context) => RiskCerradoPage(
    openTargets: openTargets,
    allocation: const (
      gaps: AllocationGaps.new,
      goals: AllocationGoalsCard.new,
    ),
  );
}
