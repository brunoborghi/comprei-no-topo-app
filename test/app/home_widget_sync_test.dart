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
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Theme extends MockCubit<ThemeMode> implements ThemeCubit {}

class _Privacy extends MockCubit<bool> implements PrivacyCubit {}

class _A11y extends MockCubit<A11yState> implements A11yCubit {}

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
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<ThemeCubit>.value(value: theme),
          BlocProvider<PrivacyCubit>.value(value: privacy),
          BlocProvider<A11yCubit>.value(value: a11y),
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
    expect(methods().last, 'refresh');
    expect(calls, hasLength(4));
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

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
