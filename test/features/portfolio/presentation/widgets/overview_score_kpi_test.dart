import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('quarto KPI da Visão Geral é Score Fundamentalista sem nota inventada', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final privacy = PrivacyCubit(prefs);
    addTearDown(privacy.close);

    const summary = PortfolioSummaryEntity(
      totalBalanceBrl: 100000,
      totalInvestedBrl: 90000,
      totalProfitBrl: 10000,
      totalProfitPct: 11.1,
      weightedDy12mPct: 6,
      projectedAnnualDividendsBrl: 6000,
      top3ConcentrationPct: 40,
      allocations: [],
      topGainers: [],
      topLosers: [],
      topPositions: [],
    );

    await tester.pumpWidget(
      BlocProvider<PrivacyCubit>.value(
        value: privacy,
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: const Scaffold(
            body: ExecutiveKpiStrip(
              summary: summary,
              assetCount: 2,
              activeAlertsCount: 0,
              columns: 4,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Score Fundamentalista'), findsOneWidget);
    expect(find.text('Score Cerrado'), findsNothing);
    expect(find.text('—'), findsOneWidget);
    expect(find.textContaining('/ 100'), findsNothing);
  });
}
