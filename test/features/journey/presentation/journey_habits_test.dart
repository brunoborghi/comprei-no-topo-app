import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_year_rings.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_rail.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_habitos_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_habitos_prototype.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/cnt_app.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1440, 1200),
    double scale = 1,
    bool dark = true,
    bool masked = false,
    bool still = true,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    await privacy.setMasked(masked);
    addTearDown(privacy.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: privacy,
        child: MaterialApp(
          theme: dark ? CntTheme.dark() : CntTheme.light(),
          builder: (_, app) => MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(scale),
              disableAnimations: still,
            ),
            child: app!,
          ),
          home: child,
        ),
      ),
    );
  }

  Future<void> next(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).hitTestable());
    await tester.pumpAndSettle();
  }

  List<CntStepState> rail(WidgetTester tester) => [
    for (final step
        in tester.widget<CntStepRail>(find.byType(CntStepRail).last).steps)
      step.state,
  ];

  for (final width in [320.0, 390.0, 768.0, 948.0, 1200.0, 1440.0]) {
    for (final (dark, scale) in [(true, 1.0), (false, 1.0), (true, 2.0)]) {
      testWidgets('cabe em $width, escuro $dark, texto $scale', (tester) async {
        await show(
          tester,
          const CatalogJourneyHabits(),
          size: Size(width, 3200),
          dark: dark,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
        // Nenhuma animação com movimento reduzido.
        expect(tester.hasRunningAnimations, isFalse);
        final list = width < 600 || scale >= 2;
        expect(
          find.text(list ? 'Ver anéis' : 'Ver como lista'),
          findsOneWidget,
        );
        await next(tester, 'Fechar novembro');
        for (var i = 0; i < 4; i++) {
          expect(tester.takeException(), isNull);
          await next(tester, 'Continuar');
        }
        expect(tester.takeException(), isNull);
        expect(find.text('Resumo de novembro'), findsOneWidget);
      });
    }
  }

  testWidgets('a explicação acompanha anéis e lista', (tester) async {
    await show(tester, const CatalogJourneyHabits());
    expect(find.textContaining('de 2023 no centro a 2026'), findsOneWidget);
    await next(tester, 'Ver como lista');
    expect(find.textContaining('Cada linha é um ano'), findsOneWidget);
    await next(tester, 'Ver anéis');
    expect(find.textContaining('Cada anel é um ano'), findsOneWidget);
  });

  testWidgets('redimensionar não repete a entrada dos anéis', (tester) async {
    await show(tester, const CatalogJourneyHabits(), still: false);
    await tester.pumpAndSettle();
    final state = tester.state(find.byType(CntYearRings));
    tester.view.physicalSize = const Size(800, 1600);
    await show(
      tester,
      const CatalogJourneyHabits(),
      size: const Size(800, 1600),
      still: false,
    );
    expect(tester.state(find.byType(CntYearRings)), same(state));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('o roteiro avança, volta e fecha o mês', (tester) async {
    await show(tester, const CatalogJourneyHabits());
    expect(find.text('11'), findsNWidgets(2));
    await next(tester, 'Fechar novembro');
    expect(find.text('Recebido em novembro'), findsOneWidget);
    await next(tester, 'Continuar');
    expect(find.text('Com aporte'), findsOneWidget);
    await next(tester, 'Voltar');
    expect(find.text('Recebido em novembro'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await next(tester, 'Continuar');
    }
    expect(rail(tester), everyElement(CntStepState.done));
    await next(tester, 'Fechar novembro');
    expect(find.text('Novembro fechado'), findsOneWidget);
    expect(find.text('Fechar novembro'), findsNothing);
    expect(rail(tester), everyElement(CntStepState.done));
    expect(find.text('12'), findsNWidgets(2));
  });

  testWidgets('sair do roteiro ou seguir um atalho não fecha o mês', (
    tester,
  ) async {
    await show(tester, const CatalogJourneyHabits());
    await next(tester, 'Fechar novembro');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Novembro está disponível'), findsOneWidget);
    await next(tester, 'Fechar novembro');
    await tester.tap(find.text('Ver proventos'));
    await tester.pump();
    await tester.pump(CntMotion.regular.deliberate);
    expect(find.text('No app, abre Proventos.'), findsOneWidget);
    expect(find.text('Novembro está disponível'), findsOneWidget);
  });

  testWidgets('o teclado percorre o roteiro sem perder o foco', (tester) async {
    await show(tester, const CatalogJourneyHabits());
    await next(tester, 'Fechar novembro');
    Focus.of(tester.element(find.text('Continuar'))).requestFocus();
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
    }
    expect(find.text('Resumo de novembro'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Novembro fechado'), findsOneWidget);
  });

  testWidgets('passo sem dado não bloqueia o fechamento', (tester) async {
    await show(
      tester,
      const CatalogJourneyHabits(closing: journeyClosingWithGaps),
      size: const Size(390, 844),
    );
    await tester.ensureVisible(find.text('Fechar novembro'));
    await next(tester, 'Fechar novembro');
    await next(tester, 'Continuar');
    expect(find.text('Sem aporte').hitTestable(), findsOneWidget);
    await next(tester, 'Continuar');
    expect(find.text('Sem meta'), findsOneWidget);
    await next(tester, 'Continuar');
    expect(find.text('A conferir'), findsOneWidget);
    await next(tester, 'Continuar');
    await next(tester, 'Fechar novembro');
    expect(find.text('Novembro fechado'), findsOneWidget);
  });

  testWidgets('com valores ocultos, o roteiro não mostra reais', (
    tester,
  ) async {
    await show(tester, const CatalogJourneyHabits(), masked: true);
    await next(tester, 'Fechar novembro');
    expect(find.textContaining('236', findRichText: true), findsNothing);
    for (var i = 0; i < 4; i++) {
      await next(tester, 'Continuar');
    }
    expect(find.textContaining('236', findRichText: true), findsNothing);
  });

  testWidgets('cada mês e cada sequência são lidos', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, const CatalogJourneyHabits());
    expect(find.semantics.byLabel('Agosto de 2025: folga'), findsOne);
    expect(find.semantics.byLabel('Março de 2026: aporte'), findsOne);
    expect(
      find.bySemanticsLabel(RegExp('^Dentro da meta\n4\n')),
      findsOneWidget,
    );
    handle.dispose();
  });
}
