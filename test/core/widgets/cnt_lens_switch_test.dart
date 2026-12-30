import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lens_switch.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/cnt_app.dart';

void main() {
  Future<LensCubit> cubit() async {
    SharedPreferences.setMockInitialValues({});
    final lens = LensCubit(
      SharedDevicePreferences(await SharedPreferences.getInstance()),
    );
    addTearDown(lens.close);
    return lens;
  }

  testWidgets('troca a lente sem reconstruir o que está em volta', (
    tester,
  ) async {
    final lens = await cubit();
    var builds = 0;
    await tester.pumpWidget(
      BlocProvider.value(
        value: lens,
        child: cntApp(
          Builder(
            builder: (context) {
              builds++;
              return const CntLensSwitch();
            },
          ),
          privacy: await testPrivacy(),
        ),
      ),
    );
    await tester.tap(find.text('Técnica'));
    await tester.pumpAndSettle();
    expect(lens.state, CntLens.price);
    expect(builds, 1);
    expect(find.bySemanticsLabel('Visão'), findsOneWidget);
  });

  testWidgets('sem LensCubit não aparece', (tester) async {
    await tester.pumpWidget(
      cntApp(const CntLensSwitch(), privacy: await testPrivacy()),
    );
    expect(find.text('Técnica'), findsNothing);
  });

  for (final (width, scale, beside) in [
    (1000.0, 1.0, true),
    (358.0, 1.0, false),
    (320.0, 2.0, false),
  ]) {
    testWidgets('na Visão geral, com $width px a ${scale * 100}%', (
      tester,
    ) async {
      await tester.pumpWidget(
        BlocProvider.value(
          value: await cubit(),
          child: cntApp(
            const ExecutiveKpiStrip(
              summary: PortfolioSummaryEntity(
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
              ),
              assetCount: 2,
            ),
            privacy: await testPrivacy(),
            width: width,
            scale: scale,
          ),
        ),
      );
      final value = tester.getRect(
        find.textContaining('100.000,00', findRichText: true).first,
      );
      final control = tester.getRect(find.byType(CntLensSwitch));
      expect(control.top < value.bottom, beside);
      expect(tester.takeException(), isNull);
    });
  }

  for (final still in [false, true]) {
    testWidgets(
      'CntLensFade ${still ? 'troca direto com movimento reduzido' : 'esmaece em base, com enter'}',
      (tester) async {
        final privacy = await testPrivacy();
        addTearDown(privacy.close);
        Future<void> show(CntLens lens) => tester.pumpWidget(
          cntApp(
            CntLensFade(lens: lens, child: Text(lens.label)),
            privacy: privacy,
            still: still,
          ),
        );
        double opacity() => tester
            .widget<FadeTransition>(
              find.descendant(
                of: find.byType(CntLensFade),
                matching: find.byType(FadeTransition),
              ),
            )
            .opacity
            .value;
        await show(CntLens.business);
        expect(opacity(), 1);
        await show(CntLens.price);
        expect(find.text(CntLens.price.label), findsOneWidget);
        if (!still) {
          expect(opacity(), 0);
          await tester.pump();
          await tester.pump(CntMotion.regular.base ~/ 2);
          expect(opacity(), moreOrLessEquals(CntMotion.enter.transform(.5)));
          await tester.pump(CntMotion.regular.base ~/ 2);
        }
        expect(opacity(), 1);
      },
    );
  }
}
