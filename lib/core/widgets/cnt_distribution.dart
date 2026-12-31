import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_return_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_readout_text.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:material_ui/material_ui.dart';

export 'package:comprei_no_topo_app/core/utils/cnt_return_charts.dart'
    show CntMonthReturn;

/// Como se distribuem os meses: quantos caíram em cada faixa de retorno, com a
/// média e o mês mais recente. Só percentuais: nada some com os valores ocultos.
class CntDistribution extends StatelessWidget {
  const CntDistribution({
    super.key,
    required this.months,
    this.title = 'Distribuição dos meses',
    this.loading = false,
    this.freshness,
  });

  /// O mês em andamento e o sem dado ficam fora.
  final List<CntMonthReturn> months;

  /// Para o leitor de tela.
  final String title;
  final bool loading;

  /// Um `CntFreshness`, no rodapé.
  final Widget? freshness;

  static const monthsNeeded = 12;

  static String _percent(double value) =>
      CntFormat.percent(value, decimals: 1, showPlusSign: true);

  /// "+0,5" ou "+0,25": os limites andam de meio em meio passo.
  static String _limit(double value) {
    final cents = (value * 100).round();
    return '${cents > 0 ? '+' : ''}'
        '${CntFormat.decimal(value, decimals: cents % 100 == 0
            ? 0
            : cents % 10 == 0
            ? 1
            : 2)}';
  }

  static String _range(CntReturnBin bin) =>
      'De ${_limit(bin.from)}% a ${_limit(bin.to)}%';

  static String _short(CntMonthReturn m) =>
      '${monthNames[m.month - 1].substring(0, 3)} '
      '${'${m.year % 100}'.padLeft(2, '0')}';

  static String _long(CntMonthReturn m) =>
      '${monthNames[m.month - 1]} de ${m.year}';

  @override
  Widget build(BuildContext context) => CntPending(
    loading: loading,
    label: 'Carregando $title',
    placeholder: const CntShapedSkeleton.columns(
      height: CntChartTheme.heightMedium,
    ),
    child: LayoutBuilder(
      builder: (context, box) {
        final closed = closedMonths(months);
        final returns = [for (final m in closed) m.pct!];
        final readout = distributionReadout(returns);
        final half = middleHalf(returns);
        if (box.maxWidth < 1) return const SizedBox.shrink();
        if (closed.length < monthsNeeded) return CntReadoutText(readout);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x4,
          children: [
            if (half != null) CntStatStrip(children: [_middle(half, closed)]),
            ?CntReadoutText.optional(context, readout),
            _board(context, box.maxWidth, closed, readout),
          ],
        );
      },
    ),
  );

  static CntMetric _middle(
    ({String low, String high}) half,
    List<CntMonthReturn> closed,
  ) {
    final note = estimatedNote(estimatedCount(closed));
    final (:low, :high) = half;
    final text = low == high ? low : '$low a $high';
    return CntMetric(
      label: 'Faixa central (50%)',
      value: Text(
        text,
        semanticsLabel: text.replaceAll(CntFormat.minus, 'menos '),
      ),
      caption: note == null ? null : Text(note),
    );
  }

  Widget _board(
    BuildContext context,
    double width,
    List<CntMonthReturn> closed,
    CntReadout readout,
  ) {
    const gap = CntChartTheme.stackGap;
    final c = context.cnt, t = context.cntText;
    final theme = context.cntChart, ink = ChartInk(context);
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final bins = returnBins(closed);
    final middle = bins.length ~/ 2;
    final latest = closed.last;
    final mean = closed.fold(0.0, (sum, m) => sum + m.pct!) / closed.length;
    final height = CntChartTheme.heightFor(width, scale);
    final axis = t.axis.copyWith(color: c.textSecondary);
    final count = t.caption.copyWith(
      color: c.textPrimary,
      fontWeight: FontWeight.w600,
    );
    final small = ink.measure(TextSpan(text: '0', style: axis)).height;
    final line = ink.measure(TextSpan(text: '0', style: count)).height;
    // Os limites das pontas ficam centrados na borda da faixa: meia largura do
    // maior deles sobra de cada lado.
    final widest = ink
        .measure(TextSpan(text: _limit(bins.first.from), style: axis))
        .width;
    final side = widest / 2;
    final band = (width - 2 * side) / bins.length;
    // Entre a média, no alto, e as barras, o número e o ponto de chegada.
    final top = small + CntSpace.x2 + line + CntSize.endDot;
    final base = height - small - CntSpace.x1_5;
    final most = bins.fold(0, (n, bin) => math.max(n, bin.months.length));
    double x(double value) =>
        side +
        (value - bins.first.from) /
            (bins.last.to - bins.first.from) *
            band *
            bins.length;
    Rect bar(int i) => Rect.fromLTRB(
      side + i * band + gap / 2,
      base - (base - top) * bins[i].months.length / most,
      side + (i + 1) * band - gap / 2,
      base,
    );
    final cells = [
      for (var i = 0; i < bins.length; i++)
        Rect.fromLTRB(bar(i).left, small + CntSpace.x1, bar(i).right, base),
    ];
    final current = bins.indexWhere((bin) => bin.months.contains(latest));
    final colors = [
      for (var i = 0; i < bins.length; i++)
        i == middle
            ? c.textTertiary
            : i > middle
            ? c.positive
            : c.negative,
    ];
    String months(int n) => CntFormat.plural(n, 'mês', 'meses');
    // De dois em dois quando não cabem todos. As pontas ficam sempre.
    final step = band >= widest + CntSpace.x1 ? 1 : 3;

    return ChartCellBoard(
      summary: '$title de ${months(closed.length)}. ${readout.spoken}',
      cells: cells,
      idOf: (i) => i,
      canvas: Size(width, height),
      first: current,
      describe: (i) => [
        _range(bins[i]).replaceAll(CntFormat.minus, 'menos '),
        months(bins[i].months.length),
        if (bins[i].months.isNotEmpty) bins[i].months.map(_long).join(', '),
      ].join(', '),
      painter: ChartCellPainter((canvas) {
        for (var i = 0; i < bins.length; i++) {
          if (bins[i].months.isEmpty) continue;
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              bar(i),
              topLeft: CntRadius.tags.topLeft,
              topRight: CntRadius.tags.topRight,
            ),
            Paint()..color = colors[i],
          );
        }
        canvas.drawLine(
          Offset(side, base),
          Offset(width - side, base),
          Paint()
            ..color = theme.zeroLine
            ..strokeWidth = CntStroke.hairline,
        );
        final at = x(mean);
        final trace = Paint()
          ..color = c.textPrimary
          ..strokeWidth = CntStroke.hairline;
        for (final (from, to) in dashSpans(
          base - small,
          CntChartTheme.averageDash,
        )) {
          canvas.drawLine(
            Offset(at, small + from),
            Offset(at, small + to),
            trace,
          );
        }
        final label = TextSpan(
          text: 'Média ${_percent(mean)}',
          style: axis.copyWith(color: c.textPrimary),
        );
        final size = ink.measure(label);
        ink.label(
          canvas,
          label,
          Offset(
                (at - size.width / 2).clamp(0, math.max(0, width - size.width)),
                0,
              ) &
              Size(size.width + 1, size.height),
        );
        for (final (i, bin) in bins.indexed) {
          if (bin.months.isEmpty) continue;
          final text = TextSpan(text: '${bin.months.length}', style: count);
          final size = ink.measure(text);
          final lift = i == current ? CntSize.endDot / 2 : 0.0;
          final box = Rect.fromLTWH(
            bar(i).center.dx - size.width / 2 - CntSpace.x0_5,
            bar(i).top - lift - line - CntSpace.x0_5,
            size.width + CntSpace.x1,
            line,
          );
          // A linha da média não passa por cima do número.
          canvas.drawRect(box, Paint()..color = theme.surface);
          ink.number(canvas, text, box);
        }
        paintEndDot(
          canvas,
          Offset(bar(current).center.dx, bar(current).top),
          c.primary,
          surface: theme.surface,
        );
        for (var i = 0; i <= bins.length; i += step) {
          final value = i == bins.length ? bins.last.to : bins[i].from;
          ink.label(
            canvas,
            TextSpan(text: _limit(value), style: axis),
            Rect.fromLTWH(
              side + i * band - widest,
              height - small,
              widest * 2,
              small,
            ),
            at: Alignment.center,
          );
        }
      }, [this.months, width, height, ink, c]),
      reading: (context, i) => ChartCellReading(
        name: i == null
            ? 'Média de ${months(closed.length)}'
            : [
                _range(bins[i]),
                if (bins[i].months.isNotEmpty)
                  bins[i].months.map(_short).join(', '),
              ].join(' · '),
        value: [
          i == null
              ? CntDelta(mean, style: t.kpiSm)
              : Text(months(bins[i].months.length), style: t.kpiSm),
        ],
      ),
      table: () => (
        columns: ['Faixa', 'Meses', 'Quais'],
        rows: [
          for (final bin in bins)
            [
              _range(bin),
              '${bin.months.length}',
              bin.months.isEmpty
                  ? CntFormat.missing
                  : bin.months.map(_short).join(', '),
            ],
        ],
      ),
      legend: CntLegend(
        items: [
          CntLegendItem(
            label: 'Média',
            color: c.textPrimary,
            mark: CntLegendMark.line,
            dash: CntChartTheme.averageDash,
          ),
          CntLegendItem(
            label:
                'Mês mais recente: ${_long(latest)}, ${_percent(latest.pct!)}',
            color: c.primary,
          ),
        ],
      ),
      freshness: freshness,
    );
  }
}
