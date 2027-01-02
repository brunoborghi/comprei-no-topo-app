import 'dart:async';

import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/utils/startup_splash.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_web_refresh.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_art.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/analytics/landing_action.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_page.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_route.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_startup_loader.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_welcome_overlay.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Mandatory Login Gate & Allowlist Forbidden Screen aligned 1:1 with
/// `openspec/specs/auth-and-security/spec.md` (Zero Acesso Visitante).
class AuthLoginGate extends StatefulWidget {
  const AuthLoginGate({
    super.key,
    required this.child,
    this.showcase = const LandingShowcase.empty(),
    this.preferences,
    this.onEntered,
    this.onLandingAction,
  });

  final Widget child;

  /// As miniaturas da entrada.
  final LandingShowcase showcase;

  /// Guarda que este aparelho já teve um acesso. Sem ela, a entrada abre como na
  /// primeira visita.
  final DevicePreferences? preferences;

  /// A primeira tela da conta está à vista, já sem as boas-vindas por cima.
  final VoidCallback? onEntered;

  /// O que a pessoa fez na entrada, para a medição.
  final ValueChanged<LandingAction>? onLandingAction;

  @override
  State<AuthLoginGate> createState() => _AuthLoginGateState();
}

class _AuthLoginGateState extends State<AuthLoginGate> {
  bool _fromSignIn = false;
  bool _welcome = false;
  bool _skipped = false;
  int _welcomeRun = 0;

  /// Só marca onde começa a tela, para achar a primeira ação dela.
  final _workspace = FocusNode(
    debugLabel: 'Tela sob as boas-vindas',
    canRequestFocus: false,
    skipTraversal: true,
  );

  static bool _inside(AuthState state) =>
      state.isAuthenticated && !state.isForbidden && !state.isGuest;

  static bool _checking(AuthState state) =>
      state.status == AuthStatus.initial || state.status == AuthStatus.loading;

  @override
  void initState() {
    super.initState();
    // Na Web a abertura da página cobre esta conferência: um carregamento só.
    final state = context.read<AuthBloc>().state;
    if (_checking(state)) holdStartupSplash();
    if (_inside(state)) _remember();
  }

  void _remember() {
    final preferences = widget.preferences;
    if (preferences == null || preferences.returning) return;
    unawaited(preferences.markReturning());
  }

  @override
  void dispose() {
    _workspace.dispose();
    super.dispose();
  }

  void _endWelcome() {
    if (!mounted) return;
    setState(() => _welcome = false);
    _announceEntry();
    if (!_skipped) return;
    _skipped = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final policy = ReadingOrderTraversalPolicy();
      FocusNode? next(FocusNode from) =>
          policy.findFirstFocus(from, ignoreCurrentFocus: true);
      // A busca para em cada escopo, e as rotas ficam em escopos próprios.
      var from = _workspace;
      var first = next(from);
      while (first is FocusScopeNode && first != from) {
        from = first;
        first = next(from);
      }
      if (first != _workspace) first?.requestFocus();
    });
  }

  void _announceEntry() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || _welcome || !_inside(context.read<AuthBloc>().state)) {
      return;
    }
    widget.onEntered?.call();
  });

  static String? _firstName(AuthState state) {
    final name = state.session.profile.displayName.trim();
    if (name.isEmpty || name == 'Conta' || name.contains('@')) return null;
    return name.split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) {
        // Only a sign-in the person just made earns the greeting. A restored
        // session goes straight to the workspace.
        _fromSignIn =
            previous.status == AuthStatus.authenticating ||
            previous.status == AuthStatus.guest;
        if (_checking(previous) && !_checking(current)) releaseStartupSplash();
        return _inside(previous) != _inside(current);
      },
      listener: (context, state) {
        if (_inside(state)) _remember();
        final greet = _inside(state) && _fromSignIn && !reduceMotion;
        if (_inside(state) && !greet) _announceEntry();
        if (greet == _welcome) return;
        setState(() {
          _welcome = greet;
          _skipped = false;
          if (greet) _welcomeRun++;
        });
      },
      builder: (context, state) {
        final Widget activeView;
        if (_inside(state)) {
          activeView = KeyedSubtree(
            key: ValueKey<String>(
              'auth_authenticated_${state.session.profile.ownerId}',
            ),
            child: widget.child,
          );
        } else if (_checking(state)) {
          // Na Web a abertura da página fica por cima e já anima a marca.
          activeView = const CntStartupLoader(
            animateMark: !kIsWeb,
            key: ValueKey<String>('auth_checking'),
          );
        } else if (state.isForbidden) {
          activeView = _ForbiddenGateScreen(
            key: const ValueKey<String>('auth_forbidden'),
            email: state.session.forbiddenEmail,
            reason:
                state.session.forbiddenReason ??
                state.errorMessage ??
                CntFailureCopy.noAccess,
            isBusy: state.isBusy,
          );
        } else {
          // A entrada mantém a mesma árvore durante o acesso: remontada, ela
          // perderia a posição da rolagem. Nessa hora, puxar não atualiza.
          activeView = LandingRoute(
            key: const ValueKey<String>('auth_sign_in'),
            child: CntWebRefresh(
              onRefresh: state.isBusy ? () async {} : null,
              child: LandingPage(
                isBusy: state.status == AuthStatus.authenticating,
                errorMessage: state.errorMessage,
                showcase: widget.showcase,
                returning: widget.preferences?.returning ?? false,
                onAction: widget.onLandingAction,
              ),
            ),
          );
        }

        final gate = AnimatedSwitcher(
          duration: !state.isAuthenticated || state.isForbidden
              ? Duration.zero
              : CntMotion.of(context).slow,
          switchInCurve: CntMotion.enter,
          switchOutCurve: CntMotion.exit.flipped,
          child:
              (state.isAuthenticated && !state.isForbidden) ||
                  state.isBusy ||
                  activeView is LandingRoute
              ? activeView
              : CntWebRefresh(key: activeView.key, child: activeView),
        );
        // Sempre a mesma pilha: a tela não é remontada quando as boas-vindas
        // entram e saem.
        return Stack(
          fit: StackFit.expand,
          children: [
            Focus.withExternalFocusNode(
              focusNode: _workspace,
              includeSemantics: false,
              child: gate,
            ),
            if (_welcome)
              AuthWelcomeOverlay(
                key: ValueKey<int>(_welcomeRun),
                firstName: _firstName(state),
                onSkip: () => _skipped = true,
                onDone: _endWelcome,
              ),
          ],
        );
      },
    );
  }
}

/// A conta entrou no Google e não está na lista de acesso.
class _ForbiddenGateScreen extends StatelessWidget {
  const _ForbiddenGateScreen({
    super.key,
    required this.email,
    required this.reason,
    required this.isBusy,
  });

  final String? email;
  final String reason;
  final bool isBusy;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.cnt.canvas,
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(CntSpace.x4),
          child: CntStateLayout(
            size: CntStateSize.page,
            title: 'Acesso restrito',
            message: reason,
            icon: CntIcons.info,
            scene: CntPinScene.paciencia,
            detail: switch (email) {
              final email? when email.isNotEmpty => CntBadge(email),
              _ => null,
            },
            actions: [
              CntButton.secondary(
                label: 'Entrar com outra conta',
                loading: isBusy,
                onPressed: () =>
                    context.read<AuthBloc>().add(const AuthSignOutRequested()),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
