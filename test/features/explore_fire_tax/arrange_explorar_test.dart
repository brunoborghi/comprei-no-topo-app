import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_handle.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/explore_fire_tax_surfaces.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/explore_page.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/explorar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/arrange_page.dart';
import '../../support/cume_widths.dart';

class _Catalog extends MockBloc<ExploreCatalogEvent, ExploreState>
    implements ExploreCatalogBloc {}

class _Comparison extends MockBloc<ComparisonEvent, ComparisonState>
    implements ExploreComparisonBloc {}

class _Alerts extends MockBloc<PriceAlertsEvent, PriceAlertsState>
    implements PriceAlertsBloc {}

Widget _story(String tab, [String state = 'Pronto']) => Builder(
  builder: explorarScreens
      .firstWhere((screen) => screen.name.endsWith(tab))
      .states
      .firstWhere((s) => s.name == state)
      .builder,
);

/// A página sem dados, para as abas e o que vem da URL.
Widget _bare({String? tab, String? ticker}) {
  final catalog = _Catalog(), comparison = _Comparison(), alerts = _Alerts();
  whenListen(
    catalog,
    const Stream<ExploreState>.empty(),
    initialState: const ExploreState(),
  );
  whenListen(
    comparison,
    const Stream<ComparisonState>.empty(),
    initialState: const ComparisonState(),
  );
  whenListen(
    alerts,
    const Stream<PriceAlertsState>.empty(),
    initialState: const PriceAlertsState(),
  );
  return BlocProvider<PriceAlertsBloc>.value(
    value: alerts,
    child: ExplorePage(
      initialTab: tab,
      initialTicker: ticker,
      createCatalog: () => catalog,
      createComparison: () => comparison,
    ),
  );
}

final _comparison = exploreSurfaces['comparador']!,
    _alertsSurface = exploreSurfaces['alertas']!;

List<String> _tabs(WidgetTester tester) => [
  for (final item
      in tester
          .widget<CntUnderlineTabs<Object>>(
            find.byWidgetPredicate((w) => w is CntUnderlineTabs).first,
          )
          .items)
    item.label,
];

void main() {
  group('abas', () {
    final mine = {
      exploreTabOrder.id: arrangement(
        exploreTabOrder,
        order: const ['alertas', 'buscador', 'fiis', 'comparador'],
      ),
    };

    double left(WidgetTester tester, String label) =>
        tester.getTopLeft(find.text(label).first).dx;

    testWidgets('seguem a ordem da pessoa, e a primeira abre sem aba na URL', (
      tester,
    ) async {
      final page = ArrangedPage(tester, mine: mine);
      await page.show(_bare());
      expect(
        left(tester, 'Alertas de preço'),
        lessThan(left(tester, 'Buscar ativos')),
      );
      expect(find.byKey(const ValueKey(ExploreBlock.create)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a aba da URL vale mais que a ordem', (tester) async {
      final page = ArrangedPage(tester, mine: mine);
      await page.show(_bare(tab: 'comparador'));
      expect(find.byKey(const ValueKey(ExploreBlock.create)), findsNothing);
      expect(find.byKey(const ValueKey(ExploreBlock.assets)), findsOneWidget);
    });

    testWidgets('um código sem aba continua sendo uma busca', (tester) async {
      final page = ArrangedPage(tester, mine: mine);
      await page.show(_bare(ticker: 'ITUB4'));
      expect(find.byKey(const ValueKey(ExploreBlock.create)), findsNothing);
      expect(find.text('ITUB4'), findsWidgets);
    });

    testWidgets('sem arranjo, a ordem e a primeira aba são as de hoje', (
      tester,
    ) async {
      final page = ArrangedPage(tester);
      await page.show(_bare());
      final at = [for (final label in exploreTabs.values) left(tester, label)];
      expect(at, [...at]..sort());
      expect(_tabs(tester), exploreTabs.values);
      expect(find.byKey(const ValueKey(ExploreBlock.create)), findsNothing);
    });

    testWidgets('numa lista, só as abas mudam de lugar, e nada some', (
      tester,
    ) async {
      final page = ArrangedPage(tester);
      await page.show(_story('Buscar ativos'));
      await page.start();
      expect(find.byType(CntArrangeBar), findsOneWidget);
      await page.tap(find.byTooltip('Opções de Comparador'));
      expect(find.text('Ocultar'), findsNothing);
      await page.tap(find.text('Mover para o início'));
      expect(find.text('PETR4'), findsWidgets);
      await page.conclude();
      expect(page.saved(exploreTabOrder)!.order.first, 'comparador');
      expect(page.saved(exploreSurfaces['buscador']!), isNull);
      expect(tester.takeException(), isNull);
    });
  });

  group('Comparador', () {
    testWidgets('o arranjo guardado muda a ordem e a largura', (tester) async {
      final page = ArrangedPage(
        tester,
        mine: {
          _comparison.id: arrangement(
            _comparison,
            order: const ['dy-roe', 'assets', 'indicators'],
            spans: const {'dy-roe': CntSpan.half, 'assets': CntSpan.half},
          ),
        },
      );
      await page.show(_story('Comparador'));
      final chart = tester.getRect(
        find.byKey(const ValueKey(ExploreBlock.fundamentals)),
      );
      final assets = tester.getRect(
        find.byKey(const ValueKey(ExploreBlock.assets)),
      );
      expect(chart.top, assets.top);
      expect(chart.right, lessThan(assets.left));
      expect(page.top(ExploreBlock.indicators), greaterThan(assets.bottom));
      expect(tester.takeException(), isNull);
      // Na coluna única do celular, vale só a ordem.
      await page.show(_story('Comparador'), width: 390);
      expect(
        page.top(ExploreBlock.fundamentals),
        lessThan(page.top(ExploreBlock.assets)),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a escolha dos ativos não se oculta; os outros, sim', (
      tester,
    ) async {
      final page = ArrangedPage(tester);
      await page.show(_story('Comparador'));
      await page.start();
      await page.tap(find.byTooltip('Opções de Comparar até 4 ativos'));
      expect(find.text('Ocultar'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await page.settle();
      await page.menu('Indicadores', 'Ocultar');
      await page.menu('DY e ROE', 'Ocultar');
      await page.conclude();
      expect(find.text('2 blocos ocultos'), findsOneWidget);
      expect(find.byKey(const ValueKey(ExploreBlock.assets)), findsOneWidget);
      expect(page.saved(_comparison)!.hidden, {'indicators', 'dy-roe'});
    });

    testWidgets('sem ativos, os blocos ausentes não contam como ocultos', (
      tester,
    ) async {
      final page = ArrangedPage(
        tester,
        mine: {
          _comparison.id: arrangement(
            _comparison,
            hidden: const {'indicators', 'dy-roe'},
          ),
        },
      );
      await page.show(_story('Comparador', 'Vazio'));
      expect(find.text('Nenhum ativo na comparação'), findsOneWidget);
      expect(find.textContaining('ocultos'), findsNothing);
    });
  });

  group('Alertas', () {
    final hidden = {
      _alertsSurface.id: arrangement(_alertsSurface, hidden: const {'create'}),
    };

    testWidgets('mover o formulário mantém o que foi digitado', (tester) async {
      final page = ArrangedPage(tester);
      await page.show(_story('Alertas de preço'));
      final ticker = find.descendant(
        of: find.byKey(const ValueKey(ExploreBlock.create)),
        matching: find.byType(EditableText),
      );
      await tester.enterText(ticker.first, 'WEGE3');
      await page.settle();
      await page.start();
      await page.menu('Seus alertas', 'Mover para o início');
      await page.conclude();
      expect(
        page.top(ExploreBlock.alerts),
        lessThan(page.top(ExploreBlock.create)),
      );
      expect(
        tester.widget<EditableText>(ticker.first).controller.text,
        'WEGE3',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('um alerta que já vem preenchido mostra o formulário oculto', (
      tester,
    ) async {
      final page = ArrangedPage(tester, mine: hidden);
      await page.show(_bare(tab: 'alertas', ticker: 'ITUB4'));
      expect(find.byKey(const ValueKey(ExploreBlock.create)), findsOneWidget);
      expect(find.text('Oculto na sua organização'), findsOneWidget);
      expect(find.text('ITUB4'), findsWidgets);
      await page.tap(find.text('Mostrar sempre'));
      expect(page.saved(_alertsSurface)?.hidden ?? const {}, isEmpty);
    });

    testWidgets('sem preenchimento, o formulário oculto continua oculto', (
      tester,
    ) async {
      final page = ArrangedPage(tester, mine: hidden);
      await page.show(_bare(tab: 'alertas'));
      expect(find.byKey(const ValueKey(ExploreBlock.create)), findsNothing);
      expect(find.text('1 bloco oculto'), findsOneWidget);
    });

    testWidgets('todos ocultos mostra o vazio, e restaurar traz tudo', (
      tester,
    ) async {
      final page = ArrangedPage(
        tester,
        mine: {
          _alertsSurface.id: arrangement(
            _alertsSurface,
            hidden: const {'create', 'alerts'},
          ),
        },
      );
      await page.show(_story('Alertas de preço'));
      expect(find.text('Todos os blocos estão ocultos'), findsOneWidget);
      await page.tap(find.text('Restaurar padrão'));
      expect(find.byKey(const ValueKey(ExploreBlock.alerts)), findsOneWidget);
    });
  });

  testWidgets('pelo teclado: pegar, mover, soltar, desistir e sair', (
    tester,
  ) async {
    final page = ArrangedPage(tester);
    await page.show(_story('Alertas de preço'));
    await page.start();
    Future<void> key(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await page.settle();
    }

    final handle = find.descendant(
      of: find.byKey(const ValueKey(ExploreBlock.alerts)),
      matching: find.byType(CntArrangeHandle),
    );
    // O foco chega à alça só com Tab.
    for (var i = 0; i < 40; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focus = FocusManager.instance.primaryFocus?.context;
      if (focus?.findAncestorWidgetOfExactType<CntArrangeHandle>() ==
          tester.widget(handle.first)) {
        break;
      }
    }
    final before = page.top(ExploreBlock.create);
    expect(before, lessThan(page.top(ExploreBlock.alerts)));
    await key(LogicalKeyboardKey.space);
    await key(LogicalKeyboardKey.arrowUp);
    await key(LogicalKeyboardKey.escape);
    expect(
      page.top(ExploreBlock.create),
      lessThan(page.top(ExploreBlock.alerts)),
    );
    await key(LogicalKeyboardKey.space);
    await key(LogicalKeyboardKey.arrowUp);
    await key(LogicalKeyboardKey.space);
    expect(
      page.top(ExploreBlock.alerts),
      lessThan(page.top(ExploreBlock.create)),
    );
    await key(LogicalKeyboardKey.escape);
    expect(find.byType(CntActionDialog), findsOneWidget);
    await page.tap(find.text('Continuar organizando'));
    await page.conclude();
    expect(page.saved(_alertsSurface)!.order, ['alerts', 'create']);
  });

  // Cada bloco nas larguras que aceita, e fora do padrão em toda janela.
  for (final (tab, surface, order, widths) in [
    (
      'Comparador',
      _comparison,
      const ['assets', 'dy-roe', 'indicators'],
      const [
        (label: 'meia', each: {'assets': CntSpan.half, 'dy-roe': CntSpan.half}),
        (
          label: 'um e dois terços',
          each: {'assets': CntSpan.third, 'dy-roe': CntSpan.twoThirds},
        ),
      ],
    ),
    (
      'Alertas de preço',
      _alertsSurface,
      const ['create', 'alerts'],
      const [
        (label: 'meia', each: {'create': CntSpan.half, 'alerts': CntSpan.half}),
        (
          label: 'um e dois terços',
          each: {'create': CntSpan.third, 'alerts': CntSpan.twoThirds},
        ),
        (
          label: 'dois e um terço',
          each: {'create': CntSpan.twoThirds, 'alerts': CntSpan.third},
        ),
      ],
    ),
  ]) {
    for (final spans in widths) {
      testWidgets('$tab · ${spans.label} cabe nas seis larguras', (
        tester,
      ) async {
        final page = ArrangedPage(
          tester,
          mine: {
            surface.id: arrangement(surface, order: order, spans: spans.each),
          },
        );
        for (final (width, scale) in [
          for (final width in cumeWidths) (width, 1.0),
          (1440.0, 1.5),
          (1920.0, 1.5),
          (2560.0, 2.0),
        ]) {
          for (final (dark, masked) in [(true, false), (false, true)]) {
            await page.show(
              _story(tab),
              width: width,
              scale: scale,
              dark: dark,
              masked: masked,
            );
            expect(
              tester.takeException(),
              isNull,
              reason: '$width, texto $scale',
            );
          }
        }
      });
    }

    testWidgets('$tab · no modo Organizar cabe nas seis larguras', (
      tester,
    ) async {
      final page = ArrangedPage(tester);
      for (final width in cumeWidths) {
        await page.show(_story(tab), width: width, height: 1000);
        await page.start();
        expect(find.byType(CntArrangeBar), findsOneWidget, reason: '$width');
        expect(tester.takeException(), isNull, reason: '$width');
        page.hub.state.host!.cancel();
        await page.settle();
      }
    });
  }

  test('as superfícies valem para as duas visões', () {
    for (final surface in exploreSurfaces.values) {
      expect(surface.keyFor(CntLens.price), surface.keyFor(CntLens.business));
      expect(surface.parts, [exploreTabOrder]);
    }
  });
}
