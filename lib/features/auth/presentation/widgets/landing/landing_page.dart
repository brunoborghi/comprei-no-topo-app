import 'dart:async';
import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/cnt_landing.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/analytics/landing_action.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_welcome_overlay.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_access_card.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_header.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_index.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_layout.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_panel.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_scene.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_strip.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// A entrada: uma página em que rolar faz o caminhante percorrer a linha do
/// patrimônio por sete paradas. O acesso está no cabeçalho, em toda a rolagem, e
/// no cartão da Chegada.
class LandingPage extends StatefulWidget {
  const LandingPage({
    super.key,
    required this.isBusy,
    this.errorMessage,
    this.showcase = const LandingShowcase.empty(),
    this.returning = false,
    this.installed = !kIsWeb,
    this.start,
    this.index,
    this.onAction,
  });

  final bool isBusy;
  final String? errorMessage;
  final LandingShowcase showcase;

  /// Alguém já entrou neste aparelho: a página abre na Chegada.
  final bool returning;

  /// Fora do navegador. No celular, a página também abre na Chegada.
  final bool installed;

  /// A parada em que a página abre. Sem ela, a Partida ou a Chegada.
  final LandingStop? start;

  /// O que vem depois do palco. Sem ele, [LandingIndex].
  final Widget? index;

  /// Recebe tudo o que a medição quer saber desta página.
  final ValueChanged<LandingAction>? onAction;

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  late final String _greeting = authGreeting(DateTime.now());

  /// De 0 a 6. Só a cena e os painéis o ouvem: a página não é reconstruída ao
  /// rolar.
  final _progress = ValueNotifier<double>(0);
  final _stop = ValueNotifier<int>(0);
  final _pointer = ValueNotifier<double>(0);

  /// As teclas da página. Um escopo, e não um nó comum: quando o recurso em foco
  /// sai com o painel dele, o foco volta para cá, e as teclas continuam.
  final _keys = FocusScopeNode(
    debugLabel: 'Entrada',
    traversalEdgeBehavior: kDefaultRouteTraversalEdgeBehavior,
  );
  late final _order = OrderedTraversalPolicy(requestFocusCallback: _focusOn);
  final _stage = GlobalKey();
  final _skip = FocusNode(debugLabel: 'Pular para o acesso');
  final _signInFocus = FocusNode(debugLabel: 'Entrar com Google');

  /// As paradas que já ficaram ativas nesta visita.
  final _seen = <int>{};

  /// A parada a que um salto está levando.
  int? _heading;

  ScrollController? _scroll;
  late double _travel;

  bool get _failed => widget.errorMessage?.isNotEmpty ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final layout = LandingLayout.of(context);
    final scroll = _scroll;
    if (scroll == null) {
      final arrived =
          _failed || widget.returning || (widget.installed && layout.phone);
      final stop = widget.start?.index ?? (arrived ? CntTrek.last : 0);
      _travel = layout.travel;
      _scroll = ScrollController(
        initialScrollOffset: _travel * stop / CntTrek.last,
        keepScrollOffset: false,
      )..addListener(_read);
      _progress.value = stop.toDouble();
      _arrive(CntTrek.activeStop(_progress.value));
    } else if (layout.travel != _travel) {
      // A barra do navegador e a rotação mudam a altura da janela. A parada
      // continua a mesma: só o percurso muda de tamanho.
      final before = _travel;
      _travel = layout.travel;
      if (scroll.hasClients) {
        final at = scroll.offset;
        scroll.position.correctPixels(
          at <= before ? at / before * _travel : _travel + at - before,
        );
      }
    }
    if (MediaQuery.disableAnimationsOf(context)) _pointer.value = 0;
  }

  @override
  void didUpdateWidget(LandingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // O erro só aparece no cartão. Quem tentou entrar de outro ponto vai até lá.
    if (_failed && widget.errorMessage != oldWidget.errorMessage) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_goTo(CntTrek.last));
      });
    }
  }

  @override
  void dispose() {
    _scroll?.dispose();
    _progress.dispose();
    _stop.dispose();
    _pointer.dispose();
    _keys.dispose();
    _skip.dispose();
    _signInFocus.dispose();
    super.dispose();
  }

  void _read() {
    final t = (_scroll!.offset / _travel * CntTrek.last).clamp(
      0.0,
      CntTrek.last.toDouble(),
    );
    _progress.value = t;
    _arrive(CntTrek.activeStop(t));
  }

  void _arrive(int stop) {
    _stop.value = stop;
    if (_heading != null && _heading != stop || !_seen.add(stop)) return;
    widget.onAction?.call(LandingStopSeen(LandingStop.values[stop]));
  }

  Future<void> _goTo(int stop) async {
    _heading = stop;
    await _scrollTo(_travel * stop / CntTrek.last);
    // Outro salto pode ter começado antes de este acabar.
    if (mounted && _heading == stop) {
      _heading = null;
      _arrive(_stop.value);
    }
  }

  Future<void> _scrollTo(double offset) async {
    final scroll = _scroll!;
    if (!scroll.hasClients) return;
    final to = offset.clamp(0.0, scroll.position.maxScrollExtent);
    final duration = CntMotion.of(context).deliberate;
    if (duration == Duration.zero) {
      scroll.jumpTo(to);
    } else {
      await scroll.animateTo(to, duration: duration, curve: CntMotion.standard);
    }
  }

  /// Escolhida na faixa. O leitor de tela diz aonde chegou.
  Future<void> _choose(int stop) async {
    final chosen = LandingStop.values[stop];
    widget.onAction?.call(LandingStopChosen(chosen));
    await _goTo(stop);
    if (!mounted || !MediaQuery.supportsAnnounceOf(context)) return;
    await SemanticsService.sendAnnouncement(
      View.of(context),
      CntLanding.stopLabel(
        stop + 1,
        LandingStop.values.length,
        chosen.copy.name,
      ),
      Directionality.of(context),
    );
  }

  void _tour() {
    widget.onAction?.call(const LandingTourStarted());
    unawaited(_goTo(0));
  }

  Future<void> _skipStory() async {
    await _goTo(CntTrek.last);
    // O cartão só existe perto da Chegada.
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) _signInFocus.requestFocus();
  }

  void _signIn(LandingSignInSource source) {
    widget.onAction?.call(LandingSignInStarted(source));
    context.read<AuthBloc>().add(const AuthSignInWithGoogleRequested());
  }

  /// O foco pelo teclado leva a rolagem até o item, e o palco está preso: para o
  /// que fica nele, a rolagem não muda, ou a história voltaria ao começo.
  void _focusOn(
    FocusNode node, {
    ScrollPositionAlignmentPolicy? alignmentPolicy,
    double? alignment,
    Duration? duration,
    Curve? curve,
  }) {
    var staged = false;
    node.context?.visitAncestorElements((element) {
      staged = element.widget.key == _stage;
      return !staged;
    });
    if (!staged) {
      return FocusTraversalPolicy.defaultTraversalRequestFocusCallback(
        node,
        alignmentPolicy: alignmentPolicy,
        alignment: alignment,
        duration: duration,
        curve: curve,
      );
    }
    node.requestFocus();
    if (_scroll!.offset > _travel) _scroll!.jumpTo(_travel);
    // Com o texto grande, o painel rola por dentro.
    final inner = Scrollable.maybeOf(node.context!)?.position;
    final target = node.context!.findRenderObject();
    if (inner == null || target == null || inner == _scroll!.position) return;
    unawaited(
      inner.ensureVisible(
        target,
        alignmentPolicy:
            alignmentPolicy ?? ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ),
    );
  }

  /// Parada a parada no percurso. Depois dele, a rolagem comum.
  KeyEventResult _key(FocusNode scope, KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        keys.isControlPressed ||
        keys.isAltPressed ||
        keys.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final space = key == LogicalKeyboardKey.space;
    // Num botão, o espaço é dele.
    if (space && !scope.hasPrimaryFocus) return KeyEventResult.ignored;
    final small =
        key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp;
    final int way;
    if (key == LogicalKeyboardKey.pageDown ||
        key == LogicalKeyboardKey.arrowDown ||
        space && !keys.isShiftPressed) {
      way = 1;
    } else if (key == LogicalKeyboardKey.pageUp ||
        key == LogicalKeyboardKey.arrowUp ||
        space) {
      way = -1;
    } else if (key == LogicalKeyboardKey.home) {
      unawaited(_goTo(0));
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.end) {
      // Da Chegada, o fim é o do índice.
      unawaited(
        _scroll!.offset < _travel - 1
            ? _goTo(CntTrek.last)
            : _scrollTo(double.infinity),
      );
      return KeyEventResult.handled;
    } else {
      return KeyEventResult.ignored;
    }
    // Com a tecla presa, um trecho de cada vez.
    if (event is KeyRepeatEvent && _heading != null) {
      return KeyEventResult.handled;
    }
    final offset = _scroll!.offset;
    if (offset > _travel + 1 || way > 0 && offset > _travel - 1) {
      final page = MediaQuery.sizeOf(context).height;
      final to = offset + way * page * (small ? _line : _page);
      unawaited(_scrollTo(math.max(to, _travel)));
      return KeyEventResult.handled;
    }
    const near = .01;
    final t = _heading?.toDouble() ?? _progress.value;
    final next = way > 0 ? (t + near).floor() + 1 : (t - near).ceil() - 1;
    unawaited(_goTo(next.clamp(0, CntTrek.last)));
    return KeyEventResult.handled;
  }

  /// Quanto da janela a tecla rola no índice.
  static const _page = .8, _line = .12;

  void _point(PointerEvent event, double width) {
    if (event.kind != PointerDeviceKind.mouse ||
        width <= 0 ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _pointer.value = (event.position.dx / width * 2 - 1).clamp(-1.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final layout = LandingLayout.of(context);
    return Scaffold(
      // A cena é grafite nos dois temas. Só o cartão de acesso segue o tema.
      backgroundColor: context.cnt.graphite.canvas,
      body: NotificationListener<LandingAction>(
        onNotification: (action) {
          widget.onAction?.call(action);
          return true;
        },
        child: FocusTraversalGroup(
          policy: _order,
          child: FocusScope(
            node: _keys,
            autofocus: true,
            onKeyEvent: _key,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomScrollView(
                  controller: _scroll,
                  slivers: [
                    // O palco fica preso enquanto o percurso rola e sai com o grupo.
                    SliverMainAxisGroup(
                      slivers: [
                        PinnedHeaderSliver(
                          child: SizedBox(
                            height: layout.window.height,
                            child: _buildStage(context, layout),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: SizedBox(height: layout.travel),
                        ),
                      ],
                    ),
                    SliverToBoxAdapter(
                      child: _Ordered(
                        _Order.guide,
                        child:
                            widget.index ??
                            LandingIndex(
                              showcase: widget.showcase,
                              busy: widget.isBusy,
                              onSignIn: () =>
                                  _signIn(LandingSignInSource.guide),
                            ),
                      ),
                    ),
                  ],
                ),
                if (widget.isBusy)
                  const SafeArea(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: CntTopProgress(label: 'Autenticando'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStage(BuildContext context, LandingLayout layout) => MouseRegion(
    key: _stage,
    opaque: false,
    onHover: (event) => _point(event, layout.window.width),
    child: ColoredBox(
      color: context.cnt.graphite.chrome,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _Ordered(
            _Order.scene,
            child: LandingScene(progress: _progress, pointer: _pointer),
          ),
          Positioned(
            top: layout.panelsTop,
            left: layout.safe.left,
            right: layout.safe.right,
            height: layout.panelsBottom - layout.panelsTop,
            child: _Ordered(
              _Order.panel,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  for (final stop in LandingStop.values)
                    LandingPanelSlot(
                      progress: _progress,
                      stop: stop.index,
                      child: LandingPanel(
                        stop: stop,
                        showcase: widget.showcase,
                        accessNotice: _failed,
                        access: stop == LandingStop.chegada
                            ? LandingAccessCard(
                                greeting: _greeting,
                                busy: widget.isBusy,
                                errorMessage: widget.errorMessage,
                                signInFocus: _signInFocus,
                                onSignIn: () =>
                                    _signIn(LandingSignInSource.arrival),
                                onTour: _tour,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            top: layout.safe.top,
            left: layout.safe.left,
            right: layout.safe.right,
            child: _Ordered(
              _Order.header,
              child: LandingHeader(
                busy: widget.isBusy,
                onSignIn: () => _signIn(LandingSignInSource.header),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _Ordered(
              _Order.strip,
              child: LandingStrip(active: _stop, onStop: _choose),
            ),
          ),
          Positioned(
            top: layout.safe.top + CntSpace.x1_5,
            left: layout.safe.left + layout.gutter,
            child: _Ordered(
              _Order.skip,
              child: _SkipLink(focusNode: _skip, onPressed: _skipStory),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A ordem do foco e do leitor de tela, que não é a da pintura.
enum _Order { skip, header, panel, scene, strip, guide }

class _Ordered extends StatelessWidget {
  const _Ordered(this.order, {required this.child});

  final _Order order;
  final Widget child;

  @override
  Widget build(BuildContext context) => FocusTraversalOrder(
    order: NumericFocusOrder(order.index.toDouble()),
    child: Semantics(
      container: true,
      explicitChildNodes: true,
      sortKey: OrdinalSortKey(order.index.toDouble()),
      child: child,
    ),
  );
}

/// O atalho para quem usa o teclado. Só aparece com o foco, sobre a marca.
class _SkipLink extends StatelessWidget {
  const _SkipLink({required this.focusNode, required this.onPressed});

  final FocusNode focusNode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => LandingGraphite(
    child: ListenableBuilder(
      listenable: focusNode,
      builder: (context, child) => IgnorePointer(
        ignoring: !focusNode.hasFocus,
        child: Opacity(
          opacity: focusNode.hasFocus ? 1 : 0,
          alwaysIncludeSemantics: true,
          child: child,
        ),
      ),
      child: CntButton(
        label: CntLanding.skip,
        focusNode: focusNode,
        onPressed: onPressed,
      ),
    ),
  );
}
