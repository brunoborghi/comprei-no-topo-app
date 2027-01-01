import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/analytics/analytics_gate.dart';
import 'package:comprei_no_topo_app/core/analytics/cnt_event.dart';
import 'package:comprei_no_topo_app/core/analytics/recording_analytics.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

final _guest = AuthState(
  status: AuthStatus.guest,
  session: AuthSessionEntity.guest(),
);
final _leaving = _guest.copyWith(status: AuthStatus.loading);
final _forbidden = AuthState(
  status: AuthStatus.forbidden,
  session: AuthSessionEntity.forbidden(email: null, reason: 'sem acesso'),
);

AuthState _account(String owner, {bool measured = true}) => AuthState(
  status: AuthStatus.authenticated,
  session: AuthSessionEntity(
    mode: AuthSessionMode.authenticated,
    profile: UserProfileEntity.guest().copyWith(
      ownerId: owner,
      isGuest: false,
      analyticsEnabled: measured,
    ),
  ),
);

void main() {
  late StreamController<AuthState> states;
  late RecordingAnalytics analytics;

  AnalyticsGate open([AuthState? initial]) {
    final auth = _Auth();
    states = StreamController<AuthState>.broadcast(sync: true);
    whenListen(
      auth,
      states.stream,
      initialState: initial ?? AuthState.initial(),
    );
    analytics = RecordingAnalytics();
    final gate = AnalyticsGate(analytics, auth);
    addTearDown(gate.close);
    addTearDown(states.close);
    return gate;
  }

  // A linha "ANALYTICS desligado" é a NoopAnalytics, em
  // test/core/analytics/firebase_analytics_sink_test.dart.
  for (final (name, state, on, user) in <(String, AuthState, bool, String?)>[
    ('conferindo a sessão', AuthState.initial(), false, null),
    ('sem login', _guest, true, null),
    (
      'entrando',
      _guest.copyWith(status: AuthStatus.authenticating),
      true,
      null,
    ),
    ('conta com a chave ligada', _account('a'), true, 'a'),
    (
      'conta com a chave desligada',
      _account('a', measured: false),
      false,
      null,
    ),
    ('acesso restrito', _forbidden, true, null),
  ]) {
    test('$name: coleta $on, conta $user', () {
      open(state);
      expect(analytics.enabled, on);
      expect(analytics.userId, user);
    });
  }

  test('desligar a chave para na hora e tira a identidade', () {
    open(_account('a'));
    analytics
      ..userProperty(CntUserProperty.theme, 'dark')
      ..log(CntEvents.analyticsOptOut());
    states.add(_account('a', measured: false));
    analytics.log(CntEvents.logout());
    expect(analytics.events, [CntEvents.analyticsOptOut()]);
    expect(analytics.userId, isNull);
    expect(analytics.properties, isEmpty);
    states.add(_account('a'));
    expect(analytics.enabled, isTrue);
    expect(analytics.userId, 'a');
  });

  test('sair limpa a identidade e as propriedades', () {
    open(_account('a'));
    analytics.userProperty(CntUserProperty.theme, 'dark');
    states.add(_leaving);
    expect(analytics.enabled, isFalse);
    expect(analytics.userId, isNull);
    expect(analytics.properties, isEmpty);
    states.add(_guest);
    analytics.log(CntEvents.logout());
    expect(analytics.sent.single.userId, isNull);
  });

  for (final between in [true, false]) {
    test('trocar de conta muda o user_id antes do primeiro evento, '
        'com saída no meio=$between', () {
      open(_account('a'));
      analytics
        ..userProperty(CntUserProperty.theme, 'dark')
        ..log(CntEvents.logout());
      // O primeiro evento da conta nova sai assim que a tela a recebe.
      states.stream.listen((state) {
        if (state.isAuthenticated) {
          analytics.log(CntEvents.classTargetsSaved());
        }
      });
      if (between) states.add(_guest);
      states.add(_account('b'));
      expect(analytics.sent, [
        (userId: 'a', event: CntEvents.logout()),
        (userId: 'b', event: CntEvents.classTargetsSaved()),
      ]);
      expect(analytics.properties, isEmpty);
    });
  }

  test('outra preferência da mesma conta não mexe na medição', () {
    open(_account('a'));
    analytics.userProperty(CntUserProperty.theme, 'light');
    states.add(_account('a').copyWith(preferenceStatus: 'saving'));
    expect(analytics.properties, {CntUserProperty.theme: 'light'});
  });

  test('fechado, não segue mais a sessão', () async {
    final gate = open(_guest);
    await gate.close();
    states.add(_account('a'));
    expect(analytics.userId, isNull);
  });
}
