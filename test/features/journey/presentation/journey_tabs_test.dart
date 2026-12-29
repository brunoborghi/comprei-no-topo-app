import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/journey.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_journey_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_year_rings.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_story_stage.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_bloc.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_content.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_habits_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_income_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_line_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_retrospective_tab.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_tops_tab.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_prototype.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_prototype_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_topos_fixture.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/cnt_app.dart';
import '../../../support/journey_fixture.dart';

class _Portfolio extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _Tops extends Cubit<JourneyTabState<JourneyTopsView>> {
  _Tops() : super(const JourneyTabLoading());
  void put(JourneyTabState<JourneyTopsView> state) => emit(state);
}

const _bodies = {
  JourneyTab.line: JourneyLineTab,
  JourneyTab.tops: JourneyTopsTab,
  JourneyTab.income: JourneyIncomeTab,
  JourneyTab.habits: JourneyHabitsTab,
  JourneyTab.retrospective: JourneyRetrospectiveTab,
};

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1440, 2600),
    double scale = 1,
    bool dark = true,
    bool masked = false,
    bool still = true,
    bool playful = false,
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
        child: CntVoice(
          playful: playful,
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
      ),
    );
  }

  Widget content({
    JourneyTab? tab,
    JourneySources sources = const JourneySources(),
  }) => Scaffold(
    body: JourneyContent(
      view: journeyPrototype,
      year: 2026,
      onYearChanged: (_) {},
      onShare: (_) {},
      onTabChanged: (_) {},
      onOpenAsset: (_) {},
      tab: tab,
      sources: sources,
    ),
  );

  Finder button(JourneyTab tab) => find.widgetWithText(CntTabButton, tab.label);
  Finder mounted(JourneyTab tab) =>
      find.byType(_bodies[tab]!, skipOffstage: false);

  Future<void> open(WidgetTester tester, JourneyTab tab) async {
    await tester.tap(button(tab));
    await tester.pump();
  }

  for (final width in [390.0, 768.0, 1200.0, 1440.0]) {
    for (final (dark, scale) in [(true, 1.0), (false, 1.0), (true, 2.0)]) {
      testWidgets('cada aba cabe em $width, escuro $dark, texto $scale', (
        tester,
      ) async {
        await show(
          tester,
          const CatalogJourneyPage(),
          size: Size(width, 4000),
          dark: dark,
          scale: scale,
        );
        for (final tab in JourneyTab.values) {
          await open(tester, tab);
          // A borda esmaecida das abas pede um quadro a mais.
          await tester.pump();
          expect(tester.takeException(), isNull, reason: tab.id);
          expect(find.byType(_bodies[tab]!), findsOneWidget);
          expect(tester.hasRunningAnimations, isFalse);
        }
      });
    }
  }

  testWidgets('só a aba aberta é montada, e as já abertas ficam', (
    tester,
  ) async {
    await show(tester, const CatalogJourneyPage(), still: false);
    await tester.pump(const Duration(seconds: 2));
    for (final tab in JourneyTab.values) {
      expect(mounted(tab), tab == JourneyTab.line ? findsOne : findsNothing);
    }
    // O que a pessoa escolheu e a entrada única sobrevivem à troca.
    await tester.tap(find.text('Marcos').first);
    await tester.pump();
    expect(find.text('Topo superado em 14 meses'), findsNothing);
    final chart = tester.state(find.byType(CntJourneyChart));
    await open(tester, JourneyTab.habits);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(JourneyLineTab), findsNothing);
    expect(find.byType(CntYearRings), findsOneWidget);
    // O ponto de hoje da Linha para de pulsar fora de vista.
    await tester.pumpAndSettle();
    await open(tester, JourneyTab.line);
    expect(tester.state(find.byType(CntJourneyChart)), same(chart));
    expect(find.text('Topo superado em 14 meses'), findsNothing);
    expect(mounted(JourneyTab.habits), findsOneWidget);
    expect(find.byType(JourneyHabitsTab), findsNothing);
  });

  testWidgets('trocar de aba sobe o conteúdo; com movimento reduzido, não', (
    tester,
  ) async {
    await show(tester, const CatalogJourneyPage(tab: JourneyTab.tops));
    await open(tester, JourneyTab.retrospective);
    expect(tester.hasRunningAnimations, isFalse);
    await show(
      tester,
      const CatalogJourneyPage(key: ValueKey(1), tab: JourneyTab.tops),
      still: false,
    );
    await tester.pumpAndSettle();
    await open(tester, JourneyTab.retrospective);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('sem fonte, abre na Retrospectiva e cada aba diz o seu vazio', (
    tester,
  ) async {
    await show(tester, content());
    expect(find.byType(CntStoryStage), findsOneWidget);
    expect(find.textContaining('topos superados'), findsNothing);
    expect(find.text('Próximos passos'), findsNothing);
    for (final playful in [false, true]) {
      final voice = CntVoiceCopy(playful: playful);
      for (final (tab, text) in [
        (JourneyTab.line, 'Nenhum saldo mensal no histórico'),
        (JourneyTab.tops, voice.noTops),
        (JourneyTab.income, voice.noIncomeYet),
        (JourneyTab.habits, 'Nenhum aporte no histórico'),
      ]) {
        await show(tester, content(tab: tab), playful: playful);
        expect(find.text(text), findsOneWidget);
        expect(find.textContaining('breve'), findsNothing);
      }
    }
  });

  testWidgets('um Cubit como fonte: carregando, falha, pronta e aviso', (
    tester,
  ) async {
    final tops = _Tops();
    addTearDown(tops.close);
    var retries = 0;
    await show(
      tester,
      BlocProvider.value(
        value: tops,
        child: content(
          tab: JourneyTab.tops,
          sources: JourneySources(
            tops: (context) => context.select((_Tops cubit) => cubit.state),
            notices: {
              JourneyTab.tops: (context) =>
                  context.select(
                    (_Tops cubit) => cubit.state is JourneyTabReady,
                  )
                  ? const Text('Avaliando 12 de 31 ativos')
                  : null,
            },
          ),
        ),
      ),
    );
    expect(find.byType(CntAreaSkeleton), findsOneWidget);
    expect(find.text('Avaliando 12 de 31 ativos'), findsNothing);
    tops.put(JourneyTabFailure(onRetry: () => retries++));
    await tester.pump();
    await tester.tap(find.text('Tentar de novo'));
    expect(retries, 1);
    tops.put(JourneyTabReady(journeyTopsPrototype));
    await tester.pump();
    expect(find.byType(JourneyTopsTab), findsOneWidget);
    expect(find.text('Avaliando 12 de 31 ativos'), findsOneWidget);
    // O resumo do alto usa a mesma fonte.
    expect(find.text('topos superados'), findsOneWidget);
    // Fecha o tempo mínimo do esqueleto.
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('o alto traz o resumo, a nota e passos que levam à aba', (
    tester,
  ) async {
    await show(tester, const CatalogJourneyPage());
    for (final text in [
      'topos superados',
      '25 meses',
      'de constância',
      'Gerado por IA · 28/12/2026',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    await tester.tap(find.text('Faltam 9% para Conta de luz'));
    await tester.pump();
    expect(find.byType(JourneyIncomeTab), findsOneWidget);
    // A leitura da aba, com a escolhida marcada.
    final handle = tester.ensureSemantics();
    await tester.pump();
    expect(
      tester.getSemantics(button(JourneyTab.income)),
      isSemantics(label: 'Renda', isButton: true, isSelected: true),
    );
    handle.dispose();
  });

  testWidgets('com valores ocultos, nenhuma aba traz reais', (tester) async {
    final handle = tester.ensureSemantics();
    final money = RegExp(r'R\$\s*\d|\d+,\d{2}\b|\d reais');
    await show(tester, const CatalogJourneyPage(), masked: true);
    for (final tab in JourneyTab.values) {
      await open(tester, tab);
      final found = <String>[
        for (final text in tester.widgetList<RichText>(find.byType(RichText)))
          text.text.toPlainText(),
      ];
      bool visit(SemanticsNode node) {
        found.addAll([node.label, node.value, node.tooltip, node.hint]);
        node.visitChildren(visit);
        return true;
      }

      visit(tester.getSemantics(find.byType(Scaffold).first));
      expect(found.join('\n'), isNot(contains(money)), reason: tab.id);
    }
    handle.dispose();
  });

  test('o endereço de cada aba volta para ela', () {
    for (final tab in JourneyTab.values) {
      expect(JourneyTab.parse(Uri.parse(tab.path).queryParameters['tab']), tab);
    }
    expect(JourneyTab.parse(null), isNull);
    expect(JourneyTab.parse('outra'), isNull);
    expect(const JourneySources().initial, JourneyTab.retrospective);
    expect(
      JourneySources(line: (_) => const JourneyTabLoading()).initial,
      JourneyTab.line,
    );
  });

  test('degrau derivado da meta usa o texto seco nas duas vozes', () {
    const goal = JourneyNextStep(
      label: '25% da meta',
      percent: 91,
      fromGoal: true,
    );
    const own = JourneyNextStep(label: 'Internet', percent: 91);
    for (final playful in [false, true]) {
      final voice = CntVoiceCopy(playful: playful);
      expect(goal.text(voice), 'Faltam 9% para 25% da meta');
      expect(
        own.text(voice),
        playful ? '9% para se livrar de Internet' : 'Faltam 9% para Internet',
      );
    }
  });

  testWidgets('no app, a aba está na URL e a troca não recria a página', (
    tester,
  ) async {
    await getIt.reset();
    getIt.registerFactory(() => JourneyBloc(const BuildJourney()));
    addTearDown(getIt.reset);
    tester.view
      ..physicalSize = const Size(1440, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final portfolio = _Portfolio();
    whenListen(
      portfolio,
      const Stream<PortfolioState>.empty(),
      initialState: journeyPortfolio(journeySnapshot()),
    );
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    final router = GoRouter(
      initialLocation: JourneyTab.tops.path,
      routes: [
        GoRoute(
          path: '/travessia',
          builder: (_, state) => Scaffold(
            body: AppJourneyPage(
              tab: JourneyTab.parse(state.uri.queryParameters['tab']),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      AppPortfolioScope.value(
        value: portfolio,
        child: BlocProvider.value(
          value: privacy,
          child: MaterialApp.router(
            theme: CntTheme.dark(),
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma compra perto da máxima.'), findsOneWidget);
    final page = tester.state(find.byType(JourneyContent));
    await tester.tap(button(JourneyTab.retrospective));
    await tester.pumpAndSettle();
    expect(router.state.uri.toString(), JourneyTab.retrospective.path);
    expect(find.byType(CntStoryStage), findsOneWidget);
    expect(tester.state(find.byType(JourneyContent)), same(page));
    router.go('/travessia');
    await tester.pumpAndSettle();
    expect(find.byType(CntStoryStage), findsOneWidget);
  });
}
