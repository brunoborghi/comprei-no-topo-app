import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_timeline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stage.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_prototype.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';

void main() {
  Future<void> show(WidgetTester tester, ThemeData theme, Widget page) async {
    tester.view
      ..physicalSize = const Size(1440, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: privacy,
        child: MaterialApp(
          theme: theme,
          themeAnimationDuration: Duration.zero,
          home: page,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  }

  Color header(WidgetTester tester) =>
      (tester
                  .widget<Container>(
                    find
                        .descendant(
                          of: find.byType(CntTopHeader),
                          matching: find.byType(Container),
                        )
                        .first,
                  )
                  .decoration!
              as BoxDecoration)
          .color!;

  /// As cores que valem dentro de [finder].
  CntColors inside(WidgetTester tester, Finder finder) =>
      tester.element(finder.first).cnt;

  Widget shell(AppDestination at) => AppShell(
    currentIndex: at.index,
    onSelectDestination: (_) {},
    body: const SizedBox(),
  );

  for (final (name, theme, base, journey) in [
    ('escuro', CntTheme.dark(), CntColors.dark, CntColors.journeyDark),
    ('claro', CntTheme.light(), CntColors.light, CntColors.journeyLight),
  ]) {
    testWidgets('o cabeçalho só muda de cor na Travessia, no $name', (
      tester,
    ) async {
      await show(tester, theme, shell(AppDestination.travessia));
      expect(header(tester), journey.canvas);
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        journey.canvas,
      );
      expect(
        inside(tester, find.byType(CntDesktopSidebar)).canvas,
        base.canvas,
      );
      await show(tester, theme, shell(AppDestination.visaoGeral));
      expect(header(tester), base.canvas);
    });

    for (final tab in JourneyTab.values) {
      testWidgets('um palco por aba, no $name: ${tab.label}', (tester) async {
        await show(tester, theme, CatalogJourneyPage(tab: tab));
        expect(find.byType(CntStage), findsOneWidget);
        if (tab == JourneyTab.line) {
          expect(
            inside(tester, find.byType(CntJourneyTimeline)).canvas,
            journey.canvas,
          );
        }
      });
    }
  }

  testWidgets('o que herda a cor no palco lê a do palco', (tester) async {
    late Color inherited;
    await show(
      tester,
      CntTheme.light(),
      Scaffold(
        body: CntStage(
          builder: (context) {
            inherited = DefaultTextStyle.of(context).style.color!;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(inherited, CntColors.stage.textPrimary);
  });

  testWidgets('em alto contraste não há violeta nem gradiente', (tester) async {
    for (final (theme, base) in [
      (CntTheme.dark(highContrast: true), CntColors.darkHighContrast),
      (CntTheme.light(highContrast: true), CntColors.lightHighContrast),
    ]) {
      await show(tester, theme, shell(AppDestination.travessia));
      expect(header(tester), base.canvas);
      await show(tester, theme, const CatalogJourneyPage());
      final stage = find.byType(CntStage);
      expect(stage, findsOneWidget);
      expect(
        inside(tester, find.byType(CntJourneyTimeline)).canvas,
        base.canvas,
      );
      expect(
        find.descendant(
          of: stage,
          matching: find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.decoration is ShapeDecoration &&
                (w.decoration! as ShapeDecoration).gradient != null,
          ),
        ),
        findsNothing,
      );
    }
  });
}
