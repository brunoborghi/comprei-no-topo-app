import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Página empilhada sobre outra, como o Raio-X no celular. Entra e sai com a
/// transição da plataforma. Com movimento reduzido, troca na hora: o Material
/// só lê a preferência do sistema, e não a do app. O gesto de voltar do iPhone
/// continua: a página acompanha o dedo e, solta, vai direto para o lugar.
class CntPageRoute<T> extends MaterialPageRoute<T> {
  CntPageRoute({required super.builder});

  bool get _still => MediaQuery.disableAnimationsOf(navigator!.context);

  @override
  Duration get transitionDuration =>
      _still ? CntMotion.reduced.slow : super.transitionDuration;

  @override
  Duration get reverseTransitionDuration =>
      _still ? CntMotion.reduced.slow : super.reverseTransitionDuration;

  @override
  AnimationController createAnimationController() => _PageMotion(
    still: () => _still,
    duration: transitionDuration,
    reverseDuration: reverseTransitionDuration,
    debugLabel: debugLabel,
    vsync: navigator!,
  );
}

/// O gesto de voltar traz a duração escrita na plataforma, e não a da rota.
class _PageMotion extends AnimationController {
  _PageMotion({
    required this.still,
    super.duration,
    super.reverseDuration,
    super.debugLabel,
    required super.vsync,
  });

  final bool Function() still;

  @override
  TickerFuture animateTo(
    double target, {
    Duration? duration,
    Curve curve = Curves.linear,
  }) => super.animateTo(
    target,
    duration: still() ? CntMotion.reduced.slow : duration,
    curve: curve,
  );

  @override
  TickerFuture animateBack(
    double target, {
    Duration? duration,
    Curve curve = Curves.linear,
  }) => super.animateBack(
    target,
    duration: still() ? CntMotion.reduced.slow : duration,
    curve: curve,
  );
}
