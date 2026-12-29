import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// Situação de uma compra feita perto da máxima.
enum CntCrossingStatus {
  /// O último preço está abaixo do que foi pago.
  crossing,

  /// O preço voltou ao que foi pago, ou passou dele.
  overcome,
}

/// Peça do museu: uma compra perto da máxima, do dia dela até hoje. O nível
/// tracejado é o preço pago e a área abaixo dele é o vale atravessado.
///
/// Recebe tudo pronto: não calcula travessia, percentual nem duração.
class CntCrossingFrame extends StatelessWidget {
  const CntCrossingFrame({
    super.key,
    required this.order,
    required this.ticker,
    required this.prices,
    required this.paid,
    required this.status,
    required this.changePct,
    required this.duration,
    required this.sentence,
    required this.boughtOn,
    required this.paidLabel,
    required this.masked,
    this.onTap,
    this.entrance = false,
  }) : assert(prices.length <= maxPoints);

  /// Quem usa reduz a série antes.
  static const maxPoints = 60;
  static const plotHeight = 148.0;

  /// Posição na coleção, a partir de 1.
  final int order;
  final String ticker;

  /// Do dia da compra ao último pregão, na mesma escala de [paid].
  final List<double> prices;
  final double paid;
  final CntCrossingStatus status;

  /// Do preço pago ao último preço, em pontos de 100.
  final double changePct;

  /// "14 meses", "47 dias".
  final String duration;

  /// A situação na voz escolhida: "Topo superado em 14 meses".
  final String sentence;
  final DateTime boughtOn;

  /// O preço pago com a moeda. Some com [masked].
  final String paidLabel;
  final bool masked;
  final VoidCallback? onTap;

  /// Revela o desenho da esquerda para a direita ao montar. Quem usa garante
  /// uma vez por visita.
  final bool entrance;

  bool get _overcome => status == CntCrossingStatus.overcome;

  /// A peça inteira numa frase. Não usa [sentence]: no tom descontraído ela
  /// pode não dizer a situação, que na tela também está na cor e no sinal.
  String get _spoken {
    final rate = CntFormat.decimal(changePct.abs(), decimals: 1);
    final side = !rate.contains(RegExp('[1-9]'))
        ? 'no preço pago'
        : '$rate% ${changePct > 0 ? 'acima' : 'abaixo'} do preço pago';
    return '$ticker, peça $order: '
        '${_overcome ? 'topo superado em' : 'em travessia há'} $duration, '
        '$side, compra em ${CntFormat.dateBr(boughtOn)}, '
        'pago ${masked ? maskedValueLabel : paidLabel}.';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final note = t.label;
    // Um valor de cartaz não quebra: na largura mínima com texto grande, encolhe.
    Widget poster(String text, TextStyle style) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        text,
        style: style,
        maxLines: 1,
        textScaler: CntTextStyles.displayScaler(context),
      ),
    );
    return CntCardSurface(
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      onTap: onTap,
      child: Semantics(
        container: true,
        label: _spoken,
        excludeSemantics: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CntSpace.x6,
                CntSpace.x6,
                CntSpace.x6,
                CntSpace.x2,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CntSpace.x1,
                children: [
                  Row(
                    spacing: CntSpace.x3,
                    children: [
                      Expanded(
                        child: Text(
                          'Nº ${'$order'.padLeft(2, '0')}',
                          style: t.overline.copyWith(color: c.textSecondary),
                        ),
                      ),
                      CntDelta(
                        changePct,
                        decimals: 1,
                        neutral: !_overcome,
                        style: t.bodyStrong,
                      ),
                    ],
                  ),
                  poster(ticker, t.display),
                ],
              ),
            ),
            RepaintBoundary(
              child: TweenAnimationBuilder(
                tween: Tween(begin: entrance ? 0.0 : 1.0, end: 1.0),
                duration: CntMotion.of(context).deliberate,
                curve: CntMotion.enter,
                builder: (_, reveal, _) => CustomPaint(
                  size: const Size(double.infinity, plotHeight),
                  painter: _CrossingPainter(
                    prices: prices,
                    paid: paid,
                    line: _overcome ? c.primary : c.textSecondary,
                    valley: fadedInk(c.textSecondary, CntOpacity.areaTopLight),
                    gain: fadedInk(c.primary, context.cntChart.areaTop),
                    level: c.textTertiary,
                    pin: c.textPrimary,
                    surface: context.cntChart.surface,
                    reveal: reveal,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CntSpace.x6,
                CntSpace.x4,
                CntSpace.x6,
                CntSpace.x6,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  poster(duration, t.hero),
                  const SizedBox(height: CntSpace.x1),
                  Text(sentence, style: t.body),
                  const SizedBox(height: CntSpace.x3),
                  MaskReveal(
                    masked: masked,
                    child: Text.rich(
                      TextSpan(
                        style: note,
                        children: [
                          TextSpan(
                            text:
                                'Compra em ${CntFormat.dateBr(boughtOn)} · pago ',
                          ),
                          if (masked)
                            maskedSpan('R\$ •••••', note)
                          else
                            TextSpan(text: paidLabel),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Onde cada preço cai no desenho. Separada do pintor para ser testada.
class CntCrossingGeometry {
  CntCrossingGeometry(List<double> prices, double paid, Size size) {
    final known = [
      for (final price in prices)
        if (price.isFinite) price,
    ];
    final area = Rect.fromLTRB(
      CntSpace.x6,
      // Acima do maior valor fica o alfinete, com haste mesmo quando o preço
      // pago é a máxima.
      CntSpace.x10,
      size.width - CntSpace.x6,
      size.height - CntSpace.x3,
    );
    final low = known.fold(paid, math.min), high = known.fold(paid, math.max);
    final span = math.max(high - low, paid.abs() * _minSpan);
    double y(double value) => span == 0
        ? area.center.dy
        : area.center.dy - (value - (low + high) / 2) / span * area.height;
    level = y(paid);
    pinHead = Offset(area.left, CntSpace.x3);
    points = [
      for (final (i, price) in known.indexed)
        Offset(
          known.length == 1
              ? area.right
              : area.left + area.width * i / (known.length - 1),
          y(price),
        ),
    ];
  }

  /// Menor variação que ocupa a altura toda. Sem ela, uma oscilação de
  /// centavos pareceria uma queda funda.
  static const _minSpan = .02;

  late final double level;
  late final Offset pinHead;
  late final List<Offset> points;

  /// Curva que passa pelos pontos sem ultrapassá-los: suavizar não pode cruzar
  /// o preço pago onde o preço não cruzou.
  Path curve() {
    final path = Path();
    if (points.isEmpty) return path;
    path.moveTo(points.first.dx, points.first.dy);
    final last = points.length - 1;
    double rise(int i) => points[i + 1].dy - points[i].dy;
    double slope(int i) {
      if (i == 0) return rise(0);
      if (i == last) return rise(last - 1);
      final a = rise(i - 1), b = rise(i);
      return a * b <= 0 ? 0 : 2 * a * b / (a + b);
    }

    for (var i = 0; i < last; i++) {
      final from = points[i], to = points[i + 1];
      final third = (to.dx - from.dx) / 3;
      path.cubicTo(
        from.dx + third,
        from.dy + slope(i) / 3,
        to.dx - third,
        to.dy - slope(i + 1) / 3,
        to.dx,
        to.dy,
      );
    }
    return path;
  }
}

class _CrossingPainter extends CustomPainter {
  const _CrossingPainter({
    required this.prices,
    required this.paid,
    required this.line,
    required this.valley,
    required this.gain,
    required this.level,
    required this.pin,
    required this.surface,
    required this.reveal,
  });

  final List<double> prices;
  final double paid;
  final Color line, valley, gain, level, pin, surface;

  /// De 0 a 1, da esquerda para a direita.
  final double reveal;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = CntCrossingGeometry(prices, paid, size);
    final CntCrossingGeometry(level: base, :pinHead, :points) = plot;
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(0, 0, size.width * reveal, size.height));
    final curve = plot.curve();
    if (points.length > 1) {
      final area = Path.from(curve)
        ..lineTo(points.last.dx, base)
        ..lineTo(points.first.dx, base)
        ..close();
      for (final (side, color) in [
        (Rect.fromLTRB(0, 0, size.width, base), gain),
        (Rect.fromLTRB(0, base, size.width, size.height), valley),
      ]) {
        canvas
          ..save()
          ..clipRect(side)
          ..drawPath(area, Paint()..color = color)
          ..restore();
      }
    }
    paintTopLevel(canvas, Offset(0, base), size.width, level);
    canvas
      ..drawPath(
        curve,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = CntChartTheme.linePrimary
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawLine(
        pinHead,
        Offset(pinHead.dx, base),
        Paint()
          ..color = pin
          ..strokeWidth = CntStroke.emphasis,
      )
      ..drawCircle(pinHead, CntSize.pin / 2, Paint()..color = pin);
    if (points.isNotEmpty) {
      paintEndDot(canvas, points.last, line, surface: surface);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CrossingPainter old) =>
      !listEquals(old.prices, prices) ||
      old.paid != paid ||
      old.line != line ||
      old.valley != valley ||
      old.gain != gain ||
      old.level != level ||
      old.pin != pin ||
      old.surface != surface ||
      old.reveal != reveal;
}
