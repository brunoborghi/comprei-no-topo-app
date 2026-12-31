import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_cells.dart';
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
import 'package:comprei_no_topo_app/core/widgets/cnt_readout_text.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:material_ui/material_ui.dart';

export 'package:comprei_no_topo_app/core/utils/cnt_return_charts.dart'
    show CntMonthReturn;

/// Em que meses ganhei e perdi: anos nas linhas e meses nas colunas, com o total
/// do ano e o CDI. Só percentuais: nada some com os valores ocultos.
///
/// Abaixo de 600 px os meses ficam sem número, o total do ano vai para baixo do
/// ano, e o toque abre o valor na leitura.
///
/// O mês estimado tem um ponto no canto, e a leitura diz por quê. O ponto também
/// marca o total do ano que inclui um deles.
class CntReturnsTable extends StatelessWidget {
  const CntReturnsTable({
    super.key,
    required this.months,
    this.title = 'Rentabilidade mensal',
    this.loading = false,
    this.freshness,
  });

  final List<CntMonthReturn> months;

  /// Para o leitor de tela.
  final String title;
  final bool loading;

  /// Um `CntFreshness`, no rodapé.
  final Widget? freshness;

  /// A cor satura neste retorno, para cima e para baixo.
  static const range = 3.0;
  static const _row = 30.0;

  static String _signed(double? value) => value == null
      ? CntFormat.missing
      : '${(value * 10).round() > 0 ? '+' : ''}'
            '${CntFormat.decimal(value, decimals: 1)}';

  static String _percent(double? value) =>
      value == null ? CntFormat.missing : CntFormat.percent(value);

  @override
  Widget build(BuildContext context) => CntPending(
    loading: loading,
    label: 'Carregando $title',
    placeholder: CntShapedSkeleton.grid(rows: 3, height: _row * 4),
    child: LayoutBuilder(
      builder: (context, box) {
        final years = returnYears(months);
        final known = closedMonths(months);
        final closed = [
          for (final m in known) (year: m.year, month: m.month, pct: m.pct),
        ];
        final note = estimatedNote(estimatedCount(known));
        final readout = returnsTableReadout(closed, note: note);
        final results = monthlyResults(closed);
        if (box.maxWidth < 1) return const SizedBox.shrink();
        if (results == null) return CntReadoutText(readout);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x4,
          children: [
            CntStatStrip(
              children: _metrics(
                results,
                note,
                known.any(
                  (m) =>
                      m.estimated &&
                      m.year == results.worstYear &&
                      m.month == results.worstMonth,
                ),
              ),
            ),
            ?CntReadoutText.optional(context, readout),
            _board(context, box.maxWidth, years, readout),
          ],
        );
      },
    ),
  );

  static List<CntMetric> _metrics(
    MonthlyResults results,
    String? note,
    bool worstEstimated,
  ) {
    final month = monthNames[results.worstMonth - 1];
    final year = '${results.worstYear % 100}'.padLeft(2, '0');
    return [
      CntMetric(
        label: 'Meses positivos',
        value: Text('${results.gains} de ${results.total}'),
        caption: note == null ? null : Text(note),
      ),
      CntMetric(
        label: 'Pior mês',
        value: Text(
          '${results.worst} · ${month.substring(0, 3)}/$year',
          semanticsLabel:
              '${results.worst.replaceAll(CntFormat.minus, 'menos ')}, em '
              '$month de ${results.worstYear}',
        ),
        caption: note == null
            ? null
            : Text(worstEstimated ? 'Mês estimado' : note),
      ),
    ];
  }

  Widget _board(
    BuildContext context,
    double width,
    List<CntReturnYear> years,
    CntReadout readout,
  ) {
    const gap = CntChartTheme.stackGap;
    final c = context.cnt, t = context.cntText;
    final theme = context.cntChart, ink = ChartInk(context);
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final compact = width / scale < CntBreakpoint.medium.min;
    final hasCdi = years.any((y) => y.cdiPct != null);
    final extras = compact ? 0 : (hasCdi ? 2 : 1);
    final per = 12 + extras;
    final lead = (compact ? CntSpace.x12 : CntSpace.x10) * scale;
    final total = CntSpace.x12 * scale;
    // Entre os meses e os totais, para não parecerem mais dois meses.
    final aside = compact ? 0.0 : CntSpace.x2;
    final column = (width - lead - aside - extras * (total + gap)) / 12 - gap;
    final header = CntSpace.x6 * scale;
    final row = math.max(
      compact ? CntSize.touch : _row,
      (compact ? CntSpace.x8 : _row) * scale,
    );
    double x(int at) => at < 12
        ? gap + at * (column + gap)
        : gap + 12 * (column + gap) + aside + (at - 12) * (total + gap);
    double y(int at) => header + at * (row + gap);
    final cells = [
      for (var r = 0; r < years.length; r++)
        for (var m = 0; m < per; m++)
          Rect.fromLTWH(x(m), y(r), m < 12 ? column : total, row),
    ];
    final canvas = Size(width - lead, y(years.length));
    final latest = closedMonths(months).last;
    final first = (years.first.year - latest.year) * per + latest.month - 1;
    final open = months.any((m) => m.open && m.known);
    final estimated = months.any((m) => m.estimated && m.known);
    final names = [
      for (final name in monthNames)
        compact ? name[0].toUpperCase() : name.substring(0, 3),
      'Ano',
      'CDI',
    ];
    final caption = t.caption;
    final strong = caption.copyWith(fontWeight: FontWeight.w600);

    (CntReturnYear, CntMonthReturn?) at(int cell) {
      final year = years[cell ~/ per], m = cell % per;
      return (year, m < 12 ? year.months[m] : null);
    }

    String name(int cell) {
      final (year, month) = at(cell);
      final m = cell % per;
      return m >= 12
          ? 'Ano de ${year.year}'
          : '${monthNames[m]} de ${year.year}'
                '${month?.open ?? false ? ', em andamento' : ''}';
    }

    String? yearEstimate(CntReturnYear year) =>
        year.pct == null ? null : estimatedNote(estimatedCount(year.months));

    /// O que ressalvar da célula: o motivo do mês ou quantos entram no ano.
    String? estimate(int cell) {
      final (year, month) = at(cell);
      if (cell % per >= 12) return yearEstimate(year);
      return month != null && month.known && month.estimated
          ? 'Estimado · ${month.estimate}'
          : null;
    }

    ({double? pct, double? cdi}) values(int cell) {
      final (year, month) = at(cell);
      return cell % per >= 12
          ? (pct: year.pct, cdi: year.cdiPct)
          : (pct: month?.pct, cdi: month?.cdiPct);
    }

    void heading(Canvas canvas, int m, Color color) => ink.label(
      canvas,
      TextSpan(
        text: names[m],
        style: caption.copyWith(color: color),
      ),
      Rect.fromLTWH(x(m), 0, m < 12 ? column : total, header),
      at: Alignment.center,
    );
    void year(Canvas canvas, int r, Color color) => ink.label(
      canvas,
      TextSpan(
        style: t.labelStrong.copyWith(color: color),
        children: [
          TextSpan(text: '${years[r].year}'),
          if (compact)
            TextSpan(
              text: '\n${_signed(years[r].pct)}',
              style: caption.copyWith(color: c.textPrimary),
            ),
        ],
      ),
      Rect.fromLTWH(0, y(r), lead - CntSpace.x1, row),
      maxLines: compact ? 2 : 1,
    );

    return ChartCellBoard(
      summary: '$title. ${readout.spoken}',
      cells: cells,
      idOf: (i) => (years[i ~/ per].year, i % per),
      canvas: canvas,
      first: first,
      rowOf: (i) => i ~/ per,
      describe: (i) {
        final v = values(i);
        return [
          name(i),
          v.pct == null ? 'sem dado' : _percent(v.pct),
          ?estimate(i),
          if (v.cdi != null) 'CDI ${_percent(v.cdi)}',
        ].join(', ');
      },
      mark: (canvas, i) => heading(canvas, i % per, c.textPrimary),
      lead: (
        width: lead,
        mark: (canvas, i) => year(canvas, i ~/ per, c.textPrimary),
        painter: ChartCellPainter((canvas) {
          for (var r = 0; r < years.length; r++) {
            year(canvas, r, c.textSecondary);
          }
        }, [months, lead, row, compact, ink, c]),
      ),
      painter: ChartCellPainter((canvas) {
        final inks = [for (final step in c.gainLoss) theme.inkOn(step)];
        for (var m = 0; m < per; m++) {
          heading(canvas, m, c.textSecondary);
        }
        for (final (i, cell) in cells.indexed) {
          final (year, month) = at(i);
          final box = cell.deflate(CntSpace.x0_5);
          if (i % per >= 12) {
            final value = i % per == 12 ? year.pct : year.cdiPct;
            ink.number(
              canvas,
              TextSpan(
                text: i % per == 12
                    ? _signed(value)
                    : value == null
                    ? CntFormat.missing
                    : CntFormat.decimal(value, decimals: 1),
                style: strong.copyWith(
                  color: i % per == 12 ? c.textPrimary : c.textSecondary,
                ),
              ),
              box,
              at: Alignment.centerRight,
            );
            if (i % per == 12 && estimate(i) != null) {
              _dot(canvas, cell, c.textSecondary, theme.surface);
            }
            continue;
          }
          final shape = CntRadius.tags.toRRect(cell);
          final value = month?.pct;
          if (month == null || !month.known) {
            if (compact) {
              _outline(canvas, shape, c.borderFaint);
            } else {
              ink.number(
                canvas,
                TextSpan(
                  text: CntFormat.missing,
                  style: caption.copyWith(color: c.textTertiary),
                ),
                box,
              );
            }
            continue;
          }
          final step = divergingStep(value!, range, c.gainLoss.length);
          canvas.drawRRect(shape, Paint()..color = c.gainLoss[step]);
          if (!compact) {
            ink.number(
              canvas,
              TextSpan(
                text: _signed(value),
                style: strong.copyWith(color: inks[step]),
              ),
              box,
            );
          } else if ((value * 10).round() < 0) {
            // Sem o sinal escrito, a hachura diz que é perda.
            paintAreaPattern(
              canvas,
              shape,
              CntAreaPattern.diagonal,
              inks[step],
            );
          }
          if (month.estimated) {
            _dot(canvas, cell, inks[step], c.gainLoss[step]);
          }
          if (month.open) {
            // A tinta do número: a borda some sobre o verde e o vermelho fortes.
            _dashed(canvas, shape, inks[step]);
          } else if (c.highContrast) {
            _outline(canvas, shape, c.borderStrong);
          }
        }
      }, [months, column, row, compact, per, ink, c]),
      reading: (context, i) => _reading(
        context,
        i == null
            ? (
                name: 'Ano de ${years.first.year}',
                pct: years.first.pct,
                cdi: years.first.cdiPct,
                estimate: yearEstimate(years.first),
              )
            : (
                name: name(i),
                pct: values(i).pct,
                cdi: values(i).cdi,
                estimate: estimate(i),
              ),
      ),
      table: () => (
        columns: [
          'Ano',
          for (final name in monthNames) name.substring(0, 3),
          'Total',
          if (hasCdi) 'CDI',
        ],
        rows: [
          for (final y in years)
            [
              '${y.year}',
              for (final m in y.months)
                '${_signed(m?.pct)}${m?.open ?? false ? '*' : ''}'
                    '${m != null && m.known && m.estimated ? ' est.' : ''}',
              _signed(y.pct),
              if (hasCdi) _signed(y.cdiPct),
            ],
        ],
      ),
      legend: Wrap(
        spacing: CntSpace.x4,
        runSpacing: CntSpace.x1,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          CntLegendScale(
            colors: c.gainLoss,
            low: '${CntFormat.percent(-range, decimals: 0)} ou menos',
            high:
                '${CntFormat.percent(range, decimals: 0, showPlusSign: true)} '
                'ou mais',
          ),
          if (compact)
            CntLegend(
              items: [
                CntLegendItem(
                  label: 'Perda',
                  color: c.gainLoss.first,
                  mark: CntLegendMark.square,
                  pattern: CntAreaPattern.diagonal,
                  patternInk: theme.inkOn(c.gainLoss.first),
                ),
              ],
            ),
          if (estimated)
            CntLegend(
              items: [CntLegendItem(label: 'Estimado', color: c.textSecondary)],
            ),
          if (open)
            Text(
              'Tracejado: mês em andamento, fora do total',
              style: caption.copyWith(color: c.textSecondary),
            ),
        ],
      ),
      freshness: freshness,
    );
  }

  Widget _reading(
    BuildContext context,
    ({String name, double? pct, double? cdi, String? estimate}) of,
  ) {
    final t = context.cntText;
    final note = t.caption.copyWith(color: context.cnt.textSecondary);
    return ChartCellReading(
      name: of.name,
      value: [CntDelta(of.pct, style: t.kpiSm)],
      detail: [
        if (of.cdi != null) Text('CDI ${_percent(of.cdi)}', style: note),
        if (of.estimate case final text?) Text(text, style: note),
      ],
    );
  }

  /// No canto de cima, com um halo na cor de [surface] para a hachura e o
  /// tracejado não o encobrirem.
  static void _dot(Canvas canvas, Rect cell, Color color, Color surface) {
    final at = cell.topRight + const Offset(-CntSpace.x1_5, CntSpace.x1_5);
    canvas
      ..drawCircle(at, CntSpace.x1 * .75, Paint()..color = surface)
      ..drawCircle(at, CntSpace.x0_5, Paint()..color = color);
  }

  static void _outline(Canvas canvas, RRect shape, Color color) =>
      canvas.drawRRect(
        shape.deflate(CntStroke.hairline / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = CntStroke.hairline
          ..color = color,
      );

  static void _dashed(Canvas canvas, RRect shape, Color color) {
    final edge = Path()..addRRect(shape.deflate(CntStroke.hairline / 2));
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = CntStroke.hairline
      ..color = color;
    for (final metric in edge.computeMetrics()) {
      for (final (from, to) in dashSpans(
        metric.length,
        CntChartTheme.averageDash,
      )) {
        canvas.drawPath(metric.extractPath(from, to), line);
      }
    }
  }
}
