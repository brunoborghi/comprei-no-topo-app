import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_story_stage.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_share_card.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_prototype.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_prototype_fixture.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/cnt_app.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1440, 2400),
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
          home: Scaffold(body: child),
        ),
      ),
    );
  }

  CatalogJourneyPage page([ValueChanged<JourneyYearView>? onShare]) =>
      CatalogJourneyPage(
        tab: JourneyTab.retrospective,
        onShare: onShare ?? (_) {},
      );
  int slide(WidgetTester tester) =>
      tester.widget<CntStoryStage>(find.byType(CntStoryStage)).index;

  /// Tudo o que está escrito, inclusive nas telas do palco fora de vista.
  String written(WidgetTester tester) => tester
      .widgetList<RichText>(find.byType(RichText, skipOffstage: false))
      .map((text) => text.text.toPlainText())
      .join('\n');

  /// Tudo o que o leitor de tela encontra.
  String spoken(WidgetTester tester) {
    final found = <String>[];
    bool visit(SemanticsNode node) {
      found.addAll([node.label, node.value, node.tooltip, node.hint]);
      node.visitChildren(visit);
      return true;
    }

    visit(
      tester.binding.rootPipelineOwner.semanticsOwner?.rootSemanticsNode ??
          tester.getSemantics(find.byType(CatalogJourneyPage)),
    );
    return found.join('\n');
  }

  for (final width in [390.0, 768.0, 1200.0, 1440.0]) {
    for (final (dark, scale) in [(true, 1.0), (false, 1.0), (true, 2.0)]) {
      testWidgets('cabe em $width, escuro $dark, texto $scale', (tester) async {
        await show(
          tester,
          page(),
          size: Size(width, 3200),
          dark: dark,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Marcos de 2026'), findsOneWidget);
        // Nenhuma animação com movimento reduzido.
        // A borda esmaecida das abas pede um quadro a mais.
        await tester.pump();
        expect(tester.hasRunningAnimations, isFalse);
      });
    }
  }

  testWidgets('o índice leva o palco, e trocar de ano volta ao começo', (
    tester,
  ) async {
    await show(tester, page());
    expect(slide(tester), 0);
    await tester.tap(find.text('Mais comprado').hitTestable().first);
    await tester.pump();
    expect(slide(tester), 5);
    await tester.tap(find.byTooltip('Próximo'));
    await tester.pump();
    expect(slide(tester), 6);
    await tester.tap(find.text('2024').hitTestable());
    await tester.pump();
    expect(slide(tester), 0);
    expect(find.text('Nenhum marco neste ano'), findsOneWidget);
  });

  testWidgets('o palco não avança sozinho', (tester) async {
    await show(tester, page(), still: false);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 1));
    expect(slide(tester), 0);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('com valores ocultos, não há reais na tela nem na leitura', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final money = RegExp(r'\d+,\d{2}|\d reais|2\.730|412');
    await show(tester, page());
    await tester.tap(find.byTooltip('Próximo'));
    await tester.pump();
    expect(written(tester), contains(money));
    expect(spoken(tester), contains(money));

    await show(tester, page(), masked: true);
    await tester.pump();
    expect(slide(tester), 1);
    expect(written(tester), isNot(contains(money)));
    expect(spoken(tester), isNot(contains(money)));
    // Percentual, contagem, data e ticker continuam.
    for (final kept in ['+38%', '12 de 12', '31 mai', 'CUME11', '1,4%']) {
      expect(written(tester), contains(kept));
    }
    semantics.dispose();
  });

  testWidgets('compartilhar entrega o ano escolhido', (tester) async {
    JourneyYearView? shared;
    await show(tester, page((year) => shared = year));
    await tester.tap(find.text('2025').hitTestable());
    await tester.pump();
    await tester.tap(find.text('Compartilhar'));
    expect(shared?.year, 2025);
  });

  testWidgets('o cartão não traz reais, quantidades nem tickers', (
    tester,
  ) async {
    for (final year in journeyPrototype.years) {
      await show(tester, JourneyShareCard(year), scale: 2, dark: false);
      expect(tester.takeException(), isNull);
      final text = written(tester);
      expect(text, contains('${year.year}'));
      expect(text, isNot(contains(r'R$')));
      expect(text, isNot(matches(RegExp('[A-Z]{4}[0-9]'))));
      expect(text, isNot(contains('compra')));
    }
    expect(
      JourneyShareCard.size * JourneyShareCard.pixelRatio,
      const Size(1080, 1350),
    );
  });

  testWidgets('o cartão do ano aberto diz com que período compara', (
    tester,
  ) async {
    for (final (open, label) in [
      (true, 'proventos sobre o mesmo período de 2025'),
      (false, 'proventos sobre 2025'),
    ]) {
      await show(
        tester,
        JourneyShareCard(
          JourneyYearView(
            year: 2026,
            open: open,
            monthsElapsed: 7,
            contributionMonths: const {1, 2, 3},
            incomeBrl: 900,
            incomeByMonth: List.filled(12, null),
            incomeGrowthPct: 38,
            summitMonths: const {1, 2},
            investingYears: 3,
            wealth: List.filled(12, null),
          ),
        ),
      );
      expect(find.text(label), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
