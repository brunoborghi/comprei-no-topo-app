import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Entrada única de um grafismo: vai de 0 a 1 ao aparecer e não se repete
/// enquanto o widget existir, nem com dado, filtro ou tema novos. Com movimento
/// reduzido começa em 1. Fora de vista (`TickerMode` desligado), espera.
class CntEntrance extends StatefulWidget {
  const CntEntrance({super.key, required this.builder});

  /// O conteúdo que sobe um pouco ao entrar.
  CntEntrance.rise({super.key, required Widget child})
    : builder = ((_, progress) => enterRising(progress, child));

  final Widget Function(BuildContext context, Animation<double> progress)
  builder;

  @override
  State<CntEntrance> createState() => _CntEntranceState();
}

class _CntEntranceState extends State<CntEntrance>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final _progress = AnimationController(vsync: this);
  var _started = false;

  /// Numa lista preguiçosa, rolar para longe e voltar não repete a entrada.
  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final duration = CntMotion.of(context).deliberate;
    if (duration == Duration.zero) {
      _progress.value = 1;
    } else if (!_started) {
      _progress
        ..duration = duration
        ..forward();
    }
    _started = true;
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.builder(context, _progress);
  }
}

/// [child] aparece e sobe um passo da escala enquanto [progress] vai de 0 a 1.
Widget enterRising(Animation<double> progress, Widget child) => FadeTransition(
  opacity: progress.drive(CurveTween(curve: CntMotion.enter)),
  alwaysIncludeSemantics: true,
  child: AnimatedBuilder(
    animation: progress,
    builder: (_, child) => Transform.translate(
      offset: Offset(
        0,
        CntSpace.x3 * (1 - CntMotion.enter.transform(progress.value)),
      ),
      child: child,
    ),
    child: child,
  ),
);

/// Revela um desenho da esquerda para a direita.
class RevealClipper extends CustomClipper<Rect> {
  RevealClipper(this.progress) : super(reclip: progress);
  final Animation<double> progress;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(
    0,
    0,
    size.width * CntMotion.enter.transform(progress.value),
    size.height,
  );

  @override
  bool shouldReclip(RevealClipper old) => old.progress != progress;
}
