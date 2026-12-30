import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_crossing_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_income_stairs.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_journey_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_year_rings.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_timeline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_story_stage.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_content.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_skeleton.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_prototype.dart';
import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/travessia.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';
import '../../support/cume_widths.dart';

/// Estados que são só um aviso ou um vazio, sem card que chegue à margem.
const _plain = {'Vazia', 'Falha', 'Histórico parcial'};

void main() {
  for (final state in travessiaScreens.single.states) {
    if (state.masked) continue;
    if (!_plain.contains(state.name)) {
      testCume(
        'Travessia, ${state.name}',
        height: 5000,
        build: (_) => Builder(builder: state.builder),
      );
      continue;
    }
    for (final at in cumeCases) {
      testWidgets('Travessia, ${state.name} · $at', (tester) async {
        await showCume(tester, Builder(builder: state.builder), at);
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
        expect(find.text('Travessia'), findsOneWidget);
        expect(find.byType(JourneyTabBar), findsNothing);
      });
    }
  }

  Future<void> show(WidgetTester tester, Widget page, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: privacy,
        child: MaterialApp(theme: CntTheme.dark(), home: page),
      ),
    );
  }

  Finder button(JourneyTab tab) => find.widgetWithText(CntTabButton, tab.label);

  for (final (tab, art) in [
    (JourneyTab.line, CntJourneyChart),
    (JourneyTab.habits, CntYearRings),
    (JourneyTab.income, CntIncomeStairs),
    (JourneyTab.retrospective, CntStoryStage),
  ]) {
    testWidgets(
      'alargar de 1440 para 2560 não repete a entrada: ${tab.label}',
      (tester) async {
        await show(
          tester,
          CatalogJourneyPage(tab: tab),
          const Size(1440, 3000),
        );
        // Tempo de sobra para as entradas. Os pontos de hoje pulsam sem parar.
        await tester.pump();
        await tester.pump(const Duration(seconds: 5));
        final before = tester.state(find.byType(art));
        tester.view.physicalSize = const Size(2560, 3000);
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(tester.state(find.byType(art)), same(before));
        if (tab == JourneyTab.habits || tab == JourneyTab.retrospective) {
          expect(tester.hasRunningAnimations, isFalse);
        }
      },
    );
  }

  testWidgets('Topos em 2560: mais colunas, sem repetir a entrada', (
    tester,
  ) async {
    int firstRow() {
      final tops = [
        for (final frame in find.byType(CntCrossingFrame).evaluate())
          (frame.renderObject! as RenderBox).localToGlobal(Offset.zero).dy,
      ];
      return tops.where((y) => y == tops.last).length;
    }

    await show(
      tester,
      const CatalogJourneyPage(tab: JourneyTab.tops),
      const Size(1000, 4000),
    );
    await tester.pumpAndSettle();
    expect(firstRow(), 1, reason: 'Quatro superados em três colunas');
    tester.view.physicalSize = const Size(2560, 4000);
    await tester.pump();
    expect(firstRow(), 4);
    expect(tester.hasRunningAnimations, isFalse);
    expect(
      tester.getRect(find.byType(CntCrossingFrame).last).right,
      closeTo(2560 - CntPageScaffold.marginFor(2560), 1),
    );
  });

  testWidgets('a linha do marco para na largura de leitura', (tester) async {
    Future<Rect> entry(double width) async {
      await show(tester, const CatalogJourneyPage(), Size(width, 4000));
      await tester.pump(const Duration(seconds: 3));
      final row = find.ancestor(
        of: find
            .descendant(
              of: find.byType(CntJourneyTimeline),
              matching: find.byType(CntJourneyHead),
            )
            .first,
        matching: find.byType(MergeSemantics),
      );
      final rect = tester.getRect(row.first);
      final date = find.descendant(
        of: row.first,
        matching: find.textContaining(RegExp(r'^\d{1,2} [a-z]{3}$')),
      );
      expect(tester.getRect(date).right, closeTo(rect.right, 1));
      return rect;
    }

    expect((await entry(2560)).width, CntSize.readingMax);
    expect((await entry(1440)).width, CntSize.readingMax);
    final narrow = await entry(390);
    expect(
      narrow.right,
      closeTo(390 - CntPageScaffold.marginFor(390), 1),
      reason: 'No celular a linha continua de margem a margem',
    );
  });

  testWidgets('as abas ficam presas, e trocar no meio leva ao começo', (
    tester,
  ) async {
    await show(tester, const CatalogJourneyPage(), const Size(1440, 900));
    await tester.pump(const Duration(seconds: 2));
    final bar = tester.getRect(find.byType(JourneyTabBar));
    expect(bar.top, 0);
    expect(
      tester.getTopLeft(find.text('Travessia')).dy,
      greaterThan(bar.bottom),
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pump();
    expect(tester.getRect(find.byType(JourneyTabBar)), bar);
    await tester.tap(button(JourneyTab.retrospective));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final start = tester.getTopLeft(find.text('Compartilhar')).dy;
    expect(start, inInclusiveRange(bar.bottom, bar.bottom + 200));
    expect(tester.takeException(), isNull);
  });

  testWidgets('trocar de aba com o alto à vista não rola a página', (
    tester,
  ) async {
    await show(tester, const CatalogJourneyPage(), const Size(1440, 900));
    await tester.pump(const Duration(seconds: 2));
    final title = tester.getRect(find.text('Travessia'));
    await tester.tap(button(JourneyTab.habits));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getRect(find.text('Travessia')), title);
  });

  testWidgets('cada aba carregando tem a própria forma, com as abas à vista', (
    tester,
  ) async {
    final heights = <double>{};
    for (final tab in JourneyTab.values) {
      await show(
        tester,
        CatalogJourneyState(
          key: ValueKey(tab),
          CatalogJourneyRead.loading,
          tab: tab,
        ),
        const Size(1440, 2400),
      );
      await tester.pump(const Duration(seconds: 1));
      final skeleton = find.byType(JourneySkeleton);
      expect(tester.widget<JourneySkeleton>(skeleton).tab, tab);
      heights.add(tester.getSize(skeleton).height);
      expect(find.byType(JourneyTabBar), findsOneWidget);
    }
    expect(heights, hasLength(JourneyTab.values.length));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('sem conexão, o aviso vem abaixo das abas', (tester) async {
    await show(
      tester,
      Builder(
        builder: travessiaScreens.single.states
            .firstWhere((state) => state.name == 'Sem conexão')
            .builder,
      ),
      const Size(1440, 900),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Você está sem conexão'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(CntOfflineNotice)).dy,
      greaterThanOrEqualTo(tester.getRect(find.byType(JourneyTabBar)).bottom),
    );
  });

  testWidgets('sem conexão e com leitura falha, um aviso só', (tester) async {
    for (final (read, offline) in [
      (CatalogJourneyRead.stale, false),
      (CatalogJourneyRead.stale, true),
      (CatalogJourneyRead.failure, true),
    ]) {
      await show(
        tester,
        ConnectionScope(
          key: UniqueKey(),
          signal: FixedConnection(offline: offline),
          child: CatalogJourneyState(read),
        ),
        const Size(1440, 900),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(
        find.textContaining('Você está sem conexão'),
        offline ? findsOneWidget : findsNothing,
      );
      expect(find.text('Tentar de novo'), findsOneWidget);
      expect(
        find.textContaining('Exibindo os dados de 28/12/2026 14:02.'),
        read == CatalogJourneyRead.stale ? findsOneWidget : findsNothing,
      );
    }
  });
}
