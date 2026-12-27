import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_account_button.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/account_preference_status.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../support/pump_loading.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class _MockPortfolioBloc extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _MockApiHealthCubit extends MockCubit<ApiHealthState>
    implements ApiHealthCubit {}

void main() {
  late SharedPreferences prefs;
  late _MockAuthBloc authBloc;
  late _MockPortfolioBloc portfolioBloc;
  late _MockApiHealthCubit healthCubit;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(const AuthStarted());
    registerFallbackValue(const AuthPreferencesRequested());
    registerFallbackValue(const PortfolioLiveQuotesRequested());
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    authBloc = _MockAuthBloc();
    portfolioBloc = _MockPortfolioBloc();
    healthCubit = _MockApiHealthCubit();
    when(() => authBloc.state).thenReturn(
      AuthState(status: AuthStatus.guest, session: AuthSessionEntity.guest()),
    );
    when(() => portfolioBloc.state).thenReturn(const PortfolioState());
    when(() => healthCubit.state).thenReturn(const ApiHealthState());
  });

  testWidgets('Only an acknowledged preference write is saved to the account', (
    tester,
  ) async {
    for (final row in {
      'unknown': 'Nenhuma gravação',
      'saving': 'Salvando preferências',
      'failed': 'Não foi possível salvar',
      'local': 'Preferências salvas neste dispositivo',
      'confirmed': 'Preferências salvas na conta',
    }.entries) {
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: AccountPreferenceStatus(preferenceStatus: row.key),
          ),
        ),
      );
      expect(find.bySemanticsLabel(RegExp(row.value)), findsOneWidget);
      if (row.key != 'confirmed') {
        expect(
          find.textContaining('Preferências salvas na conta'),
          findsNothing,
        );
      }
    }
  });

  Future<void> openMenu(
    WidgetTester tester,
    Size size, {
    bool dark = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(prefs)),
          BlocProvider<PrivacyCubit>(create: (_) => PrivacyCubit(prefs)),
          BlocProvider<A11yCubit>(create: (_) => A11yCubit(prefs)),
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<PortfolioBloc>.value(value: portfolioBloc),
          BlocProvider<ApiHealthCubit>.value(value: healthCubit),
        ],
        child: MediaQuery(
          data: MediaQueryData(size: size),
          child: MaterialApp(
            theme: dark ? CntTheme.dark() : CntTheme.light(),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => AuthControlSheet.show(context),
                  child: const Text('Abrir conta'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir conta'));
    await pumpLoading(tester);
  }

  for (final dark in [false, true]) {
    for (final width in [390.0, 1440.0]) {
      for (final failed in [false, true]) {
        testWidgets(
          'Conta distingue espera e falha $width dark=$dark failed=$failed',
          (tester) async {
            final profile = AuthSessionEntity.guest().profile.copyWith(
              ownerId: 'u',
              displayName: 'Usuário teste',
              email: 'test@example.com',
            );
            when(() => authBloc.state).thenReturn(
              AuthState(
                status: AuthStatus.authenticated,
                preferenceStatus: 'failed',
                session: AuthSessionEntity(
                  mode: AuthSessionMode.authenticated,
                  profile: profile,
                ),
              ),
            );
            when(() => portfolioBloc.state).thenReturn(
              PortfolioState(
                ownerId: 'u',
                isAuthenticated: true,
                status: failed
                    ? PortfolioLoadStatus.failure
                    : PortfolioLoadStatus.loading,
                readFailed: failed,
              ),
            );
            when(() => healthCubit.state).thenReturn(
              ApiHealthState(
                status: failed
                    ? HealthLoadStatus.offline
                    : HealthLoadStatus.loading,
              ),
            );
            await openMenu(tester, Size(width, 900), dark: dark);
            expect(find.text('Conta conectada'), findsOneWidget);
            expect(
              find.textContaining('Não foi possível salvar as preferências'),
              findsOneWidget,
            );
            expect(find.text('Sincronizada'), findsNothing);
            if (failed) {
              expect(find.text('Tentar carregar novamente'), findsOneWidget);
              expect(find.text('Verificar conexão'), findsOneWidget);
            } else {
              expect(find.byType(CntAreaSkeleton), findsOneWidget);
              expect(find.text('Verificando…'), findsOneWidget);
            }
          },
        );
      }
    }
  }
  testWidgets('Tema da sessão acompanha o tema local ao alterar a escala', (
    tester,
  ) async {
    when(() => authBloc.state).thenReturn(
      AuthState(
        status: AuthStatus.authenticated,
        session: AuthSessionEntity(
          mode: AuthSessionMode.authenticated,
          profile: AuthSessionEntity.guest().profile.copyWith(ownerId: 'u'),
        ),
      ),
    );
    await openMenu(tester, const Size(1200, 900));
    final context = tester.element(find.text('Tema grafite sóbrio'));
    final theme = context.read<ThemeCubit>();
    final target = theme.isDark
        ? AppThemePreference.light
        : AppThemePreference.dark;
    await tester.tap(find.text('Tema grafite sóbrio'));
    await tester.pumpAndSettle();
    expect(theme.contractValue, target.value);
    verify(
      () => authBloc.add(AuthPreferencesRequested(ownerId: 'u', theme: target)),
    ).called(1);
    await tester.tap(find.text('200%'));
    await tester.pumpAndSettle();
    expect(theme.contractValue, target.value);
  });

  testWidgets('desktop account menu exposes the four accessibility options', (
    tester,
  ) async {
    await openMenu(tester, const Size(1200, 900));

    expect(find.text('Tamanho de texto'), findsOneWidget);
    expect(find.text('Alto contraste'), findsOneWidget);
    expect(find.text('Reduzir movimento'), findsOneWidget);
    expect(find.text('Densidade'), findsOneWidget);

    await tester.tap(find.text('200%'));
    await tester.pumpAndSettle();
    expect(prefs.getInt(A11yCubit.textScaleKey), 200);

    await tester.tap(find.text('Alto contraste'));
    await tester.pumpAndSettle();
    expect(prefs.getBool(A11yCubit.highContrastKey), isTrue);

    await tester.tap(find.text('Compacta'));
    await tester.pumpAndSettle();
    expect(prefs.getString(A11yCubit.densityKey), 'compacta');
  });

  testWidgets('mobile account menu exposes the four accessibility options', (
    tester,
  ) async {
    await openMenu(tester, const Size(390, 844));

    expect(find.text('Tamanho de texto'), findsOneWidget);
    expect(find.text('Alto contraste'), findsOneWidget);
    expect(find.text('Reduzir movimento'), findsOneWidget);
    expect(find.text('Densidade'), findsOneWidget);

    await tester.ensureVisible(find.text('Reduzir movimento'));
    await tester.tap(find.text('Reduzir movimento'));
    await tester.pumpAndSettle();
    expect(prefs.getBool(A11yCubit.reduceMotionKey), isTrue);
  });
}
