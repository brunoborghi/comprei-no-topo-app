import 'package:comprei_no_topo_app/core/widgets/cnt_web_refresh.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_summit_panel.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

const String _googleMarkSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
  <path fill="#4285F4" d="M23.49 12.27c0-.79-.07-1.54-.2-2.27H12v4.3h6.45a5.52 5.52 0 0 1-2.39 3.62v3h3.87c2.26-2.08 3.56-5.15 3.56-8.65z"/>
  <path fill="#34A853" d="M12 24c3.24 0 5.95-1.07 7.93-2.91l-3.87-3c-1.07.72-2.45 1.15-4.06 1.15-3.12 0-5.77-2.11-6.72-4.95H1.28v3.1A12 12 0 0 0 12 24z"/>
  <path fill="#FBBC05" d="M5.28 14.29A7.2 7.2 0 0 1 4.9 12c0-.79.14-1.57.38-2.29v-3.1H1.28A12 12 0 0 0 0 12c0 1.94.46 3.77 1.28 5.39l4-3.1z"/>
  <path fill="#EA4335" d="M12 4.75c1.76 0 3.34.61 4.59 1.8l3.44-3.44C17.95 1.19 15.24 0 12 0A12 12 0 0 0 1.28 6.61l4 3.1c.95-2.84 3.6-4.96 6.72-4.96z"/>
</svg>
''';

/// Mandatory Login Gate & Allowlist Forbidden Screen aligned 1:1 with
/// `openspec/specs/auth-and-security/spec.md` (Zero Acesso Visitante).
class AuthLoginGate extends StatelessWidget {
  const AuthLoginGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final Widget activeView;
        if (state.isAuthenticated && !state.isForbidden && !state.isGuest) {
          activeView = KeyedSubtree(
            key: const ValueKey<String>('auth_authenticated'),
            child: child,
          );
        } else if (state.status == AuthStatus.initial ||
            state.status == AuthStatus.loading) {
          activeView = const _CheckingGateScreen(
            key: ValueKey<String>('auth_checking'),
          );
        } else if (state.isForbidden) {
          activeView = _ForbiddenGateScreen(
            key: const ValueKey<String>('auth_forbidden'),
            email: state.session.forbiddenEmail,
            reason: state.session.forbiddenReason ?? state.errorMessage ?? 'Esta conta Google não está autorizada a acessar esta carteira.',
            isBusy: state.isBusy,
          );
        } else {
          activeView = _SignInGateScreen(
            key: const ValueKey<String>('auth_sign_in'),
            isBusy: state.status == AuthStatus.authenticating,
            errorMessage: state.errorMessage,
          );
        }

        return AnimatedSwitcher(
          duration: reduceMotion || !state.isAuthenticated || state.isForbidden
              ? Duration.zero
              : const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: (state.isAuthenticated && !state.isForbidden) || state.isBusy
              ? activeView
              : CntWebRefresh(key: activeView.key, child: activeView),
        );
      },
    );
  }
}

class _CheckingGateScreen extends StatelessWidget {
  const _CheckingGateScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.cnt.canvas,
    body: SafeArea(
      child: Column(
        children: [
          const CntTopProgress(label: 'Verificando sua sessão'),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CntBrandMark(size: 54),
                      const SizedBox(height: 16),
                      Text('Comprei no Topo', style: context.cntText.pageTitle),
                      const SizedBox(height: 12),
                      Text(
                        'Preparando sua carteira...',
                        style: context.cntText.label,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SignInGateScreen extends StatelessWidget {
  const _SignInGateScreen({super.key, required this.isBusy, this.errorMessage});

  final bool isBusy;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Scaffold(
      backgroundColor: c.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final split =
                width >= 768 &&
                MediaQuery.textScalerOf(context).scale(16) <= 22;
            final compact = height < 680;
            final inset = split ? (width >= 1100 ? 36.0 : 22.0) : 20.0;
            final welcome = _WelcomeLandscape(
              split: split,
              short: compact,
              height: height,
            );
            final signIn = _AuthActionCard(
              isBusy: isBusy,
              errorMessage: errorMessage,
            );
            return Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: inset,
                      vertical: compact ? 14 : inset,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: split ? 1320 : 510),
                      child: split
                          ? Row(
                              children: [
                                Expanded(flex: 11, child: welcome),
                                Expanded(
                                  flex: 9,
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: width >= 1100 ? 56 : 24,
                                    ),
                                    child: Center(
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 368,
                                        ),
                                        child: signIn,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                welcome,
                                SizedBox(height: compact ? 22 : 36),
                                signIn,
                              ],
                            ),
                    ),
                  ),
                ),
                if (isBusy)
                  const Align(
                    alignment: Alignment.topCenter,
                    child: CntTopProgress(label: 'Autenticando'),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WelcomeLandscape extends StatelessWidget {
  const _WelcomeLandscape({
    required this.split,
    required this.short,
    required this.height,
  });
  final bool split;
  final bool short;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final wide = split && MediaQuery.sizeOf(context).width >= 1100;
    final inset = wide
        ? 48.0
        : split
        ? 28.0
        : 20.0;
    final sceneHeight = split
        ? (height * .36).clamp(190.0, 355.0)
        : (height * .176).clamp(72.0, 156.0);
    return CntSummitPanel(
      sceneHeight: sceneHeight,
      child: Padding(
        padding: EdgeInsets.fromLTRB(inset, inset, inset, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CntBrandMark(size: split ? 40 : 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Comprei no Topo',
                    style: t.sectionTitle.copyWith(
                      fontSize: split ? 19 : 16,
                      letterSpacing: -.4,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: split ? (short ? 32 : 60) : 22),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 530),
              child: Text(
                'Patrimônio, risco e proventos sob controle.',
                style: t.pageTitle.copyWith(
                  fontSize: wide
                      ? 46
                      : split
                      ? 34
                      : 26,
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                  letterSpacing: wide ? -1.8 : -.8,
                ),
              ),
            ),
            if (split) ...[
              const SizedBox(height: 18),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Text(
                  'Veja como sua carteira evoluiu, de onde vem sua renda e quanto falta para atingir suas metas.',
                  style: t.body.copyWith(
                    fontSize: 16,
                    height: 1.5,
                    color: c.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AuthActionCard extends StatelessWidget {
  const _AuthActionCard({required this.isBusy, this.errorMessage});

  final bool isBusy;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Acesse sua carteira',
          style: t.pageTitle.copyWith(
            fontSize: 28,
            height: 1.15,
            letterSpacing: -.8,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Entre com o Google para consultar suas posições, acompanhar proventos e revisar alertas.',
          style: t.body.copyWith(color: c.textSecondary, height: 1.45),
        ),
        if (errorMessage != null && errorMessage!.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.negativeSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.negative.withValues(alpha: 0.35)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(LucideIcons.circleAlert, size: 16, color: c.negative),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    errorMessage!,
                    style: t.micro.copyWith(color: c.negative),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 22),
        _GoogleSignInButton(
          isBusy: isBusy,
          onTap: () => context.read<AuthBloc>().add(
            const AuthSignInWithGoogleRequested(),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.shieldCheck, size: 15, color: c.textSecondary),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                'Acesso restrito a contas autorizadas',
                style: t.micro.copyWith(color: c.textSecondary, height: 1.35),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GoogleSignInButton extends StatelessWidget {
  const _GoogleSignInButton({required this.isBusy, required this.onTap});

  final bool isBusy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(44, 50))),
    onPressed: isBusy
        ? null
        : () {
            CntHaptics.trigger(CntHapticLevel.medium);
            onTap();
          },
    icon: Container(
      width: 26,
      height: 26,
      padding: const EdgeInsets.all(4.5),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: CntRadius.controls,
      ),
      child: SvgPicture.string(_googleMarkSvg, width: 16, height: 16),
    ),
    label: Text(
      isBusy ? 'Autenticando...' : 'Continuar com Google',
      textAlign: TextAlign.center,
    ),
  );
}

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
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: c.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _AmbientAuthBackdrop(isDark: isDark, primary: c.negative),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: c.negative.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: c.negativeSoft,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: c.negative.withValues(alpha: 0.30),
                                ),
                              ),
                              child: Icon(
                                LucideIcons.shieldAlert,
                                color: c.negative,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Acesso Restrito',
                                    style: t.sectionTitle.copyWith(
                                      fontSize: 19,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Comprei no Topo',
                                    style: t.micro.copyWith(
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (email != null && email!.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: c.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: c.borderSubtle),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  LucideIcons.mail,
                                  size: 14,
                                  color: c.textSecondary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    email!,
                                    style: t.label.copyWith(
                                      color: c.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Text(
                          reason,
                          style: t.body.copyWith(
                            color: c.textSecondary,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 22),
                        OutlinedButton.icon(
                          onPressed: isBusy
                              ? null
                              : () {
                                  CntHaptics.light();
                                  context.read<AuthBloc>().add(
                                    const AuthSignOutRequested(),
                                  );
                                },
                          icon: const Icon(LucideIcons.logOut),
                          label: const Text('Sair e trocar de conta'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientAuthBackdrop extends StatelessWidget {
  const _AmbientAuthBackdrop({required this.isDark, required this.primary});

  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.45),
            radius: 1.05,
            colors: [
              primary.withValues(alpha: isDark ? 0.20 : 0.11),
              primary.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}
