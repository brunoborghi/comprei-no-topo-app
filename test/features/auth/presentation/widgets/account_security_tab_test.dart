import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/account_tools.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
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
import 'package:comprei_no_topo_app/features/street_mode/data/datasources/no_network_reader.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/network_reader.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/street_repository.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/widgets/street_settings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/pump_loading.dart';

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Portfolio extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _Health extends MockCubit<ApiHealthState> implements ApiHealthCubit {}

class _Repository extends Mock implements StreetRepository {}

class _Gate extends Mock implements UnlockGate {}

void main() {
  final connected = AuthState(
    status: AuthStatus.authenticated,
    session: AuthSessionEntity(
      mode: AuthSessionMode.authenticated,
      profile: AuthSessionEntity.guest().profile.copyWith(ownerId: 'u'),
    ),
  );
  final guest = AuthState(
    status: AuthStatus.guest,
    session: AuthSessionEntity.guest(),
  );

  Future<void> open(
    WidgetTester tester,
    AuthState state,
    Size size, {
    double scale = 1,
    StreetCubit? street,
    Future<void> Function(BuildContext context)? onOpen,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = SharedDevicePreferences(
      await SharedPreferences.getInstance(),
    );
    final auth = _Auth(), portfolio = _Portfolio(), health = _Health();
    when(() => auth.state).thenReturn(state);
    when(() => portfolio.state).thenReturn(const PortfolioState());
    when(() => health.state).thenReturn(const ApiHealthState());
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(prefs)),
          BlocProvider(create: (_) => PrivacyCubit(prefs)),
          BlocProvider(create: (_) => A11yCubit(prefs)),
          BlocProvider<AuthBloc>.value(value: auth),
          AppPortfolioScope.value(value: portfolio),
          BlocProvider<ApiHealthCubit>.value(value: health),
          if (street != null) BlocProvider.value(value: street),
        ],
        child: MaterialApp(
          theme: CntTheme.dark(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => onOpen != null
                    ? onOpen(context)
                    : AuthControlSheet.show(
                        context,
                        security: const Text('conteúdo do modo rua'),
                      ),
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await pumpLoading(tester);
  }

  for (final (size, scale) in const [
    (Size(320, 800), 2.0),
    (Size(390, 844), 1.0),
    (Size(768, 1024), 1.0),
    (Size(1440, 900), 1.0),
  ]) {
    testWidgets('Segurança entre Preferências e Carteira em $size', (
      tester,
    ) async {
      await open(tester, connected, size, scale: scale);
      final tabs = [
        for (final label in ['Preferências', 'Segurança', 'Carteira'])
          tester.getCenter(find.text(label)),
      ];
      // Com o texto ampliado as abas quebram em linhas, na mesma ordem.
      for (var i = 1; i < tabs.length; i++) {
        expect(
          tabs[i].dy > tabs[i - 1].dy ||
              (tabs[i].dy == tabs[i - 1].dy && tabs[i].dx > tabs[i - 1].dx),
          isTrue,
        );
      }
      expect(find.text('conteúdo do modo rua'), findsNothing);
      await tester.tap(find.text('Segurança'));
      await pumpLoading(tester);
      expect(find.text('conteúdo do modo rua'), findsOneWidget);
      expect(find.text('Tema'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('o app liga a aba ao modo rua', (tester) async {
    final gate = _Gate();
    getIt
      ..registerSingleton<NetworkReader>(const NoNetworkReader())
      ..registerSingleton<UnlockGate>(gate);
    addTearDown(getIt.reset);
    final street = StreetCubit(
      _Repository(),
      getIt<NetworkReader>(),
      gate,
      StreetPlatform.android,
    );
    addTearDown(street.close);
    await open(
      tester,
      connected,
      const Size(390, 844),
      street: street,
      onOpen: showAccountTools,
    );
    await tester.tap(find.text('Segurança'));
    await pumpLoading(tester);
    expect(find.byType(StreetSettingsPanel), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pela busca, a conta abre direto em Segurança', (tester) async {
    for (final (state, shown) in [(connected, true), (guest, false)]) {
      await open(
        tester,
        state,
        const Size(1200, 900),
        onOpen: (context) => AuthControlSheet.show(
          context,
          onSecurity: true,
          security: const Text('conteúdo do modo rua'),
        ),
      );
      expect(
        find.text('conteúdo do modo rua'),
        shown ? findsOneWidget : findsNothing,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('sem conta, a aba não abre', (tester) async {
    await open(tester, guest, const Size(1200, 900));
    await tester.tap(find.text('Segurança'), warnIfMissed: false);
    await pumpLoading(tester);
    expect(find.text('conteúdo do modo rua'), findsNothing);
    expect(find.text('Tema'), findsOneWidget);
  });
}
