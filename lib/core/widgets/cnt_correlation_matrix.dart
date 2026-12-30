import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:material_ui/material_ui.dart';

enum CntCorrelationLayout {
  /// Triângulo inferior. Rola para o lado quando não cabe.
  grid,

  /// Pares da maior correlação para a menor, com uma barra cada.
  list,
}

/// O que anda junto na carteira. A leitura traduz o número do par em foco: ao
/// lado da célula ou, com [CntReadings], em cima do desenho e também em repouso.
///
/// O coeficiente não é dinheiro: continua visível com valores ocultos.
class CntCorrelationMatrix extends StatelessWidget {
  const CntCorrelationMatrix({
    super.key,
    required this.labels,
    required this.matrix,
    this.shortLabels,
    this.pairNote,
    this.layout = CntCorrelationLayout.grid,
    this.title = 'Correlação entre classes',
    this.freshness,
    this.loading = false,
  });

  final List<String> labels;

  /// Coeficiente de −1 a 1. Só a metade de baixo é lida. Nulo é par sem meses
  /// em comum.
  final List<List<double?>> matrix;

  /// Nomes dos cabeçalhos de coluna, na ordem de [labels].
  final List<String>? shortLabels;

  /// De onde vem o número: "24 meses comparados".
  final String? Function(int a, int b)? pairNote;
  final CntCorrelationLayout layout;
  final String title;

  /// Um `CntFreshness`, no rodapé.
  final Widget? freshness;
  final bool loading;

  /// Abaixo disto o número sai da célula e fica só na leitura.
  static const _numberCell = 36.0;
  static const _maxCell = 64.0;

  // Um passo antes da ponta: 3:1 sobre o card nos dois temas.
  static Color _negative(CntColors c) => c.diverging[1];
  static Color _positive(CntColors c) => c.diverging[c.diverging.length - 2];

  double? _at(int row, int column) {
    final value = matrix[row][column];
    return value != null && value.isFinite ? value : null;
  }

  String _sentence((int, int) pair) => correlationSentence(
    labels[pair.$1],
    labels[pair.$2],
    _at(pair.$1, pair.$2),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
      final width = box.maxWidth;
      if (width < 1) return const SizedBox.shrink();
      final height = CntChartTheme.heightFor(width, scale);
      if (loading) {
        return CntAreaSkeleton.custom(
          label: 'Carregando $title',
          child: CntShapedSkeleton.grid(columns: 6, rows: 5, height: height),
        );
      }
      if (labels.length < 2) return cntChartEmpty(context, height);
      final pairs = correlationPairs(labels.length);
      final ranked = rankedPairs(pairs, _at);
      return layout == CntCorrelationLayout.list
          ? _list(context, width, scale, [for (final i in ranked) pairs[i]])
          : _grid(context, width, scale, pairs, ranked.first);
    },
  );

  Widget _grid(
    BuildContext context,
    double width,
    double scale,
    List<(int, int)> pairs,
    int top,
  ) {
    const gap = CntChartTheme.stackGap;
    final c = context.cnt, theme = context.cntChart, ink = ChartInk(context);
    final count = labels.length - 1;
    final touch = MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min;
    final lead = math.min(
      width * .4,
      (width < CntChartTheme.mediumWidth ? 92.0 : 136.0) * scale,
    );
    final numbered = _numberCell * scale;
    final double cell = ((width - lead) / count - gap).clamp(
      touch ? CntSize.touch * scale : CntSpace.x6,
      _maxCell * scale,
    );
    final style = context.cntText.caption;
    final header = scale * style.fontSize! * style.height! * 2 + CntSpace.x2;
    final cells = [
      for (final (row, column) in pairs)
        Rect.fromLTWH(
          column * (cell + gap) + gap,
          (row - 1) * (cell + gap) + gap,
          cell,
          cell,
        ),
    ];
    final bottom = count * (cell + gap) + gap;
    final canvas = Size(bottom, bottom + header);
    final names = shortLabels ?? labels;
    void column(Canvas canvas, int at, Color color) => ink.label(
      canvas,
      TextSpan(
        text: names[at],
        style: style.copyWith(color: color),
      ),
      Rect.fromLTWH(at * (cell + gap) + gap, bottom, cell, header),
      at: Alignment.topCenter,
      maxLines: 2,
    );
    void row(Canvas canvas, int at, Color color) => ink.label(
      canvas,
      TextSpan(
        text: labels[at],
        style: context.cntText.label.copyWith(color: color),
      ),
      Rect.fromLTWH(0, (at - 1) * (cell + gap) + gap, lead - CntSpace.x2, cell),
      maxLines: 2,
    );
    // Sem o número, o sinal vai para a hachura.
    final shown = cell >= numbered;
    return _board(
      context,
      width,
      scale,
      pairs: pairs,
      top: top,
      cells: cells,
      canvas: canvas,
      hatchLegend: !shown,
      mark: (canvas, i) => column(canvas, pairs[i].$2, c.textPrimary),
      lead: (
        width: lead,
        painter: ChartCellPainter((canvas) {
          for (var i = 1; i <= count; i++) {
            row(canvas, i, c.textSecondary);
          }
        }, [labels, cell, lead, ink, c]),
        mark: (canvas, i) => row(canvas, pairs[i].$1, c.textPrimary),
      ),
      painter: ChartCellPainter((canvas) {
        final inks = [for (final step in c.diverging) theme.inkOn(step)];
        for (final (i, (r, col)) in pairs.indexed) {
          final value = _at(r, col);
          final step = value == null
              ? null
              : divergingStep(value, 1, c.diverging.length);
          final shape = CntRadius.tags.toRRect(cells[i]);
          canvas.drawRRect(
            shape,
            Paint()..color = step == null ? c.elevated : c.diverging[step],
          );
          final tint = step == null ? c.textSecondary : inks[step];
          if (!shown && value != null && value < 0) {
            paintAreaPattern(canvas, shape, CntAreaPattern.diagonal, tint);
          }
          if (!shown) continue;
          ink.number(
            canvas,
            TextSpan(
              text: value == null
                  ? CntFormat.missing
                  : CntFormat.decimal(value),
              style: style.copyWith(color: tint, fontWeight: FontWeight.w600),
            ),
            cells[i].deflate(CntSpace.x0_5),
          );
        }
        for (var i = 0; i < count; i++) {
          column(canvas, i, c.textSecondary);
        }
      }, [matrix, names, cell, ink, c]),
    );
  }

  Widget _list(
    BuildContext context,
    double width,
    double scale,
    List<(int, int)> pairs,
  ) {
    final c = context.cnt, theme = context.cntChart, ink = ChartInk(context);
    final t = context.cntText;
    final narrow = width < CntChartTheme.mediumWidth * scale;
    final line = scale * t.label.fontSize! * t.label.height!;
    final height = math.max(
      CntSize.touch,
      (narrow ? line * 2 : line) + CntSpace.x3,
    );
    final figure = 52.0 * scale;
    final name = narrow ? width : (width - figure) * .5;
    final track = Rect.fromLTRB(
      narrow ? 0 : name + CntSpace.x4,
      0,
      width - figure,
      CntSize.progress,
    );
    final cells = [
      for (var i = 0; i < pairs.length; i++)
        Rect.fromLTWH(0, i * height, width, height - CntChartTheme.stackGap),
    ];
    return _board(
      context,
      width,
      scale,
      pairs: pairs,
      top: 0,
      cells: cells,
      canvas: Size(width, height * pairs.length),
      hatchLegend: null,
      painter: ChartCellPainter((canvas) {
        for (final (i, (a, b)) in pairs.indexed) {
          final value = _at(a, b);
          final row = cells[i];
          // Em tela estreita, o nome fica em cima da barra.
          final upper = narrow
              ? Rect.fromLTWH(0, row.top + CntSpace.x1, width, line)
              : row;
          final lower = narrow
              ? Rect.fromLTRB(0, upper.bottom, width, row.bottom)
              : row;
          ink
            ..label(
              canvas,
              TextSpan(text: '${labels[a]} e ${labels[b]}', style: t.label),
              Rect.fromLTRB(0, upper.top, name, upper.bottom),
            )
            ..number(
              canvas,
              TextSpan(
                text: value == null
                    ? CntFormat.missing
                    : CntFormat.decimal(value),
                style: value == null
                    ? t.labelStrong.copyWith(color: c.textSecondary)
                    : t.labelStrong,
              ),
              Rect.fromLTRB(
                width - figure + CntSpace.x2,
                lower.top,
                width,
                lower.bottom,
              ),
              at: Alignment.centerRight,
            );
          final bar = track.shift(
            Offset(0, lower.center.dy - track.height / 2),
          );
          canvas.drawRRect(
            CntRadius.pills.toRRect(bar),
            Paint()..color = c.elevated,
          );
          final zero = bar.center.dx;
          if (value != null) {
            final end = zero + value.clamp(-1, 1) * bar.width / 2;
            canvas.drawRRect(
              CntRadius.tags.toRRect(
                Rect.fromLTRB(
                  math.min(zero, end),
                  bar.top,
                  math.max(zero, end),
                  bar.bottom,
                ),
              ),
              Paint()..color = value < 0 ? _negative(c) : _positive(c),
            );
          }
          canvas.drawLine(
            Offset(zero, bar.top - CntSpace.x1),
            Offset(zero, bar.bottom + CntSpace.x1),
            Paint()
              ..color = theme.zeroLine
              ..strokeWidth = CntStroke.hairline,
          );
        }
      }, [matrix, labels, width, ink, c]),
    );
  }

  Widget _board(
    BuildContext context,
    double width,
    double scale, {
    required List<(int, int)> pairs,
    required int top,
    required List<Rect> cells,
    required Size canvas,
    required CustomPainter painter,
    required bool? hatchLegend,
    ChartLead? lead,
    void Function(Canvas canvas, int cell)? mark,
  }) {
    final c = context.cnt, t = context.cntText;
    final told = CntReadings.of(context);
    final sentences = [for (final pair in pairs) _sentence(pair)];
    // A maior frase reserva a altura: o desenho não se move com o foco.
    final longest = sentences.reduce((a, b) => b.length > a.length ? b : a);
    Widget reading(int i) {
      final note = pairNote?.call(pairs[i].$1, pairs[i].$2);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              if (told)
                Visibility(
                  visible: false,
                  maintainState: true,
                  maintainAnimation: true,
                  maintainSize: true,
                  child: Text(longest, style: t.bodyStrong),
                ),
              Text(sentences[i], style: t.bodyStrong),
            ],
          ),
          if (told ? pairNote != null : note != null)
            Text(
              note ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.caption.copyWith(color: c.textSecondary),
            ),
        ],
      );
    }

    final known = _at(pairs[top].$1, pairs[top].$2) != null;
    return ChartCellBoard(
      summary:
          '$title, ${CntFormat.plural(pairs.length, 'par', 'pares')}. '
          '${known ? 'Maior correlação: ' : ''}${sentences[top]}.',
      cells: cells,
      idOf: (i) => (labels[pairs[i].$1], labels[pairs[i].$2]),
      canvas: canvas,
      painter: painter,
      lead: lead,
      mark: mark,
      first: top,
      describe: (i) =>
          [sentences[i], ?pairNote?.call(pairs[i].$1, pairs[i].$2)].join('. '),
      reading: (context, i) => told ? reading(i ?? top) : null,
      tooltip: told ? null : (context, i) => reading(i),
      tooltipOnPin: true,
      table: () => (
        columns: ['Par', 'Correlação', if (pairNote != null) 'Amostra'],
        rows: [
          for (final (a, b) in pairs)
            [
              '${labels[a]} e ${labels[b]}',
              switch (_at(a, b)) {
                final value? => CntFormat.decimal(value),
                null => CntFormat.missing,
              },
              if (pairNote != null) pairNote!(a, b) ?? CntFormat.missing,
            ],
        ],
      ),
      legend: hatchLegend == null
          ? CntLegend(
              items: [
                CntLegendItem(label: 'Andam juntos', color: _positive(c)),
                CntLegendItem(
                  label: 'Em sentidos opostos',
                  color: _negative(c),
                ),
              ],
            )
          : Wrap(
              spacing: CntSpace.x4,
              runSpacing: CntSpace.x1,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CntLegendScale(
                  colors: c.diverging,
                  low: '${CntFormat.minus}1, opostos',
                  high: '+1, juntos',
                ),
                if (hatchLegend)
                  CntLegend(
                    items: [
                      CntLegendItem(
                        label: 'Negativa',
                        color: c.textSecondary,
                        mark: CntLegendMark.square,
                        hatched: true,
                      ),
                    ],
                  ),
              ],
            ),
      freshness: freshness,
    );
  }
}
