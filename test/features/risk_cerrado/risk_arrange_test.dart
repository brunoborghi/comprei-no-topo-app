import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_handle.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_hidden.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/risk_cerrado_surfaces.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_layouts.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/risco.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';
import '../../support/tap_tab.dart';

const _risk = 'risco.risk', _tabs = 'risco.abas', _kpis = 'risco.kpis';
const _order = [
  RiskBlock.drawdown,
  RiskBlock.kpis,
  RiskBlock.paths,
  RiskBlock.largest,
  RiskBlock.drift,
  RiskBlock.exposure,
  RiskBlock.correlation,
  RiskBlock.samples,
];

CumeCase _at(double width) =>
    (width: width, scale: 1, dark: true, masked: false);

class _App {
  _App(Map<String, ScreenLayout> mine, {List<CntLayoutForm>? forms})
    : layouts = LayoutCubit(
        CatalogLayouts(
          LayoutDocument(
            forms: {
              if (mine.isNotEmpty)
                for (final form in forms ?? CntLayoutForm.values) form: mine,
            },
          ),
        ),
      );

  final LayoutCubit layouts;
  final hub = ArrangeHub();

  Widget wrap(Widget child) => MultiBlocProvider(
    providers: [
      BlocProvider<LayoutCubit>.value(value: layouts),
      BlocProvider<ArrangeHub>.value(value: hub),
    ],
    child: child,
  );

  ScreenLayout? saved(String key, [CntLayoutForm form = CntLayoutForm.large]) =>
      layouts.state.read(key, form);

  void close() {
    layouts.close();
    hub.close();
  }
}

Future<_App> _open(
  WidgetTester tester, {
  double width = 1440,
  double height = 5000,
  Map<String, ScreenLayout> mine = const {},
  List<CntLayoutForm>? forms,
  Widget page = const CatalogRiskPage(exposure: CatalogExposure.funds),
}) async {
  final app = _App(mine, forms: forms);
  addTearDown(app.close);
  await showCume(tester, app.wrap(page), _at(width), height: height);
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
  return app;
}

Future<void> _start(WidgetTester tester, _App app) async {
  app.hub.state.host!.start();
  await tester.pumpAndSettle();
  expect(find.byType(CntArrangeBar), findsOneWidget);
}

Future<void> _tap(WidgetTester tester, Finder what) async {
  await tester.ensureVisible(what);
  await tester.pumpAndSettle();
  await tester.tap(what);
  await tester.pumpAndSettle();
}

Future<void> _menu(WidgetTester tester, String title, String action) async {
  await _tap(tester, find.byTooltip('Opções de $title'));
  await _tap(tester, find.text(action));
}

Finder _block(String id) => find.byKey(ValueKey(id));
Rect _rect(WidgetTester tester, String id) => tester.getRect(_block(id));

Finder _goal(AssetClass cls) => find.descendant(
  of: find.byKey(ValueKey(cls)),
  matching: find.byType(EditableText),
);

String _typed(WidgetTester tester) =>
    tester.widget<EditableText>(_goal(AssetClass.fiis)).controller.text;

ScreenLayout _tabOrder(List<RiskTab> tabs) =>
    ScreenLayout(order: [for (final tab in tabs) tab.name]);

/// Um arranjo próprio: outra ordem, larguras e um oculto.
final _mine = {
  _risk: ScreenLayout(
    order: const [
      RiskBlock.correlation,
      RiskBlock.kpis,
      RiskBlock.samples,
      RiskBlock.largest,
      RiskBlock.drawdown,
      RiskBlock.drift,
      RiskBlock.exposure,
      RiskBlock.paths,
    ],
    hidden: const {RiskBlock.exposure},
    spans: const {
      RiskBlock.kpis: CntSpan.twoThirds,
      RiskBlock.correlation: CntSpan.third,
      RiskBlock.largest: CntSpan.third,
      RiskBlock.drawdown: CntSpan.twoThirds,
    },
  ),
  _kpis: ScreenLayout(
    order: const [RiskKpi.volatility, RiskKpi.sharpe, RiskKpi.beta],
  ),
};

Widget _arranged(Map<String, ScreenLayout> mine) => _Provided(mine);

class _Provided extends StatefulWidget {
  const _Provided(this.mine);
  final Map<String, ScreenLayout> mine;

  @override
  State<_Provided> createState() => _ProvidedState();
}

class _ProvidedState extends State<_Provided> {
  late final _app = _App(widget.mine);

  @override
  void dispose() {
    _app.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _app.wrap(const CatalogRiskPage(exposure: CatalogExposure.funds));
}

void main() {
  testCume('Risco organizado', build: (_) => _arranged(_mine), height: 5000);
  testCume(
    'Risco organizado, todos ocultos',
    build: (_) =>
        _arranged({_risk: ScreenLayout(order: _order, hidden: _order.toSet())}),
    settle: (tester) async {
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Todos os blocos estão ocultos'), findsOneWidget);
      // O vazio não é card: a conferência da margem usa o de outra aba.
      await tapTab(tester, find.text('Simulações'));
      await tester.pump(const Duration(seconds: 1));
    },
  );

  group('Padrão', () {
    for (final width in cumeWidths) {
      testWidgets('organizar e voltar ao padrão não muda nada · $width', (
        tester,
      ) async {
        final app = await _open(tester, width: width);
        List<Rect> all() => [
          for (final id in _order)
            if (_block(id).evaluate().isNotEmpty) _rect(tester, id),
        ];
        final before = all();
        expect(before, hasLength(_order.length - 1));
        await _start(tester, app);
        app.hub.state.host!.cancel();
        await tester.pumpAndSettle();
        expect(all(), before);
        expect(find.byType(CntArrangeHiddenLine), findsNothing);
      });
    }

    test('só a exposição toma a linha em duas colunas', () {
      RiskGrid grid(double area, {double scale = 1, bool paired = true}) =>
          RiskGrid.of(
            window: area,
            area: area,
            scaler: TextScaler.linear(scale),
            cardPadding: 20,
            classes: 6,
            paired: paired,
          );
      CntSpan span(RiskGrid grid, String id) =>
          riskSurface(grid).specs.firstWhere((spec) => spec.id == id).span;
      expect(grid(899).columns, 1);
      expect(grid(900).columns, 2);
      expect(grid(1565).columns, 2);
      expect(grid(1566).columns, 3);
      expect(grid(1124, scale: 1.5).columns, 1);
      expect(span(grid(1124), RiskBlock.exposure), CntSpan.full);
      expect(span(grid(1124), RiskBlock.samples), CntSpan.half);
      expect(span(grid(1124, paired: false), RiskBlock.exposure), CntSpan.half);
      expect(span(grid(2244), RiskBlock.exposure), CntSpan.third);
      // O quadro nunca tem menos colunas do que o padrão usa.
      expect(grid(2244, scale: 2).columns, 2);
      expect(grid(2244, scale: 2).board, 2);
      expect(grid(1124).board, 2);
      expect(grid(1376).board, 12);
      expect(span(grid(899), RiskBlock.samples), CntSpan.full);
      // Entre uma coluna e duas, só exposições e desvio formam par.
      RiskGrid many(double area) => RiskGrid.of(
        window: area,
        area: area,
        scaler: TextScaler.noScaling,
        cardPadding: 20,
        classes: 9,
        paired: true,
      );
      expect(span(many(960), RiskBlock.drift), CntSpan.half);
      expect(span(many(960), RiskBlock.samples), CntSpan.full);
      expect(many(960).board, 2);
    });
  });

  group('Blocos', () {
    testWidgets('mover pelo menu, concluir e guardar só na tela larga', (
      tester,
    ) async {
      final app = await _open(tester);
      await _start(tester, app);
      expect(
        find.textContaining('Organizando Risco e metas · Tela larga'),
        findsOneWidget,
      );
      await _menu(tester, 'Correlação entre classes', 'Mover para o início');
      expect(app.saved(_risk), isNull);
      await _tap(tester, find.text('Concluir'));
      expect(app.saved(_risk)!.order.first, RiskBlock.correlation);
      expect(app.saved(_risk, CntLayoutForm.phone), isNull);
      expect(
        _rect(tester, RiskBlock.correlation).top,
        lessThan(_rect(tester, RiskBlock.drawdown).top),
      );
    });

    testWidgets('escolher a largura padrão fixa o bloco até restaurar', (
      tester,
    ) async {
      final app = await _open(tester);
      await _start(tester, app);
      await _menu(tester, 'Correlação entre classes', 'Ocultar');
      double width() => _rect(tester, RiskBlock.samples).width;
      final full = _rect(tester, RiskBlock.drawdown).width;
      expect(width(), full);
      // O selo dos blocos também diz "Meia": o do menu é o último.
      await _tap(
        tester,
        find.byTooltip('Opções de Amostras por classe e ativo'),
      );
      await _tap(tester, find.text('Meia').last);
      expect(width(), closeTo((full - CntSpace.x6) / 2, .01));
      await _tap(tester, find.text('Concluir'));
      expect(app.saved(_risk)!.spans, {RiskBlock.samples: CntSpan.half});
      expect(width(), closeTo((full - CntSpace.x6) / 2, .01));

      await _start(tester, app);
      await _tap(tester, find.text('Restaurar padrão'));
      await _tap(tester, find.text('Concluir'));
      expect(app.saved(_risk), isNull);
      await _start(tester, app);
      await _menu(tester, 'Correlação entre classes', 'Ocultar');
      expect(width(), full);
    });

    testWidgets('o arranjo do celular não vale na tela larga', (tester) async {
      final app = await _open(
        tester,
        mine: _mine,
        forms: const [CntLayoutForm.phone],
      );
      expect(
        _rect(tester, RiskBlock.drawdown).top,
        lessThan(_rect(tester, RiskBlock.correlation).top),
      );
      expect(app.saved(_risk), isNull);
    });

    testWidgets('teclado: Espaço, seta e Espaço; Esc devolve', (tester) async {
      final app = await _open(tester);
      await _start(tester, app);
      final handle = tester.ensureSemantics();
      Future<void> key(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      final grip = find.bySemanticsLabel('Mover Queda máxima');
      for (var i = 0; i < 60; i++) {
        final focus = FocusManager.instance.primaryFocus?.context;
        if (focus != null &&
            tester
                .getRect(grip)
                .contains(
                  tester.getCenter(find.byElementPredicate((e) => e == focus)),
                )) {
          break;
        }
        await key(LogicalKeyboardKey.tab);
      }
      bool first() =>
          _rect(tester, RiskBlock.drawdown).top <
          _rect(tester, RiskBlock.kpis).top;
      await key(LogicalKeyboardKey.space);
      await key(LogicalKeyboardKey.arrowDown);
      expect(first(), isFalse);
      await key(LogicalKeyboardKey.escape);
      expect(first(), isTrue);
      expect(find.byType(CntArrangeBar), findsOneWidget);
      await key(LogicalKeyboardKey.space);
      await key(LogicalKeyboardKey.arrowDown);
      await key(LogicalKeyboardKey.space);
      expect(first(), isFalse);
      await _tap(tester, find.text('Concluir'));
      expect(app.saved(_risk)!.order.take(2), [
        RiskBlock.kpis,
        RiskBlock.drawdown,
      ]);
      handle.dispose();
    });

    testWidgets('mover não fecha o que está aberto num bloco', (tester) async {
      final app = await _open(tester);
      await _tap(tester, find.byTooltip('Ver dados do gráfico').last);
      expect(find.byTooltip('Voltar ao gráfico'), findsOneWidget);
      await _start(tester, app);
      await _menu(tester, 'Desvio da meta', 'Mover para o início');
      await _menu(tester, 'Correlação entre classes', 'Mover para o início');
      await _menu(tester, 'Queda máxima', 'Mover para baixo');
      await _tap(tester, find.text('Concluir'));
      expect(find.byTooltip('Voltar ao gráfico'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ocultar, a linha do fim e todos ocultos', (tester) async {
      final app = await _open(tester, mine: _mine);
      expect(_block(RiskBlock.exposure), findsNothing);
      expect(find.text('1 bloco oculto'), findsOneWidget);
      await _start(tester, app);
      await _menu(tester, 'Desvio da meta', 'Ocultar');
      await _tap(tester, find.text('Concluir'));
      expect(find.text('2 blocos ocultos'), findsOneWidget);
      await app.layouts.save(CntLayoutForm.large, {
        _risk: ScreenLayout(order: _order, hidden: _order.toSet()),
      });
      await tester.pumpAndSettle();
      expect(find.text('Todos os blocos estão ocultos'), findsOneWidget);
      await _tap(tester, find.text('Restaurar padrão'));
      expect(app.saved(_risk), isNull);
      expect(_block(RiskBlock.drift), findsOneWidget);
    });

    testWidgets('a exposição desligada não aparece nem em Ocultos', (
      tester,
    ) async {
      final app = await _open(
        tester,
        mine: _mine,
        page: const CatalogRiskPage(),
      );
      expect(find.byType(CntArrangeHiddenLine), findsNothing);
      await _start(tester, app);
      expect(find.byTooltip('Opções de Exposição'), findsNothing);
      await _menu(tester, 'Queda máxima', 'Mover para o início');
      await _tap(tester, find.text('Concluir'));
      // A posição gravada e o oculto voltam quando o bloco voltar.
      expect(app.saved(_risk)!.hidden, {RiskBlock.exposure});
    });
  });

  group('Indicadores', () {
    final order = find.textContaining('Ordem dos indicadores');
    Finder handle(String title) => find.byWidgetPredicate(
      (w) => w is CntArrangeHandle && w.label == title,
    );
    Rect metric(WidgetTester tester, CntTerm term) => tester.getRect(
      find.byWidgetPredicate((w) => w is CntMetric && w.term == term).last,
    );
    const volatility = 'Volatilidade anual';
    const swapped = [RiskKpi.beta, RiskKpi.volatility, RiskKpi.sharpe];

    testWidgets('mudam de ordem no grupo, e a concentração é fixa', (
      tester,
    ) async {
      final app = await _open(tester);
      expect(order, findsNothing);
      await _start(tester, app);
      expect(order, findsOneWidget);
      expect(find.byTooltip('Opções de Concentração'), findsNothing);
      // Sozinho no grupo, o Sharpe não tem para onde ir.
      expect(find.byTooltip('Opções de Índice de Sharpe'), findsNothing);
      expect(handle('Índice de Sharpe'), findsNothing);
      await _menu(tester, 'Beta', 'Mover para o início');
      await _tap(tester, find.text('Concluir'));
      expect(app.saved(_kpis)!.order, swapped);
      expect(order, findsNothing);
      expect(
        metric(tester, CntTerm.reacaoBolsa).left,
        lessThan(metric(tester, CntTerm.oscilacao).left),
      );
      // Os títulos ficam, na mesma ordem.
      expect(
        tester.getTopLeft(find.text('Volatilidade')).dy,
        lessThan(tester.getTopLeft(find.text('Retorno ajustado ao risco')).dy),
      );
    });

    testWidgets('o menu para no fim do grupo', (tester) async {
      final app = await _open(tester);
      await _start(tester, app);
      await _tap(tester, find.byTooltip('Opções de Beta'));
      final ahead = find.ancestor(
        of: find.text('Mover para a direita'),
        matching: find.byType(CntPressable),
      );
      expect(tester.widget<CntPressable>(ahead.first).enabled, isFalse);
    });

    testWidgets('o teclado e o anúncio não passam do grupo', (tester) async {
      final app = await _open(tester);
      await _start(tester, app);
      final label = find.bySemanticsLabel(RegExp('^$volatility, posição'));
      expect(
        tester.getSemantics(label).label,
        contains('$volatility, posição 1 de 2'),
      );
      Focus.of(
        tester.element(
          find
              .descendant(
                of: handle(volatility),
                matching: find.byType(MouseRegion),
              )
              .last,
        ),
      ).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(label).label,
        contains('$volatility, posição 2 de 2'),
      );
      await _tap(tester, find.text('Concluir'));
      expect(app.saved(_kpis)!.order, swapped);
    });

    testWidgets('o arraste só troca com os do grupo', (tester) async {
      final app = await _open(tester);
      await _start(tester, app);
      Future<void> drag(Offset to) async {
        final finger = await tester.startGesture(
          tester.getCenter(handle(volatility)),
          kind: PointerDeviceKind.mouse,
        );
        await finger.moveBy(const Offset(20, 0));
        await tester.pump();
        await finger.moveTo(to);
        await tester.pump();
        await finger.up();
        await tester.pumpAndSettle();
      }

      // Sobre o Sharpe do bloco, embaixo, nada muda.
      await drag(metric(tester, CntTerm.retornoPeloRisco).center);
      expect(
        find.bySemanticsLabel(RegExp('$volatility, posição 1 de 2')),
        findsOneWidget,
      );
      await drag(tester.getCenter(find.byTooltip('Opções de Beta')));
      await _tap(tester, find.text('Concluir'));
      expect(app.saved(_kpis)!.order, swapped);
    });

    for (final (mixed, first, second) in [
      (
        const [RiskKpi.volatility, RiskKpi.sharpe, RiskKpi.beta],
        CntTerm.oscilacao,
        CntTerm.reacaoBolsa,
      ),
      (
        const [RiskKpi.sharpe, RiskKpi.beta, RiskKpi.volatility],
        CntTerm.reacaoBolsa,
        CntTerm.oscilacao,
      ),
    ]) {
      testWidgets('arranjo gravado que mistura é lido por grupo · $mixed', (
        tester,
      ) async {
        await _open(tester, mine: {_kpis: ScreenLayout(order: mixed)});
        expect(
          tester.getTopLeft(find.text('Volatilidade')).dy,
          lessThan(
            tester.getTopLeft(find.text('Retorno ajustado ao risco')).dy,
          ),
        );
        expect(
          metric(tester, first).left,
          lessThan(metric(tester, second).left),
        );
        expect(
          metric(tester, CntTerm.retornoPeloRisco).top,
          greaterThan(metric(tester, second).bottom),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Abas', () {
    final mine = {
      _tabs: _tabOrder(const [
        RiskTab.stress,
        RiskTab.risk,
        RiskTab.targets,
        RiskTab.notes,
      ]),
    };

    testWidgets('a primeira da pessoa abre a tela', (tester) async {
      await _open(tester, mine: mine);
      expect(_block(RiskBlock.stress), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Simulações')).dx,
        lessThan(tester.getTopLeft(find.text('Risco')).dx),
      );
    });

    testWidgets('mudar a ordem numa aba vale nas outras', (tester) async {
      final app = await _open(tester);
      await tapTab(tester, find.text('Notas por ativo'));
      await tester.pumpAndSettle();
      await _start(tester, app);
      await _menu(tester, 'Metas', 'Mover para a esquerda');
      await _tap(tester, find.text('Concluir'));
      expect(app.saved(_tabs)!.order.take(2), ['targets', 'risk']);
      // A aba aberta continua aberta.
      expect(_block(RiskBlock.notes), findsOneWidget);
    });

    testWidgets('o endereço vale mais que a ordem, e a busca mostra o bloco', (
      tester,
    ) async {
      final app = _App({
        ...mine,
        _risk: ScreenLayout(
          order: _order,
          hidden: const {RiskBlock.correlation},
        ),
      });
      addTearDown(app.close);
      final router = GoRouter(
        initialLocation: AppDestination.risco.path,
        routes: [
          GoRoute(
            path: AppDestination.risco.path,
            builder: (_, state) => CatalogRiskPage(
              key: const ValueKey('página'),
              openTargets: state.uri.queryParameters['tab'] == 'metas',
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await showCume(
        tester,
        app.wrap(Router<Object>.withConfig(config: router)),
        _at(1440),
        height: 5000,
      );
      await tester.pumpAndSettle();
      expect(_block(RiskBlock.stress), findsOneWidget);
      app.hub.want(_risk, RiskBlock.correlation);
      router.go(riskScreens.first.path);
      await tester.pumpAndSettle();
      expect(_block(RiskBlock.drawdown), findsOneWidget);
      expect(find.text('Oculto na sua organização'), findsOneWidget);
      router.go(RiskTab.targets.path);
      await tester.pumpAndSettle();
      expect(_block(RiskBlock.goals), findsOneWidget);
      // Trocar de aba limpa o endereço, e o mesmo link volta a funcionar.
      await tapTab(tester, find.text('Simulações'));
      await tester.pumpAndSettle();
      expect(
        router.routerDelegate.currentConfiguration.uri.toString(),
        AppDestination.risco.path,
      );
      expect(_block(RiskBlock.stress), findsOneWidget);
    });
  });

  group('Metas em edição', () {
    for (final width in [390.0, 1440.0]) {
      testWidgets('organizar a aba Metas mantém o que foi digitado · $width', (
        tester,
      ) async {
        final app = await _open(tester, width: width);
        await tapTab(tester, find.text('Metas'));
        await tester.pumpAndSettle();
        await tester.enterText(_goal(AssetClass.fiis), '31');
        await tester.pump();
        await _start(tester, app);
        // Sem foco, o campo escreve o número com as casas.
        expect(_typed(tester), '31,00');
        // O bloco único não sai da aba.
        await _tap(tester, find.byTooltip('Opções de Metas de alocação'));
        expect(find.text('Ocultar'), findsNothing);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        await _menu(tester, 'Metas', 'Mover para o início');
        await _tap(tester, find.text('Concluir'));
        expect(app.hub.state.active, isFalse);
        expect(_typed(tester), '31,00');
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        'mover um bloco de Risco mantém o que foi digitado · $width',
        (tester) async {
          final app = await _open(tester, width: width);
          await tapTab(tester, find.text('Metas'));
          await tester.pumpAndSettle();
          await tester.ensureVisible(_goal(AssetClass.fiis));
          await tester.enterText(_goal(AssetClass.fiis), '31');
          // A primeira confirmação troca o rodapé do card, com ou sem o modo.
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();
          final state = tester.state(
            find.ancestor(
              of: _goal(AssetClass.fiis),
              matching: find.byType(TextField),
            ),
          );
          await tapTab(tester, find.text('Risco'));
          await tester.pumpAndSettle();
          await _start(tester, app);
          await _menu(tester, 'Maiores exposições', 'Mover para o início');
          await _menu(tester, 'Desvio da meta', 'Ocultar');
          await _tap(tester, find.text('Concluir'));
          await tapTab(tester, find.text('Metas'));
          await tester.pumpAndSettle();
          expect(_typed(tester), '31,00');
          expect(
            tester.state(
              find.ancestor(
                of: _goal(AssetClass.fiis),
                matching: find.byType(TextField),
              ),
            ),
            same(state),
          );
        },
      );
    }

    testWidgets('no modo, só a barra do modo tem ações', (tester) async {
      final app = await _open(tester, height: 900);
      await tapTab(tester, find.text('Metas'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(_goal(AssetClass.fiis));
      await tester.enterText(_goal(AssetClass.fiis), '21');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('Salvar metas'), findsOneWidget);
      await _start(tester, app);
      expect(find.text('Salvar metas'), findsNothing);
      await _tap(tester, find.text('Cancelar'));
      expect(find.text('Salvar metas'), findsOneWidget);
      expect(find.text('Faltam 4 p.p.'), findsOneWidget);
    });
  });

  testWidgets('toque longo no título entra no modo com o bloco erguido', (
    tester,
  ) async {
    final app = await _open(tester, width: 390, height: 844);
    final finger = await tester.startGesture(
      _rect(tester, RiskBlock.drawdown).topLeft + const Offset(60, 20),
    );
    await tester.pump(CntMotion.hold + const Duration(milliseconds: 50));
    await tester.pump();
    expect(app.hub.state.active, isTrue);
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.byType(CntArrangeActions), findsOneWidget);
    expect(find.byType(CntPressable), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
