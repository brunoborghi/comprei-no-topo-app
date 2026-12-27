// Prova de viabilidade da direção Cume em Flutter.
// Cada classe prova uma técnica citada em viabilidade-flutter.md.
// Não é código de produção: os valores vêm fixos, sem tema nem tokens.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

class C {
  static const canvas = Color(0xFF0E0E12);
  static const card = Color(0xFF19191E);
  static const elev = Color(0xFF212127);
  static const t1 = Color(0xFFF1F1F4);
  static const t2 = Color(0xFFB9BAC2);
  static const t3 = Color(0xFF91919B);
  static const borderFaint = Color(0x12FFFFFF);
  static const border = Color(0x1FFFFFFF);
  static const borderStrong = Color(0x38FFFFFF);
  static const primary = Color(0xFFAF97FF);
  static const button = Color(0xFF7B3AEC);
  static const peak = Color(0xFFEBE3FE);
  static const pos = Color(0xFF4BDBA0);
  static const neg = Color(0xFFFC7182);
  static const teal = Color(0xFF2BDAC1);
  static const orange = Color(0xFFFC9252);
}

const _family = 'IBM Plex Sans';
const tabular = [FontFeature.tabularFigures(), FontFeature.liningFigures()];

TextPainter label(String s, {double size = 11, Color color = C.t3, FontWeight weight = FontWeight.w500}) {
  return TextPainter(
    text: TextSpan(text: s, style: TextStyle(fontFamily: _family, fontSize: size, color: color, fontWeight: weight, fontFeatures: tabular)),
    textDirection: TextDirection.ltr,
  )..layout();
}

/// Linha tracejada sem pacote: percorre o caminho com PathMetric.
Path dashed(Path source, double on, double off) {
  final out = Path();
  for (final m in source.computeMetrics()) {
    var d = 0.0;
    while (d < m.length) {
      out.addPath(m.extractPath(d, math.min(d + on, m.length)), Offset.zero);
      d += on + off;
    }
  }
  return out;
}

/// Hachura com espessura constante em qualquer tamanho de forma: recorte + linhas.
void hatch(Canvas canvas, RRect shape, Color color, {double gap = 5, double stroke = 1.6}) {
  canvas.save();
  canvas.clipRRect(shape);
  canvas.drawRRect(shape, Paint()..color = color.withValues(alpha: 0.16));
  final p = Paint()
    ..color = color.withValues(alpha: 0.6)
    ..strokeWidth = stroke;
  final r = shape.outerRect;
  for (var x = r.left - r.height; x < r.right; x += gap) {
    canvas.drawLine(Offset(x, r.bottom), Offset(x + r.height, r.top), p);
  }
  canvas.restore();
}

/// Alfinete: marca uma compra. Círculo de 5 com halo de 11 a 18%.
void pin(Canvas canvas, Offset c, Color color) {
  canvas.drawCircle(c, 11, Paint()..color = color.withValues(alpha: 0.18));
  canvas.drawCircle(c, 5, Paint()..color = color);
}

/// Ponto de chegada: fim da linha, na cor da série, com contorno da superfície.
void endDot(Canvas canvas, Offset c, Color color, {Color surface = C.card, double ripple = 0}) {
  if (ripple > 0) {
    canvas.drawCircle(c, 5 + 30 * ripple, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = color.withValues(alpha: 0.6 * (1 - ripple)));
  }
  canvas.drawCircle(c, 6.5, Paint()..color = surface);
  canvas.drawCircle(c, 4.5, Paint()..color = color);
}

/// Marcador de posição em medidor e faixa.
void knob(Canvas canvas, Offset c, {Color surface = C.card}) {
  canvas.drawCircle(c, 7.5, Paint()..color = surface);
  canvas.drawCircle(c, 5, Paint()..color = C.t1);
}

/// Nível do topo: tracejado de 4 e vão de 5, como em CntPinChart.
void topLevel(Canvas canvas, Offset from, double untilX) {
  final p = Paint()..color = C.t1.withValues(alpha: 0.24)..strokeWidth = 1;
  for (var x = from.dx + 10; x < untilX; x += 9) {
    canvas.drawLine(Offset(x, from.dy), Offset(math.min(x + 4, untilX), from.dy), p);
  }
}

/// Etiqueta do alfinete.
void tag(Canvas canvas, Size size, String text, Offset anchor) {
  final t = label(text, size: 12, color: C.t1);
  final box = Size(t.width + 18, t.height + 12);
  var left = anchor.dx + 12;
  if (left + box.width > size.width - 4) left = anchor.dx - 12 - box.width;
  final top = math.max(0.0, anchor.dy - box.height - 12);
  final r = RRect.fromRectAndRadius(Offset(left, top) & box, const Radius.circular(6));
  canvas.drawRRect(r, Paint()..color = C.elev);
  canvas.drawRRect(r, Paint()..style = PaintingStyle.stroke..color = C.borderStrong);
  t.paint(canvas, Offset(left + 9, top + 6));
}

/// Cartão com canto superelíptico e realce de 1 px no topo.
/// Flutter não tem sombra interna: o realce é um traço recortado pela forma.
class CumeCard extends StatelessWidget {
  const CumeCard({super.key, required this.child, this.radius = 16, this.highlight = false, this.padding = const EdgeInsets.all(20)});
  final Widget child;
  final double radius;
  final bool highlight;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(radius),
      side: const BorderSide(color: C.border),
    );
    return DecoratedBox(
      decoration: ShapeDecoration(color: C.card, shape: shape),
      child: CustomPaint(
        foregroundPainter: highlight ? _TopHighlight(radius) : null,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _TopHighlight extends CustomPainter {
  _TopHighlight(this.radius);
  final double radius;
  @override
  void paint(Canvas canvas, Size size) {
    final shader = ui.Gradient.linear(Offset.zero, Offset(size.width, 0),
        [const Color(0x00FFFFFF), const Color(0x24FFFFFF), const Color(0x00FFFFFF)], [0, 0.5, 1]);
    canvas.drawLine(Offset(radius, 0.5), Offset(size.width - radius, 0.5), Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_TopHighlight old) => old.radius != radius;
}

/// Valor com símbolo e centavos menores, na mesma linha de base.
class Amount extends StatelessWidget {
  const Amount(this.integer, this.cents, {super.key, this.size = 48});
  final String integer;
  final String cents;
  final double size;
  @override
  Widget build(BuildContext context) {
    final big = TextStyle(fontFamily: _family, fontSize: size, fontWeight: FontWeight.w600, color: C.t1, height: 1.05, letterSpacing: -size * 0.02, fontFeatures: tabular);
    final small = big.copyWith(fontSize: size * 0.62, color: C.t2, letterSpacing: 0);
    return Text.rich(TextSpan(children: [
      TextSpan(text: 'R\$ ', style: small),
      TextSpan(text: integer, style: big),
      TextSpan(text: ',$cents', style: small),
    ]));
  }
}

/// Barras mensais: recebido cheio, previsto com hachura, média tracejada.
class DividendBarsPainter extends CustomPainter {
  DividendBarsPainter(this.received, this.forecast, this.months);
  final List<double> received;
  final List<double> forecast;
  final List<String> months;
  @override
  void paint(Canvas canvas, Size size) {
    const axis = 56.0, foot = 22.0, top = 12.0, maxV = 1000.0;
    final plot = Rect.fromLTRB(0, top, size.width - axis, size.height - foot);
    double y(double v) => plot.bottom - v / maxV * plot.height;
    for (final v in <double>[0, 250, 500, 750, 1000]) {
      canvas.drawLine(Offset(plot.left, y(v)), Offset(plot.right, y(v)), Paint()..color = v == 0 ? C.borderStrong : C.borderFaint);
      final t = label(v == 0 ? '0' : 'R\$ ${v.toInt()}');
      t.paint(canvas, Offset(size.width - t.width, y(v) - t.height / 2));
    }
    final n = received.length;
    final bw = plot.width / n * 0.58;
    for (var i = 0; i < n; i++) {
      final cx = plot.left + plot.width / n * (i + 0.5);
      final yr = y(received[i]), yf = y(received[i] + forecast[i]);
      final hasF = forecast[i] > 0;
      if (received[i] > 0) {
        canvas.drawRRect(
          RRect.fromLTRBAndCorners(cx - bw / 2, yr, cx + bw / 2, plot.bottom, topLeft: Radius.circular(hasF ? 0 : 4), topRight: Radius.circular(hasF ? 0 : 4)),
          Paint()..color = C.primary,
        );
      }
      if (hasF) {
        hatch(canvas, RRect.fromLTRBAndCorners(cx - bw / 2, yf, cx + bw / 2, yr - (received[i] > 0 ? 2 : 0), topLeft: const Radius.circular(4), topRight: const Radius.circular(4)), C.primary);
      }
      final t = label(months[i], color: i == n - 1 ? C.t1 : C.t3, weight: i == n - 1 ? FontWeight.w600 : FontWeight.w500);
      t.paint(canvas, Offset(cx - t.width / 2, plot.bottom + 6));
    }
    final avg = received.where((v) => v > 0).fold(0.0, (a, b) => a + b) / received.where((v) => v > 0).length;
    final line = Path()
      ..moveTo(plot.left, y(avg))
      ..lineTo(plot.right, y(avg));
    canvas.drawPath(dashed(line, 3, 3), Paint()..color = C.t3..style = PaintingStyle.stroke);
    label('Média R\$ ${avg.round()}', color: C.t2, weight: FontWeight.w600).paint(canvas, Offset(plot.left + 4, y(avg) - 16));
  }

  @override
  bool shouldRepaint(DividendBarsPainter old) => old.received != received || old.forecast != forecast;
}

/// Assinatura: a série real desenhada com a gramática do alfinete.
/// Nível do topo tracejado, distância do topo hachurada, compras como alfinetes.
class SummitChartPainter extends CustomPainter {
  SummitChartPainter(this.values, {this.buys = const {}, this.cursor}) : super(repaint: cursor);
  final List<double> values;
  final Map<int, bool> buys; // índice da compra -> perto da máxima
  final ValueNotifier<int?>? cursor; // o cursor repinta sem reconstruir o widget
  @override
  void paint(Canvas canvas, Size size) {
    const axis = 64.0, foot = 20.0, top = 40.0;
    final plot = Rect.fromLTRB(0, top, size.width - axis, size.height - foot);
    final lo = values.reduce(math.min) * 0.9, hi = values.reduce(math.max) * 1.04;
    double x(int i) => plot.left + i / (values.length - 1) * (plot.width - 12);
    double y(double v) => plot.bottom - (v - lo) / (hi - lo) * plot.height;
    for (final v in <double>[80, 120, 160]) {
      canvas.drawLine(Offset(plot.left, y(v)), Offset(plot.right, y(v)), Paint()..color = C.borderFaint);
      final t = label('R\$ ${v.toInt()} mil');
      t.paint(canvas, Offset(size.width - t.width, y(v) - t.height / 2));
    }
    var bestI = 0;
    for (var i = 1; i < values.length; i++) {
      if (values[i] >= values[bestI]) bestI = i;
    }
    final best = values[bestI];
    final linePath = Path()..moveTo(x(0), y(values[0]));
    for (var i = 1; i < values.length; i++) {
      linePath.lineTo(x(i), y(values[i]));
    }
    final area = Path.from(linePath)
      ..lineTo(x(values.length - 1), plot.bottom)
      ..lineTo(plot.left, plot.bottom)
      ..close();
    canvas.drawPath(area, Paint()..shader = ui.Gradient.linear(plot.topCenter, plot.bottomCenter, [C.primary.withValues(alpha: 0.20), C.primary.withValues(alpha: 0)]));
    if (bestI < values.length - 1) {
      // distância do topo: hachura recortada pelo vão entre o nível e a série
      final gap = Path()..moveTo(x(bestI), y(best));
      for (var i = bestI + 1; i < values.length; i++) {
        gap.lineTo(x(i), y(values[i]));
      }
      gap
        ..lineTo(x(values.length - 1), y(best))
        ..close();
      canvas.save();
      canvas.clipPath(gap);
      final hp = Paint()..color = C.neg.withValues(alpha: 0.5)..strokeWidth = 1.2;
      for (var hx = plot.left - plot.height; hx < plot.right; hx += 5) {
        canvas.drawLine(Offset(hx, plot.bottom), Offset(hx + plot.height, plot.top), hp);
      }
      canvas.restore();
    }
    topLevel(canvas, Offset(x(bestI), y(best)), plot.right);
    canvas.drawPath(linePath, Paint()..color = C.primary..style = PaintingStyle.stroke..strokeWidth = 2..strokeJoin = StrokeJoin.round..strokeCap = StrokeCap.round);
    final tp = label('TOPO  R\$ ${best.toStringAsFixed(1).replaceAll('.', ',')} mil', size: 10, color: C.t2, weight: FontWeight.w600);
    tp.paint(canvas, Offset(plot.right - tp.width, y(best) - 16));
    for (final b in buys.entries) {
      final at = Offset(x(b.key), y(values[b.key]));
      pin(canvas, at, b.value ? C.neg : C.t1);
      if (b.value) tag(canvas, size, 'Você comprou aqui', at);
    }
    endDot(canvas, Offset(x(values.length - 1), y(values.last)), C.primary);
    final i = cursor?.value;
    if (i != null) {
      canvas.drawLine(Offset(x(i), plot.top - 8), Offset(x(i), plot.bottom), Paint()..color = C.t1.withValues(alpha: 0.22));
      canvas.drawCircle(Offset(x(i), y(values[i])), 6.5, Paint()..color = C.primary.withValues(alpha: 0.28));
      canvas.drawCircle(Offset(x(i), y(values[i])), 3.5, Paint()..color = C.t1);
    }
  }

  @override
  bool shouldRepaint(SummitChartPainter old) => old.values != values || old.buys != buys;
}

/// A história do nome, a mesma série de CntPinChart: sobe, topo, cai, supera.
double storyValue(double x) {
  const peakX = .34, troughX = .56;
  final double base;
  if (x <= peakX) {
    final t = x / peakX;
    base = .20 + .54 * t * t * (.55 + .45 * t);
  } else if (x <= troughX) {
    final t = (x - peakX) / (troughX - peakX);
    base = .74 - .40 * (1 - (1 - t) * (1 - t));
  } else {
    final t = (x - troughX) / (1 - troughX);
    base = .34 + .58 * t * t * (3 - 2 * t);
  }
  final calm = math.min(1.0, (x - peakX).abs() / .05) * math.min(1.0, (1 - x) / .04);
  return base + calm * (.022 * math.sin(x * 61 + 1.3) + .014 * math.sin(x * 137 + .4) + .010 * math.sin(x * 23));
}

/// Arte do alfinete: um recorte da história, sem eixo e sem número.
class PinArtPainter extends CustomPainter {
  PinArtPainter(this.from, this.to, {this.broken = false, this.ripple = 0, this.caption});
  final double from, to, ripple;
  final bool broken;
  final String? caption;
  @override
  void paint(Canvas canvas, Size size) {
    const peakX = .34, low = .13, high = .97, padTop = 30.0, inset = 20.0;
    Offset at(double x) => Offset((x - from) / (to - from) * (size.width - inset), padTop + (1 - (storyValue(x) - low) / (high - low)) * (size.height - padTop - 6));
    for (var i = 1; i <= 3; i++) {
      final rx = (size.width - inset) * i / 4;
      canvas.drawLine(Offset(rx, padTop - 8), Offset(rx, size.height), Paint()..color = C.t1.withValues(alpha: 0.05));
    }
    final solidEnd = broken ? from + (to - from) * 0.78 : to;
    final path = Path()..moveTo(at(from).dx, at(from).dy);
    final rest = Path();
    var started = false;
    for (var i = 1; i <= 80; i++) {
      final x = from + (to - from) * i / 80;
      if (x <= solidEnd) {
        path.lineTo(at(x).dx, at(x).dy);
      } else {
        if (!started) {
          rest.moveTo(at(solidEnd).dx, at(solidEnd).dy);
          started = true;
        }
        rest.lineTo(at(x).dx, at(x).dy);
      }
    }
    final head = at(solidEnd);
    canvas.drawPath(Path.from(path)..lineTo(head.dx, size.height)..lineTo(0, size.height)..close(),
        Paint()..shader = ui.Gradient.linear(const Offset(0, padTop), Offset(0, size.height), [C.primary.withValues(alpha: 0.20), C.primary.withValues(alpha: 0)]));
    final peak = at(peakX);
    if (to > peakX) topLevel(canvas, Offset(math.max(peak.dx, -10), peak.dy), size.width);
    final stroke = Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..color = C.primary;
    canvas.drawPath(path, stroke);
    if (broken) canvas.drawPath(dashed(rest, 3, 6), stroke..color = C.primary.withValues(alpha: 0.5));
    if (from < peakX && to > peakX) pin(canvas, peak, C.neg);
    if (!broken) endDot(canvas, at(to), C.primary, ripple: ripple);
    if (caption != null) label(caption!, size: 11, color: C.t3).paint(canvas, const Offset(0, 0));
  }

  @override
  bool shouldRepaint(PinArtPainter old) => old.from != from || old.to != to || old.broken != broken || old.ripple != ripple;
}

/// Medidor em arco, com três faixas e o marcador na posição.
class MeterPainter extends CustomPainter {
  MeterPainter(this.value);
  final double value; // 0 a 1
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.62), r = size.width * 0.36;
    final rect = Rect.fromCircle(center: c, radius: r);
    const start = 150 * math.pi / 180, sweep = 240 * math.pi / 180, g = 0.035;
    Paint band(Color col) => Paint()..style = PaintingStyle.stroke..strokeWidth = 10..strokeCap = StrokeCap.round..color = col;
    canvas.drawArc(rect, start, sweep / 3 - g, false, band(C.elev));
    canvas.drawArc(rect, start + sweep / 3 + g, sweep / 3 - 2 * g, false, band(C.border));
    canvas.drawArc(rect, start + 2 * sweep / 3 + g, sweep / 3 - g, false, band(C.borderStrong));
    canvas.drawArc(rect, start, sweep * value, false, band(C.primary.withValues(alpha: 0.55)));
    final a = start + sweep * value;
    knob(canvas, c + Offset(math.cos(a), math.sin(a)) * r);
    final n = label('${(value * 100).round()}', size: 26, color: C.t1, weight: FontWeight.w600);
    n.paint(canvas, c - Offset(n.width / 2, n.height / 2 + 4));
    final t = label('Equilibrada', size: 13, color: C.t2);
    t.paint(canvas, c + Offset(-t.width / 2, 14));
  }

  @override
  bool shouldRepaint(MeterPainter old) => old.value != value;
}

/// Disposição do mapa de posições. Função pura: mora em lib/core/utils.
List<Rect> squarify(List<double> values, Rect area) {
  final total = values.fold(0.0, (a, b) => a + b);
  final items = [for (final v in values) v * area.width * area.height / total];
  final out = <Rect>[];
  var rect = area;
  var i = 0;
  while (i < items.length) {
    final side = math.min(rect.width, rect.height);
    double worst(List<double> row) {
      final s = row.fold(0.0, (a, b) => a + b);
      return math.max(side * side * row.reduce(math.max) / (s * s), s * s / (side * side * row.reduce(math.min)));
    }

    final row = <double>[items[i]];
    var j = i + 1;
    while (j < items.length && worst([...row, items[j]]) <= worst(row)) {
      row.add(items[j]);
      j++;
    }
    final thick = row.fold(0.0, (a, b) => a + b) / side;
    final wide = rect.width >= rect.height;
    var off = 0.0;
    for (final it in row) {
      final len = it / thick;
      out.add(wide ? Rect.fromLTWH(rect.left, rect.top + off, thick, len) : Rect.fromLTWH(rect.left + off, rect.top, len, thick));
      off += len;
    }
    rect = wide ? Rect.fromLTRB(rect.left + thick, rect.top, rect.right, rect.bottom) : Rect.fromLTRB(rect.left, rect.top + thick, rect.right, rect.bottom);
    i = j;
  }
  return out;
}

const gainLoss = [Color(0xFFFC7182), Color(0xFF97464F), Color(0xFF4F2D2F), Color(0xFF28282F), Color(0xFF204C38), Color(0xFF248860), Color(0xFF4BDBA0)];
Color gainLossColor(double pct, {double range = 3}) => gainLoss[(((pct + range) / (2 * range)) * 6).round().clamp(0, 6)];
Color inkOn(Color c) => c.computeLuminance() > 0.3 ? C.canvas : C.t1;

class TreemapPainter extends CustomPainter {
  TreemapPainter(this.tickers, this.weights, this.changes);
  final List<String> tickers;
  final List<double> weights;
  final List<double> changes;
  @override
  void paint(Canvas canvas, Size size) {
    final rects = squarify(weights, Offset.zero & size);
    for (var i = 0; i < rects.length; i++) {
      final r = rects[i].deflate(1);
      final col = gainLossColor(changes[i]);
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), Paint()..color = col);
      if (r.width > 58 && r.height > 40) {
        label(tickers[i], size: 14, color: inkOn(col), weight: FontWeight.w600).paint(canvas, r.topLeft + const Offset(10, 8));
        final v = changes[i];
        label('${v >= 0 ? '▲ +' : '▼ −'}${v.abs().toStringAsFixed(1).replaceAll('.', ',')}%', size: 12, color: inkOn(col)).paint(canvas, r.topLeft + const Offset(10, 28));
      }
    }
  }

  @override
  bool shouldRepaint(TreemapPainter old) => old.weights != weights || old.changes != changes;
}

/// Anel de foco único: 2 px afastados 2 px, na forma do alvo.
class FocusRing extends StatelessWidget {
  const FocusRing({super.key, required this.child, this.radius = 10});
  final Widget child;
  final double radius;
  @override
  Widget build(BuildContext context) => CustomPaint(foregroundPainter: _RingPainter(radius), child: child);
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.radius);
  final double radius;
  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius((Offset.zero & size).inflate(3), Radius.circular(radius + 3));
    canvas.drawRRect(r, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = C.primary);
  }

  @override
  bool shouldRepaint(_RingPainter old) => false;
}
