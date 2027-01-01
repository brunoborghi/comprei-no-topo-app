import 'dart:async';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek.dart';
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
    this.index,
  });

  final bool isBusy;
  final String? errorMessage;
  final LandingShowcase showcase;

  /// Alguém já entrou neste aparelho: a página abre na Chegada.
  final bool returning;

  /// Fora do navegador. No celular, a página também abre na Chegada.
  final bool installed;

  /// O que vem depois do palco. Sem ele, [LandingIndex].
  final Widget? index;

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
      _travel = layout.travel;
      _scroll = ScrollController(
        initialScrollOffset: arrived ? _travel : 0,
        keepScrollOffset: false,
      )..addListener(_read);
      _progress.value = arrived ? CntTrek.last.toDouble() : 0;
      _stop.value = CntTrek.activeStop(_progress.value);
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
        if (mounted) _goTo(CntTrek.last);
      });
    }
  }

  @override
  void dispose() {
    _scroll?.dispose();
    _progress.dispose();
    _stop.dispose();
    _pointer.dispose();
    super.dispose();
  }

  void _read() {
    final t = (_scroll!.offset / _travel * CntTrek.last).clamp(
      0.0,
      CntTrek.last.toDouble(),
    );
    _progress.value = t;
    _stop.value = CntTrek.activeStop(t);
  }

  void _goTo(int stop) {
    final scroll = _scroll!;
    if (!scroll.hasClients) return;
    final to = _travel * stop / CntTrek.last;
    final duration = CntMotion.of(context).deliberate;
    if (duration == Duration.zero) {
      scroll.jumpTo(to);
    } else {
      unawaited(
        scroll.animateTo(to, duration: duration, curve: CntMotion.standard),
      );
    }
  }

  void _signIn() =>
      context.read<AuthBloc>().add(const AuthSignInWithGoogleRequested());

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
      body: Stack(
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
                      child: _stage(context, layout),
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: layout.travel)),
                ],
              ),
              SliverToBoxAdapter(
                child:
                    widget.index ??
                    LandingIndex(
                      showcase: widget.showcase,
                      busy: widget.isBusy,
                      onSignIn: _signIn,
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
    );
  }

  Widget _stage(BuildContext context, LandingLayout layout) => MouseRegion(
    opaque: false,
    onHover: (event) => _point(event, layout.window.width),
    child: ColoredBox(
      color: context.cnt.graphite.chrome,
      child: Stack(
        fit: StackFit.expand,
        children: [
          LandingScene(progress: _progress, pointer: _pointer),
          Positioned(
            top: layout.panelsTop,
            left: layout.safe.left,
            right: layout.safe.right,
            height: layout.panelsBottom - layout.panelsTop,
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
                              onSignIn: _signIn,
                              onTour: () => _goTo(0),
                            )
                          : null,
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            top: layout.safe.top,
            left: layout.safe.left,
            right: layout.safe.right,
            child: LandingHeader(busy: widget.isBusy, onSignIn: _signIn),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: LandingStrip(active: _stop, onStop: _goTo),
          ),
        ],
      ),
    ),
  );
}
