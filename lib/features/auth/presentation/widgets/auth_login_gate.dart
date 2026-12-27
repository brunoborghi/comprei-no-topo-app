import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_web_refresh.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_startup_loader.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_chart.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_welcome_overlay.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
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
class AuthLoginGate extends StatefulWidget {
  const AuthLoginGate({super.key, required this.child});

  final Widget child;

  @override
  State<AuthLoginGate> createState() => _AuthLoginGateState();
}

class _AuthLoginGateState extends State<AuthLoginGate> {
  bool _fromSignIn = false;
  bool _welcome = false;
  int _welcomeRun = 0;

  static bool _inside(AuthState state) =>
      state.isAuthenticated && !state.isForbidden && !state.isGuest;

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
        return _inside(previous) != _inside(current);
      },
      listener: (context, state) {
        final greet = _inside(state) && _fromSignIn && !reduceMotion;
        if (greet == _welcome) return;
        setState(() {
          _welcome = greet;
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
        } else if (state.status == AuthStatus.initial ||
            state.status == AuthStatus.loading) {
          // The web preloader already draws the mark before Flutter starts.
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
          activeView = _SignInGateScreen(
            key: const ValueKey<String>('auth_sign_in'),
            isBusy: state.status == AuthStatus.authenticating,
            errorMessage: state.errorMessage,
          );
        }

        final gate = AnimatedSwitcher(
          duration: reduceMotion || !state.isAuthenticated || state.isForbidden
              ? Duration.zero
              : const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: (state.isAuthenticated && !state.isForbidden) || state.isBusy
              ? activeView
              : CntWebRefresh(key: activeView.key, child: activeView),
        );
        if (!_welcome) return gate;
        return Stack(
          fit: StackFit.expand,
          children: [
            gate,
            AuthWelcomeOverlay(
              key: ValueKey<int>(_welcomeRun),
              firstName: _firstName(state),
              onDone: () {
                if (mounted) setState(() => _welcome = false);
              },
            ),
          ],
        );
      },
    );
  }
}

enum _GateSize { phone, tablet, desktop }

class _SignInGateScreen extends StatefulWidget {
  const _SignInGateScreen({super.key, required this.isBusy, this.errorMessage});

  final bool isBusy;
  final String? errorMessage;

  @override
  State<_SignInGateScreen> createState() => _SignInGateScreenState();
}

class _SignInGateScreenState extends State<_SignInGateScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  late final String _greeting = authGreeting(DateTime.now());

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else if (_intro.status == AnimationStatus.dismissed) {
      _intro.forward();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final viewport = MediaQuery.sizeOf(context);
    final size = viewport.width < 768
        ? _GateSize.phone
        : viewport.width < 1200
        ? _GateSize.tablet
        : _GateSize.desktop;

    final access = _AccessPanel(
      greeting: _greeting,
      isBusy: widget.isBusy,
      errorMessage: widget.errorMessage,
    );

    return Scaffold(
      backgroundColor: c.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (size == _GateSize.phone)
            _phone(context, access)
          else
            _split(context, access, viewport, size),
          if (widget.isBusy)
            const SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: CntTopProgress(label: 'Autenticando'),
              ),
            ),
        ],
      ),
    );
  }

  /// Graphite scene on the left, access on the content canvas.
  Widget _split(
    BuildContext context,
    Widget access,
    Size viewport,
    _GateSize size,
  ) {
    final c = context.cnt;
    final desktop = size == _GateSize.desktop;
    final accessWidth = (viewport.width * .42).clamp(336.0, 560.0);
    final gutter = desktop ? 56.0 : 28.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ColoredBox(
            color: c.graphite.chrome,
            child: SafeArea(
              right: false,
              child: _FillOrScroll(
                padding: EdgeInsets.symmetric(vertical: gutter),
                child: _HeroCopy(
                  intro: _intro,
                  size: size,
                  gutter: gutter,
                  showFeatures: true,
                  wideFeatures: viewport.width - accessWidth >= 720,
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: accessWidth,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.canvas,
              border: BorderDirectional(
                start: BorderSide(color: c.borderSubtle),
              ),
            ),
            child: SafeArea(
              left: false,
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: desktop ? 48 : 28,
                    vertical: 32,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: AuthRise(
                      animation: _intro,
                      from: .04,
                      to: .34,
                      child: access,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The scene fills the screen; access rests on a sheet at the thumb. The
  /// sheet is measured first, so the Google action never leaves the viewport.
  Widget _phone(BuildContext context, Widget access) {
    final c = context.cnt;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return ColoredBox(
      color: c.graphite.chrome,
      child: CustomMultiChildLayout(
        delegate: _PhoneStack(),
        children: [
          LayoutId(
            id: _PhoneSlot.hero,
            child: SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, box) {
                  // Drop the least important copy first on short screens.
                  // The chart keeps its share; the pin is the point.
                  final room = box.maxHeight - 114 - 96;
                  final headline = room >= 118 * textScale;
                  final lead = room >= 210 * textScale;
                  final features = room >= 316 * textScale;
                  return SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 16, 0, 24),
                          child: _HeroCopy(
                            intro: _intro,
                            size: _GateSize.phone,
                            gutter: 20,
                            showHeadline: headline,
                            showLead: lead,
                            showFeatures: features,
                            wideFeatures: false,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          LayoutId(
            id: _PhoneSlot.sheet,
            child: AuthRise(
              animation: _intro,
              from: .04,
              to: .36,
              offset: 36,
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: c.canvas,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  border: Border(top: BorderSide(color: c.borderSubtle)),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 24, 20, 20 + bottom),
                  child: access,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _PhoneSlot { hero, sheet }

class _PhoneStack extends MultiChildLayoutDelegate {
  _PhoneStack();

  @override
  void performLayout(Size size) {
    final sheet = layoutChild(
      _PhoneSlot.sheet,
      BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        maxHeight: size.height,
      ),
    );
    positionChild(_PhoneSlot.sheet, Offset(0, size.height - sheet.height));
    layoutChild(
      _PhoneSlot.hero,
      BoxConstraints.tightFor(
        width: size.width,
        height: size.height - sheet.height,
      ),
    );
    positionChild(_PhoneSlot.hero, Offset.zero);
  }

  @override
  bool shouldRelayout(_PhoneStack oldDelegate) => false;
}

/// Lets a column with a spacer fill the viewport, and scroll once large text
/// or a short window no longer fits.
class _FillOrScroll extends StatelessWidget {
  const _FillOrScroll({required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: box.maxHeight),
        child: IntrinsicHeight(
          child: Padding(padding: padding, child: child),
        ),
      ),
    ),
  );
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.intro,
    required this.size,
    required this.gutter,
    required this.showFeatures,
    required this.wideFeatures,
    this.showHeadline = true,
    this.showLead = true,
  });

  final Animation<double> intro;
  final _GateSize size;

  /// Side margin of the copy. The chart ignores it and runs edge to edge.
  final double gutter;
  final bool showHeadline;
  final bool showLead;
  final bool showFeatures;
  final bool wideFeatures;

  static const _features = [
    (
      icon: LucideIcons.activity,
      title: 'Mercado ao vivo',
      detail: 'B3, EUA e cripto com cotações em tempo real.',
    ),
    (
      icon: LucideIcons.radar,
      title: 'Diagrama do Cerrado',
      detail: 'Risco e rebalanceamento com método.',
    ),
    (
      icon: LucideIcons.sparkles,
      title: 'Proventos & IA',
      detail: 'Agenda de renda e análises sob demanda.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.cnt.graphite;
    final t = context.cntText;
    final phone = size == _GateSize.phone;
    final headline = t.pageTitle.copyWith(
      color: c.chromeText,
      fontSize: switch (size) {
        _GateSize.phone => 32,
        _GateSize.tablet => 38,
        _GateSize.desktop => 54,
      },
      height: 1.06,
      letterSpacing: phone ? -.9 : -1.6,
    );

    final side = EdgeInsets.symmetric(horizontal: gutter);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: side,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: AuthRise(
              animation: intro,
              from: 0,
              to: .26,
              offset: 10,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CntBrandMark(size: phone ? 34 : 40),
                  const SizedBox(width: 12),
                  Text(
                    'Comprei no Topo',
                    style: t.sectionTitle.copyWith(
                      color: c.chromeText,
                      fontSize: phone ? 17 : 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: phone ? 96 : 200),
            child: CntPinChart(reveal: intro),
          ),
        ),
        SizedBox(height: phone ? 16 : 28),
        Padding(
          padding: side,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showHeadline) ...[
                AuthRise(
                  animation: intro,
                  from: .1,
                  to: .4,
                  offset: 10,
                  child: Text(
                    'CARTEIRA INTELIGENTE',
                    style: t.micro.copyWith(
                      color: c.primaryHover,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
                SizedBox(height: phone ? 10 : 16),
                Semantics(
                  header: true,
                  label: 'Todo mundo já comprou no topo.',
                  child: ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AuthRise(
                          animation: intro,
                          from: .10,
                          to: .40,
                          mask: true,
                          child: Text('Todo mundo já', style: headline),
                        ),
                        AuthRise(
                          animation: intro,
                          from: .28,
                          to: .56,
                          mask: true,
                          child: Text(
                            'comprou no topo.',
                            style: headline.copyWith(color: c.primaryHover),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (showHeadline && showLead) ...[
                SizedBox(height: phone ? 12 : 18),
                AuthRise(
                  animation: intro,
                  from: .40,
                  to: .70,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Text(
                      'O que importa é o que você faz depois. Patrimônio, proventos e risco em um só lugar, para decidir com calma.',
                      style: t.body.copyWith(
                        color: c.chromeMuted,
                        fontSize: phone ? 15 : 17,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
              if (showHeadline && showLead && showFeatures) ...[
                SizedBox(height: phone ? 20 : 36),
                if (phone)
                  AuthRise(
                    animation: intro,
                    from: .44,
                    to: .82,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final feature in _features)
                          _FeaturePill(
                            icon: feature.icon,
                            label: feature.title,
                          ),
                      ],
                    ),
                  )
                else if (wideFeatures)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: c.chromeBorder)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 22),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final (i, feature) in _features.indexed) ...[
                            if (i > 0) const SizedBox(width: 24),
                            Expanded(
                              child: AuthRise(
                                animation: intro,
                                from: .44 + .07 * i,
                                to: .8 + .07 * i,
                                child: _FeatureNote(
                                  icon: feature.icon,
                                  title: feature.title,
                                  detail: feature.detail,
                                  stacked: true,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                else
                  for (final (i, feature) in _features.indexed)
                    Padding(
                      padding: EdgeInsets.only(top: i == 0 ? 0 : 14),
                      child: AuthRise(
                        animation: intro,
                        from: .44 + .07 * i,
                        to: .8 + .07 * i,
                        child: _FeatureNote(
                          icon: feature.icon,
                          title: feature.title,
                          detail: feature.detail,
                          stacked: false,
                        ),
                      ),
                    ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FeatureNote extends StatelessWidget {
  const _FeatureNote({
    required this.icon,
    required this.title,
    required this.detail,
    required this.stacked,
  });

  final IconData icon;
  final String title;
  final String detail;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt.graphite;
    final t = context.cntText;
    final mark = Icon(icon, size: 18, color: c.primaryHover);
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: t.labelSemiBold.copyWith(color: c.chromeText)),
        const SizedBox(height: 3),
        Text(
          detail,
          style: t.micro.copyWith(
            color: c.chromeMuted,
            fontWeight: FontWeight.w400,
            height: 1.4,
          ),
        ),
      ],
    );
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [mark, const SizedBox(height: 10), copy],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(top: 1), child: mark),
        const SizedBox(width: 12),
        Expanded(child: copy),
      ],
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt.graphite;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.chromeElevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.chromeBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: c.primaryHover),
          const SizedBox(width: 6),
          Text(
            label,
            style: context.cntText.micro.copyWith(
              color: c.chromeText,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccessPanel extends StatelessWidget {
  const _AccessPanel({
    required this.greeting,
    required this.isBusy,
    this.errorMessage,
  });

  final String greeting;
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
          greeting.toUpperCase(),
          style: t.micro.copyWith(
            color: c.accent,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Acesse sua carteira',
          style: t.pageTitle.copyWith(fontSize: 26, letterSpacing: -.5),
        ),
        const SizedBox(height: 8),
        Text(
          'Entre com sua conta Google autorizada para acompanhar seus investimentos, proventos e alertas.',
          style: t.body.copyWith(color: c.textSecondary, height: 1.45),
        ),
        if (errorMessage != null && errorMessage!.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.negativeSoft,
              borderRadius: CntRadius.panels,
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
          children: [
            Icon(LucideIcons.shieldCheck, size: 16, color: c.positive),
            const SizedBox(width: 10),
            Expanded(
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
                                    'Acesso restrito',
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
