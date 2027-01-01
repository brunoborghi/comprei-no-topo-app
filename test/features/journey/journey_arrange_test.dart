import 'package:comprei_no_topo_app/app/arrange.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_income_stairs.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_journey_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_year_rings.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_choice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_story_stage.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/journey_surfaces.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_content.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_habitos_fixture.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_prototype_fixture.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_renda_fixture.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_topos_fixture.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/arrange_app.dart';
import '../../support/cume_widths.dart';

/// A página, com o endereço trocado pelos toques nas abas.
class _Page extends StatefulWidget {
  const _Page({super.key, this.tab});
  final JourneyTab? tab;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  late var tab = widget.tab;
  var edits = 0, year = journeyPrototype.years.last.year;

  void go(JourneyTab? next) => setState(() => tab = next);

  @override
  Widget build(BuildContext context) => JourneyContent(
    view: journeyPrototype,
    year: year,
    onYearChanged: (next) => setState(() => year = next),
    onShare: (_) {},
    onTabChanged: go,
    onOpenAsset: (_) {},
    tab: tab,
    sources: JourneySources(
      line: (_) => JourneyTabReady(journeyLinePrototype),
      tops: (_) => JourneyTabReady(journeyTopsPrototype),
      income: (_) => JourneyTabReady(journeyIncome),
      habits: (_) => JourneyTabReady(journeyHabitsPrototype()),
      onEditSteps: (_) => edits++,
      onCloseMonth: (_, _) {},
    ),
  );
}

final _tabIds = [for (final tab in JourneyTab.values) tab.id];

ScreenLayout _tabs(JourneyTab first) => ScreenLayout(
  order: [first.id, ..._tabIds.where((id) => id != first.id)],
  side: const {},
);

ScreenLayout _income({
  Set<String> hidden = const {},
  Map<String, CntSpan> spans = const {},
}) => ScreenLayout(
  order: const [JourneyBlock.snowball, JourneyBlock.stairs],
  hidden: hidden,
  spans: spans,
  side: const {},
);

const _half = {
  JourneyBlock.stairs: CntSpan.half,
  JourneyBlock.snowball: CntSpan.half,
};

void main() {
  Finder button(JourneyTab tab) => find.widgetWithText(CntTabButton, tab.label);
  bool selected(WidgetTester tester, JourneyTab tab) =>
      tester.widget<CntTabButton>(button(tab)).selected;
  double x(WidgetTester tester, JourneyTab tab) =>
      tester.getCenter(button(tab)).dx;
  Finder filter(String label) => find.descendant(
    of: find.byWidgetPredicate((widget) => widget is CntChoiceChips),
    matching: find.text(label),
  );
  // No modo, o nome do bloco também está na barra dele, acima do título.
  final stairs = find.byType(CntIncomeStairs),
      snowball = find.text('Bola de neve').last;
  double y(WidgetTester tester, Finder what) => tester.getTopLeft(what).dy;

  group('abas', () {
    testWidgets('sem aba no endereço abre a primeira da pessoa; com ela, não', (
      tester,
    ) async {
      final mine = {'travessia.abas': _tabs(JourneyTab.income)};
      await showArranged(tester, const _Page(), mine: mine);
      expect(selected(tester, JourneyTab.income), isTrue);
      expect(
        x(tester, JourneyTab.income),
        lessThan(x(tester, JourneyTab.line)),
      );
      await showArranged(
        tester,
        const _Page(key: ValueKey(1), tab: JourneyTab.tops),
        mine: mine,
      );
      expect(selected(tester, JourneyTab.tops), isTrue);
      // Voltar ao endereço sem aba abre de novo a primeira.
      tester.state<_PageState>(find.byType(_Page)).go(null);
      await tester.pumpAndSettle();
      expect(selected(tester, JourneyTab.income), isTrue);
    });

    testWidgets('reordenar não troca a aba aberta, e só a ordem é gravada', (
      tester,
    ) async {
      final app = await showArranged(tester, const _Page());
      await startArranging(tester, app);
      expect(find.textContaining('Organizando Travessia · Linha'), findsOne);
      await chooseOption(tester, 'Retrospectiva', 'Mover para o início');
      await tapShown(tester, find.text('Concluir'));
      expect(selected(tester, JourneyTab.line), isTrue);
      expect(
        x(tester, JourneyTab.retrospective),
        lessThan(x(tester, JourneyTab.line)),
      );
      final saved = app.layouts.state.document.forms[CntLayoutForm.large]!;
      expect(saved.keys, ['travessia.abas']);
      expect(saved.values.single.order.first, JourneyTab.retrospective.id);
      expect(app.layouts.state.document.forms.keys, [CntLayoutForm.large]);
    });

    testWidgets(
      'a aba que já abriu continua montada depois de organizar outra',
      (tester) async {
        final app = await showArranged(tester, const _Page());
        await tapShown(tester, filter('Marcos'));
        expect(find.text('Topo superado em 14 meses'), findsNothing);
        final chart = tester.state(find.byType(CntJourneyChart));
        await tapShown(tester, button(JourneyTab.income));
        await startArranging(tester, app);
        await chooseOption(tester, 'Bola de neve', 'Mover para cima');
        await tapShown(tester, find.text('Concluir'));
        await tapShown(tester, button(JourneyTab.line));
        expect(tester.state(find.byType(CntJourneyChart)), same(chart));
        expect(find.text('Topo superado em 14 meses'), findsNothing);
        expect(app.layouts.state.document.forms[CntLayoutForm.large]!.keys, [
          'travessia.renda',
        ]);
      },
    );
  });

  testWidgets('mover um bloco não repete a entrada nem perde a rolagem', (
    tester,
  ) async {
    final app = await showArranged(
      tester,
      const _Page(tab: JourneyTab.income),
      size: const Size(800, 1400),
    );
    final before = tester.state(stairs);
    final scroll = find.descendant(
      of: stairs,
      matching: find.byType(Scrollable),
    );
    await tester.drag(scroll, const Offset(-120, 0));
    await tester.pumpAndSettle();
    double offset() => tester.state<ScrollableState>(scroll).position.pixels;
    final read = offset();
    expect(read, greaterThan(0));
    await startArranging(tester, app);
    await chooseOption(tester, 'Bola de neve', 'Mover para o início');
    await tapShown(tester, find.text('Concluir'));
    expect(y(tester, snowball), lessThan(y(tester, stairs)));
    expect(tester.state(stairs), same(before));
    expect(offset(), read);
  });

  testWidgets('meia largura só divide a linha onde a escada cabe inteira', (
    tester,
  ) async {
    final mine = {'travessia.renda': _income(spans: _half)};
    await showArranged(
      tester,
      const _Page(tab: JourneyTab.income),
      size: const Size(2560, 1400),
      mine: mine,
    );
    expect(
      tester.getTopLeft(stairs).dx,
      greaterThan(tester.getTopLeft(snowball).dx + 900),
    );
    tester.view.physicalSize = const Size(1440, 2400);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(stairs).dx,
      closeTo(tester.getTopLeft(snowball).dx, 2),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('no modo, o que é fixo não recebe toque nem ganha alça', (
    tester,
  ) async {
    final app = await showArranged(tester, const _Page(tab: JourneyTab.income));
    await startArranging(tester, app);
    await tester.tap(find.text('Editar degraus'), warnIfMissed: false);
    expect(tester.state<_PageState>(find.byType(_Page)).edits, 0);
    await tapShown(tester, find.text('Cancelar'));
    await tester.tap(find.text('Editar degraus'));
    expect(tester.state<_PageState>(find.byType(_Page)).edits, 1);

    await tapShown(tester, button(JourneyTab.retrospective));
    await startArranging(tester, app);
    expect(find.byTooltip('Opções de O ano em destaques'), findsOneWidget);
    final year = tester.state<_PageState>(find.byType(_Page)).year;
    await tester.tap(find.text('${year - 1}').first, warnIfMissed: false);
    expect(tester.state<_PageState>(find.byType(_Page)).year, year);
    await tapShown(tester, find.text('Cancelar'));

    // Em Topos as duas coleções são a cauda: só as abas se organizam.
    await tapShown(tester, button(JourneyTab.tops));
    await startArranging(tester, app);
    expect(find.text('Em travessia'), findsOneWidget);
    expect(find.byTooltip('Opções de Topos'), findsOneWidget);
    expect(
      find.byTooltip(RegExp('^Opções de ')),
      findsNWidgets(JourneyTab.values.length),
    );
    expect(tester.takeException(), isNull);
  });

  group('Hábitos', () {
    final rings = find.byType(CntYearRings),
        closing = find.text('Fechamento mensal').last,
        streaks = find.text('Meses fechados');

    testWidgets('a coluna lateral segue a área, e a região fica guardada', (
      tester,
    ) async {
      final app = await showArranged(
        tester,
        const _Page(tab: JourneyTab.habits),
        mine: {
          'travessia.habitos': ScreenLayout(
            order: const [
              JourneyBlock.closing,
              JourneyBlock.constancy,
              JourneyBlock.streaks,
            ],
            side: const {JourneyBlock.streaks},
          ),
        },
      );
      expect(y(tester, closing), lessThan(y(tester, rings)));
      expect(
        tester.getTopLeft(streaks).dx,
        greaterThan(tester.getTopRight(rings).dx),
      );
      tester.view.physicalSize = const Size(1100, 2400);
      await tester.pumpAndSettle();
      expect(y(tester, streaks), greaterThan(y(tester, rings)));
      expect(
        app.layouts.state.read('travessia.habitos', CntLayoutForm.large)!.side,
        {JourneyBlock.streaks},
      );
      tester.view.physicalSize = const Size(1440, 1400);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(streaks).dx,
        greaterThan(tester.getTopRight(rings).dx),
      );
    });

    testWidgets('mover a constância não troca a apresentação escolhida', (
      tester,
    ) async {
      final app = await showArranged(
        tester,
        const _Page(tab: JourneyTab.habits),
      );
      final before = tester.state(rings);
      expect(tester.widget<CntYearRings>(rings).view, CntYearRingsView.rings);
      tester.widget<CntYearRings>(rings).onViewChanged!(CntYearRingsView.list);
      await tester.pumpAndSettle();
      await startArranging(tester, app);
      await chooseOption(tester, 'Fechamento mensal', 'Mover para o início');
      await chooseOption(tester, 'Sequências', 'Mover para a área principal');
      await tapShown(tester, find.text('Concluir'));
      expect(y(tester, closing), lessThan(y(tester, rings)));
      expect(tester.state(rings), same(before));
      expect(tester.widget<CntYearRings>(rings).view, CntYearRingsView.list);
    });
  });

  group('ocultos', () {
    testWidgets('sem o gráfico, a lista volta inteira', (tester) async {
      final app = await showArranged(tester, const _Page());
      await tapShown(tester, filter('Marcos'));
      expect(find.text('Topo superado em 14 meses'), findsNothing);
      await startArranging(tester, app);
      await chooseOption(tester, 'Patrimônio e marcos', 'Ocultar');
      await tapShown(tester, find.text('Concluir'));
      expect(find.byType(CntJourneyChart), findsNothing);
      expect(find.text('Topo superado em 14 meses'), findsOneWidget);
      // Mostrado por um caminho, o filtro e a lista concordam de novo.
      app.hub.want('travessia.linha', JourneyBlock.chart);
      await tester.pumpAndSettle();
      expect(find.byType(CntJourneyChart), findsOneWidget);
      await tapShown(tester, filter('Topos'));
      expect(find.text('Topo superado em 14 meses'), findsWidgets);
      await tapShown(tester, find.text('Mostrar sempre'));
      expect(
        app.layouts.state.document.forms.keys,
        isNot(contains(CntLayoutForm.large)),
      );
    });

    testWidgets('todos ocultos: a abertura fica, e restaurar volta', (
      tester,
    ) async {
      final app = await showArranged(
        tester,
        const _Page(tab: JourneyTab.income),
        mine: {
          'travessia.renda': _income(
            hidden: {JourneyBlock.stairs, JourneyBlock.snowball},
          ),
        },
      );
      expect(find.text('Editar degraus'), findsOneWidget);
      expect(stairs, findsNothing);
      expect(find.text('Todos os blocos estão ocultos'), findsOneWidget);
      await tapShown(tester, find.text('Restaurar padrão'));
      expect(
        app.layouts.state.document.forms.keys,
        isNot(contains(CntLayoutForm.large)),
      );
      expect(y(tester, stairs), lessThan(y(tester, snowball)));
    });

    test('a busca acha o bloco e o endereço da aba dele', () {
      final found = hiddenBlocks(
        document: LayoutDocument(
          forms: {
            CntLayoutForm.phone: {
              'travessia.renda': _income(hidden: {JourneyBlock.snowball}),
            },
          },
        ),
        lens: CntLens.business,
        form: CntLayoutForm.phone,
        settings: RemoteSettings.defaults,
      ).single;
      expect(found.block.title, 'Bola de neve');
      expect(found.screen.path, JourneyTab.income.path);
    });
  });

  group('teclado', () {
    testWidgets('ergue, move, devolve e solta', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = await showArranged(tester, const _Page());
      // Abrir Linha antes deixa as alças dela montadas, fora de vista.
      await tapShown(tester, button(JourneyTab.income));
      await startArranging(tester, app);
      Future<void> key(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      await focusHandle(tester, 'Degraus da renda');
      await key(LogicalKeyboardKey.space);
      await key(LogicalKeyboardKey.arrowDown);
      expect(y(tester, snowball), lessThan(y(tester, stairs)));
      await key(LogicalKeyboardKey.escape);
      expect(y(tester, stairs), lessThan(y(tester, snowball)));
      expect(find.byType(CntArrangeBar), findsOneWidget);
      await key(LogicalKeyboardKey.space);
      await key(LogicalKeyboardKey.arrowDown);
      await key(LogicalKeyboardKey.space);
      await tapShown(tester, find.text('Concluir'));
      expect(
        app.layouts.state.read('travessia.renda', CntLayoutForm.large)!.order,
        [JourneyBlock.snowball, JourneyBlock.stairs],
      );
      semantics.dispose();
    });

    testWidgets('o Tab não passa pelas alças de uma aba fora de vista', (
      tester,
    ) async {
      final app = await showArranged(tester, const _Page());
      await tapShown(tester, button(JourneyTab.income));
      await startArranging(tester, app);
      final hidden = find
          .byType(CntJourneyChart, skipOffstage: false)
          .evaluate()
          .single;
      final line = hidden.findAncestorWidgetOfExactType<SliverVisibility>()!;
      for (var i = 0; i < 40; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(
          FocusManager.instance.primaryFocus!.context!
              .findAncestorWidgetOfExactType<SliverVisibility>(),
          isNot(same(line)),
        );
      }
    });
  });

  testWidgets('no celular, segurar o título de um bloco abre o modo', (
    tester,
  ) async {
    final app = await showArranged(
      tester,
      const _Page(tab: JourneyTab.income),
      size: const Size(390, 844),
    );
    await tester.ensureVisible(snowball);
    await tester.pumpAndSettle();
    final finger = await tester.startGesture(tester.getCenter(snowball));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump();
    expect(find.byType(CntArrangeBar), findsOneWidget);
    await finger.up();
    await tester.pumpAndSettle();
    await tapShown(tester, find.text('Cancelar'));
    // Os blocos encolhem ao abrir o modo, e o dedo pode cair noutra posição.
    final discard = find.text('Descartar');
    if (discard.evaluate().isNotEmpty) await tapShown(tester, discard);
    expect(app.layouts.state.document.isEmpty, isTrue);
    expect(y(tester, stairs), lessThan(y(tester, snowball)));

    await startArranging(tester, app);
    await chooseOption(tester, 'Bola de neve', 'Mover para o início');
    await tapShown(tester, find.text('Concluir'));
    expect(y(tester, snowball), lessThan(y(tester, stairs)));
    expect(app.layouts.state.document.forms.keys, [CntLayoutForm.phone]);
    expect(tester.takeException(), isNull);
  });

  for (final (name, tab, mine) in [
    (
      'Renda em meia largura',
      JourneyTab.income,
      {
        'travessia.renda': _income(spans: _half),
        'travessia.abas': _tabs(JourneyTab.income),
      },
    ),
    (
      'Hábitos em meia largura',
      JourneyTab.habits,
      {
        'travessia.habitos': ScreenLayout(
          order: const [
            JourneyBlock.streaks,
            JourneyBlock.constancy,
            JourneyBlock.closing,
          ],
          spans: const {
            JourneyBlock.streaks: CntSpan.half,
            JourneyBlock.constancy: CntSpan.half,
            JourneyBlock.closing: CntSpan.half,
          },
          side: const {},
        ),
      },
    ),
    (
      'Renda sem a bola de neve',
      JourneyTab.income,
      {
        'travessia.renda': _income(hidden: {JourneyBlock.snowball}),
      },
    ),
  ]) {
    testCume(
      'Travessia organizada, $name',
      height: 3000,
      build: (_) => arrangeScope(
        mine: mine,
        child: _Page(tab: tab),
      ),
    );
  }

  // Sem card na tela, só os estouros importam.
  for (final at in cumeCases) {
    testWidgets('Travessia sem os blocos · $at', (tester) async {
      await showCume(
        tester,
        arrangeScope(
          mine: {
            for (final (tab, block) in [
              (JourneyTab.line, JourneyBlock.chart),
              (JourneyTab.retrospective, JourneyBlock.stage),
            ])
              'travessia.${tab.id}': ScreenLayout(
                order: [block],
                hidden: {block},
                side: const {},
              ),
          },
          child: const _Page(),
        ),
        at,
        height: 3000,
      );
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Todos os blocos estão ocultos'), findsOneWidget);
      await tester.tap(button(JourneyTab.retrospective));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(CntStoryStage), findsNothing);
      expect(find.text('Todos os blocos estão ocultos'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
