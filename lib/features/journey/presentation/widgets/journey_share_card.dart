import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_smooth_path.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:material_ui/material_ui.dart';

/// O ano para compartilhar. Desenhado em [size] e exportado com [pixelRatio],
/// sai em 1080 × 1350. É grafite nos dois temas, ignora a escala de texto do
/// sistema e nunca traz reais, quantidades nem tickers.
class JourneyShareCard extends StatelessWidget {
  const JourneyShareCard(this.year, {super.key});

  final JourneyYearView year;

  static const size = Size(360, 450);
  static const pixelRatio = 3.0;

  @override
  Widget build(BuildContext context) => Theme(
    data: CntTheme.dark(),
    child: MediaQuery(
      data: const MediaQueryData(size: size, disableAnimations: true),
      child: SizedBox.fromSize(size: size, child: _Card(year)),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card(this.year);
  final JourneyYearView year;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final summits = year.summitMonths.length;
    final stats = [
      if (year.contributionMonths case final contributed?)
        ('${contributed.length} de ${year.monthsElapsed}', 'meses com aporte'),
      if (year.incomeGrowthPct case final growth?)
        (
          CntFormat.percent(growth, decimals: 0, showPlusSign: true),
          // Um ano aberto é comparado até o mesmo dia do anterior.
          'proventos sobre ${year.open ? 'o mesmo período de ' : ''}'
              '${year.year - 1}',
        ),
      (CntFormat.plural(summits, 'mês', 'meses'), 'de novo topo'),
      if (year.investingYears > 0)
        (CntFormat.plural(year.investingYears, 'ano', 'anos'), 'investindo'),
    ];
    Widget stat((String, String) item) => Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: c.borderStrong)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: CntSpace.x2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.$1, style: t.figure),
              Text(item.$2, style: t.caption.copyWith(color: c.textSecondary)),
            ],
          ),
        ),
      ),
    );
    const inset = CntSpace.x6;
    return ColoredBox(
      color: c.canvas,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(inset, inset, inset, 0),
            child: Row(
              spacing: CntSpace.x2,
              children: [
                const CntBrandMark(size: CntSize.logoSm),
                Expanded(child: Text('Comprei no Topo', style: t.sectionTitle)),
                Text('Travessia', style: t.label),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned(
                  left: inset,
                  top: CntSpace.x2,
                  child: Text('${year.year}', style: t.posterXl),
                ),
                Positioned.fill(child: _YearLine(year)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(inset),
            child: Column(
              spacing: CntSpace.x4,
              children: [
                for (var i = 0; i < stats.length; i += 2)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: CntSpace.x5,
                    children: [
                      stat(stats[i]),
                      if (i + 1 < stats.length) stat(stats[i + 1]),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A linha do ano, o nível do topo e um alfinete em cada mês com marco.
class _YearLine extends StatelessWidget {
  const _YearLine(this.year);
  final JourneyYearView year;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final pins = <int, List<CntJourneyGroup>>{};
    for (final mark in year.marks) {
      (pins[mark.date.month] ??= []).add(mark.group);
    }
    final months = pins.keys.toList()..sort();
    return LayoutBuilder(
      builder: (context, box) {
        final spots = _spots(box.biggest);
        if (spots.isEmpty) return const SizedBox.shrink();
        final top = spots.values.map((p) => p.dy).reduce(math.min);
        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _LinePainter(
                  spots.values.toList(),
                  top: top,
                  line: c.primary,
                  level: c.textSecondary,
                  end: c.textPrimary,
                ),
              ),
            ),
            for (final (i, month) in months.indexed)
              if (spots[month] case final at?)
                Positioned(
                  left: at.dx,
                  top: at.dy,
                  child: FractionalTranslation(
                    translation: const Offset(-.5, -1),
                    child: CntJourneyPin(
                      pins[month]!.first,
                      count: pins[month]!.length,
                      small: true,
                      stem: i.isEven ? CntSpace.x3 : CntSpace.x6,
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }

  /// Mês → ponto na tela. A linha fica na parte de baixo, sob o ano.
  Map<int, Offset> _spots(Size size) {
    final known = [
      for (final (i, value) in year.wealth.indexed)
        if (value != null) (i + 1, value),
    ];
    if (known.isEmpty) return const {};
    final values = known.map((p) => p.$2);
    final low = values.reduce(math.min), high = values.reduce(math.max);
    final floor = size.height - CntSpace.x3, ceiling = size.height * .68;
    return {
      for (final (month, value) in known)
        month: Offset(
          CntSpace.x5 + (month - 1) / 11 * (size.width - CntSpace.x12),
          high == low
              ? ceiling
              : floor - (value - low) / (high - low) * (floor - ceiling),
        ),
    };
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter(
    this.points, {
    required this.top,
    required this.line,
    required this.level,
    required this.end,
  });

  final List<Offset> points;
  final double top;
  final Color line, level, end;

  @override
  void paint(Canvas canvas, Size size) {
    paintTopLevel(canvas, Offset(0, top), size.width, level);
    canvas.drawPath(
      smoothPath(points),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = CntStroke.focus
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = line,
    );
    canvas.drawCircle(
      points.last,
      CntSize.pinHalo / 2,
      Paint()..color = fadedInk(line, CntOpacity.glow),
    );
    paintEndDot(canvas, points.last, end);
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.points != points ||
      old.top != top ||
      old.line != line ||
      old.level != level ||
      old.end != end;
}
