import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Desenha a marca da opção escolhida em [mark], que desliza na troca. [cells]
/// são as áreas de todas as opções.
typedef CntMarkPaint = void Function(
  Canvas canvas,
  Rect? mark,
  List<Rect> cells,
);

/// A marca que desliza até a opção escolhida, nas abas, na barra lateral e na
/// barra inferior. Quem usa põe uma chave na área de cada opção e desenha a
/// marca em [paint].
class CntSlidingMark extends StatefulWidget {
  const CntSlidingMark({
    super.key,
    required this.selected,
    this.cells = const [],
    required this.paint,
    required this.child,
    this.axis = Axis.horizontal,
    this.behind = false,
  });

  /// Chave da área escolhida. Nula, não há marca.
  final GlobalKey? selected;
  final List<GlobalKey> cells;
  final CntMarkPaint paint;
  final Widget child;

  /// Direção do movimento. Entre duas linhas, ou duas colunas, a marca troca de
  /// lugar sem atravessar o texto.
  final Axis axis;

  /// A marca fica atrás do conteúdo.
  final bool behind;

  @override
  State<CntSlidingMark> createState() => _CntSlidingMarkState();
}

class _CntSlidingMarkState extends State<CntSlidingMark>
    with SingleTickerProviderStateMixin {
  final _host = GlobalKey();
  late final _motion = AnimationController(vsync: this, value: 1);

  /// De onde a marca sai e onde foi desenhada por último.
  Rect? _from, _at;

  @override
  void didUpdateWidget(CntSlidingMark old) {
    super.didUpdateWidget(old);
    if (old.selected == widget.selected) return;
    _from = _at;
    _motion.duration = CntMotion.of(context).base;
    _motion.forward(from: 0);
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  void _paint(Canvas canvas) {
    final host = _host.currentContext?.findRenderObject();
    Rect? area(GlobalKey? key) {
      final box = key?.currentContext?.findRenderObject();
      return box is RenderBox && box.attached && box.hasSize && host != null
          ? MatrixUtils.transformRect(
              box.getTransformTo(host),
              Offset.zero & box.size,
            )
          : null;
    }

    final to = area(widget.selected);
    final from = _from;
    double lane(Rect rect) =>
        widget.axis == Axis.horizontal ? rect.top : rect.left;
    _at = to == null || from == null || (lane(from) - lane(to)).abs() > 1
        ? to
        : Rect.lerp(from, to, CntMotion.standard.transform(_motion.value));
    widget.paint(canvas, _at, [for (final key in widget.cells) ?area(key)]);
  }

  @override
  Widget build(BuildContext context) {
    final painter = _MarkPainter(_paint, _motion);
    return CustomPaint(
      key: _host,
      painter: widget.behind ? painter : null,
      foregroundPainter: widget.behind ? null : painter,
      child: widget.child,
    );
  }
}

/// Lê as áreas na hora de pintar, com o leiaute já pronto: a marca nunca fica
/// um quadro atrás do texto.
class _MarkPainter extends CustomPainter {
  _MarkPainter(this.draw, Listenable motion) : super(repaint: motion);

  final void Function(Canvas canvas) draw;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas);

  @override
  bool shouldRepaint(_MarkPainter old) => true;

  @override
  bool? hitTest(Offset position) => false;
}
