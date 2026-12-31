import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/admin_panel.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/admin/domain/usecases/admin_usecases.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/models/admin_tabs.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/pages/admin_panel_page.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'support/admin_fixtures.dart';

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Health extends MockCubit<ApiHealthState> implements ApiHealthCubit {}

class _Settings extends MockCubit<SettingsState> implements SettingsCubit {}

AuthState _account(String email, {required bool admin}) => AuthState(
  status: AuthStatus.authenticated,
  session: AuthSessionEntity(
    mode: AuthSessionMode.authenticated,
    profile: UserProfileEntity.guest(),
    backendAuth: CntAuthMe(
      uid: email,
      email: email,
      name: 'Nome',
      authProvider: 'firebase_oidc',
      serverRuntime: 'dotnet-10',
      serverVersion: '3.0.0',
      scalarUrl: '/scalar',
      roles: const ['investor'],
      isAdmin: admin,
    ),
  ),
);

/// A composição do app: aba na URL, permissão e os casos de uso da DI.
void main() {
  late MockAdminRepository repository;
  late _Auth auth;
  late _Settings app;
  late GoRouter router;
  late StreamController<AuthState> accounts;

  setUp(() {
    repository = MockAdminRepository();
    when(repository.loadSettings).thenAnswer((_) async => Success(settings()));
    when(repository.loadAccess).thenAnswer((_) async => Success(access()));
    getIt
      ..registerSingleton(LoadAdminSettings(repository))
      ..registerSingleton(SaveAdminSettings(repository))
      ..registerSingleton(LoadSettingsHistory(repository))
      ..registerSingleton(LoadBrapiUsage(repository))
      ..registerSingleton(LoadAiUsage(repository))
      ..registerSingleton(LoadAccessLists(repository))
      ..registerSingleton(SaveAccessLists(repository));
    auth = _Auth();
    accounts = StreamController<AuthState>.broadcast();
    app = _Settings();
    when(app.refresh).thenAnswer((_) async {});
  });
  tearDown(() async {
    router.dispose();
    await accounts.close();
    await getIt.reset();
  });

  Future<void> open(
    WidgetTester tester,
    String address, {
    bool admin = true,
  }) async {
    tester.view
      ..physicalSize = const Size(1200, 4000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    whenListen(
      auth,
      accounts.stream,
      initialState: _account('a@example.com', admin: admin),
    );
    final health = _Health();
    when(() => health.state)
        .thenReturn(const ApiHealthState(status: HealthLoadStatus.online));
    router = GoRouter(
      initialLocation: address,
      routes: [
        GoRoute(
          path: '/admin',
          builder: (_, _) => const Scaffold(body: AppAdminPanelPage()),
        ),
      ],
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<ApiHealthCubit>.value(value: health),
          BlocProvider<SettingsCubit>.value(value: app),
        ],
        child: MaterialApp.router(theme: CntTheme.dark(), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  String address() => router.routerDelegate.currentConfiguration.uri.toString();

  testWidgets('O endereço escolhe a aba e a aba muda o endereço', (
    tester,
  ) async {
    await open(tester, '/admin?tab=acesso');
    expect(find.text('Liberados'), findsOneWidget);
    await tester.tap(find.text(AdminTab.settings.label));
    await tester.pumpAndSettle();
    expect(address(), '/admin?tab=config');
    expect(find.text('Tempos'), findsOneWidget);
  });

  testWidgets('Investidor comum não abre /admin?tab=config', (tester) async {
    await open(tester, '/admin?tab=config', admin: false);
    expect(find.byKey(const Key('admin_page_restricted')), findsOneWidget);
    expect(find.text(AdminTab.settings.label), findsNothing);
    verifyZeroInteractions(repository);
  });

  Future<void> change(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('market.quote.openSeconds')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '180');
    await tester.tap(find.text('Incluir alteração'));
    await tester.pumpAndSettle();
  }

  testWidgets('Salvar faz o app reler a configuração que usa', (tester) async {
    await open(tester, '/admin?tab=config');
    when(
      () => repository.saveSettings(
        baseRevision: any(named: 'baseRevision'),
        changes: any(named: 'changes'),
      ),
    ).thenAnswer((_) async => Success(settings(revision: 8)));
    await change(tester);
    verifyNever(app.refresh);
    await tester.tap(find.text('Revisar e salvar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar 1 alteração'));
    await tester.pumpAndSettle();
    verify(app.refresh).called(1);
  });

  testWidgets('Trocar de conta não herda as pendentes', (tester) async {
    await open(tester, '/admin?tab=config');
    await change(tester);
    expect(find.text('1 alteração pendente'), findsOneWidget);
    accounts.add(_account('b@example.com', admin: true));
    await tester.pumpAndSettle();
    expect(find.text('1 alteração pendente'), findsNothing);
    expect(find.byType(AdminPanelPage), findsOneWidget);
  });
}
