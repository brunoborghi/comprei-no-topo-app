// A página inteira da Travessia, uma aba por vez, com os dados fictícios do
// protótipo. Fora do conjunto padrão:
// flutter test --update-goldens test/widgetbook/travessia_abas_capture.dart
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_share_card.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_prototype.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_prototype_fixture.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/cnt_app.dart';

const _folder =
    '../../openspec/changes/archive/2026-12-29-travessia-1-motor-e-retrospectiva/evidencias/abas';
const _capture = Key('capture');

void main() {
  Future<void> shoot(
    WidgetTester tester,
    JourneyTab tab,
    double width, {
    required String suffix,
    bool dark = true,
    bool masked = false,
    bool playful = false,
    double scale = 1,
  }) async {
    final privacy = await testPrivacy();
    await privacy.setMasked(masked);
    addTearDown(privacy.close);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    Future<void> lay(double height) async {
      tester.view.physicalSize = Size(width, height);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _capture,
          child: BlocProvider.value(
            value: privacy,
            child: CntVoice(
              playful: playful,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: dark ? CntTheme.dark() : CntTheme.light(),
                // O ponto de hoje pulsa sem parar.
                builder: (context, app) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(disableAnimations: true),
                  child: app!,
                ),
                home: CatalogJourneyPage(tab: tab),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    // Rola até o fim para medir a página inteira.
    await lay(900);
    final scroll = tester
        .stateList<ScrollableState>(find.byType(Scrollable))
        .firstWhere((s) => s.position.axis == Axis.vertical)
        .position;
    while (scroll.pixels < scroll.maxScrollExtent) {
      scroll.jumpTo(scroll.maxScrollExtent);
      await tester.pumpAndSettle();
    }
    final height = 900 + scroll.maxScrollExtent;
    scroll.jumpTo(0);
    await lay(height.ceilToDouble());
    await expectLater(
      find.byKey(_capture),
      matchesGoldenFile('$_folder/${tab.id}-${width.toInt()}-$suffix.png'),
    );
  }

  for (final tab in JourneyTab.values) {
    for (final width in [390.0, 1440.0]) {
      for (final dark in [true, false]) {
        final theme = dark ? 'escuro' : 'claro';
        testWidgets('${tab.id} $width $theme', (tester) async {
          await shoot(tester, tab, width, dark: dark, suffix: theme);
        });
      }
    }
  }
  testWidgets('texto em 200%', (tester) async {
    await shoot(tester, JourneyTab.income, 390, scale: 2, suffix: '200');
  });
  testWidgets('valores ocultos', (tester) async {
    await shoot(tester, JourneyTab.line, 1440, masked: true, suffix: 'ocultos');
  });
  testWidgets('tom descontraído', (tester) async {
    await shoot(
      tester,
      JourneyTab.line,
      1440,
      playful: true,
      suffix: 'descontraido',
    );
  });

  for (final dark in [true, false]) {
    final theme = dark ? 'escuro' : 'claro';
    testWidgets('cartão do ano aberto, $theme', (tester) async {
      tester.view
        ..physicalSize = JourneyShareCard.size * JourneyShareCard.pixelRatio
        ..devicePixelRatio = JourneyShareCard.pixelRatio;
      addTearDown(tester.view.reset);
      final year = journeyPrototype.years.last;
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: dark ? CntTheme.dark() : CntTheme.light(),
          home: Scaffold(
            body: JourneyShareCard(
              JourneyYearView(
                year: year.year,
                open: true,
                monthsElapsed: year.monthsElapsed,
                contributionMonths: year.contributionMonths,
                incomeBrl: year.incomeBrl,
                incomeByMonth: year.incomeByMonth,
                incomeGrowthPct: year.incomeGrowthPct,
                summitMonths: year.summitMonths,
                investingYears: year.investingYears,
                wealth: year.wealth,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(JourneyShareCard),
        matchesGoldenFile('$_folder/cartao-ano-aberto-$theme.png'),
      );
    });
  }
}
