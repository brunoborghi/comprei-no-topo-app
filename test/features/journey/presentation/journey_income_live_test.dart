import 'dart:async';

import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_income_trail.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_income_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_reading.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_content.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_live_sources.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_next_step_card.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_next_step_slot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/fire_goal.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_prototype_fixture.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/cnt_app.dart';
import '../../../support/journey_fixture.dart';
import '../../../support/journey_income_fixture.dart';

const _goal = FireGoal(8000, 4, 1);

void main() {
  late FakeJourneySettings repo;
  setUp(
    () => repo = FakeJourneySettings([incomeStep('s1', 'Conta de luz', 250)]),
  );

  /// A aba Renda da página, com as fontes que o app liga.
  final tab = SizedBox(
    height: 2400,
    child: JourneyContent(
      view: journeyPrototype,
      year: 2026,
      onYearChanged: (_) {},
      onShare: (_) {},
      onTabChanged: (_) {},
      onOpenAsset: (_) {},
      tab: JourneyTab.income,
      sources: const JourneySources(
        income: journeyIncomeSource,
        notices: {JourneyTab.income: journeyIncomeNotice},
        onEditSteps: editJourneySteps,
      ),
    ),
  );
  late JourneyIncomeCubit cubit;

  JourneyInput paid(double total) => journeyInput(
    incomeMonths: [
      if (total > 0)
        for (var m = 1; m <= 12; m++)
          (month: '2026-${'$m'.padLeft(2, '0')}', total: total),
    ],
  );

  Future<void> show(
    WidgetTester tester, {
    Widget? child,
    double width = 1440,
    double income = 200,
    FireGoal? goal = _goal,
    bool dark = true,
    bool masked = false,
    bool playful = false,
    double scale = 1,
  }) async {
    final screen = Size(width, 2400);
    tester.view
      ..physicalSize = screen
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    await privacy.setMasked(masked);
    cubit = JourneyIncomeCubit(
      BuildIncomeTrail(const MagicNumberService()),
      repo,
    );
    addTearDown(privacy.close);
    addTearDown(cubit.close);
    cubit.portfolioChanged(
      JourneyIncomeReading(
        ownerId: 'uid',
        authenticated: true,
        input: paid(income),
        goal: goal,
        assets: [incomeAsset('MXRF11')],
      ),
    );
    await tester.pumpWidget(
      CntVoice(
        playful: playful,
        child: cntApp(
          BlocProvider.value(value: cubit, child: child ?? tab),
          privacy: privacy,
          width: width - 32,
          screen: screen,
          scale: scale,
          still: true,
          theme: dark ? CntTheme.dark() : CntTheme.light(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) =>
      find.byWidgetPredicate((w) => w is CntTextField && w.label == label);
  Finder input(String label, [int at = 0]) => find.descendant(
    of: field(label).at(at),
    matching: find.byType(EditableText),
  );
  Future<void> type(WidgetTester tester, Finder field, String text) async {
    await tester.enterText(field, text);
    await tester.pump();
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('Editar degraus'));
    await tester.pumpAndSettle();
    expect(find.text('Salvar'), findsOneWidget);
  }

  for (final width in [390.0, 768.0, 1200.0, 1440.0]) {
    for (final dark in [true, false]) {
      testWidgets('Aba e edição cabem em $width, escuro $dark', (tester) async {
        await show(tester, width: width, dark: dark);
        expect(find.text('Faltam 20% para Conta de luz'), findsOneWidget);
        expect(find.text('Bola de neve'), findsOneWidget);
        await open(tester);
        await tester.tap(find.text('Adicionar degrau'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Salvar'));
        await tester.pumpAndSettle();
        expect(find.text('Dê um nome ao degrau'), findsOneWidget);
        expect(find.text('Informe um valor maior que zero'), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(repo.writes, 0);
      });
    }
  }

  testWidgets('A edição cabe no celular com o texto em 200%', (tester) async {
    await show(tester, width: 390, scale: 2);
    await open(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sugestão, "1.250" como mil duzentos e cinquenta, e gravação', (
    tester,
  ) async {
    await show(tester);
    await open(tester);
    await tester.tap(find.text('Mercado'));
    await tester.pumpAndSettle();
    // Vai ao valor, que nunca é sugerido.
    for (final text in ['1', '1.', '1,2', '1,25', '1,250']) {
      await type(tester, input('Valor por mês', 1), text);
    }
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    final saved = repo.saved.incomeSteps;
    expect(
      [for (final s in saved) (s.label, s.monthlyBrl)],
      [('Conta de luz', 250), ('Mercado', 1250)],
    );
    expect(find.text('Salvar'), findsNothing);
    expect(find.text('Mercado'), findsOneWidget);
  });

  testWidgets('A falha mantém a edição e não mostra sucesso', (tester) async {
    await show(tester);
    await open(tester);
    await type(tester, input('Nome'), 'Luz e gás');
    repo.failSave = const NetworkFailure(message: 'Sem conexão.');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Os degraus não foram gravados'), findsOneWidget);
    expect(find.text('Sem conexão.'), findsOneWidget);
    expect(
      tester.widget<EditableText>(input('Nome')).controller.text,
      'Luz e gás',
    );
    expect(repo.saved.incomeSteps.single.label, 'Conta de luz');
    repo.failSave = null;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('Salvar'), findsNothing);
    expect(repo.saved.incomeSteps.single.label, 'Luz e gás');
    expect(repo.writes, 2);
  });

  testWidgets('Gravando: o botão espera e um segundo toque não repete', (
    tester,
  ) async {
    await show(tester);
    await open(tester);
    await type(tester, input('Nome'), 'Luz');
    final hold = repo.hold = Completer<void>();
    await tester.tap(find.text('Salvar'));
    await tester.pump();
    final button = tester.widget<CntButton>(
      find.byWidgetPredicate((w) => w is CntButton && w.label == 'Salvar'),
    );
    expect(button.loading, isTrue);
    hold.complete();
    await tester.pumpAndSettle();
    expect(repo.writes, 1);
  });

  testWidgets('Fechar com edição pergunta antes de descartar', (tester) async {
    await show(tester);
    await open(tester);
    await tester.tap(findNamed('Remover Conta de luz').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Descartar alterações?'), findsOneWidget);
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();
    expect(find.text('Salvar'), findsNothing);
    expect(repo.writes, 0);
  });

  testWidgets('Valores ocultos: nenhum valor de degrau, nem na edição', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await show(tester, masked: true);
    void hidden() {
      final written = tester
          .widgetList<RichText>(find.byType(RichText))
          .map((text) => text.text.toPlainText());
      final spoken = tester.semantics
          .simulatedAccessibilityTraversal()
          .map((node) => node.getSemanticsData())
          .map((data) => '${data.label} ${data.value}');
      for (final text in [written.join('\n'), spoken.join('\n')]) {
        expect(text, isNot(contains(RegExp(r'250,00|200,00|8\.000|40%'))));
      }
    }

    hidden();
    expect(find.text('80%'), findsOneWidget);
    expect(find.textContaining(maskedValueLabel), findsNothing);
    await open(tester);
    hidden();
    expect(field('Valor por mês'), findsNothing);
    await tester.tap(find.text('Mostrar valores'));
    await tester.pumpAndSettle();
    expect(field('Valor por mês'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Sem proventos, nas duas vozes', (tester) async {
    await show(tester, income: 0);
    expect(find.text('A trilha começa no primeiro provento'), findsOneWidget);
    expect(find.text('Editar degraus'), findsNothing);
    await show(tester, income: 0, playful: true);
    expect(find.text('Nenhum provento ainda. Paciência'), findsOneWidget);
  });

  testWidgets('Sem meta e sem degraus, convida a criar', (tester) async {
    repo = FakeJourneySettings();
    await show(tester, goal: null);
    await tester.tap(find.text('Criar degrau'));
    await tester.pumpAndSettle();
    expect(find.text('Adicionar degrau'), findsOneWidget);
  });

  testWidgets('Falha dos degraus próprios: aviso, meta e nova tentativa', (
    tester,
  ) async {
    repo.failRead = const NetworkFailure();
    await show(tester);
    expect(find.text('Degraus próprios indisponíveis'), findsOneWidget);
    expect(find.textContaining('10% da meta'), findsWidgets);
    // Sem saber o que está gravado, a edição não abre.
    await tester.tap(find.text('Editar degraus'));
    await tester.pumpAndSettle();
    expect(find.text('Salvar'), findsNothing);
    repo.failRead = null;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('Degraus próprios indisponíveis'), findsNothing);
    expect(find.text('Conta de luz'), findsOneWidget);
  });

  testWidgets('Cartão de Proventos: some com o espaço se a leitura falha', (
    tester,
  ) async {
    repo.failRead = const NetworkFailure();
    final slot = JourneyNextStepSlot(
      onOpen: () {},
      padding: const EdgeInsets.all(24),
    );
    await show(tester, child: slot);
    expect(find.byType(JourneyNextStepCard), findsNothing);
    expect(
      find.descendant(
        of: find.byType(JourneyNextStepSlot),
        matching: find.byType(Padding),
      ),
      findsNothing,
    );
    expect(find.textContaining('indisponíveis'), findsNothing);
    // A leitura que chega depois traz o cartão, com o degrau próprio.
    repo.announce(repo.saved);
    await tester.pumpAndSettle();
    expect(find.byType(JourneyNextStepCard), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
  });

  testWidgets('Cartão de Proventos: uma releitura que falha o mantém', (
    tester,
  ) async {
    await show(tester, child: JourneyNextStepSlot(onOpen: () {}));
    expect(find.text('80%'), findsOneWidget);
    repo.failRead = const NetworkFailure();
    final hold = repo.hold = Completer<void>();
    final again = cubit.retrySettings();
    await tester.pump();
    expect(find.byType(JourneyNextStepCard), findsOneWidget);
    hold.complete();
    await again;
    await tester.pumpAndSettle();
    expect(repo.reads, 2);
    // Vale o degrau próprio já confirmado, e não o da meta.
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('Faltam 20% para Conta de luz'), findsOneWidget);
    expect(find.textContaining('indisponíveis'), findsNothing);
  });

  testWidgets('Cartão de Proventos: sem degraus próprios, o da meta', (
    tester,
  ) async {
    repo = FakeJourneySettings();
    await show(tester, child: JourneyNextStepSlot(onOpen: () {}));
    expect(find.byType(JourneyNextStepCard), findsOneWidget);
    expect(find.textContaining('10% da meta'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
  });

  testWidgets('Cartão de Proventos: mostra, abre e some', (tester) async {
    var opened = 0;
    final slot = JourneyNextStepSlot(onOpen: () => opened++);
    await show(tester, child: slot);
    expect(find.text('80%'), findsOneWidget);
    await tester.tap(find.byType(JourneyNextStepCard));
    expect(opened, 1);
    await show(tester, child: slot, income: 300, goal: null);
    expect(find.byType(JourneyNextStepCard), findsNothing);
    await show(tester, child: slot, income: 0);
    expect(find.byType(JourneyNextStepCard), findsNothing);
  });
}
