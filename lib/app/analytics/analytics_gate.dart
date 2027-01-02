import 'dart:async';

import 'package:comprei_no_topo_app/core/analytics/analytics.dart';
import 'package:comprei_no_topo_app/core/analytics/cnt_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';

/// Liga e desliga a medição conforme a sessão e a chave da conta, e diz de quem
/// ela é. Num build sem `ANALYTICS=on`, [Analytics] não faz nada e este também não.
///
/// Abra antes do primeiro evento de [AuthBloc], para receber a troca de conta
/// antes das telas.
final class AnalyticsGate {
  AnalyticsGate(this._analytics, AuthBloc auth) {
    _follow(auth.state);
    _session = auth.stream.listen(_follow);
  }

  final Analytics _analytics;
  late final StreamSubscription<AuthState> _session;
  ({bool on, String? user})? _last;

  Future<void> close() => _session.cancel();

  void _follow(AuthState state) {
    final next = _decide(state);
    if (next == _last) return;
    _last = next;
    // A conta anterior sai antes de qualquer envio da próxima. Vem antes de
    // desligar, porque o SDK desligado não apaga nada.
    unawaited(_analytics.identify(null));
    for (final property in CntUserProperty.values) {
      _analytics.userProperty(property, null);
    }
    if (next.user case final user?) unawaited(_analytics.identify(user));
    unawaited(_analytics.setEnabled(next.on));
  }

  static ({bool on, String? user}) _decide(AuthState state) {
    // Ainda não se sabe de quem é a sessão, nem se a pessoa desligou a chave.
    if (state.status == AuthStatus.initial ||
        state.status == AuthStatus.loading) {
      return (on: false, user: null);
    }
    if (!state.isAuthenticated || state.isForbidden) {
      return (on: true, user: null);
    }
    final profile = state.session.profile;
    return profile.analyticsEnabled
        ? (on: true, user: profile.ownerId)
        : (on: false, user: null);
  }
}
