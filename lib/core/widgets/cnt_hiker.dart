import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_story.dart';
import 'package:material_ui/material_ui.dart';

/// A pose do caminhante. É função do lugar em que ele está, nunca do relógio.
@immutable
class CntHikerPose {
  const CntHikerPose({
    this.phase = 0,
    this.sit = 0,
    this.droop = 0,
    this.joy = 0,
    this.staff = false,
  });

  /// A pose em [x] da série, com [walked] px andados no mundo. Com [still], o
  /// passo não muda: ele aparece de pé, e só as paradas mudam a pose.
  factory CntHikerPose.at(double x, {double walked = 0, bool still = false}) {
    final valley = _near(x, CntPinStory.troughX);
    return CntHikerPose(
      phase: still ? 0 : walked / _stride,
      sit: math.max(valley, _near(x, CntPinStory.campX)),
      droop: valley,
      joy: ((x - _joyFrom) / _joySpan).clamp(0.0, 1.0),
      staff: !CntPinStory.planted(x),
    );
  }

  /// A fase do passo, em radianos. Zero é de pé.
  final double phase;

  /// De 0, de pé, a 1, sentado.
  final double sit;

  /// Ombro e cabeça para a frente, de 0 a 1.
  final double droop;

  /// De 0 a 1: os braços sobem, o passo para e o sorriso aparece.
  final double joy;

  /// Com o alfinete na mão, como cajado.
  final bool staff;

  /// Distância andada, em px, por radiano do passo.
  static const _stride = 11.0;
  static const _sitReach = .012;
  static const _joyFrom = .962, _joySpan = .02;

  static double _near(double x, double stop) =>
      (1 - (x - stop).abs() / _sitReach).clamp(0.0, 1.0);

  @override
  bool operator ==(Object other) =>
      other is CntHikerPose &&
      other.phase == phase &&
      other.sit == sit &&
      other.droop == droop &&
      other.joy == joy &&
      other.staff == staff;

  @override
  int get hashCode => Object.hash(phase, sit, droop, joy, staff);
}

/// O caminhante da entrada, a traço, com os pés em [foot]. [slope] é o ângulo do
/// terreno, em radianos. Todas as medidas são partes de [height].
void paintHiker(
  Canvas canvas,
  Offset foot,
  CntColors colors, {
  required double height,
  double slope = 0,
  CntHikerPose pose = const CntHikerPose(),
}) {
  final s = height;
  final CntHikerPose(:phase, :sit, :droop, :joy, :staff) = pose;
  final ink = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = s * .055
    ..color = colors.chromeText;
  Offset reach(Offset from, double angle, double length) =>
      from + Offset(math.sin(angle), math.cos(angle)) * (length * s);

  canvas
    ..save()
    ..translate(foot.dx, foot.dy)
    ..rotate((-slope * .3).clamp(-.22, .22) * (1 - sit));

  final swing = math.sin(phase) * .55 * (1 - sit) * (1 - joy);
  final hip = Offset(-.08 * sit, -lerpDouble(.45, .20, sit)!) * s;
  final shoulder = hip + Offset(.04 + droop * .08, -.36) * s;
  final armpit = shoulder + Offset(0, .04 * s);
  final head = shoulder + Offset(.03 + droop * .06, -(.13 - droop * .03)) * s;

  canvas
    ..drawLine(
      hip,
      reach(hip, lerpDouble(swing, 1.25, sit)! + joy * .32, .45),
      ink,
    )
    ..drawLine(
      hip,
      reach(hip, lerpDouble(-swing, 1, sit)! - joy * .32, .45),
      ink,
    )
    // A mochila fica atrás do tronco.
    ..drawRRect(
      RRect.fromRectAndRadius(
        (shoulder + Offset(-.22, .02) * s) & Size(.17, .26) * s,
        Radius.elliptical(.05 * s, .05 * s),
      ),
      Paint()..color = colors.primaryButtonBg,
    )
    ..drawLine(hip, shoulder, ink)
    ..drawCircle(head, .09 * s, Paint()..color = colors.chromeText);
  if (joy > .3) {
    canvas.drawArc(
      Rect.fromCircle(center: head.translate(0, -.005 * s), radius: .05 * s),
      .18 * math.pi,
      .64 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = s * .028
        ..color = colors.chrome,
    );
  }

  if (staff) {
    final hand = shoulder + Offset(.22, .16) * s;
    final top = Offset(hand.dx - .02 * s, -CntHiker.staff * s);
    canvas
      ..drawLine(armpit, hand, ink)
      ..drawLine(
        Offset(hand.dx + .06 * s, 0),
        top,
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = s * .04
          ..color = colors.pin,
      )
      ..drawCircle(top, .075 * s, Paint()..color = colors.pin);
  } else {
    final angle = lerpDouble(lerpDouble(-swing * .8, .9, sit), 2.5, joy)!;
    canvas.drawLine(armpit, reach(armpit, angle, .3 + joy * .04), ink);
  }
  final angle = lerpDouble(lerpDouble(swing * .8, .7, sit), -2.5, joy)!;
  canvas
    ..drawLine(armpit, reach(armpit, angle, .28 + joy * .06), ink)
    ..restore();
}

/// O caminhante sozinho, sobre grafite. Na entrada, quem o desenha é
/// `CntTrekScene`.
class CntHiker extends StatelessWidget {
  const CntHiker({
    super.key,
    this.pose = const CntHikerPose(),
    this.height = tall,
    this.slope = 0,
  });

  /// Altura na entrada, e no celular.
  static const tall = 58.0, small = 44.0;

  /// Altura do cajado, em partes da altura dele.
  static const staff = 1.1;

  final CntHikerPose pose;
  final double height, slope;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        // Cabem o cajado, mais alto que a cabeça, e as pernas de quem senta.
        size: Size(height * 1.2, height * 1.25),
        painter: _HikerPainter(pose, height, slope, context.cnt.graphite),
      ),
    ),
  );
}

class _HikerPainter extends CustomPainter {
  const _HikerPainter(this.pose, this.height, this.slope, this.colors);

  final CntHikerPose pose;
  final double height, slope;
  final CntColors colors;

  @override
  void paint(Canvas canvas, Size size) => paintHiker(
    canvas,
    Offset(size.width / 2, size.height - height * .04),
    colors,
    height: height,
    slope: slope,
    pose: pose,
  );

  @override
  bool shouldRepaint(_HikerPainter old) =>
      old.pose != pose ||
      old.height != height ||
      old.slope != slope ||
      old.colors != colors;
}
