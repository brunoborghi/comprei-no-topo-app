import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_hiker.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_story.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

/// A cena da entrada: o caminhante percorre a linha do patrimônio sob um céu que
/// muda com ela. Tudo é função de [progress] e de [pointer]: com os dois
/// parados, nenhum quadro novo é pintado.
///
/// Ocupa a janela inteira e é a mesma nos dois temas. Quem chama descreve a
/// ilustração para o leitor de tela.
class CntTrekScene extends StatelessWidget {
  const CntTrekScene({super.key, required this.progress, this.pointer});

  /// De 0, na Partida, a 6, na Chegada.
  final ValueListenable<double> progress;

  /// O mouse na largura da janela, de -1 a 1. Ignorado com movimento reduzido.
  final ValueListenable<double>? pointer;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt.graphite;
    final still = MediaQuery.disableAnimationsOf(context);
    // O desenho tem a mesma medida em toda largura, e o texto também.
    final styles = CntTheme.textStylesFor(context.cnt, isMobile: false);
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _TrekPainter(
          progress: progress,
          pointer: still ? null : pointer,
          still: still,
          colors: c,
          tag: styles.caption.copyWith(color: c.chromeText, height: 1),
          // O rótulo passa sobre o céu, que clareia na Chegada.
          level: styles.overline.copyWith(
            color: c.chromeText,
            height: 1,
            shadows: [Shadow(color: c.chrome, blurRadius: CntSpace.x1_5)],
          ),
          textScaler: MediaQuery.textScalerOf(context),
        ),
      ),
    );
  }
}

/// Uma cadeia de montanhas. [parallax] é quanto ela anda por px da câmera;
/// [tall], a altura em partes da janela; [scale], a largura de um cume, em px;
/// [haze], quanto da cor da moldura entra no horizonte; [base], a distância do
/// horizonte ao pé.
typedef _Ridge = ({
  double parallax,
  double tall,
  double scale,
  double seed,
  double haze,
  double base,
});

class _TrekPainter extends CustomPainter {
  _TrekPainter({
    required this.progress,
    required this.pointer,
    required this.still,
    required this.colors,
    required this.tag,
    required this.level,
    required this.textScaler,
  }) : super(repaint: Listenable.merge([progress, pointer]));

  final ValueListenable<double> progress;
  final ValueListenable<double>? pointer;
  final bool still;
  final CntColors colors;
  final TextStyle tag, level;
  final TextScaler textScaler;

  static const _line = 3.0;

  /// Desfoque dos halos, em px: o da linha e do alfinete, o da chegada e o das
  /// faíscas.
  static const _glow = 18.0, _endGlow = 25.0, _sparkGlow = 10.0;

  /// Opacidade do véu atrás dos painéis.
  static const _veil = .62;

  static const _ridges = <_Ridge>[
    (parallax: .10, tall: .30, scale: 520, seed: 1.3, haze: .42, base: 30),
    (parallax: .22, tall: .22, scale: 380, seed: 4.1, haze: .66, base: 64),
    (parallax: .42, tall: .15, scale: 300, seed: 7.7, haze: .86, base: 98),
  ];

  static double _random(int i) {
    final v = math.sin(i * 127.1 + 311.7) * 43758.5453;
    return v - v.floorToDouble();
  }

  /// Lugar, raio e brilho de cada estrela, em partes do céu.
  static final _stars = [
    for (var i = 0; i < 120; i++)
      (
        x: _random(i) * 1.4,
        y: _random(i + 500) * .92,
        radius: .5 + _random(i + 900) * 1.1,
        shine: .15 + _random(i + 70) * .65,
      ),
  ];

  static double _span(double v, double from, double length) =>
      ((v - from) / length).clamp(0.0, 1.0);

  static ({Color top, Color horizon}) _sky(double x) {
    const sky = CntAurora.sky;
    var i = 0;
    while (i < sky.length - 2 && x > sky[i + 1].at) {
      i++;
    }
    final from = sky[i], to = sky[i + 1];
    final t = _span(x, from.at, to.at - from.at);
    return (
      top: Color.lerp(from.top, to.top, t)!,
      horizon: Color.lerp(from.horizon, to.horizon, t)!,
    );
  }

  static double _profile(double u, double seed) =>
      .58 * (1 - math.sin(u + seed).abs()) +
      .30 * (1 - math.sin(u * 2.13 + seed * 2.7).abs()) +
      .12 * (1 - math.sin(u * 4.7 + seed).abs());

  static MaskFilter _blur(double radius) =>
      MaskFilter.blur(BlurStyle.normal, radius / 2);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final view = CntTrekView(
      width: size.width,
      height: size.height,
      phone: size.width < CntBreakpoint.tablet.min,
    );
    final x = CntTrek.position(progress.value);
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    _paintBackdrop(canvas, size, view, x);
    // Daqui em diante as coordenadas são as do mundo: a hachura e os pontilhados
    // andam com a linha, e não com a janela.
    canvas.translate(-view.camera(x), 0);
    _paintTrail(canvas, view, x);
    canvas.restore();
  }

  void _paintBackdrop(Canvas canvas, Size size, CntTrekView view, double x) {
    final Size(:width, :height) = size;
    final camera = view.camera(x), mouse = pointer?.value ?? 0;
    final horizon = view.bandTop + view.bandHeight / 2;
    final sky = _sky(x);
    final sunrise = _span(x, .62, .36);
    void fill(Rect area, ui.Gradient shader) =>
        canvas.drawRect(area, Paint()..shader = shader);

    fill(
      Offset.zero & size,
      ui.Gradient.linear(Offset.zero, Offset(0, horizon + 90), [
        sky.top,
        sky.horizon,
      ]),
    );

    final night = _span(x, .28, .24) * (1 - .75 * _span(x, .88, .1));
    final star = Paint();
    for (final s in _stars) {
      canvas.drawCircle(
        Offset((s.x * width - camera * .04 - mouse * 5) % width, s.y * horizon),
        s.radius,
        star..color = fadedInk(colors.chromeText, s.shine * (.25 + .5 * night)),
      );
    }

    if (sunrise > 0) {
      final ahead = view.worldWidth - width - camera;
      final sun = Offset(
        width * .7 + ahead * .08 - mouse * 6,
        horizon + 70 - sunrise * 170,
      );
      fill(
        Rect.fromCircle(center: sun, radius: 420),
        ui.Gradient.radial(
          sun,
          420,
          [
            fadedInk(CntAurora.sunGlow, sunrise),
            fadedInk(CntAurora.sunRim, sunrise),
            fadedInk(CntAurora.sunRim, 0),
          ],
          const [0, .25, 1],
        ),
      );
      canvas.drawCircle(
        sun,
        30,
        Paint()..color = fadedInk(CntAurora.sunDisc, sunrise),
      );
    }

    final euphoria = 1 - _span(x, 0, .45);
    if (euphoria > 0) {
      final at = Offset(width * .3 - camera * .05, horizon - 20);
      fill(
        Rect.fromCircle(center: at, radius: 360),
        ui.Gradient.radial(at, 360, [
          fadedInk(CntAurora.euphoriaGlow, euphoria),
          fadedInk(CntAurora.euphoriaGlow, 0),
        ]),
      );
    }

    final crest = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = CntStroke.hairline
      ..color = fadedInk(
        Color.lerp(sky.horizon, colors.chromeText, .35)!,
        .10 + .14 * sunrise,
      );
    for (final ridge in _ridges) {
      final shift = (camera + mouse * 40) * ridge.parallax;
      final foot = horizon + ridge.base, tall = height * ridge.tall;
      // Os pontos ficam presos à montanha, e não à janela: assim o cume não
      // treme enquanto ela anda.
      const step = 6.0;
      final outline = Path();
      final start = -(shift % step) - step;
      for (var at = start; at <= width + step; at += step) {
        final y =
            foot - tall * _profile((at + shift) / ridge.scale, ridge.seed);
        at == start ? outline.moveTo(at, y) : outline.lineTo(at, y);
      }
      canvas
        ..drawPath(
          Path.from(outline)
            ..lineTo(width + step, height)
            ..lineTo(start, height)
            ..close(),
          Paint()..color = Color.lerp(sky.horizon, colors.chrome, ridge.haze)!,
        )
        ..drawPath(outline, crest);
    }

    // O texto dos painéis e a faixa de paradas continuam legíveis. O véu dos
    // painéis é uma elipse no canto: some antes da linha, sem borda à vista.
    final reach = Size(width * (view.phone ? 1.5 : 1), view.bandTop * 1.2);
    fill(
      Rect.fromLTWH(0, 0, width, math.min(height, reach.height)),
      ui.Gradient.radial(
        Offset.zero,
        1,
        [
          fadedInk(colors.chrome, _veil),
          fadedInk(colors.chrome, _veil),
          fadedInk(colors.chrome, 0),
        ],
        const [0, .4, 1],
        TileMode.clamp,
        Matrix4.diagonal3Values(reach.width, reach.height, 1).storage,
      ),
    );
    fill(
      Rect.fromLTRB(0, height - 130, width, height),
      ui.Gradient.linear(Offset(0, height - 130), Offset(0, height), [
        fadedInk(colors.chrome, 0),
        fadedInk(colors.chrome, .92),
      ]),
    );
  }

  void _paintTrail(Canvas canvas, CntTrekView view, double x) {
    final c = colors;
    final left = view.camera(x), right = left + view.width;
    Offset at(double x) =>
        Offset(view.worldX(x), view.y(CntPinStory.valueAt(x)));
    final here = at(x), peak = at(CntPinStory.peakX);
    final planted = CntPinStory.planted(x);

    /// A linha de [from] a [to], só com os pontos perto da janela.
    Path trace(double from, double to) {
      const room = 40.0;
      double series(double world) =>
          (world - view.margin) / (view.worldWidth - 2 * view.margin);
      final a = math.max(from, series(left - room));
      final b = math.max(a, math.min(to, series(right + room)));
      final start = at(a), end = at(b);
      final path = Path()..moveTo(start.dx, start.dy);
      for (final point in CntPinStory.points) {
        if (point.dx <= a || point.dx >= b) continue;
        path.lineTo(view.worldX(point.dx), view.y(point.dy));
      }
      return path..lineTo(end.dx, end.dy);
    }

    _paintAhead(canvas, view, x);

    if (planted) {
      const dash = 9.0;
      // O primeiro traço à vista, no mesmo passo dos que já saíram dela.
      final hidden = math.max(0, ((left - peak.dx) / dash).floor());
      paintTopLevel(
        canvas,
        peak.translate(hidden * dash, 0),
        math.min(right, view.worldWidth),
        c.topLevel,
      );
      final name = _text('TOPO', level);
      name.paint(
        canvas,
        Offset(
          math.max(peak.dx + 96, left + CntSpace.x4),
          peak.dy - CntSpace.x1_5 - name.height,
        ),
      );
      name.dispose();

      final end = math.min(x, CntPinStory.recross);
      if (end > CntPinStory.peakX && view.worldX(end) > left) {
        final valley = trace(CntPinStory.peakX, end);
        final box = valley.getBounds();
        paintHatchLines(
          canvas,
          valley
            ..lineTo(box.right, peak.dy)
            ..lineTo(box.left, peak.dy)
            ..close(),
          fadedInk(c.pin, CntOpacity.hatch),
        );
      }
    }

    final walked = trace(0, x), box = walked.getBounds();
    final floor = view.bandTop + view.bandHeight + 60;
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas
      ..drawPath(
        Path.from(walked)
          ..lineTo(box.right, floor)
          ..lineTo(box.left, floor)
          ..close(),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, view.bandTop),
            Offset(0, floor),
            [fadedInk(c.primary, CntOpacity.areaTop), fadedInk(c.primary, 0)],
          ),
      )
      ..drawPath(
        walked,
        stroke(fadedInk(c.primary, .85), _line)..maskFilter = _blur(_glow),
      )
      ..drawPath(walked, stroke(c.primary, _line));

    // Os proventos que chegam durante a espera.
    for (var i = 0; i <= 10; i++) {
      final paid = .60 + i * .026;
      if (paid > x) break;
      canvas.drawCircle(
        at(paid).translate(0, -16),
        3.2,
        Paint()..color = c.positive,
      );
    }

    _paintCamp(canvas, at(.748), at(.718), x >= .67 ? 1 : CntOpacity.dimmed);

    for (final stop in CntTrek.stops) {
      if (stop == CntPinStory.peakX) continue;
      final mark = at(stop).translate(0, 18);
      final passed = x >= stop - .001;
      // Um quadrado de 8 px de pé sobre a ponta.
      const half = 4 * math.sqrt2;
      canvas.drawPath(
        Path()..addPolygon([
          mark.translate(0, -half),
          mark.translate(half, 0),
          mark.translate(0, half),
          mark.translate(-half, 0),
        ], true),
        passed
            ? (Paint()..color = c.primary)
            : stroke(fadedInk(c.chromeText, .3), CntStroke.emphasis),
      );
    }

    final height = view.phone ? CntHiker.small : CntHiker.tall;
    if (planted) _paintPlanted(canvas, peak, height * CntHiker.staff);

    if (x >= .975) {
      final end = here.translate(34, -6);
      canvas
        ..drawCircle(end, 12, stroke(fadedInk(c.primary, .45), CntStroke.focus))
        ..drawCircle(
          end,
          CntSize.endDot / 2,
          Paint()
            ..color = c.primary
            ..maskFilter = _blur(_endGlow),
        );
      paintEndDot(canvas, end, c.primary);
    }

    final pose = CntHikerPose.at(x, walked: here.dx, still: still);
    _paintSparks(canvas, here.translate(0, -height), pose.joy);

    final before = at(x - .004), after = at(x + .004);
    paintHiker(
      canvas,
      here,
      c,
      height: height,
      slope: (after - before).direction,
      pose: pose,
    );
  }

  /// O que falta andar, pontilhado. Os pontos são contados do fim da linha para
  /// trás: ficam parados, e o caminhante os apaga ao passar.
  void _paintAhead(Canvas canvas, CntTrekView view, double x) {
    const gap = 10.0;
    final left = math.max(view.worldX(x), view.camera(x));
    final right = view.camera(x) + view.width;
    final points = CntPinStory.points, dots = <Offset>[];
    Offset place(int i) =>
        Offset(view.worldX(points[i].dx), view.y(points[i].dy));
    var from = place(points.length - 1), next = 0.0;
    for (var i = points.length - 2; i >= 0 && from.dx > left; i--) {
      final to = place(i), length = (to - from).distance;
      for (; next < length; next += gap) {
        final dot = Offset.lerp(from, to, next / length)!;
        if (dot.dx > left && dot.dx < right) dots.add(dot);
      }
      next -= length;
      from = to;
    }
    canvas.drawPoints(
      ui.PointMode.points,
      dots,
      Paint()
        ..strokeWidth = CntStroke.focus
        ..strokeCap = StrokeCap.round
        ..color = fadedInk(colors.chromeText, .16),
    );
  }

  /// A barraca e a fogueira da paciência.
  void _paintCamp(Canvas canvas, Offset tent, Offset log, double opacity) {
    final fire = log.translate(0, 2);
    Path lines(Offset origin, List<List<Offset>> strokes) => strokes.fold(
      Path(),
      (path, points) =>
          path..addPolygon([for (final p in points) origin + p], false),
    );
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = CntStroke.focus
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = fadedInk(colors.chromeMuted, opacity);
    canvas
      ..drawPath(
        lines(tent, const [
          [Offset(-22, 0), Offset(0, -32), Offset(22, 0)],
          [Offset(0, -32), Offset(5, 0)],
          [Offset(-30, 0), Offset(30, 0)],
        ]),
        ink,
      )
      ..drawPath(
        lines(fire, const [
          [Offset(-7, 0), Offset(7, -5)],
          [Offset(7, 0), Offset(-7, -5)],
        ]),
        ink,
      )
      ..drawPath(
        Path()
          ..moveTo(fire.dx - 5, fire.dy - 6)
          ..quadraticBezierTo(fire.dx, fire.dy - 24, fire.dx + 5, fire.dy - 6)
          ..close(),
        Paint()..color = fadedInk(colors.warning, opacity),
      );
  }

  /// O alfinete fincado no topo, com a etiqueta. Tem a altura do cajado: é o
  /// mesmo, e a bola aparece acima da cabeça de quem o fincou.
  void _paintPlanted(Canvas canvas, Offset peak, double tall) {
    final c = colors, head = peak.translate(0, -tall);
    canvas
      ..drawLine(
        peak,
        head,
        Paint()
          ..strokeWidth = CntPinMarks.line
          ..strokeCap = StrokeCap.round
          ..color = c.pin,
      )
      ..drawCircle(
        head,
        CntSize.pin / 2,
        Paint()
          ..color = c.pin
          ..maskFilter = _blur(_glow),
      );
    paintPin(canvas, head, c.pin);

    final text = _text('Você comprou aqui', tag);
    final box = Rect.fromLTWH(
      peak.dx - text.width / 2 - CntSpace.x3,
      head.dy - CntSpace.x4 - text.height - CntSpace.x1_5 * 2,
      text.width + CntSpace.x3 * 2,
      text.height + CntSpace.x1_5 * 2,
    );
    final pill = CntRadius.pills.toRRect(box);
    canvas
      ..drawRRect(pill, Paint()..color = c.chromeElevated)
      ..drawRRect(
        pill,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = CntStroke.hairline
          ..color = fadedInk(c.pin, .5),
      );
    text.paint(canvas, box.topLeft + const Offset(CntSpace.x3, CntSpace.x1_5));
    text.dispose();
  }

  /// As faíscas da chegada, em volta do alto da cabeça. Afastam-se com a
  /// alegria, que é função da rolagem.
  void _paintSparks(Canvas canvas, Offset head, double joy) {
    if (joy <= 0) return;
    final c = colors;
    for (final (at, radius, color) in [
      (const Offset(-34, -18), 5.0, c.warning),
      (const Offset(30, -30), 6.0, c.primary),
      (const Offset(-14, -44), 4.0, c.primary),
      (const Offset(44, 2), 4.0, c.warning),
      (const Offset(-46, 10), 3.5, c.positive),
      (const Offset(10, -58), 3.5, c.positive),
    ]) {
      final center = head + at * (.6 + .4 * joy);
      final star = Path()
        ..addPolygon([
          for (var k = 0; k < 8; k++)
            center +
                Offset.fromDirection(
                  k * math.pi / 4,
                  k.isOdd ? radius * .35 : radius,
                ),
        ], true);
      final ink = Paint()..color = fadedInk(color, joy);
      canvas
        ..drawPath(
          star,
          Paint()
            ..color = ink.color
            ..maskFilter = _blur(_sparkGlow),
        )
        ..drawPath(star, ink);
    }
  }

  TextPainter _text(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
    maxLines: 1,
  )..layout();

  @override
  bool shouldRepaint(_TrekPainter old) =>
      old.progress != progress ||
      old.pointer != pointer ||
      old.still != still ||
      old.colors != colors ||
      old.tag != tag ||
      old.level != level ||
      old.textScaler != textScaler;
}
