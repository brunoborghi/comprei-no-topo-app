import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/utils/startup_splash.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_web_refresh.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_art.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_startup_loader.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_story.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_welcome_overlay.dart';
import 'package:flutter/foundation.dart' show ValueListenable, kIsWeb;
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
  const AuthLoginGate({super.key, required this.child, this.onEntered});

  final Widget child;

  /// A primeira tela da conta está à vista, já sem as boas-vindas por cima.
  final VoidCallback? onEntered;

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
    if (_checking(context.read<AuthBloc>().state)) holdStartupSplash();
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
          activeView = _SignInGateScreen(
            key: const ValueKey<String>('auth_sign_in'),
            isBusy: state.status == AuthStatus.authenticating,
            errorMessage: state.errorMessage,
          );
        }

        final gate = AnimatedSwitcher(
          duration: !state.isAuthenticated || state.isForbidden
              ? Duration.zero
              : CntMotion.of(context).slow,
          switchInCurve: CntMotion.enter,
          switchOutCurve: CntMotion.exit.flipped,
          child: (state.isAuthenticated && !state.isForbidden) || state.isBusy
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

enum _GateSize { phone, tablet, desktop }

/// Medidas de composição da entrada.
abstract final class _GateLayout {
  /// Cartão de acesso, ao lado do título.
  static const card = 400.0;
  static const cardNarrow = 336.0;

  /// Altura mínima da ilustração, e a máxima como parte da largura: numa
  /// janela em pé a história não vira uma parede.
  static const chart = 200.0;
  static const chartShort = 160.0;
  static const chartPhone = 96.0;
  static const chartAspect = .6;

  /// Altura de janela a partir da qual cabem o cartaz e as margens largas.
  static const tall = 760.0;
  static const mark = 40.0;
  static const markPhone = 34.0;

  /// No celular: a marca com as margens, e a altura a partir da qual cabem o
  /// título, a frase de apoio e os recursos.
  static const phoneBrand = 70.0;
  static const phoneHeadline = 118.0;
  static const phoneLead = 190.0;
  static const phoneFeatures = 306.0;
  static const sheetRise = 36.0;
}

/// O que o app faz em cada momento da história, na ordem de
/// `CntPinStory.moments`.
const _features = [
  (
    icon: LucideIcons.chartCandlestick,
    title: 'Mercado ao vivo',
    detail: 'B3, EUA e cripto em tempo real, antes de decidir.',
  ),
  (
    icon: LucideIcons.layers,
    title: 'Meus ativos',
    detail: 'Cada compra alfinetada no gráfico, com o preço médio.',
  ),
  (
    icon: LucideIcons.shieldCheck,
    title: 'Risco e metas',
    detail: 'Concentração, volatilidade e rebalanceamento com método.',
  ),
  (
    icon: LucideIcons.coins,
    title: 'Proventos',
    detail: 'Agenda e extrato da renda que chega enquanto você espera.',
  ),
  (
    icon: LucideIcons.milestone,
    title: 'Travessia',
    detail: 'Os marcos do caminho até a independência.',
  ),
];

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
    duration: CntMotion.regular.story,
  );
  late final String _greeting = authGreeting(DateTime.now());

  /// Onde o cursor está na história, e em qual dos cinco momentos. A
  /// ilustração e a faixa sob ela movem e leem o mesmo cursor.
  final _scrub = ValueNotifier<double?>(null);
  final _moment = ValueNotifier<int?>(null);

  @override
  void initState() {
    super.initState();
    _scrub.addListener(() {
      final at = _scrub.value;
      _moment.value = at == null ? null : CntPinStory.momentAt(at);
    });
  }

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
    _scrub.dispose();
    _moment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context);
    final size = viewport.width < CntBreakpoint.tablet.min
        ? _GateSize.phone
        : viewport.width < CntBreakpoint.desktop.min
        ? _GateSize.tablet
        : _GateSize.desktop;

    final access = _AccessPanel(
      greeting: _greeting,
      isBusy: widget.isBusy,
      errorMessage: widget.errorMessage,
    );

    return Scaffold(
      // A cena é grafite nos dois temas. Só o acesso segue o tema.
      backgroundColor: context.cnt.graphite.chrome,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (size == _GateSize.phone)
            _phone(context, access)
          else
            _wide(context, access, size, viewport),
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

  /// One scene across the window: the pitch and the access side by side, the
  /// story under both from edge to edge, and what the app does at each moment
  /// of it.
  Widget _wide(
    BuildContext context,
    Widget access,
    _GateSize size,
    Size viewport,
  ) {
    final desktop = size == _GateSize.desktop;
    final tall = viewport.height >= _GateLayout.tall;
    final gutter = desktop ? CntSpace.x12 : CntSpace.x6;
    final side = EdgeInsets.symmetric(horizontal: gutter);
    final edge = !tall
        ? CntSpace.x5
        : desktop
        ? CntSpace.x10
        : CntSpace.x6;
    final chartMin = tall ? _GateLayout.chart : _GateLayout.chartShort;

    return SafeArea(
      child: _FillOrScroll(
        padding: EdgeInsets.only(top: edge, bottom: tall ? CntSpace.x6 : edge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: side,
              child: _Signature(intro: _intro, mark: _GateLayout.mark),
            ),
            SizedBox(height: tall ? CntSpace.x10 : CntSpace.x6),
            Padding(
              padding: side,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _Pitch(
                      intro: _intro,
                      size: size,
                      poster: desktop && tall,
                      showBody: desktop || tall,
                    ),
                  ),
                  SizedBox(width: gutter),
                  SizedBox(
                    width: desktop ? _GateLayout.card : _GateLayout.cardNarrow,
                    child: AuthRise(
                      animation: _intro,
                      from: .04,
                      to: .34,
                      child: CntCardSurface(
                        padding: EdgeInsets.all(
                          desktop ? CntSpace.x6 : CntSpace.x5,
                        ),
                        child: access,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: chartMin,
                    maxHeight: math.max(
                      chartMin,
                      viewport.width * _GateLayout.chartAspect,
                    ),
                  ),
                  child: CntPinChart(
                    reveal: _intro,
                    moments: true,
                    scrub: _scrub,
                  ),
                ),
              ),
            ),
            _MomentStrip(
              intro: _intro,
              scrub: _scrub,
              moment: _moment,
              gutter: gutter,
              detailed: desktop,
            ),
          ],
        ),
      ),
    );
  }

  /// The scene fills the screen; access rests on a sheet at the thumb. The
  /// sheet is measured first, so the Google action never leaves the viewport.
  Widget _phone(BuildContext context, Widget access) {
    final c = context.cnt;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    const side = EdgeInsets.symmetric(horizontal: CntSpace.x5);

    return CustomMultiChildLayout(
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
                final room =
                    box.maxHeight -
                    _GateLayout.phoneBrand -
                    _GateLayout.chartPhone;
                final headline = room >= _GateLayout.phoneHeadline * textScale;
                final lead = room >= _GateLayout.phoneLead * textScale;
                final features = room >= _GateLayout.phoneFeatures * textScale;
                return SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.only(top: CntSpace.x4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: side,
                              child: _Signature(
                                intro: _intro,
                                mark: _GateLayout.markPhone,
                              ),
                            ),
                            if (headline) ...[
                              const SizedBox(height: CntSpace.x5),
                              Padding(
                                padding: side,
                                child: _Pitch(
                                  intro: _intro,
                                  size: _GateSize.phone,
                                  showLead: lead,
                                  showBody: false,
                                ),
                              ),
                            ],
                            if (headline && lead && features) ...[
                              const SizedBox(height: CntSpace.x4),
                              Padding(
                                padding: side,
                                child: AuthRise(
                                  animation: _intro,
                                  from: .44,
                                  to: .82,
                                  child: Wrap(
                                    spacing: CntSpace.x2,
                                    runSpacing: CntSpace.x2,
                                    children: [
                                      for (final feature in _features)
                                        _FeaturePill(
                                          icon: feature.icon,
                                          label: feature.title,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            Expanded(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: _GateLayout.chartPhone,
                                ),
                                child: CntPinChart(reveal: _intro),
                              ),
                            ),
                          ],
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
            offset: _GateLayout.sheetRise,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: CntRadius.sheets,
                border: Border(top: BorderSide(color: c.borderSubtle)),
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  CntSpace.x5,
                  CntSpace.x6,
                  CntSpace.x5,
                  CntSpace.x5 + bottom,
                ),
                child: access,
              ),
            ),
          ),
        ),
      ],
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

/// A assinatura horizontal: o símbolo e o nome.
class _Signature extends StatelessWidget {
  const _Signature({required this.intro, required this.mark});

  final Animation<double> intro;
  final double mark;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt.graphite;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: AuthRise(
        animation: intro,
        from: 0,
        to: .26,
        offset: 10,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CntBrandMark(size: mark, colors: c),
            const SizedBox(width: CntSpace.x3),
            Text(
              'Comprei no Topo',
              style: context.cntText.sectionTitle.copyWith(color: c.chromeText),
            ),
          ],
        ),
      ),
    );
  }
}

/// O que o nome quer dizer, em cartaz, e a resposta a ele.
class _Pitch extends StatelessWidget {
  const _Pitch({
    required this.intro,
    required this.size,
    this.poster = false,
    this.showLead = true,
    this.showBody = true,
  });

  final Animation<double> intro;
  final _GateSize size;

  /// O título no maior cartaz, onde a janela comporta.
  final bool poster;
  final bool showLead, showBody;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt.graphite;
    final t = context.cntText;
    final phone = size == _GateSize.phone;
    final headline = (poster ? t.poster : t.posterSm).copyWith(
      color: c.chromeText,
    );
    final scaler = CntTextStyles.displayScaler(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthRise(
          animation: intro,
          from: .1,
          to: .4,
          offset: 10,
          child: Text(
            'Investir é uma travessia',
            style: t.overline.copyWith(color: c.primaryHover),
          ),
        ),
        SizedBox(height: phone ? CntSpace.x2 : CntSpace.x4),
        Semantics(
          header: true,
          label: 'Todo mundo já comprou no topo.',
          child: ExcludeSemantics(
            // As duas linhas encolhem juntas onde a coluna é estreita.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AuthRise(
                    animation: intro,
                    from: .10,
                    to: .40,
                    mask: true,
                    child: Text(
                      'Todo mundo já',
                      softWrap: false,
                      textScaler: scaler,
                      style: headline,
                    ),
                  ),
                  // Com o alfinete: a frase pousa quando ele cai no topo.
                  AuthRise(
                    animation: intro,
                    from: .28,
                    to: .56,
                    mask: true,
                    child: Text(
                      'comprou no topo.',
                      softWrap: false,
                      textScaler: scaler,
                      style: headline.copyWith(color: c.primaryHover),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showLead) ...[
          SizedBox(height: phone ? CntSpace.x3 : CntSpace.x5),
          AuthRise(
            animation: intro,
            from: .44,
            to: .74,
            child: Text(
              // Em duas linhas iguais onde uma só não cabe.
              size == _GateSize.desktop
                  ? 'O que importa é o que você faz depois.'
                  : 'O que importa é\no que você faz depois.',
              textScaler: scaler,
              style: t.lead.copyWith(color: c.chromeText),
            ),
          ),
          if (showBody) ...[
            const SizedBox(height: CntSpace.x2),
            AuthRise(
              animation: intro,
              from: .5,
              to: .8,
              child: CntReadingWidth(
                child: Text(
                  'Acompanhe patrimônio, proventos e risco em um só lugar e '
                  'decida com calma, em qualquer momento do gráfico.',
                  style: t.body.copyWith(color: c.chromeMuted),
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

/// Os cinco momentos sob a ilustração, cada um na largura que ocupa nela, com
/// o que o app faz naquela hora. Passar por um leva o cursor da ilustração
/// até ele.
class _MomentStrip extends StatelessWidget {
  const _MomentStrip({
    required this.intro,
    required this.scrub,
    required this.moment,
    required this.gutter,
    required this.detailed,
  });

  final Animation<double> intro;
  final ValueNotifier<double?> scrub;
  final ValueListenable<int?> moment;
  final double gutter;

  /// Com a frase de cada recurso. Sem ela, só o momento e o nome.
  final bool detailed;

  static final _reached = [
    for (final moment in CntPinStory.moments)
      CntPinStory.reached(moment.from).clamp(.04, .8),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.cnt.graphite;
    final t = context.cntText;
    final rule = BorderSide(color: fadedInk(c.chromeText, CntPinMarks.rule));

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.chromeBorder)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, story) in CntPinStory.moments.indexed)
              Expanded(
                flex: ((CntPinStory.momentEnd(i) - story.from) * 1000).round(),
                child: MouseRegion(
                  onEnter: (_) =>
                      scrub.value = (story.from + CntPinStory.momentEnd(i)) / 2,
                  onExit: (_) => scrub.value = null,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: i == 0 ? null : BorderDirectional(start: rule),
                    ),
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: i == 0 ? gutter : CntSpace.x3,
                        end: CntSpace.x3,
                        top: CntSpace.x3,
                      ),
                      child: AuthRise(
                        animation: intro,
                        from: _reached[i],
                        to: _reached[i] + .2,
                        offset: 10,
                        child: ValueListenableBuilder<int?>(
                          valueListenable: moment,
                          builder: (context, now, child) => Opacity(
                            opacity: now == null || now == i
                                ? 1
                                : CntOpacity.dimmed,
                            child: child,
                          ),
                          child: MergeSemantics(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  story.name,
                                  style: t.overline.copyWith(
                                    color: c.primaryHover,
                                  ),
                                ),
                                const SizedBox(height: CntSpace.x1),
                                Text(
                                  _features[i].title,
                                  style: t.labelStrong.copyWith(
                                    color: c.chromeText,
                                  ),
                                ),
                                if (detailed) ...[
                                  const SizedBox(height: CntSpace.x0_5),
                                  Text(
                                    _features[i].detail,
                                    style: t.caption.copyWith(
                                      color: c.chromeMuted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(width: CntPinChart.defaultEndInset),
          ],
        ),
      ),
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
      padding: const EdgeInsets.symmetric(
        horizontal: CntSpace.x3,
        vertical: CntSpace.x1_5,
      ),
      decoration: BoxDecoration(
        color: c.chromeElevated,
        borderRadius: CntRadius.pills,
        border: Border.all(color: c.chromeBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: CntSize.iconXs, color: c.primaryHover),
          const SizedBox(width: CntSpace.x1_5),
          Text(
            label,
            style: context.cntText.caption.copyWith(color: c.chromeText),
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
        Text(greeting, style: t.overline.copyWith(color: c.primary)),
        const SizedBox(height: CntSpace.x2),
        Semantics(
          header: true,
          child: Text('Acesse sua carteira', style: t.pageTitle),
        ),
        const SizedBox(height: CntSpace.x2),
        Text(
          'Entre com a conta Google autorizada. Sua carteira é privada, e só '
          'você a vê.',
          style: t.body.copyWith(color: c.textSecondary),
        ),
        if (errorMessage case final message? when message.isNotEmpty) ...[
          const SizedBox(height: CntSpace.x4),
          CntNotice(type: CntNoticeType.error, message: message),
        ],
        const SizedBox(height: CntSpace.x6),
        CntButton.secondary(
          label: 'Continuar com Google',
          loadingLabel: 'Entrando…',
          size: CntControlSize.lg,
          expand: true,
          loading: isBusy,
          // A marca do Google mantém as cores dela nos dois temas.
          leading: SvgPicture.string(
            _googleMarkSvg,
            width: CntSize.iconMd,
            height: CntSize.iconMd,
            excludeFromSemantics: true,
          ),
          onPressed: () => context.read<AuthBloc>().add(
            const AuthSignInWithGoogleRequested(),
          ),
        ),
        const SizedBox(height: CntSpace.x4),
        Row(
          spacing: CntSpace.x2,
          children: [
            const CntIcon(
              LucideIcons.shieldCheck,
              size: CntIconSize.sm,
              tone: CntTone.neutral,
            ),
            Expanded(
              child: Text(
                'Acesso restrito a contas autorizadas',
                style: t.caption.copyWith(color: c.textSecondary),
              ),
            ),
          ],
        ),
      ],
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
