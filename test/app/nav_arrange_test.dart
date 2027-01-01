import 'dart:ui' show PointerDeviceKind;

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../support/nav_app.dart';

class _Catalog extends MockBloc<ExploreCatalogEvent, ExploreState>
    implements ExploreCatalogBloc {}

class _Comparison extends MockBloc<ComparisonEvent, ComparisonState>
    implements ExploreComparisonBloc {}

class _Search extends MockBloc<MarketSearchEvent, MarketSearchState>
    implements MarketSearchBloc {}

/// Os destinos de cima para baixo.
List<AppDestination> _listed(
  WidgetTester tester,
  Finder where, {
  bool icons = false,
}) {
  final found = <(double, AppDestination)>[];
  for (final item in AppDestination.values) {
    final at = find.descendant(
      of: where,
      matching: icons ? find.byIcon(item.icon) : find.text(item.label),
    );
    if (at.evaluate().isEmpty) continue;
    // No painel, o grupo vem antes da barra inferior.
    found.add((tester.getCenter(at.first).dy, item));
  }
  return [
    for (final (_, item) in found..sort((a, b) => a.$1.compareTo(b.$1))) item,
  ];
}

List<String> _tabs(WidgetTester tester) {
  final texts = find.descendant(of: navBar, matching: find.byType(Text));
  return [for (final text in tester.widgetList<Text>(texts)) text.data!];
}

List<String> _rows(WidgetTester tester) => [
  for (final item in _listed(tester, navPanel)) item.id,
];

NavLayout _sent(NavApp app) =>
    verify(() => app.remote.writeNav('a', captureAny())).captured.single
        as NavLayout;

Future<void> _focusHandle(WidgetTester tester, String title) async {
  final handle = find.bySemanticsLabel('Mover $title');
  await tester.ensureVisible(handle);
  for (var i = 0; i < 60; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final at = FocusManager.instance.primaryFocus?.context;
    if (at != null &&
        find
            .descendant(
              of: find.byWidget(at.widget),
              matching: find.byWidget(tester.widget(handle)),
            )
            .evaluate()
            .isNotEmpty) {
      return;
    }
    final box = at?.findRenderObject();
    if (box is RenderBox &&
        tester
            .getRect(handle)
            .contains(box.localToGlobal(box.size.center(Offset.zero)))) {
      return;
    }
  }
  fail('Tab não chegou à alça de $title');
}

void main() {
  setUpAll(() {
    registerNavFallbacks();
    registerFallbackValue(const CatalogRequested());
  });

  testWidgets('sem arranjo, a navegação é a de hoje', (tester) async {
    await openNav(tester, isAdmin: true);
    expect(_listed(tester, navSidebar), [
      for (final group in AppNavGroup.values)
        ...AppDestination.byGroup(group, includeAdmin: true),
    ]);
    await openNav(tester, size: navPhone, isAdmin: true);
    expect(_tabs(tester), ['Início', 'Ativos', 'Proventos', 'Mercado', 'Mais']);
    await openMore(tester);
    expect(
      _listed(tester, find.byType(BottomSheet)),
      AppDestination.mobileOverflowFor(isAdmin: true),
    );
  });

  testWidgets('a ordem do grupo vale na barra lateral, no trilho e em "Mais"', (
    tester,
  ) async {
    const nav = NavLayout(
      order: [
        'proventos',
        'pendencias',
        'visao-geral',
        'bussola',
        'ativos',
        'extrato',
        'risco',
        'ir',
        'fire',
        'travessia',
      ],
    );
    const wallet = [
      AppDestination.proventos,
      AppDestination.pendencias,
      AppDestination.visaoGeral,
    ];
    await openNav(tester, nav: nav, isAdmin: true);
    final listed = _listed(tester, navSidebar);
    expect(listed.take(3), wallet);
    expect(listed.last, AppDestination.administracao);
    for (final (size, collapsed) in [(navDesktop, true), (navTablet, false)]) {
      await openNav(
        tester,
        nav: nav,
        isAdmin: true,
        size: size,
        collapsed: collapsed,
      );
      expect(_listed(tester, navSidebar, icons: true), listed);
      expect(navRailEntry, findsOneWidget);
    }
    await openNav(tester, nav: nav, isAdmin: true, size: navPhone);
    await openMore(tester);
    final more = _listed(tester, find.byType(BottomSheet));
    expect(more, [
      for (final item in listed)
        if (!AppDestination.mobilePrimary.contains(item)) item,
    ]);
  });

  testWidgets('cada item abre o próprio ramo, em qualquer ordem', (
    tester,
  ) async {
    const nav = NavLayout(
      order: ['proventos', 'visao-geral', 'ir', 'fire', 'travessia'],
      bar: ['visao-geral', 'travessia', 'ir', 'ativos'],
    );
    final app = await openNav(tester, nav: nav);
    String path() => app.router.routerDelegate.currentConfiguration.uri.path;
    for (final item in AppDestination.values.where((d) => !d.adminOnly)) {
      await tapOn(tester, textIn(navSidebar, item.label));
      expect(path(), item.path);
    }
    final phone = await openNav(tester, nav: nav, size: navPhone);
    expect(_tabs(tester), ['Início', 'Travessia', 'IR', 'Ativos', 'Mais']);
    for (final item in [
      AppDestination.travessia,
      AppDestination.ir,
      AppDestination.ativos,
      AppDestination.visaoGeral,
    ]) {
      await tapOn(tester, textIn(navBar, item.mobileLabel));
      expect(
        phone.router.routerDelegate.currentConfiguration.uri.path,
        item.path,
      );
    }
    await openMore(tester);
    await tapOn(tester, find.text('Mercado').last);
    expect(
      phone.router.routerDelegate.currentConfiguration.uri.path,
      '/mercado',
    );
  });

  testWidgets('o ponto de alerta acompanha o destino que foi para a barra', (
    tester,
  ) async {
    int dots() => find
        .descendant(of: navBar, matching: find.byType(CntCount))
        .evaluate()
        .length;
    for (final bar in [
      null,
      ['visao-geral', 'ativos', 'explorar', 'mercado'],
    ]) {
      await openNav(
        tester,
        size: navPhone,
        nav: NavLayout(bar: bar),
        alerts: 2,
      );
      expect(dots(), 1);
      final dot = tester.getCenter(
        find.descendant(of: navBar, matching: find.byType(CntCount)),
      );
      final tab = tester.getCenter(
        textIn(navBar, bar == null ? 'Mais' : 'Explorar'),
      );
      expect((dot.dx - tab.dx).abs(), lessThan(CntSpace.x6));
    }
  });

  testWidgets('organiza pela barra lateral, conclui e guarda', (tester) async {
    final app = await openNav(tester);
    await openNavFromSidebar(tester);
    expect(find.text('Administração'), findsNothing);
    await chooseIn(tester, 'Proventos', 'Mover para o início');
    verifyNever(() => app.remote.writeNav(any(), any()));
    expect(_listed(tester, navSidebar).first, AppDestination.visaoGeral);
    await tapOn(tester, find.text('Concluir'));
    expect(navPanel, findsNothing);
    final sent = _sent(app);
    expect(sent.order!.take(2), ['proventos', 'visao-geral']);
    expect(sent.bar, isNull);
    expect(_listed(tester, navSidebar).first, AppDestination.proventos);
    // Volta ao padrão: o campo é apagado.
    await openNavFromSidebar(tester);
    await tapOn(tester, find.text('Restaurar padrão'));
    await tapOn(tester, find.text('Concluir'));
    expect(_sent(app).isEmpty, isTrue);
    expect(_listed(tester, navSidebar).first, AppDestination.visaoGeral);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no celular, troca uma tela da barra inferior', (tester) async {
    final app = await openNav(tester, size: navPhone);
    await openMore(tester);
    await tapOn(tester, find.text('Organizar menu'));
    expect(navPanel, findsOneWidget);
    expect(find.byTooltip('Opções de Início na barra inferior'), findsNothing);
    expect(find.text('Fixo'), findsOneWidget);
    await tapOn(tester, find.byTooltip('Opções de Mercado na barra inferior'));
    await tapOn(tester, find.text('Travessia').last);
    await tapOn(tester, find.text('Concluir'));
    expect(
      _sent(app),
      const NavLayout(bar: ['visao-geral', 'ativos', 'proventos', 'travessia']),
    );
    expect(_tabs(tester), [
      'Início',
      'Ativos',
      'Proventos',
      'Travessia',
      'Mais',
    ]);
    await openMore(tester);
    final more = _listed(tester, find.byType(BottomSheet));
    expect(more, contains(AppDestination.mercado));
    expect(more, isNot(contains(AppDestination.travessia)));
    expect(tester.takeException(), isNull);
  });

  testWidgets('teclado: Espaço ergue, setas movem, Espaço solta, Esc devolve', (
    tester,
  ) async {
    await openNav(tester);
    await openNavFromSidebar(tester);
    final before = _rows(tester);
    await _focusHandle(tester, 'Bússola');
    Future<void> key(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    // Sem erguer, as setas não movem.
    await key(LogicalKeyboardKey.arrowDown);
    expect(_rows(tester), before);
    await _focusHandle(tester, 'Bússola');
    await key(LogicalKeyboardKey.space);
    await key(LogicalKeyboardKey.arrowDown);
    await key(LogicalKeyboardKey.arrowDown);
    final moved = _rows(tester);
    expect(moved.indexOf('bussola'), before.indexOf('bussola') + 2);
    await key(LogicalKeyboardKey.escape);
    expect(navPanel, findsOneWidget);
    expect(find.text('Descartar alterações?'), findsNothing);
    expect(_rows(tester), before);
    // O foco continua na alça.
    await key(LogicalKeyboardKey.enter);
    await key(LogicalKeyboardKey.arrowUp);
    await key(LogicalKeyboardKey.enter);
    expect(_rows(tester).first, 'bussola');
    // Sem item erguido, Esc pergunta antes de descartar.
    await key(LogicalKeyboardKey.escape);
    expect(find.text('Descartar alterações?'), findsOneWidget);
    await tapOn(tester, find.text('Continuar editando'));
    expect(_rows(tester).first, 'bussola');
    await tapOn(tester, find.text('Desfazer'));
    expect(_rows(tester), before);
    // Sem mudança, fecha direto.
    await tapOn(tester, find.text('Cancelar'));
    expect(navPanel, findsNothing);
  });

  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('arrasta pela alça e Esc devolve · ${kind.name}', (
      tester,
    ) async {
      final app = await openNav(
        tester,
        size: kind == PointerDeviceKind.touch ? navPhone : navDesktop,
      );
      if (kind == PointerDeviceKind.touch) {
        await openMore(tester);
        await tapOn(tester, find.text('Organizar menu'));
      } else {
        await openNavFromSidebar(tester);
      }
      final before = _rows(tester);
      Offset row(String title) =>
          tester.getCenter(find.bySemanticsLabel('Mover $title'));
      Future<TestGesture> lift() async {
        final pointer = await tester.startGesture(row('Bússola'), kind: kind);
        await tester.pump();
        await pointer.moveTo(row('Visão geral') - const Offset(0, 10));
        await tester.pump();
        expect(_rows(tester).first, 'bussola');
        return pointer;
      }

      final held = await lift();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await held.up();
      await tester.pumpAndSettle();
      expect(navPanel, findsOneWidget);
      expect(_rows(tester), before);

      await (await lift()).up();
      await tester.pumpAndSettle();
      expect(_rows(tester).first, 'bussola');
      await tapOn(tester, find.text('Concluir'));
      expect(_sent(app).order!.first, 'bussola');
    });
  }

  testWidgets('arrastar junto da borda rola a lista', (tester) async {
    await openNav(tester, size: const Size(390, 600));
    await openMore(tester);
    await tapOn(tester, find.text('Organizar menu'));
    final handle = find.bySemanticsLabel('Mover Visão geral');
    final scroll = Scrollable.of(tester.element(navPanel)).position;
    final pointer = await tester.startGesture(tester.getCenter(handle));
    await tester.pump();
    await pointer.moveTo(
      Offset(40, tester.getRect(find.text('Concluir')).top - 60),
    );
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(scroll.pixels, greaterThan(0));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('"Organizar esta tela" em "Mais", só onde a tela se organiza', (
    tester,
  ) async {
    await openNav(tester, size: navPhone);
    await openMore(tester);
    expect(find.text('Organizar esta tela'), findsNothing);
    expect(find.text('Organizar menu'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tapOn(tester, textIn(navBar, 'Ativos'));
    await openMore(tester);
    for (final name in ['Organizar esta tela', 'Organizar menu']) {
      expect(
        tester
            .getSize(
              find.ancestor(
                of: find.text(name),
                matching: find.byType(CntButton),
              ),
            )
            .height,
        greaterThanOrEqualTo(CntSize.touch),
      );
    }
    await tapOn(tester, find.text('Organizar esta tela'));
    expect(find.byType(CntArrangeBar), findsOneWidget);
    expect(find.textContaining('Organizando Meus ativos'), findsOneWidget);
    expect(navBar, findsNothing);
  });

  testWidgets('a busca volta à tela de origem, com a barra trocada', (
    tester,
  ) async {
    final catalog = _Catalog(), comparison = _Comparison(), search = _Search();
    when(() => catalog.state).thenReturn(
      const ExploreState(
        isLoading: false,
        search: ExploreList(status: ExploreStatus.ready),
      ),
    );
    when(() => comparison.state).thenReturn(const ComparisonState());
    when(() => search.state).thenReturn(const MarketSearchState());
    getIt
      ..registerFactory<ExploreCatalogBloc>(() => catalog)
      ..registerFactory<ExploreComparisonBloc>(() => comparison)
      ..registerFactory<MarketSearchBloc>(() => search);
    addTearDown(getIt.reset);
    await openNav(
      tester,
      size: navPhone,
      nav: const NavLayout(
        bar: ['visao-geral', 'travessia', 'proventos', 'mercado'],
      ),
    );
    await tapOn(tester, textIn(navBar, 'Travessia'));
    await tapOn(tester, find.byTooltip('Buscar ativo ou seção'));
    await tester.enterText(find.byType(TextField).first, 'itub4');
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('Buscar ITUB4 no mercado'));
    expect(navBar.hitTestable(), findsNothing);
    await tapOn(tester, find.byTooltip('Voltar à origem'));
    expect(find.text('Tela travessia').hitTestable(), findsOneWidget);
    expect(_tabs(tester)[1], 'Travessia');
  });

  testWidgets('a conta B não vê o menu da conta A, e A o reencontra', (
    tester,
  ) async {
    final app = await openNav(tester);
    await openNavFromSidebar(tester);
    await chooseIn(tester, 'Proventos', 'Mover para o início');
    await tapOn(tester, find.text('Concluir'));
    final mine = app.layouts.state.document;
    app.layouts.signedOut();
    await app.layouts.adopt('b', const LayoutDocument());
    await tester.pumpAndSettle();
    expect(_listed(tester, navSidebar).first, AppDestination.visaoGeral);
    app.layouts.signedOut();
    await app.layouts.adopt('a', mine);
    await tester.pumpAndSettle();
    expect(_listed(tester, navSidebar).first, AppDestination.proventos);
  });

  testWidgets('leitor de tela: nome, posição e ações de cada item', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openNav(tester);
    await openNavFromSidebar(tester);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Bússola, posição 2 de 7')),
      matchesSemantics(
        label: 'Bússola, posição 2 de 7',
        customActions: const [
          CustomSemanticsAction(label: 'Mover para cima'),
          CustomSemanticsAction(label: 'Mover para baixo'),
        ],
      ),
    );
    expect(
      find.bySemanticsLabel('Mercado na barra inferior, posição 4 de 4'),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
