import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:material_ui/material_ui.dart';

/// Grupo de um marco. A forma do glifo diz o mesmo que a cor.
enum CntJourneyGroup {
  /// Triângulo dourado: o topo superado é o destaque da página.
  tops('Topos'),

  /// Círculo, na cor do texto.
  marks('Marcos'),

  /// Losango, na cor positiva.
  habits('Hábitos');

  const CntJourneyGroup(this.label);
  final String label;

  Color color(CntColors c) => switch (this) {
    tops => c.warning,
    marks => c.textPrimary,
    habits => c.positive,
  };

  /// O glifo num quadrado de lado [side].
  Path glyph(double side) {
    final path = Path();
    switch (this) {
      case tops:
        path
          ..moveTo(side / 2, side * .125)
          ..lineTo(side * .917, side * .875)
          ..lineTo(side * .083, side * .875)
          ..close();
      case marks:
        path.addOval(
          Rect.fromCircle(center: Offset(side / 2, side / 2), radius: side / 3),
        );
      case habits:
        path
          ..moveTo(side / 2, side * .083)
          ..lineTo(side * .917, side / 2)
          ..lineTo(side / 2, side * .917)
          ..lineTo(side * .083, side / 2)
          ..close();
    }
    return path;
  }
}

/// A cabeça do alfinete sozinha, para listas e filtros. Com mais de um marco,
/// mostra a contagem no lugar do glifo.
class CntJourneyHead extends StatelessWidget {
  const CntJourneyHead(
    this.group, {
    super.key,
    this.count = 1,
    this.size = CntSize.avatarSm,
  });

  final CntJourneyGroup group;
  final int count;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: group.color(c),
          ),
          child: count > 1
              ? Padding(
                  padding: const EdgeInsets.all(CntSpace.x1),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$count',
                      textScaler: TextScaler.noScaling,
                      style: context.cntText.labelStrong.copyWith(
                        color: c.card,
                      ),
                    ),
                  ),
                )
              : CustomPaint(painter: _GlyphPainter(group, c.card)),
        ),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.group, this.color);
  final CntJourneyGroup group;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide * 3 / 7;
    canvas
      ..translate((size.width - side) / 2, (size.height - side) / 2)
      ..drawPath(group.glyph(side), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.group != group || old.color != color;
}

/// Um mês com marco sobre uma linha: cabeça, haste e ponto de apoio. O centro
/// do apoio é o meio da borda de baixo, então `Positioned` com
/// `FractionalTranslation(Offset(-.5, -1))` crava o alfinete no ponto.
class CntJourneyPin extends StatelessWidget {
  const CntJourneyPin(
    this.group, {
    super.key,
    this.count = 1,
    this.selected = false,
    this.small = false,
    this.stem = stemShort,
    this.drop,
    this.label,
  });

  /// Do primeiro marco do mês.
  final CntJourneyGroup group;
  final int count;

  /// Cabeça maior e anel.
  final bool selected;

  /// Para uma peça pequena, como o cartão de compartilhar.
  final bool small;

  /// Alterne [stemShort] e [stemLong] em meses vizinhos.
  final double stem;

  /// Queda de 0, no alto, a 1, pousado. Sem ela, já está no lugar.
  final Animation<double>? drop;

  /// "Outubro de 2026, 2 marcos". Sem ele, quem usa descreve o desenho.
  final String? label;

  static const stemShort = 28.0, stemLong = 62.0;

  @override
  Widget build(BuildContext context) {
    final color = group.color(context.cnt);
    final base = small ? CntSpace.x1_5 : CntSize.dot;
    final head = CntJourneyHead(
      group,
      count: count,
      size: small
          ? CntSize.logoXs
          : selected
          ? CntSize.avatarMd
          : CntSize.avatarSm,
    );
    final pin = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (selected)
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: CntStroke.emphasis),
            ),
            child: Padding(
              padding: const EdgeInsets.all(CntSpace.x1),
              child: head,
            ),
          )
        else
          head,
        SizedBox(
          width: CntStroke.emphasis,
          height: stem,
          child: ColoredBox(color: color),
        ),
        SizedBox(
          width: base,
          height: base / 2,
          child: OverflowBox(
            alignment: Alignment.topCenter,
            maxHeight: base,
            child: SizedBox.square(
              dimension: base,
              child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              ),
            ),
          ),
        ),
      ],
    );
    final shown = drop == null ? pin : dropIn(drop!, pin);
    return label == null
        ? ExcludeSemantics(child: shown)
        : Semantics(label: label, selected: selected, child: shown);
  }
}

/// [child] esmaece e cai no lugar enquanto [progress] vai de 0 a 1.
Widget dropIn(Animation<double> progress, Widget child) => FadeTransition(
  opacity: progress.drive(CurveTween(curve: CntMotion.enter)),
  child: AnimatedBuilder(
    animation: progress,
    builder: (_, child) => Transform.translate(
      offset: Offset(
        0,
        -CntPinMarks.drop * (1 - Curves.easeOutBack.transform(progress.value)),
      ),
      child: child,
    ),
    child: child,
  ),
);

/// A vez de [index] numa entrada em sequência. Da décima em diante entram
/// todos juntos, para uma lista longa não atrasar.
Animation<double> inTurn(Animation<double> progress, int index) {
  const step = .06, wait = 9;
  final start = (index < wait ? index : wait) * step;
  return progress.drive(CurveTween(curve: Interval(start, start + .46)));
}
