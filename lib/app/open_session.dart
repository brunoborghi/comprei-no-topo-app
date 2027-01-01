import 'dart:async';

import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Segue a sessão aberta: a conta autenticada **e** o portão do modo rua aberto.
/// A entrada e o desbloqueio chamam [onOpened]. A saída e o bloqueio, [onClosed].
class OpenSessionListener extends StatefulWidget {
  const OpenSessionListener({
    super.key,
    required this.onOpened,
    required this.onClosed,
    required this.child,
  });

  final void Function(BuildContext context, String ownerId) onOpened;

  /// [ownerId] é o titular que deixou de estar aberto.
  final void Function(BuildContext context, String ownerId) onClosed;
  final Widget child;

  @override
  State<OpenSessionListener> createState() => _OpenSessionListenerState();
}

class _OpenSessionListenerState extends State<OpenSessionListener> {
  late final AuthBloc _auth = context.read<AuthBloc>();
  late final StreetCubit _street = context.read<StreetCubit>();
  late final List<StreamSubscription<Object?>> _changes;
  String? _open;

  @override
  void initState() {
    super.initState();
    _changes = [
      _auth.stream.listen((_) => _follow()),
      _street.stream.listen((_) => _follow()),
    ];
    _follow();
  }

  @override
  void dispose() {
    for (final change in _changes) {
      unawaited(change.cancel());
    }
    super.dispose();
  }

  void _follow() {
    if (!mounted) return;
    final auth = _auth.state;
    final now = auth.isAuthenticated && _street.state.status.isOpen
        ? auth.session.profile.ownerId
        : null;
    final before = _open;
    if (now == before) return;
    _open = now;
    if (before != null) widget.onClosed(context, before);
    if (now != null) widget.onOpened(context, now);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Carrega a carteira e os alertas com a sessão aberta e os limpa quando ela
/// fecha.
class AppOpenSession extends StatelessWidget {
  const AppOpenSession({
    super.key,
    required this.access,
    required this.messenger,
    required this.child,
  });

  final SessionAccess access;
  final GlobalKey<ScaffoldMessengerState> messenger;
  final Widget child;

  @override
  Widget build(BuildContext context) => OpenSessionListener(
    onOpened: (context, owner) {
      context.read<PortfolioBloc>().add(
        PortfolioSubscriptionRequested(ownerId: owner, isAuthenticated: true),
      );
      context.read<PriceAlertsBloc>().add(
        PriceAlertsSubscriptionRequested(ownerId: owner, isAuthenticated: true),
      );
    },
    onClosed: (context, owner) {
      // Um aviso à vista pode citar a carteira e passaria à tela de bloqueio.
      messenger.currentState
        ?..clearSnackBars()
        ..removeCurrentSnackBar();
      renewAccess(access, owner);
      context.read<PriceAlertsBloc>().add(
        const PriceAlertsSubscriptionRequested(
          ownerId: 'guest',
          isAuthenticated: false,
        ),
      );
      context.read<PortfolioBloc>().add(
        const PortfolioSubscriptionRequested(
          ownerId: 'guest',
          isAuthenticated: false,
          clearOnly: true,
        ),
      );
    },
    child: child,
  );
}

/// Cancela as requisições em curso e recusa as respostas atrasadas, sem
/// encerrar a conta: a aprovação de `/api/auth/me` continua valendo para ela.
/// Depois da saída ou de uma revogação não há o que manter.
void renewAccess(SessionAccess access, String owner) {
  if (!access.allows(owner, access.generation)) return;
  access.invalidate();
  access.approve(owner, access.begin(owner));
}
