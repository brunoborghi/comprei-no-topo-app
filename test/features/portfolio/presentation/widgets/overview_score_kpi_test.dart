import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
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
        final prefs = SharedDevicePreferences(
          await SharedPreferences.getInstance(),
        );
        final privacy = PrivacyCubit(prefs);
        addTearDown(privacy.close);
        final lens = LensCubit(prefs);
        addTearDown(lens.close);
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
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: privacy),
              BlocProvider.value(value: lens),
            ],
            child: MaterialApp(
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: ExecutiveKpiStrip(
                    summary: summary,
                    assetCount: 2,
                    totalProfitabilityPct: -4,
                  ),
                ),
              ),
            ),
          ),
        );
        // O resultado e a renda são da lente Negócio; a rentabilidade, da Preço.
        for (final masked in [false, true]) {
          await privacy.setMasked(masked);
          await lens.setLens(CntLens.business);
          await tester.pump();
          expect(find.textContaining('+10,00%'), findsOneWidget);
          expect(find.textContaining('6,00%'), findsOneWidget);
          await lens.setLens(CntLens.price);
          await tester.pump();
          expect(find.textContaining('−4,00%'), findsOneWidget);
          expect(
            find.textContaining('11.000.000,00'),
            masked ? findsNothing : findsOneWidget,
          );
        }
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
      final lens = LensCubit(prefs);
      addTearDown(lens.close);
      await lens.setLens(CntLens.price);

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
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: privacy),
            BlocProvider.value(value: lens),
          ],
          child: MaterialApp(
            theme: CntTheme.dark(),
            home: const Scaffold(
              body: ExecutiveKpiStrip(summary: summary, assetCount: 2),
            ),
          ),
        ),
      );

      expect(find.text('Rentabilidade'), findsOneWidget);
      expect(find.text('Acumulado indisponível'), findsOneWidget);
      expect(find.text('Score Cerrado'), findsNothing);
      // A rentabilidade, a oscilação e a distância do topo, sem histórico.
      expect(find.text('—'), findsNWidgets(3));
      expect(find.text('Ainda sem histórico'), findsOneWidget);
      expect(find.textContaining('/ 100'), findsNothing);
    },
  );
}
