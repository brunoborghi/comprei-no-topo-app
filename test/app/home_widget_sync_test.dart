import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/home_widget_sync.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_state_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Theme extends MockCubit<ThemeMode> implements ThemeCubit {}

class _Privacy extends MockCubit<bool> implements PrivacyCubit {}

class _A11y extends MockCubit<A11yState> implements A11yCubit {}

class _Street extends MockCubit<StreetStateView> implements StreetCubit {}

StreetStateView _street(
  bool enabled, {
  StreetState state = StreetState.home,
  bool loadFailed = false,
}) => StreetStateView(
  street: enabled ? state : StreetState.off,
  account: StreetAccount(settings: StreetSettings(enabled: enabled)),
  loadFailed: loadFailed,
);

void main() {
  const channel = AppHomeWidgetSync.channel;
  final signedOut = AuthState.initial();
  final signedIn = AuthState(
    status: AuthStatus.authenticated,
    session: AuthSessionEntity(
      mode: AuthSessionMode.authenticated,
      profile: UserProfileEntity(
        ownerId: 'uid_42',
        displayName: 'Teste',
        email: 'teste@example.com',
        initials: 'TE',
        theme: AppThemePreference.dark,
        density: AppDensityPreference.confortavel,
        startMasked: false,
        textScale: 100,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
      hasExistingCloudProfile: true,
    ),
  );

  late List<MethodCall> calls;
  var opened = 0;

  Future<void> pump(
    WidgetTester tester, {
    required AuthState auth,
    Stream<AuthState> changes = const Stream.empty(),
    Stream<bool> masked = const Stream.empty(),
    StreetStateView street = const StreetStateView(),
    Stream<StreetStateView> streets = const Stream.empty(),
  }) async {
    calls = [];
    opened = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      return null;
    });
    final authBloc = _Auth();
    final theme = _Theme();
    final privacy = _Privacy();
    final a11y = _A11y();
    final streetCubit = _Street();
    whenListen(streetCubit, streets, initialState: street);
    whenListen(authBloc, changes, initialState: auth);
    whenListen(
      theme,
      const Stream<ThemeMode>.empty(),
      initialState: ThemeMode.light,
    );
    whenListen(privacy, masked, initialState: false);
    whenListen(
      a11y,
      const Stream<A11yState>.empty(),
      initialState: const A11yState(highContrast: true),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        key: UniqueKey(),
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<ThemeCubit>.value(value: theme),
          BlocProvider<PrivacyCubit>.value(value: privacy),
          BlocProvider<A11yCubit>.value(value: a11y),
          BlocProvider<StreetCubit>.value(value: streetCubit),
        ],
        child: AppHomeWidgetSync(
          onOpenOverview: () => opened++,
          child: const SizedBox(),
        ),
      ),
    );
    await tester.pump();
  }

  List<String> methods() => [for (final call in calls) call.method];

  testWidgets(
    'envia a aparência ao abrir e só atualiza com a conta conectada',
    (tester) async {
      await pump(
        tester,
        auth: signedOut,
        changes: Stream.fromIterable([signedIn, signedOut]),
      );
      expect(methods(), ['look', 'refresh', 'clear']);
      expect(calls.first.arguments, {
        'light': true,
        'highContrast': true,
        'masked': false,
      });
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('valores ocultos chegam ao widget e a volta ao app atualiza', (
    tester,
  ) async {
    await pump(tester, auth: signedIn, masked: Stream.value(true));
    expect(methods(), ['look', 'refresh', 'look']);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(methods(), ['look', 'refresh', 'look', 'look', 'refresh']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  List<Object?> locks() => [
    for (final call in calls)
      if (call.method == 'look') (call.arguments as Map)['locked'],
  ];

  testWidgets(
    'o modo rua chega ao widget só quando muda na conta, em casa ou na rua',
    (tester) async {
      await pump(
        tester,
        auth: signedIn,
        streets: Stream.fromIterable([
          _street(false),
          _street(true),
          _street(true, state: const StreetState.locked(StreetReason.street)),
          _street(true, state: StreetState.unlocked),
          _street(false),
        ]),
      );
      expect(locks(), [null, false, true, false]);
      // Sem a conta lida, a chave nem vai: o widget mantém o que tem.
      expect((calls.first.arguments as Map).containsKey('locked'), isFalse);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('a cópia do aparelho bloqueia o widget e não o desbloqueia', (
    tester,
  ) async {
    await pump(tester, auth: signedIn, street: _street(true));
    expect(locks(), [true]);
    await pump(tester, auth: signedIn, street: _street(true, loadFailed: true));
    expect(locks(), [true]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets(
    'com a leitura da conta em falta, uma cópia desligada não diz nada',
    (tester) async {
      await pump(
        tester,
        auth: signedIn,
        street: _street(false, loadFailed: true),
      );
      expect(locks(), [null]);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'sair da conta não desbloqueia, e a volta ao app reenvia o modo',
    (tester) async {
      await pump(
        tester,
        auth: signedIn,
        street: _street(true),
        streets: Stream.value(const StreetStateView()),
      );
      expect(locks(), [true, null]);
      await pump(tester, auth: signedIn, street: _street(false));
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(locks(), [false, false]);
      expect(methods().last, 'refresh');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('o toque no widget abre a Visão geral', (tester) async {
    await pump(tester, auth: signedIn);
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      channel.name,
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('openOverview'),
      ),
      (_) {},
    );
    expect(opened, 1);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('no iPhone não envia nada', (tester) async {
    await pump(tester, auth: signedIn);
    expect(calls, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
