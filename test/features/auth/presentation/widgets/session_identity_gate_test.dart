import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/app/cnt_command_bar.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/app/account_tools.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_login_gate.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class _MockPortfolioBloc extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _MockApiHealthCubit extends MockCubit<ApiHealthState>
    implements ApiHealthCubit {}

void main() {
  setUpAll(() {
    registerFallbackValue(const AuthStarted());
    registerFallbackValue(const AuthPreferencesRequested());
    registerFallbackValue(const PortfolioLiveQuotesRequested());
  });

  testWidgets('login gate exige sessão e não oferece modo visitante', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authBloc = _MockAuthBloc();
    final state = AuthState(
      status: AuthStatus.guest,
      session: AuthSessionEntity.guest(),
    );
    whenListen(authBloc, Stream<AuthState>.value(state), initialState: state);

    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: const AuthLoginGate(child: Text('Workspace')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Workspace'), findsNothing);
    expect(find.widgetWithText(CntButton, 'Entrar'), findsOneWidget);
    expect(find.textContaining('Modo Visitante'), findsNothing);
    expect(find.textContaining('Obsidian Dark'), findsNothing);
    expect(find.textContaining('Editorial Light'), findsNothing);
  });

  testWidgets('conta autenticada mostra o nome da sessão', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );

    final profile = UserProfileEntity(
      ownerId: 'uid_42',
      displayName: 'Bruno Costa',
      email: 'bruno@compreinotopo.app',
      initials: 'BC',
      theme: AppThemePreference.dark,
      density: AppDensityPreference.confortavel,
      startMasked: false,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );
    final authBloc = _MockAuthBloc();
    final portfolioBloc = _MockPortfolioBloc();
    final healthCubit = _MockApiHealthCubit();
    final authState = AuthState(
      status: AuthStatus.authenticated,
      session: AuthSessionEntity(
        mode: AuthSessionMode.authenticated,
        profile: profile,
        hasExistingCloudProfile: true,
      ),
    );
    when(() => authBloc.state).thenReturn(authState);
    when(() => authBloc.stream).thenAnswer((_) => Stream.value(authState));
    when(() => portfolioBloc.state).thenReturn(const PortfolioState());
    when(() => portfolioBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => healthCubit.state).thenReturn(const ApiHealthState());
    when(() => healthCubit.stream).thenAnswer((_) => const Stream.empty());

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(prefs)),
          BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
          BlocProvider<A11yCubit>(create: (_) => A11yCubit(prefs)),
          BlocProvider<AuthBloc>.value(value: authBloc),
          AppPortfolioScope.value(value: portfolioBloc),
          BlocProvider<ApiHealthCubit>.value(value: healthCubit),
        ],
        child: MaterialApp(
          theme: CntTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  TextButton(
                    onPressed: () => showAccountTools(context),
                    child: const Text('Abrir conta'),
                  ),
                  TextButton(
                    onPressed: () => CntCommandBar.show(context),
                    child: const Text('Abrir busca'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir conta'));
    await tester.pumpAndSettle();
    expect(find.text('Bruno Costa'), findsOneWidget);
    expect(find.text('bruno@compreinotopo.app'), findsOneWidget);
    expect(find.textContaining('Modo Visitante'), findsNothing);
    expect(find.textContaining('Obsidian Dark'), findsNothing);
    expect(find.textContaining('Editorial Light'), findsNothing);
    expect(find.text('Claro'), findsOneWidget);
    expect(find.text('Escuro'), findsOneWidget);

    Navigator.of(tester.element(find.text('Bruno Costa'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Abrir busca'));
    await tester.pumpAndSettle();
    expect(find.text('Alternar tema (claro ou escuro)'), findsOneWidget);
    expect(find.textContaining('Obsidian Dark'), findsNothing);
    expect(find.textContaining('Editorial Light'), findsNothing);
    expect(find.textContaining('Modo Visitante'), findsNothing);
  });
}
