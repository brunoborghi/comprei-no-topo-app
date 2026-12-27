import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Brand artwork shared between sign-in and the first portfolio setup.
class CntSummitPanel extends StatelessWidget {
  const CntSummitPanel({
    super.key,
    required this.child,
    required this.sceneHeight,
  });

  final Widget child;
  final double sceneHeight;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return ClipRRect(
      borderRadius: CntRadius.dialogs,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(c.primary.withValues(alpha: .05), c.surface),
              Color.alphaBlend(c.primary.withValues(alpha: .16), c.surface),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            child,
            SizedBox(
              height: sceneHeight,
              child: RepaintBoundary(
                child: CustomPaint(painter: _SummitLandscape(c)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Decorative landscape. No portfolio data or projected returns are shown here.
class _SummitLandscape extends CustomPainter {
  const _SummitLandscape(this.colors);

  final CntColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final dark = colors.isDarkPalette;
    final light = CntColors.brandPeakDot;
    final violet = CntColors.brandGradStart;
    final indigo = CntColors.brandGradEnd;
    final night = colors.graphite.chrome;
    Color blend(Color a, Color b, double amount) => Color.lerp(a, b, amount)!;

    canvas.save();
    canvas.clipRect(bounds);
    final sun = Offset(size.width * .685, size.height * .49);
    final radius = size.shortestSide * .304;
    final glow = dark ? light : CntColors.summitGlow;
    canvas.drawCircle(
      sun,
      radius,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [glow, glow.withValues(alpha: .25)],
        ).createShader(Rect.fromCircle(center: sun, radius: radius)),
    );
    for (final ring in [1.14, 1.32, 1.54]) {
      canvas.drawCircle(
        sun,
        radius * ring,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = glow.withValues(alpha: dark ? .15 : .55),
      );
    }

    canvas.scale(size.width / 700, size.height / 320);
    void ridge(Path crest, Color top, Color base) {
      final shape = Path.from(crest)
        ..lineTo(700, 320)
        ..lineTo(0, 320)
        ..close();
      canvas.drawPath(
        shape,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, base],
          ).createShader(shape.getBounds()),
      );
    }

    final haze = blend(light, violet, .38);
    ridge(
      Path()
        ..moveTo(0, 131)
        ..lineTo(64, 112)
        ..lineTo(92, 120)
        ..lineTo(148, 101)
        ..lineTo(180, 116)
        ..lineTo(208, 112)
        ..lineTo(330, 170)
        ..lineTo(444, 122)
        ..lineTo(509, 136)
        ..lineTo(620, 87)
        ..lineTo(700, 115),
      dark ? blend(night, haze, .46) : haze,
      light,
    );
    final summit = Path()
      ..moveTo(0, 208)
      ..lineTo(75, 175)
      ..lineTo(124, 184)
      ..lineTo(208, 147)
      ..lineTo(238, 151)
      ..lineTo(297, 120)
      ..lineTo(330, 126)
      ..lineTo(407, 78)
      ..lineTo(435, 101)
      ..lineTo(450, 102)
      ..lineTo(497, 132)
      ..lineTo(530, 127)
      ..lineTo(600, 161)
      ..lineTo(700, 139);
    ridge(
      summit,
      dark ? blend(violet, night, .36) : violet,
      blend(violet, light, .48),
    );
    canvas.drawPath(
      Path()
        ..moveTo(407, 78)
        ..lineTo(435, 101)
        ..lineTo(450, 102)
        ..lineTo(497, 132)
        ..lineTo(530, 127)
        ..lineTo(600, 161)
        ..lineTo(374, 227)
        ..lineTo(425, 150)
        ..lineTo(397, 148)
        ..lineTo(419, 122)
        ..close(),
      Paint()..color = light.withValues(alpha: .25),
    );

    final foreground = Path()
      ..moveTo(0, 139)
      ..cubicTo(120, 145, 145, 233, 310, 199)
      ..cubicTo(423, 176, 472, 223, 700, 100);
    ridge(foreground, blend(indigo, violet, .25), blend(indigo, night, .35));
    final valley = Path()
      ..moveTo(0, 246)
      ..cubicTo(178, 280, 210, 195, 360, 232)
      ..cubicTo(477, 264, 607, 171, 700, 167);
    ridge(valley, blend(indigo, night, .46), blend(indigo, night, .84));
    final line = Paint()
      ..color = light.withValues(alpha: .17)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .95;
    for (int i = 0; i < 18; i++) {
      canvas.drawPath(valley.shift(Offset(0, 6.0 + i * 10)), line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SummitLandscape oldDelegate) =>
      colors != oldDelegate.colors;
}
