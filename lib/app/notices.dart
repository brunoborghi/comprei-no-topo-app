import 'dart:async';

import 'package:comprei_no_topo_app/app/auth_profile_sync.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/notices_bloc.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/push_cubit.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/widgets/notices_inbox.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// O endereço da caixa de avisos, usado também pela notificação da Web.
const noticesPath = '/avisos';

/// A caixa é um painel: o endereço abre a Visão geral com ela por cima.
final noticesOverview = Uri(
  path: AppDestination.visaoGeral.path,
  queryParameters: {'painel': 'avisos'},
).toString();

/// O navegador em que a caixa está aberta. Outra sessão cria outro.
NavigatorState? _openIn;

/// Abre a caixa sobre a tela atual, uma vez só.
Future<void> openNotices(BuildContext context) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  if (_openIn == navigator && navigator.mounted) return;
  _openIn = navigator;
  try {
    await showNoticesInbox(context);
  } finally {
    if (_openIn == navigator) _openIn = null;
  }
}

/// Segue a sessão, a volta ao app e o toque na notificação.
class AppNotices extends StatefulWidget {
  const AppNotices({
    super.key,
    required this.router,
    required this.taps,
    required this.child,
  });

  final GoRouter router;
  final Stream<void> taps;
  final Widget child;

  @override
  State<AppNotices> createState() => _AppNoticesState();
}

class _AppNoticesState extends State<AppNotices> {
  late final StreamSubscription<void> _taps;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Sem serviço de mensagens, o app segue sem o toque.
    _taps = widget.taps.listen((_) => _open(), onError: (Object _) {});
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(context.read<PushCubit>().refresh()),
    );
  }

  @override
  void dispose() {
    unawaited(_taps.cancel());
    _lifecycle.dispose();
    super.dispose();
  }

  void _open() {
    final screen = widget.router.routerDelegate.navigatorKey.currentContext;
    if (screen == null) {
      // Ainda entrando: o endereço espera a sessão.
      widget.router.go(noticesPath);
    } else {
      unawaited(openNotices(screen));
    }
  }

  @override
  Widget build(BuildContext context) => BlocListener<AuthBloc, AuthState>(
    listenWhen: (previous, current) =>
        shouldHydrateAuthenticatedProfile(previous, current) ||
        previous.isAuthenticated && !current.isAuthenticated,
    listener: (context, state) {
      final notices = context.read<NoticesBloc>();
      final push = context.read<PushCubit>();
      if (state.isAuthenticated) {
        final owner = state.session.profile.ownerId;
        notices.add(NoticesRequested(owner));
        unawaited(push.sessionStarted(owner));
      } else {
        notices.add(const NoticesRequested(null));
        push.sessionEnded();
      }
    },
    child: widget.child,
  );
}

/// Abre a caixa quando a tela chega por [noticesPath] e limpa o endereço, para
/// que recarregar a página não a abra de novo.
class AppNoticesLink extends StatefulWidget {
  const AppNoticesLink({super.key, required this.open, required this.child});

  final bool open;
  final Widget child;

  @override
  State<AppNoticesLink> createState() => _AppNoticesLinkState();
}

class _AppNoticesLinkState extends State<AppNoticesLink> {
  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(AppNoticesLink oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.open) _follow();
  }

  void _follow() {
    if (!widget.open) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.go(AppDestination.visaoGeral.path);
      unawaited(openNotices(context));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
