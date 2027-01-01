import 'package:comprei_no_topo_app/app/arrange.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_path_list.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/dividends_surfaces.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/dividend_payers_card.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/payment_reconciliation_card.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/statement_widgets.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/stock_income_card.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_layouts.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/proventos_extrato.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cnt_app.dart';
import '../../support/cume_widths.dart';

const _analysis = 'proventos.analise', _statement = 'extrato';
const _large = CntLayoutForm.large, _phone = CntLayoutForm.phone;

typedef _App = ({LayoutCubit layouts, ArrangeHub hub, GoRouter router});

/// As duas telas com o roteador, a organização e a busca ligados.
Future<_App> _open(
  WidgetTester tester, {
  String at = '/proventos',
  CumeCase on = (width: 1440, scale: 1, dark: true, masked: false),
  Map<String, ScreenLayout> mine = const {},
  double height = 4000,
}) async {
  final size = Size(on.width, height);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final privacy = await testPrivacy();
  await privacy.setMasked(on.masked);
  final layouts = LayoutCubit(
    CatalogLayouts(
      LayoutDocument(forms: {CntLayoutForm.forWidth(on.width): mine}),
    ),
  );
  final hub = ArrangeHub();
  final router = GoRouter(
    initialLocation: at,
    routes: [
      for (final to in [AppDestination.proventos, AppDestination.extrato])
        GoRoute(
          path: to.path,
          builder: (_, state) => Scaffold(
            body: Row(
              children: [
                SizedBox(
                  width: on.width >= 1200
                      ? CntSize.sidebar
                      : on.width >= 768
                      ? CntSize.sidebarRail
                      : 0,
                ),
                Expanded(
                  child: DividendsSample(
                    to == AppDestination.extrato
                        ? DividendsSampleView.statement
                        : state.uri.queryParameters['tab'] == 'mapa'
                        ? DividendsSampleView.map
                        : DividendsSampleView.analysis,
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
  for (final close in [privacy.close, layouts.close, hub.close]) {
    addTearDown(close);
  }
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<PrivacyCubit>.value(value: privacy),
        BlocProvider<LayoutCubit>.value(value: layouts),
        BlocProvider<ArrangeHub>.value(value: hub),
      ],
      child: MaterialApp.router(
        theme: on.dark ? CntTheme.dark() : CntTheme.light(),
        routerConfig: router,
        builder: (context, app) => MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(on.scale),
            disableAnimations: true,
          ),
          child: CntPathOpener(onOpen: (_) {}, child: app!),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (layouts: layouts, hub: hub, router: router);
}

ScreenLayout _mine(
  CntArrangeSurface surface, {
  List<String> first = const [],
  Set<String> hidden = const {},
  Map<String, CntSpan> spans = const {},
}) => ScreenLayout(
  order: [
    ...first,
    for (final spec in surface.specs)
      if (!first.contains(spec.id)) spec.id,
  ],
  hidden: hidden,
  spans: spans,
);

final _income = incomeSurface(IncomeGrid.single);
final _ledger = statementSurface(beside: false);

Finder _card(String title) => find.ancestor(
  of: find.textContaining(title),
  matching: find.byType(CntSectionCard),
);

/// Os cartões da análise, na ordem padrão.
final _cards = {
  IncomeBlock.monthly: _card('Proventos mensais'),
  IncomeBlock.annual: _card('Proventos anuais'),
  IncomeBlock.classes: _card('Proventos por classe'),
  IncomeBlock.payers: find.byType(DividendPayersCard),
  IncomeBlock.reconciliation: find.byType(PaymentReconciliationCard),
  IncomeBlock.stocks: find.byType(StockIncomeCard),
};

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

Future<void> _start(WidgetTester tester, _App app) async {
  app.hub.state.host!.start();
  await tester.pumpAndSettle();
  expect(find.byType(CntArrangeBar), findsOneWidget);
}

/// Cada linha: a fração da largura de cada bloco, em doze avos.
typedef _Row = List<(String, int)>;

/// O desenho de antes do modo Organizar, com as áreas de então.
List<_Row> _before(double area) {
  List<_Row> alone(List<String> ids) => [
    for (final id in ids) [(id, 12)],
  ];
  return [
    if (area >= 1560) ...[
      [(IncomeBlock.monthly, 6), (IncomeBlock.annual, 6)],
      [(IncomeBlock.classes, 4), (IncomeBlock.payers, 8)],
    ] else if (area >= 1040) ...[
      ...alone([IncomeBlock.monthly]),
      [(IncomeBlock.annual, 8), (IncomeBlock.classes, 4)],
      ...alone([IncomeBlock.payers]),
    ] else
      ...alone([
        IncomeBlock.monthly,
        IncomeBlock.annual,
        IncomeBlock.classes,
        IncomeBlock.payers,
      ]),
  ];
}

double _sidebar(double width) => width >= 1200
    ? CntSize.sidebar
    : width >= 768
    ? CntSize.sidebarRail
    : 0;

void _expectRow(
  WidgetTester tester,
  List<(Finder, int)> row, {
  required double left,
  required double width,
}) {
  var x = left;
  final free = width - CntSpace.x6 * (row.length - 1);
  final first = tester.getRect(row.first.$1);
  for (final (card, twelfths) in row) {
    final rect = tester.getRect(card);
    expect(rect.left, closeTo(x, .02), reason: '$card');
    expect(rect.width, closeTo(free * twelfths / 12, .02), reason: '$card');
    expect(rect.top, closeTo(first.top, .02), reason: '$card');
    x += rect.width + CntSpace.x6;
  }
}

void main() {
  group('padrão igual ao de antes', () {
    for (final at in cumeCases.where((at) => at.dark)) {
      testWidgets('${at.width.toInt()}, texto ${at.scale}'
          '${at.masked ? ', valores ocultos' : ''}', (tester) async {
        final app = await _open(tester, on: at, height: 9000);
        final margin = CntPageScaffold.marginFor(at.width);
        final left = _sidebar(at.width) + margin;
        final width = at.width - margin - left;
        final area = width / at.scale;
        final rows = [
          ..._before(area),
          if (width >= 2 * 560 * at.scale + CntSpace.x6)
            [(IncomeBlock.reconciliation, 6), (IncomeBlock.stocks, 6)]
          else ...[
            [(IncomeBlock.reconciliation, 12)],
            [(IncomeBlock.stocks, 12)],
          ],
        ];
        double? below;
        for (final row in rows) {
          _expectRow(
            tester,
            [for (final (id, share) in row) (_cards[id]!, share)],
            left: left,
            width: width,
          );
          final rects = [
            for (final (id, _) in row) tester.getRect(_cards[id]!),
          ];
          expect({for (final r in rects) r.bottom.round()}, hasLength(1));
          if (below != null) {
            expect(rects.first.top - below, closeTo(CntSpace.x8, .02));
          }
          below = rects.first.bottom;
        }
        expect(find.textContaining('oculto'), findsNothing);

        app.router.go('/extrato');
        await tester.pumpAndSettle();
        final filters = tester.getRect(find.byType(StatementFilters));
        final summary = tester.getRect(find.byType(StatementSummary));
        final due = tester.getRect(_card('A receber'));
        final list = tester.getRect(_card('Realizados'));
        expect(summary.top - filters.bottom, closeTo(CntSpace.x6, .02));
        if (area >= 1200) {
          final third = (width - CntSpace.x6) / 3;
          expect(due.width, closeTo(third, .02));
          expect(due.top, closeTo(summary.top, .02));
        } else {
          expect(due.width, closeTo(width, .02));
          expect(due.top - summary.bottom, closeTo(CntSpace.x8, .02));
        }
        expect(list.width, closeTo(width, .02));
        expect(list.top, greaterThan(due.bottom));
      });
    }
  });

  group('arranjo próprio', () {
    for (final at in cumeCases) {
      testWidgets('${at.width.toInt()}, texto ${at.scale}, '
          '${at.dark ? 'escuro' : 'claro'}'
          '${at.masked ? ', valores ocultos' : ''}', (tester) async {
        final app = await _open(
          tester,
          on: at,
          height: 9000,
          mine: {
            _analysis: _mine(
              _income,
              first: [IncomeBlock.stocks, IncomeBlock.payers],
              hidden: {IncomeBlock.annual},
              spans: {
                IncomeBlock.monthly: CntSpan.half,
                IncomeBlock.classes: CntSpan.half,
              },
            ),
            _statement: _mine(_ledger, first: [StatementBlock.receivables]),
          },
        );
        double top(String id) => tester.getRect(_cards[id]!).top;
        expect(_cards[IncomeBlock.annual], findsNothing);
        expect(top(IncomeBlock.stocks), lessThan(top(IncomeBlock.payers)));
        expect(top(IncomeBlock.payers), lessThan(top(IncomeBlock.monthly)));
        expect(find.text('1 bloco oculto'), findsOneWidget);
        expect(tester.takeException(), isNull);
        app.router.go('/extrato');
        await tester.pumpAndSettle();
        final due = tester.getRect(_card('A receber'));
        final summary = tester.getRect(find.byType(StatementSummary));
        expect(due.top < summary.top || due.left < summary.left, isTrue);
        expect(
          tester.getRect(_card('Realizados')).top,
          greaterThan(summary.bottom),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('o do celular não vale na tela larga', (tester) async {
      final app = await _open(
        tester,
        on: (width: 390, scale: 1, dark: true, masked: false),
        mine: {
          _analysis: _mine(_income, first: [IncomeBlock.payers]),
        },
        height: 9000,
      );
      double top(String id) => tester.getRect(_cards[id]!).top;
      expect(top(IncomeBlock.payers), lessThan(top(IncomeBlock.monthly)));
      expect(app.layouts.state.read(_analysis, _large), isNull);
      tester.view.physicalSize = const Size(1440, 9000);
      await tester.pumpAndSettle();
    });

    testWidgets('todos ocultos mantém o topo e oferece restaurar', (
      tester,
    ) async {
      for (final width in [390.0, 1440.0]) {
        final app = await _open(
          tester,
          on: (width: width, scale: 1, dark: true, masked: false),
          mine: {
            _analysis: _mine(
              _income,
              hidden: {for (final spec in _income.specs) spec.id},
            ),
            _statement: _mine(
              _ledger,
              hidden: {for (final spec in _ledger.specs) spec.id},
            ),
          },
        );
        expect(find.text('Todos os blocos estão ocultos'), findsOneWidget);
        expect(find.textContaining('Recebido em'), findsWidgets);
        await _tap(tester, find.text('Restaurar padrão'));
        expect(_cards[IncomeBlock.monthly], findsOneWidget);
        app.router.go('/extrato');
        await tester.pumpAndSettle();
        expect(find.text('Todos os blocos estão ocultos'), findsOneWidget);
        // A lista não se oculta, e a busca continua à mão.
        expect(_card('Realizados'), findsOneWidget);
        expect(find.byType(CntSearchField), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  testWidgets('mover a conferência aberta não a fecha', (tester) async {
    final app = await _open(tester);
    await _tap(tester, find.textContaining('Conferência com o arquivo'));
    final open = find.textContaining('grupos por ativo e dia');
    expect(open, findsOneWidget);
    final state = tester.state(find.byType(PaymentReconciliationCard));
    await _start(tester, app);
    await _menu(tester, 'Conferência com o arquivo', 'Mover para o início');
    await _tap(tester, find.text('Concluir'));
    expect(open, findsOneWidget);
    expect(tester.state(find.byType(PaymentReconciliationCard)), same(state));
    expect(
      tester.getRect(_cards[IncomeBlock.reconciliation]!).top,
      lessThan(tester.getRect(_cards[IncomeBlock.monthly]!).top),
    );
    expect(
      app.layouts.state.read(_analysis, _large)!.order.first,
      IncomeBlock.reconciliation,
    );
    expect(app.layouts.state.read(_analysis, _phone), isNull);
  });

  testWidgets('a comparação mensal continua escolhida depois de mover', (
    tester,
  ) async {
    final app = await _open(tester);
    await _tap(tester, find.text('Mensal'));
    final monthly = find.textContaining('Comparativo mensal');
    expect(monthly, findsOneWidget);
    await _start(tester, app);
    await _menu(tester, 'Proventos anuais', 'Mover para cima');
    await _tap(tester, find.text('Concluir'));
    expect(monthly, findsOneWidget);
  });

  testWidgets('o caminho mostra Proventos por classe oculto', (tester) async {
    final app = await _open(
      tester,
      mine: {
        _analysis: _mine(_income, hidden: {IncomeBlock.classes}),
      },
      height: 900,
    );
    expect(_cards[IncomeBlock.classes], findsNothing);
    final path = find.descendant(
      of: find.byType(CntPathList),
      matching: find.byType(CntPressable),
    );
    await _tap(tester, path.first);
    expect(_cards[IncomeBlock.classes], findsOneWidget);
    expect(
      tester.getRect(_cards[IncomeBlock.classes]!).top,
      inInclusiveRange(0, 900),
    );
    await _tap(tester, find.text('Mostrar sempre'));
    expect(find.text('Oculto na sua organização'), findsNothing);
    expect(app.layouts.state.read(_analysis, _large), isNull);
  });

  group('abas', () {
    final order = {
      incomeTabs.id: _mine(incomeTabs, first: ['mapa']),
    };
    Finder map() => find.textContaining('Proventos por ativo e mês');

    testWidgets('sem aba no endereço, abre a primeira da ordem', (
      tester,
    ) async {
      final app = await _open(tester, mine: order);
      expect(map(), findsOneWidget);
      expect(
        tester.getRect(find.text('Mapa anual')).left,
        lessThan(tester.getRect(find.text('Análise')).left),
      );
      await _tap(tester, find.text('Análise'));
      expect(map(), findsNothing);
      expect(_cards[IncomeBlock.monthly], findsOneWidget);
      expect(app.router.state.uri.toString(), '/proventos?tab=analise');
      await _tap(tester, find.text('Mapa anual'));
      expect(app.router.state.uri.toString(), '/proventos?tab=mapa');
      app.router.go('/proventos?tab=analise');
      await tester.pumpAndSettle();
      expect(map(), findsNothing);
      app.router.go('/proventos');
      await tester.pumpAndSettle();
      expect(map(), findsOneWidget);
    });

    testWidgets('a aba do endereço vale mais que a ordem', (tester) async {
      await _open(tester, mine: order, at: '/proventos?tab=analise');
      expect(_cards[IncomeBlock.monthly], findsOneWidget);
    });

    testWidgets('no padrão, os endereços são os de antes', (tester) async {
      final app = await _open(tester);
      await _tap(tester, find.text('Mapa anual'));
      expect(app.router.state.uri.toString(), '/proventos?tab=mapa');
      await _tap(tester, find.text('Análise'));
      expect(app.router.state.uri.toString(), '/proventos');
      expect(_cards[IncomeBlock.monthly], findsOneWidget);
    });

    testWidgets('trocar de aba pelo teclado mantém o foco nela', (
      tester,
    ) async {
      await _open(tester);
      final tab = find.descendant(
        of: find.byType(CntTabButton),
        matching: find.text('Mapa anual'),
      );
      Focus.of(tester.element(tab)).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(map(), findsOneWidget);
      expect(Focus.of(tester.element(tab)).hasFocus, isTrue);
    });

    testWidgets('a ordem se muda no modo, com os blocos', (tester) async {
      final app = await _open(tester);
      await _start(tester, app);
      await _menu(tester, 'Mapa anual', 'Mover para a esquerda');
      await _tap(tester, find.text('Concluir'));
      expect(app.layouts.state.read(incomeTabs.id, _large)!.order, [
        'mapa',
        'analise',
      ]);
      // A aba aberta continua.
      expect(_cards[IncomeBlock.monthly], findsOneWidget);
    });

    testWidgets('no Mapa anual só a ordem das abas muda', (tester) async {
      for (final width in [390.0, 1440.0]) {
        final form = CntLayoutForm.forWidth(width);
        final app = await _open(
          tester,
          at: '/proventos?tab=mapa',
          on: (width: width, scale: 1, dark: true, masked: false),
        );
        final map = _card('Proventos por ativo e mês');
        final before = tester.getRect(map.first);
        await _start(tester, app);
        await _menu(tester, 'Mapa anual', 'Mover para a esquerda');
        // O mapa tem alça, mas não se oculta nem muda de largura.
        await _tap(
          tester,
          find.byTooltip('Opções de Proventos por ativo e mês'),
        );
        expect(find.text('Ocultar'), findsNothing);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        await _tap(tester, find.text('Concluir'));
        expect(app.layouts.state.document.forms[form]!.keys, [incomeTabs.id]);
        expect(app.layouts.state.read(incomeTabs.id, form)!.order, [
          'mapa',
          'analise',
        ]);
        expect(tester.getRect(map.first), before);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a busca leva à análise, seja qual for a ordem', (
      tester,
    ) async {
      final app = await _open(
        tester,
        at: '/extrato',
        mine: {
          ...order,
          _analysis: _mine(_income, hidden: {IncomeBlock.stocks}),
        },
      );
      final found = hiddenBlocks(
        document: app.layouts.state.document,
        lens: CntLens.business,
        form: _large,
        settings: RemoteSettings.defaults,
      ).single;
      app.hub.want(found.screen.surface.id, found.block.id);
      app.router.go(found.screen.path);
      await tester.pumpAndSettle();
      expect(_cards[IncomeBlock.stocks], findsOneWidget);
    });
  });

  testWidgets('os indicadores mudam de ordem, e o recebido no ano fica', (
    tester,
  ) async {
    for (final width in [390.0, 1440.0]) {
      final app = await _open(
        tester,
        on: (width: width, scale: 1, dark: true, masked: false),
      );
      final hero = find.textContaining('Recebido em').first;
      final before = tester.getRect(hero);
      await _start(tester, app);
      await _menu(tester, incomeKpis.specs.last.title, 'Mover para o início');
      await _tap(tester, find.text('Concluir'));
      expect(
        app.layouts.state
            .read(incomeKpis.id, CntLayoutForm.forWidth(width))!
            .order,
        ['yield-on-cost', 'receivable', 'average'],
      );
      final strip = find.byType(CntArrangedStrip);
      final metrics = tester.widgetList<CntMetric>(
        find.descendant(of: strip, matching: find.byType(CntMetric)),
      );
      expect(metrics.last.label, 'Média mensal');
      expect(tester.getRect(hero), before);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  group('extrato', () {
    testWidgets('mover guarda a busca, a lista e a seção aberta', (
      tester,
    ) async {
      final app = await _open(tester, at: '/extrato', height: 1400);
      await _tap(tester, find.text('A receber').first);
      final lists = find.byType(StatementList);
      expect(lists, findsNWidgets(2));
      await _start(tester, app);
      await _menu(tester, 'A receber', 'Mover para o início');
      await _tap(tester, find.text('Concluir'));
      expect(lists, findsNWidgets(2));
      expect(
        app.layouts.state.read(_statement, _large)!.order.first,
        StatementBlock.receivables,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('no modo, a busca e a lista não respondem', (tester) async {
      final app = await _open(tester, at: '/extrato', height: 1400);
      await _start(tester, app);
      // A lista não tem alça nem menu: não se move nem se oculta.
      expect(find.byTooltip('Opções de Realizados'), findsNothing);
      await tester.tap(find.byType(CntSearchField), warnIfMissed: false);
      await tester.tap(find.text('ITUB4').first, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Valor do registro'), findsNothing);
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<CntSearchField>(),
        isNull,
      );
    });

    testWidgets('filtro sem resultado e carga continuam com a busca', (
      tester,
    ) async {
      await _open(
        tester,
        at: '/extrato',
        mine: {
          _statement: _mine(_ledger, hidden: {StatementBlock.summary}),
        },
      );
      await tester.enterText(find.byType(CntSearchField), 'zzz');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(
        find.text('Nenhuma movimentação corresponde aos filtros'),
        findsOneWidget,
      );
      expect(find.textContaining('oculto'), findsNothing);
      expect(find.text('zzz'), findsOneWidget);
    });
  });

  testWidgets('teclado: erguer, mover, devolver e soltar', (tester) async {
    final app = await _open(tester);
    await _start(tester, app);
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    double top(String id) => tester.getRect(find.byKey(ValueKey(id)).first).top;
    Future<void> focus(String label) async {
      for (var i = 0; i < 80; i++) {
        await press(LogicalKeyboardKey.tab);
        final at = FocusManager.instance.primaryFocus?.context;
        final name = at
            ?.findAncestorWidgetOfExactType<Semantics>()
            ?.properties
            .label;
        if (name == label) return;
      }
      fail('O Tab não chega a $label');
    }

    final start = top(IncomeBlock.classes);
    await focus('Mover Maiores pagadores');
    await press(LogicalKeyboardKey.space);
    await press(LogicalKeyboardKey.arrowUp);
    await press(LogicalKeyboardKey.escape);
    expect(find.byType(CntArrangeBar), findsOneWidget);
    expect(top(IncomeBlock.classes), closeTo(start, .1));
    await press(LogicalKeyboardKey.space);
    await press(LogicalKeyboardKey.arrowUp);
    await press(LogicalKeyboardKey.space);
    await _tap(tester, find.text('Concluir'));
    final order = app.layouts.state.read(_analysis, _large)!.order;
    expect(
      order.indexOf(IncomeBlock.payers),
      order.indexOf(IncomeBlock.classes) - 1,
    );
  });
}
