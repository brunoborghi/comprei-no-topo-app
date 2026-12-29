import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/app/cnt_command_bar.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

void main() {
  Future<void> openSearch(
    WidgetTester tester, {
    bool compact = false,
    LensCubit? lens,
    BenchCubit? bench,
  }) async {
    tester.view.physicalSize = compact
        ? const Size(320, 568)
        : const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final portfolio = _Portfolio();
    when(() => portfolio.state)
        .thenReturn(const PortfolioState(isAuthenticated: true));
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => CntCommandBar.show(context),
              child: const Text('Abrir busca'),
            ),
          ),
        ),
        for (final d in [
          AppDestination.fire,
          AppDestination.travessia,
          AppDestination.ir,
          AppDestination.ativos,
        ])
          GoRoute(
            path: d.path,
            builder: (_, _) => Scaffold(body: Text('Destino: ${d.label}')),
          ),
      ],
    );
    addTearDown(router.dispose);
    Widget scope(Widget child) {
      if (lens != null) child = BlocProvider.value(value: lens, child: child);
      if (bench != null) child = BlocProvider.value(value: bench, child: child);
      return child;
    }

    await tester.pumpWidget(
      scope(
        AppPortfolioScope.value(
          value: portfolio,
          child: MaterialApp.router(
            theme: compact
                ? CntTheme.light(highContrast: true)
                : CntTheme.dark(),
            routerConfig: router,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(compact ? 2 : 1),
                disableAnimations: compact,
              ),
              child: child!,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir busca'));
    await tester.pumpAndSettle();
  }

  testWidgets('a lente se troca pela barra de comandos', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final lens = LensCubit(
      SharedDevicePreferences(await SharedPreferences.getInstance()),
    );
    addTearDown(lens.close);
    await openSearch(tester, lens: lens);
    await tester.enterText(find.byType(TextField), 'lente');
    await tester.pumpAndSettle();
    expect(find.text('Visão Fundamentos'), findsOneWidget);
    expect(find.text('Em uso nas telas de análise'), findsOneWidget);
    await tester.tap(find.text('Visão Técnica'));
    await tester.pumpAndSettle();
    expect(lens.state, CntLens.price);
    expect(find.byType(CntCommandBar), findsNothing);
  });

  testWidgets('a bancada abre pela barra de comandos, em Meus ativos', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final bench = BenchCubit(
      SharedDevicePreferences(await SharedPreferences.getInstance()),
    );
    addTearDown(bench.close);
    await openSearch(tester, bench: bench);
    await tester.enterText(find.byType(TextField), 'tabela');
    await tester.pumpAndSettle();
    expect(find.text('Abrir a tabela'), findsOneWidget);
    // O nome antigo ainda encontra.
    await tester.enterText(find.byType(TextField), 'bancada');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir a tabela'));
    await tester.pumpAndSettle();
    expect(bench.state.enabled, isTrue);
    expect(find.text('Destino: Meus ativos'), findsOneWidget);
  });

  testWidgets('Setas mantêm o foco no campo e Enter abre a seção destacada', (
    tester,
  ) async {
    await openSearch(tester);
    final field = find.byType(TextField);
    await tester.enterText(field, 'planejamento');
    await tester.pumpAndSettle();
    expect(find.text('Independência financeira'), findsOneWidget);
    expect(find.text('Imposto de Renda'), findsOneWidget);
    for (final key in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Destino: Travessia'), findsOneWidget);
    expect(find.byType(CntCommandBar), findsNothing);
  });

  testWidgets('Ao sair do campo, Enter ativa o botão Limpar em foco', (
    tester,
  ) async {
    await openSearch(tester);
    final field = find.byType(TextField);
    await tester.enterText(field, 'ativos');
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).focusNode!.hasFocus, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
  });

  testWidgets('A seleção acompanha a rolagem até os últimos destinos', (
    tester,
  ) async {
    await openSearch(tester);
    for (int i = 0; i < 24; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Pendências').hitTestable(), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ativos');
    await tester.pumpAndSettle();
    expect(find.text('Meus ativos').hitTestable(), findsOneWidget);
  });

  testWidgets(
    'Busca sem resultados mantém a consulta ao mercado e permite recomeçar a 200%',
    (tester) async {
      await openSearch(tester, compact: true);
      final field = find.byType(TextField);
      await tester.enterText(field, 'ativo-ainda-inexistente');
      await tester.pumpAndSettle();
      expect(find.textContaining('Nada encontrado para'), findsOneWidget);
      expect(find.byKey(const Key('command_market_lookup')), findsOneWidget);
      await tester.tap(find.byTooltip('Limpar busca'));
      await tester.pumpAndSettle();
      expect(find.text('Ações rápidas'), findsOneWidget);
      expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
      expect(tester.widget<TextField>(field).controller!.text, isEmpty);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.byType(CntCommandBar), findsOneWidget);
      await tester.enterText(field, 'ativos');
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('Destino: Meus ativos'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Mais encaminha alerta para Explorar e bloqueia atualização duplicada',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final prefs = SharedDevicePreferences(
        await SharedPreferences.getInstance(),
      );
      int? selected;
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => ThemeCubit(prefs)),
            BlocProvider(create: (_) => PrivacyCubit(prefs)),
          ],
          child: MaterialApp(
            theme: CntTheme.light(),
            home: AppShell(
              currentIndex: AppDestination.extrato.index,
              onSelectDestination: (value) => selected = value,
              triggeredAlertsCount: 3,
              quotesLoading: true,
              onRefreshQuotes: () => fail('Atualização duplicada'),
              body: const SizedBox.shrink(),
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Mais')).hint,
        contains('3 alertas de preço em Explorar ativos'),
      );
      await tester.tap(find.text('Mais'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('3'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Explorar ativos[^]*3 alertas de preço')),
        findsOneWidget,
      );
      final refresh = find.text('Atualizando preços…');
      await tester.ensureVisible(refresh);
      await tester.pump();
      await tester.tap(refresh);
      await tester.pump();
      expect(find.text('Mais seções'), findsOneWidget);
      await tester.ensureVisible(find.text('Explorar ativos'));
      await tester.pump();
      await tester.tap(find.text('Explorar ativos'));
      await tester.pump(const Duration(seconds: 1));
      expect(selected, AppDestination.explorar.index);
    },
  );

  testWidgets('A barra fica a 12% do topo no computador e enche o celular', (
    tester,
  ) async {
    await openSearch(tester);
    final surface = find.descendant(
      of: find.byType(CntCommandBar),
      matching: find.byType(ClipRSuperellipse),
    );
    final rect = tester.getRect(surface.first);
    expect(rect.top, closeTo(900 * .12, 2));
    expect(rect.width, closeTo(CntSize.dialogWide, 2));
    expect(find.text('Esc'), findsNWidgets(2));
    await tester.tap(find.bySemanticsLabel('Fechar busca'));
    await tester.pumpAndSettle();
    expect(find.byType(CntCommandBar), findsNothing);

    await openSearch(tester, compact: true);
    expect(tester.getSize(find.byType(CntCommandBar)), const Size(320, 568));
    expect(find.text('Esc'), findsNothing);
  });

  testWidgets('Em alto contraste a linha ativa usa o anel de foco comum', (
    tester,
  ) async {
    await openSearch(tester, compact: true);
    bool ringed() => tester
        .widgetList<CntFocusRing>(find.byType(CntFocusRing))
        .any((ring) => ring.focused);
    expect(ringed(), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(ringed(), isTrue);
  });
}
