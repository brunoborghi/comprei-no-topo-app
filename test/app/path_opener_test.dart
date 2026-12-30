import 'package:comprei_no_topo_app/app/path_opener.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/raiox_fixture.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

class _Analyst extends Mock implements AiAnalystBloc {}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  testWidgets('outra tela fecha o que está por cima e abre na aba', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/ativos',
      routes: [
        GoRoute(path: '/ativos', builder: (_, _) => const Text('Ativos')),
        GoRoute(
          path: '/travessia',
          builder: (_, state) =>
              Text('Travessia ${state.uri.queryParameters['tab']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        builder: (_, child) => CntPathOpener(
          onOpen: (target) => openPath(router, target),
          child: child!,
        ),
      ),
    );
    router.routerDelegate.navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => TextButton(
          onPressed: CntPathOpener.actionOf(context, CntPathTarget.tops),
          child: const Text('Raio-X'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Raio-X'));
    await tester.pumpAndSettle();
    expect(find.text('Travessia topos'), findsOneWidget);
    expect(find.text('Raio-X'), findsNothing);
  });

  testWidgets('um ativo da carteira abre o Raio-X sobre a tela', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1440, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    registerRaioX();
    getIt.registerFactory<AiAnalystBloc>(() {
      final analyst = _Analyst();
      when(() => analyst.state).thenReturn(const AiAnalystState());
      when(() => analyst.stream).thenAnswer((_) => const Stream.empty());
      when(analyst.close).thenAnswer((_) async {});
      return analyst;
    });
    addTearDown(() => getIt.unregister<AiAnalystBloc>());
    final bloc = _Portfolio();
    when(() => bloc.state).thenReturn(
      PortfolioState(
        ownerId: 'uid',
        isAuthenticated: true,
        status: PortfolioLoadStatus.ready,
        snapshot: raioxSnapshot(),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const Text('Risco'))],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          AppPortfolioScope.value(value: bloc),
          BlocProvider(create: (_) => PrivacyCubit(prefs)),
          BlocProvider(create: (_) => LensCubit(prefs)),
        ],
        child: MaterialApp.router(theme: CntTheme.dark(), routerConfig: router),
      ),
    );
    openPath(router, CntPathTarget.asset(raioxStock.toLowerCase()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final pane = tester.widget<SecurityRaioXPane>(
      find.byType(SecurityRaioXPane),
    );
    expect((pane.asset.ticker, pane.marketOnly), (raioxStock, false));
    expect(find.text('Risco'), findsOneWidget);
  });

  testWidgets('na mesma tela, só chama a ação', (tester) async {
    var here = 0;
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const SizedBox())],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    openPath(router, CntPathTarget.here(() => here++));
    expect(here, 1);
  });
}
