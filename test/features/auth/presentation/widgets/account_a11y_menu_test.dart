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
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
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

  Future<void> openMenu(WidgetTester tester, Size size) async {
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
            theme: CntTheme.light(),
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
    await tester.pumpAndSettle();
  }

  testWidgets('desktop account menu exposes the four accessibility options', (
    tester,
  ) async {
    await openMenu(tester, const Size(1200, 900));

    expect(find.text('Tamanho de texto'), findsOneWidget);
    expect(find.text('Alto contraste'), findsOneWidget);
    expect(find.text('Reduzir movimento'), findsOneWidget);
    expect(find.text('Densidade'), findsOneWidget);

    await tester.tap(find.text('200'));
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
