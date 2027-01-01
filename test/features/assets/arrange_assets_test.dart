import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_journey_signals.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_handle.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_data_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_menu.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/bench_positions.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/assets_surfaces.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bench_choice.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_layouts.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/ativos.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_tese.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/cume_widths.dart';
import '../../support/raiox_fixture.dart';

void main() {
  late SharedDevicePreferences prefs;
  // Nascem no teste, e não no `setUp`: os avisos deles seguem o relógio dele.
  LayoutCubit? made;
  LayoutCubit layouts() => made ??= LayoutCubit(CatalogLayouts());
  late BenchCubit bench;
  late LensCubit lens;
  late ArrangeHub hub;

  setUpAll(() => initializeDateFormatting('pt_BR'));
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = SharedDevicePreferences(await SharedPreferences.getInstance());
    made = null;
    addTearDown(() => made?.close());
    bench = BenchCubit(prefs);
    lens = LensCubit(prefs);
    hub = ArrangeHub();
    for (final close in [bench.close, lens.close, hub.close]) {
      addTearDown(close);
    }
  });

  final list = ativosScreens.first.states.first.builder;
  final table = ativosScreens.last.states.first.builder;
  Widget raioX({
    RaioXPreviewKind kind = RaioXPreviewKind.stock,
    CntLens lens = CntLens.business,
  }) => RaioXPreview(key: ValueKey((kind, lens)), kind: kind, lens: lens);

  Widget provided(Widget child) => MultiBlocProvider(
    providers: [
      BlocProvider<LayoutCubit>.value(value: layouts()),
      BlocProvider<BenchCubit>.value(value: bench),
      BlocProvider<LensCubit>.value(value: lens),
      BlocProvider<ArrangeHub>.value(value: hub),
    ],
    child: CntPathOpener(
      onOpen: (_) {},
      child: CntJourneySignals(crossings: 2, child: child),
    ),
  );

  Future<void> show(
    WidgetTester tester,
    WidgetBuilder page, {
    double width = 1440,
    double height = 1000,
    double scale = 1,
    bool dark = true,
    bool masked = false,
  }) async {
    await showCume(tester, provided(Builder(builder: page)), (
      width: width,
      scale: scale,
      dark: dark,
      masked: masked,
    ), height: height);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> calm(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await calm(tester);
    await tester.tap(what);
    await calm(tester);
  }

  Future<void> menu(WidgetTester tester, String title, String action) async {
    await tap(tester, find.byTooltip('Opções de $title'));
    await tap(tester, find.text(action));
  }

  Future<void> start(WidgetTester tester) async {
    hub.state.host!.start();
    await calm(tester);
    expect(find.byType(CntArrangeBar), findsOneWidget);
  }

  Future<void> conclude(WidgetTester tester) async {
    await tap(tester, find.text('Concluir'));
    expect(find.byType(CntArrangeBar), findsNothing);
  }

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await calm(tester);
  }

  Future<void> focus(WidgetTester tester, String title) async {
    final handle = find.bySemanticsLabel('Mover $title');
    await tester.ensureVisible(handle);
    Focus.of(
      tester.element(find.descendant(of: handle, matching: find.byType(Icon))),
    ).requestFocus();
    await calm(tester);
  }

  ScreenLayout? saved(String key, [CntLayoutForm form = CntLayoutForm.large]) =>
      layouts().state.read(key, form);

  group('Meus ativos', () {
    const title = 'Opções de Caminhos';

    testWidgets('oculta os caminhos só na forma em uso', (tester) async {
      await show(tester, list);
      expect(hub.state.host!.surface.id, 'ativos');
      expect(find.byTooltip(title), findsNothing);
      await start(tester);
      await menu(tester, 'Caminhos', 'Ocultar');
      // A lista continua inteira, e não entra no modo.
      expect(find.byTooltip('Ordenar posições'), findsNothing);
      await conclude(tester);
      expect(saved('ativos')!.hidden, {AssetsBlock.paths});
      expect(saved('ativos', CntLayoutForm.phone), isNull);
      // O resto da tela está à vista: só a linha de ocultos.
      expect(find.text('1 bloco oculto'), findsOneWidget);
      expect(find.text('Todos os blocos estão ocultos'), findsNothing);
      await start(tester);
      await tap(tester, find.text('Restaurar padrão'));
      await conclude(tester);
      expect(layouts().state.document.isEmpty, isTrue);
      expect(tester.takeException(), isNull);
    });

    final session = find.textContaining('Último pregão ·');
    final allocation = find.text('Alocação por classe');

    testWidgets('alocação e pregão trocam de lugar, e o saldo é fixo', (
      tester,
    ) async {
      await show(tester, list);
      expect(
        tester.getTopLeft(allocation).dy,
        lessThan(tester.getTopLeft(session).dy),
      );
      final amount = find.text('Distância do topo');
      // A tela rola no caminho: vale a distância até o primeiro bloco.
      final before = tester.getTopLeft(amount) - tester.getTopLeft(allocation);
      await start(tester);
      expect(find.byTooltip('Opções de Patrimônio'), findsNothing);
      await menu(tester, 'Último pregão', 'Mover para o início');
      await conclude(tester);
      expect(saved('ativos')!.order, [
        AssetsBlock.session,
        AssetsBlock.allocation,
        AssetsBlock.paths,
      ]);
      expect(
        tester.getTopLeft(session).dy,
        lessThan(tester.getTopLeft(allocation).dy),
      );
      expect(tester.getTopLeft(amount) - tester.getTopLeft(session), before);
      expect(tester.takeException(), isNull);
    });

    testWidgets('com os dois ocultos, o saldo fica e um volta pelo teclado', (
      tester,
    ) async {
      await show(tester, list);
      await start(tester);
      await menu(tester, 'Último pregão', 'Ocultar');
      await menu(tester, 'Alocação por classe', 'Ocultar');
      await conclude(tester);
      expect(saved('ativos')!.hidden, {
        AssetsBlock.session,
        AssetsBlock.allocation,
      });
      expect(allocation, findsNothing);
      expect(session, findsNothing);
      expect(find.text('Distância do topo'), findsOneWidget);
      expect(find.text('2 blocos ocultos'), findsOneWidget);
      // A busca mostra um deles só nesta visita.
      hub.want('ativos', AssetsBlock.session);
      await calm(tester);
      expect(session, findsOneWidget);
      expect(find.text('Oculto na sua organização'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no celular, a alocação se oculta e o pregão não existe', (
      tester,
    ) async {
      await show(tester, list, width: 390);
      await start(tester);
      expect(find.byTooltip('Opções de Último pregão'), findsNothing);
      await menu(tester, 'Alocação por classe', 'Ocultar');
      await conclude(tester);
      expect(saved('ativos', CntLayoutForm.phone)!.hidden, {
        AssetsBlock.allocation,
      });
      expect(saved('ativos'), isNull);
      expect(tester.takeException(), isNull);
    });
  });

  group('Tabela', () {
    const key0 = 'ativos.tabela--business';

    List<String> columns(WidgetTester tester) => [
      for (final column
          in tester
              .widget<CntDataGrid<BenchRow>>(find.byType(CntDataGrid<BenchRow>))
              .columns)
        column.id,
    ];
    List<String> standard(CntLens lens) => [
      for (final column in BenchColumn.defaults(lens)) column.name,
    ];

    testWidgets('muda a ordem pelo menu e pelo teclado, e guarda por visão', (
      tester,
    ) async {
      await show(tester, table);
      expect(columns(tester), standard(CntLens.business));
      await start(tester);
      await menu(tester, 'Proventos', 'Mover para o início');
      expect(columns(tester).first, 'income');
      // O teclado de D11: ergue, anda e solta.
      await focus(tester, 'Saldo');
      await key(tester, LogicalKeyboardKey.space);
      await key(tester, LogicalKeyboardKey.arrowLeft);
      await key(tester, LogicalKeyboardKey.space);
      expect(columns(tester).last, 'costYield');
      // Uma letra da Tabela não age no modo.
      await key(tester, LogicalKeyboardKey.keyL);
      expect(lens.state, CntLens.business);
      await conclude(tester);
      expect(saved(key0)!.order.first, 'income');
      expect(saved('ativos'), isNull);
      await lens.setLens(CntLens.price);
      await calm(tester);
      expect(columns(tester), standard(CntLens.price));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Esc devolve a coluna, e depois sai do modo', (tester) async {
      await show(tester, table);
      await start(tester);
      await focus(tester, 'Saldo');
      await key(tester, LogicalKeyboardKey.space);
      await key(tester, LogicalKeyboardKey.arrowLeft);
      await key(tester, LogicalKeyboardKey.escape);
      expect(find.byType(CntArrangeBar), findsOneWidget);
      expect(columns(tester), standard(CntLens.business));
      await key(tester, LogicalKeyboardKey.escape);
      expect(find.byType(CntArrangeBar), findsNothing);
      expect(layouts().state.document.isEmpty, isTrue);
    });

    testWidgets('o seletor marca, muda a ordem e restaura na hora', (
      tester,
    ) async {
      await show(tester, table);
      await tap(tester, find.text('Colunas'));
      await tap(tester, find.text('Custo'));
      expect(columns(tester), contains('cost'));
      // Até a ponta, onde o botão se desliga, e o seletor continua aberto.
      await tap(tester, find.byTooltip('Mover Custo para cima'));
      await tap(tester, find.byTooltip('Mover Custo para cima'));
      expect(columns(tester).first, 'cost');
      expect(saved(key0)!.order.first, 'cost');
      await focus(tester, 'Custo');
      await key(tester, LogicalKeyboardKey.space);
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(columns(tester).first, 'cost');
      await key(tester, LogicalKeyboardKey.escape);
      expect(find.text('Ordem na tabela'), findsOneWidget);
      await key(tester, LogicalKeyboardKey.enter);
      await key(tester, LogicalKeyboardKey.arrowDown);
      await key(tester, LogicalKeyboardKey.enter);
      expect(columns(tester).take(2), ['quote', 'cost']);
      final grip = find.bySemanticsLabel('Mover Custo');
      await tester.timedDrag(
        grip,
        Offset(0, tester.getSize(grip).height * 2),
        const Duration(milliseconds: 400),
      );
      await calm(tester);
      expect(columns(tester).indexOf('cost'), 3);
      await tap(tester, find.text('Restaurar padrão'));
      expect(columns(tester), standard(CntLens.business));
      expect(layouts().state.document.isEmpty, isTrue);
      expect(bench.state.columns, isEmpty);
      expect(tester.takeException(), isNull);
    });

    group('colunas guardadas no aparelho', () {
      setUp(() {
        GetIt.I.registerSingleton<DevicePreferences>(prefs);
        addTearDown(() => GetIt.I.unregister<DevicePreferences>());
      });

      testWidgets('vão para a conta uma vez, e ficam no aparelho', (
        tester,
      ) async {
        await bench.setColumns(CntLens.business, ['balance', 'quote']);
        await show(tester, table);
        expect(columns(tester), ['quote', 'balance']);
        expect(saved(key0)!.order.take(2), ['quote', 'balance']);
        expect(prefs.benchColumns(CntLens.business), ['balance', 'quote']);
        await layouts().save(CntLayoutForm.large, {key0: null});
        await calm(tester);
        expect(columns(tester), standard(CntLens.business));
        // Abrir de novo não traz de volta o que a pessoa restaurou.
        late BuildContext context;
        await show(tester, (inner) {
          context = inner;
          return const SizedBox();
        });
        BenchChoice.adoptDevice(context, 'catalogo');
        await show(tester, table);
        expect(columns(tester), standard(CntLens.business));
      });

      testWidgets('o arranjo da conta vale mais', (tester) async {
        await bench.setColumns(CntLens.business, ['balance', 'quote']);
        final mine = BenchLayout.fromDevice(CntLens.business, ['cost']);
        await layouts().save(CntLayoutForm.large, {key0: mine});
        await show(tester, table);
        expect(columns(tester), ['cost']);
        expect(saved(key0), mine);
      });
    });
  });

  group('Raio-X ao lado da Tabela', () {
    final entry = find.byTooltip('Organizar o Raio-X');
    final close = find.byTooltip('Fechar painel');
    final discard = find.text('Descartar organização?');

    Future<void> open(WidgetTester tester, {double width = 1920}) async {
      registerRaioX();
      await show(
        tester,
        (context) => Provider<AssetAnalysisBuilder>.value(
          value: ({required asset}) => const SizedBox.shrink(),
          child: Builder(builder: table),
        ),
        width: width,
      );
      await key(tester, LogicalKeyboardKey.enter);
      expect(find.byType(SecurityRaioXPane), findsOneWidget);
    }

    testWidgets('o cabeçalho organiza a Tabela, e o ícone, o Raio-X', (
      tester,
    ) async {
      await open(tester);
      expect(hub.state.host!.surface.id, 'ativos');
      expect(hub.state.panel!.surface.id, startsWith('raio-x.'));
      await start(tester);
      expect(find.textContaining('Organizando Meus ativos'), findsOneWidget);
      expect(entry, findsNothing);
      await menu(tester, 'Proventos', 'Mover para o início');
      await conclude(tester);
      expect(saved('ativos.tabela--business')!.order.first, 'income');
      await tap(tester, entry);
      expect(find.byType(CntArrangeBar), findsOneWidget);
      expect(find.textContaining('Organizando Raio-X'), findsOneWidget);
      await tap(tester, find.text('Cancelar'));
      expect(entry, findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('com a faixa em linhas, Tab segue a ordem das colunas', (
      tester,
    ) async {
      await open(tester, width: 1440);
      await start(tester);
      final columns = tester
          .widgetList<CntArrangeHandle>(find.byType(CntArrangeHandle))
          .map((handle) => handle.label)
          .toList();
      final tops = {
        for (final handle in find.byType(CntArrangeHandle).evaluate())
          tester.getTopLeft(find.byElementPredicate((e) => e == handle)).dy,
      };
      expect(tops.length, greaterThan(1));
      String? focused() {
        String? found;
        primaryFocus!.context!.visitAncestorElements((element) {
          found = switch (element.widget) {
            CntArrangeHandle(:final label) => label,
            CntActionMenu(:final label) => label,
            _ => null,
          };
          return found == null;
        });
        return found;
      }

      for (var i = 0; i < 20 && focused() != columns.first; i++) {
        await key(tester, LogicalKeyboardKey.tab);
      }
      final seen = <String?>[];
      for (var i = 0; i < columns.length * 2; i++) {
        seen.add(focused());
        await key(tester, LogicalKeyboardKey.tab);
      }
      expect(seen, [
        for (final column in columns) ...[column, 'Opções de $column'],
      ]);
    });

    testWidgets('fechar o painel com rascunho pergunta antes', (tester) async {
      await open(tester);
      await start(tester);
      // Com a Tabela no modo, o painel não recebe toque.
      expect(close.hitTestable(), findsNothing);
      await conclude(tester);
      expect(close.hitTestable(), findsOneWidget);
      await tap(tester, entry);
      await menu(tester, 'Proventos', 'Mover para o início');
      await tap(tester, close);
      expect(discard, findsOneWidget);
      await tap(tester, find.text('Continuar organizando'));
      expect(find.byType(SecurityRaioXPane), findsOneWidget);
      await tap(tester, close);
      await tap(tester, find.text('Descartar'));
      expect(find.byType(SecurityRaioXPane), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('Raio-X', () {
    const business = 'raio-x.business--business';
    final entry = find.byTooltip('Organizar o Raio-X');

    double top(WidgetTester tester, String text) =>
        tester.getTopLeft(find.text(text).first).dy;

    testWidgets('abre pelo botão do painel, move e vale para os outros', (
      tester,
    ) async {
      await show(tester, (_) => raioX(), height: 4000);
      expect(top(tester, 'Valuation'), lessThan(top(tester, 'Qualidade')));
      await tap(tester, entry);
      expect(entry, findsNothing);
      expect(
        find.textContaining('Organizando Raio-X · Fundamentos · Tela larga'),
        findsOneWidget,
      );
      await menu(tester, 'Qualidade', 'Mover para o início');
      await conclude(tester);
      expect(saved(business)!.order.first, RaioXBlock.quality);
      expect(top(tester, 'Qualidade'), lessThan(top(tester, 'Valuation')));
      // Um fundo não tem Qualidade: nem à vista nem entre os ocultos.
      await show(
        tester,
        (_) => raioX(kind: RaioXPreviewKind.fund),
        height: 4000,
      );
      expect(find.text('Qualidade'), findsNothing);
      await tap(tester, entry);
      expect(find.byTooltip('Opções de Qualidade'), findsNothing);
      await menu(tester, 'Magic Number', 'Ocultar');
      await conclude(tester);
      expect(saved(business)!.order.first, RaioXBlock.quality);
      expect(saved(business)!.hidden, {RaioXBlock.magic});
      expect(find.text('1 bloco oculto'), findsOneWidget);
      await show(tester, (_) => raioX(), height: 4000);
      expect(find.text('1 bloco oculto'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a primeira aba da ordem abre, e a aberta não muda no modo', (
      tester,
    ) async {
      await show(tester, (_) => raioX(), height: 4000);
      await tap(tester, entry);
      await menu(tester, 'Proventos', 'Mover para o início');
      expect(find.byTooltip('Opções de Valuation'), findsOneWidget);
      await conclude(tester);
      expect(find.text('Valuation'), findsOneWidget);
      await show(tester, (_) => const SizedBox());
      await show(tester, (_) => raioX(), height: 4000);
      expect(find.text('Valuation'), findsNothing);
      expect(hub.state.panel!.surface.id, 'raio-x.income');
      expect(saved('raio-x.abas--business')!.order.first, RaioXTabId.income);
    });

    testWidgets('mover não perde a aba de Resultados aberta', (tester) async {
      await show(tester, (_) => raioX(), height: 4000);
      await tap(tester, find.text('Balanço'));
      await tap(tester, entry);
      await menu(tester, 'Resultados', 'Mover para o início');
      await conclude(tester);
      final tabs = tester
          .widgetList<CntUnderlineTabs>(
            find.byWidgetPredicate((w) => w is CntUnderlineTabs),
          )
          .where((tabs) => tabs.items.any((item) => item.label == 'Balanço'))
          .last;
      expect('${tabs.selected}', contains('balanco'));
    });

    testWidgets('a tese e o último balanço também se organizam', (
      tester,
    ) async {
      Widget page(BuildContext _) =>
          const RaioXPreview(insights: raioXInsights);
      await show(tester, page, height: 5000);
      expect(top(tester, 'Valuation'), lessThan(top(tester, 'Tese')));
      expect(top(tester, 'Qualidade'), lessThan(top(tester, 'Último balanço')));
      await tap(tester, entry);
      await menu(tester, 'Tese', 'Mover para o início');
      await menu(tester, 'Último balanço', 'Ocultar');
      await conclude(tester);
      expect(top(tester, 'Tese'), lessThan(top(tester, 'Valuation')));
      expect(find.text('Último balanço'), findsNothing);
      expect(find.text('1 bloco oculto'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renda fixa não tem visão', (tester) async {
      await show(
        tester,
        (_) => raioX(kind: RaioXPreviewKind.bond),
        height: 3000,
      );
      await tap(tester, entry);
      expect(find.textContaining('Organizando Raio-X · Tela larga'), findsOne);
      expect(find.byTooltip('Opções de Movimentações'), findsWidgets);
      expect(find.text('Ocultar'), findsNothing);
    });

    testWidgets('no painel, Esc larga o bloco, pergunta e não fecha', (
      tester,
    ) async {
      await show(
        tester,
        (context) => Center(
          child: FilledButton(
            onPressed: () => showCntRightDrawer<void>(
              context: context,
              title: 'Raio-X',
              size: CntPanelSize.lg,
              scrollBody: false,
              body: provided(raioX()),
            ),
            child: const Text('abrir'),
          ),
        ),
      );
      await tap(tester, find.text('abrir'));
      await tap(tester, entry);
      await menu(tester, 'Preço-teto', 'Mover para cima');
      await focus(tester, 'Dividendos');
      await key(tester, LogicalKeyboardKey.space);
      await key(tester, LogicalKeyboardKey.escape);
      expect(find.text('Descartar organização?'), findsNothing);
      expect(find.byType(CntArrangeBar), findsOneWidget);
      await key(tester, LogicalKeyboardKey.escape);
      expect(find.text('Descartar organização?'), findsOneWidget);
      await tap(tester, find.text('Descartar'));
      expect(find.byType(CntArrangeBar), findsNothing);
      expect(find.byType(RaioXPreview), findsOneWidget);
      await key(tester, LogicalKeyboardKey.escape);
      expect(find.byType(RaioXPreview), findsNothing);
      expect(layouts().state.document.isEmpty, isTrue);
    });

    testWidgets('no celular entra pela busca, com o arranjo da forma', (
      tester,
    ) async {
      await show(tester, (_) => raioX(), width: 390, height: 6000);
      expect(entry, findsNothing);
      await start(tester);
      await menu(tester, 'Dividendos', 'Ocultar');
      await conclude(tester);
      expect(saved(business), isNull);
      expect(saved(business, CntLayoutForm.phone)!.hidden, {
        RaioXBlock.dividends,
      });
      expect(tester.takeException(), isNull);
    });
  });
}
