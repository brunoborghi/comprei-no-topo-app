import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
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
        if (state.isAuthenticated && !state.isGuest) {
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
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: activeView,
        );
      },
    );
  }
}

class _CheckingGateScreen extends StatefulWidget {
  const _CheckingGateScreen({super.key});

  @override
  State<_CheckingGateScreen> createState() => _CheckingGateScreenState();
}

class _CheckingGateScreenState extends State<_CheckingGateScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _scaleAnim = Tween<double>(
      begin: 0.98,
      end: 1.04,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOutSine));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _pulseCtrl.stop();
      _pulseCtrl.value = 0;
    } else if (!_pulseCtrl.isAnimating) {
      _pulseCtrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final brandMark = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: c.primaryButtonBg.withValues(alpha: isDark ? 0.36 : 0.22),
            blurRadius: 32,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const CntBrandMark(size: 64),
    );

    return Scaffold(
      backgroundColor: c.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _AmbientAuthBackdrop(isDark: isDark, primary: c.primaryButtonBg),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (reduceMotion)
                    brandMark
                  else
                    ScaleTransition(scale: _scaleAnim, child: brandMark),
                  const SizedBox(height: 20),
                  Text(
                    'Comprei no Topo',
                    style: t.pageTitle.copyWith(
                      fontSize: 20,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: 156,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        minHeight: 3,
                        backgroundColor: c.primary.withValues(alpha: 0.16),
                        valueColor: AlwaysStoppedAnimation<Color>(c.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Preparando sua carteira...',
                    style: t.label.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SignInGateScreen extends StatelessWidget {
  const _SignInGateScreen({super.key, required this.isBusy, this.errorMessage});

  final bool isBusy;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width;
    final isSplit = width >= 768;

    return Scaffold(
      backgroundColor: c.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _AmbientAuthBackdrop(isDark: isDark, primary: c.primaryButtonBg),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isSplit ? 32 : 20,
                  vertical: isSplit ? 28 : 16,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isSplit ? 1080 : 460),
                  child: isSplit
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Expanded(
                              flex: 6,
                              child: _FintechHeroColumn(compact: false),
                            ),
                            const SizedBox(width: 32),
                            Expanded(
                              flex: 5,
                              child: _AuthActionCard(
                                isBusy: isBusy,
                                errorMessage: errorMessage,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _AuthActionCard(
                              isBusy: isBusy,
                              errorMessage: errorMessage,
                            ),
                            const SizedBox(height: 22),
                            const _FintechHeroColumn(compact: true),
                          ],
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

class _FintechHeroColumn extends StatelessWidget {
  const _FintechHeroColumn({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CntBrandMark(size: compact ? 38 : 44),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Comprei no Topo',
                  style: t.sectionTitle.copyWith(
                    fontSize: compact ? 17 : 19,
                    letterSpacing: -0.25,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: c.primary.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Text(
                    'CARTEIRA INTELIGENTE',
                    style: t.micro.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: c.accent,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: compact ? 18 : 26),
        Text(
          'Patrimônio, risco e proventos sob controle.',
          style: t.pageTitle.copyWith(
            fontSize: compact ? 24 : 34,
            height: 1.16,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Acompanhe B3, ações globais, FIIs e renda fixa com cotações ao vivo, Diagrama do Cerrado e inteligência artificial.',
          style: t.body.copyWith(
            fontSize: compact ? 13.5 : 15,
            height: 1.48,
            color: c.textSecondary,
          ),
        ),
        SizedBox(height: compact ? 18 : 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            _CapabilityPill(
              icon: LucideIcons.activity,
              label: 'Cotações ao vivo',
            ),
            _CapabilityPill(
              icon: LucideIcons.radar,
              label: 'Diagrama do Cerrado',
            ),
            _CapabilityPill(
              icon: LucideIcons.sparkles,
              label: 'Proventos & IA',
            ),
          ],
        ),
      ],
    );
  }
}


class _CapabilityPill extends StatelessWidget {
  const _CapabilityPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: c.accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: t.micro.copyWith(
              color: c.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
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

    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Acesse sua carteira',
            style: t.sectionTitle.copyWith(fontSize: 20),
          ),
          const SizedBox(height: 6),
          Text(
            'Entre com sua conta Google autorizada para sincronizar seus investimentos, proventos e alertas em tempo real.',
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.borderSubtle),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.shieldCheck, size: 16, color: c.positive),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Acesso protegido via Google • Dados sincronizados em nuvem',
                    style: t.micro.copyWith(
                      color: c.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleSignInButton extends StatelessWidget {
  const _GoogleSignInButton({required this.isBusy, required this.onTap});

  final bool isBusy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;

    return CntPressable(
      onTap: isBusy ? null : onTap,
      enabled: !isBusy,
      haptic: CntHapticLevel.medium,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isBusy
              ? c.primaryButtonBg.withValues(alpha: 0.72)
              : c.primaryButtonBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isBusy)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            else
              Container(
                width: 26,
                height: 26,
                padding: const EdgeInsets.all(4.5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SvgPicture.string(_googleMarkSvg, width: 16, height: 16),
              ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                isBusy ? 'Autenticando...' : 'Continuar com Google',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.bodySemiBold.copyWith(
                  color: c.primaryButtonFg,
                  fontSize: 14.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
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
                        CntPressable(
                          onTap: isBusy
                              ? null
                              : () => context.read<AuthBloc>().add(
                                  const AuthSignOutRequested(),
                                ),
                          enabled: !isBusy,
                          haptic: CntHapticLevel.light,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: c.borderStrong),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  LucideIcons.logOut,
                                  size: 16,
                                  color: c.textPrimary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Sair e trocar de conta',
                                  style: t.bodySemiBold,
                                ),
                              ],
                            ),
                          ),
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
