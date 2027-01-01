import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_choice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_data_grid.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/assets_surfaces.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/assets_bench.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_layouts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/bench_fixture.dart';
import '../../support/raiox_fixture.dart';

class _Quotes extends Mock implements MarketQuotesRepository {}

class _Portfolio extends Mock implements PortfolioBloc {}

typedef _Bench = ({BenchCubit bench, LensCubit lens, GoRouter router});

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<_Bench> open(
    WidgetTester tester, {
    double width = 1300,
    bool masked = false,
    CntLens lens = CntLens.price,
    PortfolioState? state,
    bool still = true,
    LayoutDocument? layouts,
  }) async {
    tester.view
      ..physicalSize = Size(width, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'comprei_no_topo_bench': true,
      'comprei_no_topo_privacy_masked': masked,
    });
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    registerRaioX();
    final quotes = _Quotes();
    getIt.registerFactory<MarketSearchBloc>(() => MarketSearchBloc(quotes));
    addTearDown(() => getIt.unregister<MarketSearchBloc>());
    final bench = BenchCubit(prefs), lenses = LensCubit(prefs);
    await lenses.setLens(lens);
    addTearDown(bench.close);
    addTearDown(lenses.close);
    final bloc = _Portfolio();
    when(() => bloc.state).thenReturn(state ?? benchState());
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: AssetsPage()),
        ),
        GoRoute(
          path: AppDestination.mercado.path,
          builder: (_, state) =>
              Text('Mercado ${state.uri.queryParameters['symbol']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: bloc),
          BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
          BlocProvider<LensCubit>.value(value: lenses),
          BlocProvider<BenchCubit>.value(value: bench),
          if (layouts != null) ...[
            BlocProvider(create: (_) => LayoutCubit(CatalogLayouts(layouts))),
            BlocProvider(create: (_) => ArrangeHub()),
          ],
          Provider<AssetAnalysisBuilder>.value(
            value: ({required asset}) => const SizedBox.shrink(),
          ),
        ],
        child: MaterialApp.router(
          theme: CntTheme.dark(),
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: still),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    return (bench: bench, lens: lenses, router: router);
  }

  Finder grid() => find.byWidgetPredicate((w) => w is CntDataGrid);
  String? active(WidgetTester tester) =>
      (tester.widget(grid()) as CntDataGrid).active!.value;
  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    String? character,
  }) async {
    await tester.sendKeyEvent(key, character: character);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('abaixo de 1200 px a lista de sempre continua', (tester) async {
    await open(tester, width: 1199);
    expect(grid(), findsNothing);
    expect(find.byTooltip('Abrir a tabela'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('o botão de densidade sai e volta', (tester) async {
    final it = await open(tester);
    expect(grid(), findsOneWidget);
    await tester.tap(find.byTooltip('Fechar a tabela'));
    await tester.pump();
    expect(grid(), findsNothing);
    expect(it.bench.state.enabled, isFalse);
    await tester.tap(find.byTooltip('Abrir a tabela'));
    await tester.pump();
    expect(grid(), findsOneWidget);
  });

  for (final estimated in [true, false]) {
    testWidgets('volatilidade com meses estimados na tabela · $estimated', (
      tester,
    ) async {
      await open(tester, state: benchState(12, estimated), masked: true);
      expect(
        find.textContaining(RegExp(r'^est\. \d+,\d%$')),
        estimated ? findsWidgets : findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('cada lente traz as suas colunas, e L troca', (tester) async {
    final it = await open(tester);
    expect(find.text('Volat.'), findsOneWidget);
    expect(find.text('YoC'), findsNothing);
    await press(tester, LogicalKeyboardKey.keyL);
    expect(it.lens.state, CntLens.business);
    expect(find.text('Volat.'), findsNothing);
    expect(find.text('YoC'), findsOneWidget);
  });

  testWidgets('setas, J e K mudam de linha, e Enter abre o Raio-X', (
    tester,
  ) async {
    await open(tester);
    final first = active(tester);
    expect(first, isNotNull);
    await press(tester, LogicalKeyboardKey.arrowDown);
    final second = active(tester);
    expect(second, isNot(first));
    await press(tester, LogicalKeyboardKey.keyJ);
    expect(active(tester), isNot(second));
    await press(tester, LogicalKeyboardKey.keyK);
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(active(tester), first);
    await press(tester, LogicalKeyboardKey.end);
    await press(tester, LogicalKeyboardKey.home);
    expect(active(tester), first);
    await press(tester, LogicalKeyboardKey.enter);
    expect(find.byType(SecurityRaioXPane), findsOneWidget);
    // Abaixo de 1440 px é a gaveta de sempre.
    expect(
      find.descendant(
        of: find.byType(AssetsBench),
        matching: find.byType(SecurityRaioXPane),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('com o campo em foco nenhuma letra age', (tester) async {
    final it = await open(tester);
    await press(tester, LogicalKeyboardKey.slash, character: '/');
    final field = find.descendant(
      of: find.byType(AssetsPage),
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(field.first).focusNode.hasFocus, isTrue);
    final before = active(tester);
    for (final (key, character) in [
      (LogicalKeyboardKey.keyJ, 'j'),
      (LogicalKeyboardKey.keyK, 'k'),
      (LogicalKeyboardKey.keyR, 'r'),
      (LogicalKeyboardKey.keyG, 'g'),
      (LogicalKeyboardKey.keyC, 'c'),
      (LogicalKeyboardKey.keyL, 'l'),
      (LogicalKeyboardKey.slash, '/'),
      (LogicalKeyboardKey.slash, '?'),
    ]) {
      await press(tester, key, character: character);
    }
    expect(active(tester), before);
    expect(it.lens.state, CntLens.price);
    expect(find.byType(QuickComposerSheet), findsNothing);
    expect(find.byType(CntCheckbox), findsNothing);
    expect(find.text('Atalhos da tabela'), findsNothing);
    expect(grid(), findsOneWidget);
    // Esc devolve o foco à tabela.
    await press(tester, LogicalKeyboardKey.escape);
    await press(tester, LogicalKeyboardKey.keyL);
    expect(it.lens.state, CntLens.business);
  });

  testWidgets('Esc limpa a busca', (tester) async {
    await open(tester);
    await press(tester, LogicalKeyboardKey.slash, character: '/');
    await tester.enterText(find.byType(EditableText).first, 'WEG');
    await tester.pump(const Duration(seconds: 1));
    expect((tester.widget(grid()) as CntDataGrid).rows, hasLength(1));
    await press(tester, LogicalKeyboardKey.escape);
    expect((tester.widget(grid()) as CntDataGrid).rows, hasLength(12));
  });

  testWidgets('C abre as colunas, grava por lente e restaura', (tester) async {
    final it = await open(tester);
    await press(tester, LogicalKeyboardKey.keyC);
    expect(find.text('Colunas da visão Técnica'), findsOneWidget);
    await tester.tap(find.widgetWithText(CntCheckbox, 'Volat.'));
    await tester.pump();
    expect(
      it.bench.state.columns[CntLens.price],
      isNot(contains('volatility')),
    );
    expect(it.bench.state.columns[CntLens.business], isNull);
    final again = BenchCubit(
      SharedDevicePreferences(await SharedPreferences.getInstance()),
    );
    addTearDown(again.close);
    expect(again.state, it.bench.state);
    await tester.ensureVisible(find.text('Restaurar padrão'));
    await tester.tap(find.text('Restaurar padrão'));
    await tester.pump();
    expect(it.bench.state.columns, isEmpty);
  });

  testWidgets('? mostra os atalhos e R registra o ativo da linha', (
    tester,
  ) async {
    await open(tester);
    await press(tester, LogicalKeyboardKey.slash, character: '?');
    expect(find.text('Atalhos da tabela'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.text('Atalhos da tabela'), findsNothing);
    // O foco voltou à tabela.
    await press(tester, LogicalKeyboardKey.arrowDown);
    // E o outro balão abre em seguida.
    await press(tester, LogicalKeyboardKey.keyC);
    expect(find.text('Colunas da visão Técnica'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.text('Colunas da visão Técnica'), findsNothing);
    final target = active(tester);
    await press(tester, LogicalKeyboardKey.keyR);
    expect(
      tester
          .widget<QuickComposerSheet>(find.byType(QuickComposerSheet))
          .initialTicker,
      target,
    );
  });

  testWidgets('C abre as colunas depois de trocar de lente', (tester) async {
    await open(tester);
    for (var i = 0; i < 2; i++) {
      await press(tester, LogicalKeyboardKey.keyL);
      await press(tester, LogicalKeyboardKey.keyC);
      expect(find.textContaining('Colunas da visão'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.escape);
      expect(find.textContaining('Colunas da visão'), findsNothing);
    }
  });

  testWidgets('G leva o ativo da linha ao Mercado', (tester) async {
    await open(tester);
    while (active(tester)!.startsWith('CDB')) {
      await press(tester, LogicalKeyboardKey.arrowDown);
    }
    final target = active(tester);
    await press(tester, LogicalKeyboardKey.keyG);
    expect(find.text('Mercado $target'), findsOneWidget);
  });

  testWidgets('com Ctrl ou ⌘ a letra não é da bancada', (tester) async {
    final it = await open(tester);
    final before = active(tester);
    for (final modifier in [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.metaLeft,
    ]) {
      await tester.sendKeyDownEvent(modifier);
      await press(tester, LogicalKeyboardKey.keyK);
      await press(tester, LogicalKeyboardKey.keyJ);
      await press(tester, LogicalKeyboardKey.keyL);
      await tester.sendKeyUpEvent(modifier);
    }
    expect(active(tester), before);
    expect(it.lens.state, CntLens.price);
  });

  for (final (lens, tab, one, two) in const [
    (CntLens.price, RaioXTabId.price, 'Rentabilidade por período', 'Risco'),
    (CntLens.business, RaioXTabId.business, 'Valuation', 'Preço-teto'),
  ]) {
    testWidgets('no painel a 1440 px, meia largura forma par · $tab', (
      tester,
    ) async {
      final surface = RaioXSurfaces.of(tab, lens: true);
      await open(
        tester,
        width: 1440,
        lens: lens,
        layouts: LayoutDocument(
          forms: {
            CntLayoutForm.large: {
              surface.keyFor(lens): ScreenLayout(
                order: surface.resolve(lens, CntLayoutForm.large, null).order,
                spans: {
                  for (final spec in surface.specs)
                    if (spec.spans.contains(CntSpan.half))
                      spec.id: CntSpan.half,
                },
              ),
            },
          },
        ),
      );
      tester.view.physicalSize = const Size(1440, 5000);
      await tester.tap(find.byTooltip('Fechar a tabela'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('VALE3').last);
      await tester.pumpAndSettle();
      final pane = find.byType(SecurityRaioXPane);
      final left = tester.getTopLeft(
        find.descendant(of: pane, matching: find.text(one)).last,
      );
      final right = tester.getTopLeft(
        find.descendant(of: pane, matching: find.text(two)).first,
      );
      expect(right.dy, left.dy);
      expect(right.dx, greaterThan(left.dx));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a partir de 1440 px o Raio-X abre ao lado, sem cobrir', (
    tester,
  ) async {
    await open(tester, width: 1440);
    await press(tester, LogicalKeyboardKey.enter);
    final pane = find.byType(SecurityRaioXPane);
    expect(pane, findsOneWidget);
    expect(find.byTooltip('Fechar painel'), findsOneWidget);
    expect(tester.getSize(pane).width, CntSize.benchPanel);
    expect(
      tester.getTopRight(grid()).dx,
      lessThanOrEqualTo(tester.getTopLeft(pane).dx),
    );
    // As setas seguem na tabela, e o painel fica.
    final opened = tester.widget<SecurityRaioXPane>(pane).asset.id;
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(active(tester), isNot(opened));
    expect(tester.widget<SecurityRaioXPane>(pane).asset.id, opened);
    await press(tester, LogicalKeyboardKey.enter);
    expect(tester.widget<SecurityRaioXPane>(pane).asset.id, active(tester));
    await press(tester, LogicalKeyboardKey.escape);
    expect(pane, findsNothing);
    final before = active(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(active(tester), isNot(before));
    expect(tester.takeException(), isNull);
  });

  testWidgets('o painel desliza na entrada e fica até o fim da saída', (
    tester,
  ) async {
    await open(tester, width: 1440, still: false);
    final pane = find.byType(SecurityRaioXPane);
    double opacity() => tester
        .widgetList<FadeTransition>(
          find.ancestor(of: pane, matching: find.byType(FadeTransition)),
        )
        .first
        .opacity
        .value;
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(opacity(), inExclusiveRange(0, 1));
    final width = tester.getSize(grid()).width;
    await tester.pump(const Duration(milliseconds: 300));
    expect(opacity(), 1);
    // A tabela mudou de largura uma vez só.
    expect(tester.getSize(grid()).width, width);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(opacity(), inExclusiveRange(0, 1));
    expect(find.byTooltip('Fechar painel').hitTestable(), findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(pane, findsNothing);
    expect(tester.getSize(grid()).width, greaterThan(width));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a troca de lente esmaece a tabela, sem refazer o estado', (
    tester,
  ) async {
    final it = await open(tester, still: false);
    final state = tester.state(grid());
    double opacity() => tester
        .widgetList<FadeTransition>(
          find.ancestor(of: grid(), matching: find.byType(FadeTransition)),
        )
        .first
        .opacity
        .value;
    await it.lens.setLens(CntLens.business);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(opacity(), inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 200));
    expect(opacity(), 1);
    expect(tester.state(grid()), same(state));
  });

  testWidgets('oculto: dinheiro e quantidade saem também da semântica', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await open(tester, masked: true, lens: CntLens.business);
    final row = tester.getSemantics(
      find.bySemanticsLabel(RegExp('^ITUB4, Itaú')),
    );
    expect(row.label, contains('Saldo: valor oculto'));
    expect(row.label, contains('Proventos: valor oculto'));
    expect(row.label, contains(RegExp(r'DY: \d')));
    expect(row.label, isNot(contains('Cotação: valor oculto')));
    handle.dispose();
  });

  testWidgets('texto a 200% e contraste não estouram', (tester) async {
    await open(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.textContaining(RegExp(r'^Mais \d+ coluna')), findsOneWidget);
  });
}
