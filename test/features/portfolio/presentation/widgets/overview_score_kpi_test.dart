import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final width in [320.0, 390.0, 1440.0]) {
    for (final dark in [false, true]) {
      testWidgets('V01 bases com sinais opostos e privacidade $width $dark', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({});
        final privacy = PrivacyCubit(
          SharedDevicePreferences(await SharedPreferences.getInstance()),
        );
        addTearDown(privacy.close);
        const summary = PortfolioSummaryEntity(
          totalBalanceBrl: 11000000,
          totalInvestedBrl: 10000000,
          totalProfitBrl: 1000000,
          totalProfitPct: 10,
          weightedDy12mPct: 6,
          projectedAnnualDividendsBrl: 60000,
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
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: ExecutiveKpiStrip(
                    summary: summary,
                    assetCount: 2,
                    activeAlertsCount: 0,
                    columns: width < 360
                        ? 1
                        : width < 1040
                        ? 2
                        : 4,
                    totalProfitabilityPct: -4,
                  ),
                ),
              ),
            ),
          ),
        );
        expect(find.textContaining('+10,00%'), findsOneWidget);
        expect(find.textContaining('-4,00%'), findsOneWidget);
        expect(find.textContaining('6,00%'), findsOneWidget);
        expect(find.textContaining('11.000.000,00'), findsOneWidget);
        await privacy.setMasked(true);
        await tester.pump();
        expect(find.textContaining('+10,00%'), findsNothing);
        expect(find.textContaining('-4,00%'), findsNothing);
        expect(find.textContaining('6,00%'), findsNothing);
        expect(find.textContaining('11.000.000,00'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets(
    'quarto KPI indica ausência de rentabilidade sem inventar valor',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final prefs = SharedDevicePreferences(
        await SharedPreferences.getInstance(),
      );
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

      expect(find.text('Rentabilidade acumulada'), findsOneWidget);
      expect(find.text('Acumulado indisponível'), findsOneWidget);
      expect(find.text('Score Cerrado'), findsNothing);
      expect(find.text('—'), findsOneWidget);
      expect(find.textContaining('/ 100'), findsNothing);
    },
  );
}
