import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/settings_sync.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Settings extends MockCubit<SettingsState> implements SettingsCubit {}

AuthState _signedIn(String owner) => AuthState(
  status: AuthStatus.authenticated,
  session: AuthSessionEntity(
    mode: AuthSessionMode.authenticated,
    profile: UserProfileEntity.guest().copyWith(ownerId: owner),
  ),
);

void main() {
  testWidgets('segue a conta validada e o primeiro plano, sem travar a tela', (
    tester,
  ) async {
    final auth = _Auth();
    final settings = _Settings();
    final accounts = StreamController<AuthState>();
    addTearDown(accounts.close);
    whenListen(auth, accounts.stream, initialState: AuthState.initial());
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<SettingsCubit>.value(value: settings),
        ],
        child: const AppSettingsSync(
          child: Text('tela', textDirection: TextDirection.ltr),
        ),
      ),
    );
    expect(find.text('tela'), findsOneWidget);
    verifyNever(() => settings.signedIn(any()));

    accounts.add(_signedIn('u1'));
    await tester.pump();
    accounts.add(_signedIn('u2'));
    await tester.pump();
    verifyInOrder([
      () => settings.signedIn('u1'),
      () => settings.signedIn('u2'),
    ]);

    clearInteractions(settings);
    accounts.add(AuthState.initial());
    await tester.pump();
    verify(settings.signedOut).called(1);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    verifyInOrder([
      () => settings.setForeground(false),
      () => settings.setForeground(true),
    ]);
  });
}
