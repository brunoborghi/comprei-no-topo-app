import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_income_stairs.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress_ring.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_income_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_next_step_card.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_renda_fixture.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/cnt_app.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    double width = 1140,
    double scale = 1,
    bool dark = true,
    bool masked = false,
    bool playful = false,
    bool still = true,
  }) async {
    final screen = Size(width, 2400);
    tester.view
      ..physicalSize = screen
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    await privacy.setMasked(masked);
    addTearDown(privacy.close);
    await tester.pumpWidget(
      CntVoice(
        playful: playful,
        child: cntApp(
          child,
          privacy: privacy,
          width: width,
          screen: screen,
          scale: scale,
          still: still,
          theme: dark ? CntTheme.dark() : CntTheme.light(),
        ),
      ),
    );
  }

  JourneyIncomeTab tab({
    JourneyIncomeView? view,
    VoidCallback? onEdit,
    ValueChanged<String>? onOpen,
  }) => JourneyIncomeTab(
    view: view ?? journeyIncome,
    onEditSteps: onEdit ?? () {},
    onOpenAsset: onOpen ?? (_) {},
  );

  String written(WidgetTester tester) => tester
      .widgetList<RichText>(find.byType(RichText))
      .map((text) => text.text.toPlainText())
      .join('\n');

  String spoken(WidgetTester tester) => [
    for (final node in tester.semantics.simulatedAccessibilityTraversal())
      if (node.getSemanticsData() case final data)
        '${data.label} ${data.value}',
  ].join('\n');

  for (final width in [358.0, 720.0, 1140.0, 1376.0]) {
    for (final (dark, scale) in [(true, 1.0), (false, 1.3), (true, 2.0)]) {
      testWidgets('Cabe em $width, escuro $dark, texto $scale', (tester) async {
        await show(tester, tab(), width: width, scale: scale, dark: dark);
        expect(tester.takeException(), isNull);
        expect(find.byType(CntProgressRing), findsNWidgets(4));
        await show(
          tester,
          JourneyNextStepCard(journeyNextStep, onTap: () {}),
          width: width,
          scale: scale,
          dark: dark,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Valores ocultos: some o dinheiro e o Magic Number', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await show(tester, tab(), masked: true);
    for (final text in [written(tester), spoken(tester)]) {
      expect(text, isNot(contains(RegExp(r'227|250,00|8\.000'))));
      expect(text, isNot(contains('64%')));
      expect(text, contains('Proventos já somam 18% da posição'));
      expect(text, contains('91%'));
      expect(text, contains('Faltam 9% para Conta de luz'));
    }
    expect(spoken(tester), contains(maskedValueLabel));
    handle.dispose();
  });

  testWidgets('Valores à vista, na tela e no leitor', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, tab());
    expect(written(tester), contains('64%'));
    expect(spoken(tester), contains('MRCO11, Magic Number'));
    expect(find.textContaining('indica a ordem'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('As duas vozes, na aba e no cartão', (tester) async {
    for (final (playful, text) in [
      (false, 'Faltam 9% para Conta de luz'),
      (true, '9% para se livrar de Conta de luz'),
    ]) {
      await show(tester, tab(), playful: playful);
      expect(find.text(text), findsOneWidget);
      await show(
        tester,
        JourneyNextStepCard(journeyNextStep, onTap: () {}),
        playful: playful,
      );
      expect(find.text(text), findsOneWidget);
      expect(find.text('91%'), findsOneWidget);
    }
    expect(const CntVoiceCopy().nextIncomeStep(1, 'Gás'), 'Falta 1% para Gás');
  });

  testWidgets('Os toques chegam a quem usa', (tester) async {
    var edits = 0, opens = 0;
    final assets = <String>[];
    await show(tester, tab(onEdit: () => edits++, onOpen: assets.add));
    await tester.tap(find.text('Editar degraus'));
    await tester.tap(find.text('PICO4'));
    await show(
      tester,
      JourneyNextStepCard(journeyNextStep, onTap: () => opens++),
    );
    await tester.tap(find.byType(JourneyNextStepCard));
    expect((edits, assets.join(), opens), (1, 'PICO4', 1));
    await tester.pumpAndSettle();
  });

  testWidgets('Sem próximo degrau e sem ativos', (tester) async {
    for (final playful in [true, false]) {
      await show(
        tester,
        tab(
          view: JourneyIncomeView(
            averageBrl: 300,
            steps: journeyIncome.steps.sublist(0, 2),
            lastCovered: 1,
            climb: 0,
            next: null,
            snowball: const [],
          ),
        ),
        playful: playful,
      );
      expect(find.text('Todos os degraus cobertos'), findsOneWidget);
    }
    expect(find.text('Bola de neve'), findsNothing);
  });

  testWidgets('A escada do protótipo cabe ao lado da barra lateral', (
    tester,
  ) async {
    // O conteúdo de uma janela de 1440 px com a barra aberta.
    await show(tester, tab(), width: 1140);
    expect(
      find.descendant(
        of: find.byType(CntIncomeStairs),
        matching: find.byType(Scrollable),
      ),
      findsNothing,
    );
  });

  testWidgets('Mudar a largura não repete a entrada', (tester) async {
    await show(tester, tab(), width: 1140, still: false);
    CntProgressRing ring() => tester.widget(find.byType(CntProgressRing).first);
    expect(ring().entrance, isTrue);
    await tester.pump(CntMotion.regular.deliberate);
    await show(tester, tab(), width: 720, still: false);
    expect(ring().entrance, isFalse);
    expect(find.byType(CntIncomeStairs), findsOneWidget);
  });
}
