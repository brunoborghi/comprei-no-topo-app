import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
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
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> openSearch(WidgetTester tester, {bool compact = false}) async {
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
    await tester.pumpWidget(
      AppPortfolioScope.value(
        value: portfolio,
        child: MaterialApp.router(
          theme: compact ? CntTheme.light(highContrast: true) : CntTheme.dark(),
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
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir busca'));
    await tester.pumpAndSettle();
  }

  testWidgets('Setas mantêm o foco no campo e Enter abre a seção destacada', (
    tester,
  ) async {
    await openSearch(tester);
    final field = find.byType(TextField);
    await tester.enterText(field, 'planejamento');
    await tester.pumpAndSettle();
    expect(find.text('Simulador FIRE'), findsOneWidget);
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
    expect(find.text('Destino: Imposto de Renda'), findsOneWidget);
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
    expect(find.text('Meus Ativos').hitTestable(), findsOneWidget);
  });

  testWidgets(
    'Busca sem resultados mantém a consulta ao mercado e permite recomeçar a 200%',
    (tester) async {
      await openSearch(tester, compact: true);
      final field = find.byType(TextField);
      await tester.enterText(field, 'ativo-ainda-inexistente');
      await tester.pumpAndSettle();
      expect(find.textContaining('Nenhuma correspondência'), findsOneWidget);
      expect(find.byKey(const Key('command_market_lookup')), findsOneWidget);
      await tester.tap(find.byTooltip('Limpar busca'));
      await tester.pumpAndSettle();
      expect(find.text('AÇÕES RÁPIDAS'), findsOneWidget);
      expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
      expect(tester.widget<TextField>(field).controller!.text, isEmpty);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.byType(CntCommandBar), findsOneWidget);
      await tester.enterText(field, 'ativos');
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('Destino: Meus Ativos'), findsOneWidget);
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
        contains('3 alertas de preço em Explorar Ativos'),
      );
      await tester.tap(find.text('Mais'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('3'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('3')).semanticsLabel,
        '3 alertas de preço',
      );
      final refresh = find.text('Atualizando preços…');
      await tester.ensureVisible(refresh);
      await tester.pump();
      await tester.tap(refresh);
      await tester.pump();
      expect(find.text('Mais seções'), findsOneWidget);
      await tester.ensureVisible(find.text('Explorar Ativos'));
      await tester.pump();
      await tester.tap(find.text('Explorar Ativos'));
      await tester.pump(const Duration(seconds: 1));
      expect(selected, AppDestination.explorar.index);
    },
  );
}
