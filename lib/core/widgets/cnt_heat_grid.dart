import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:material_ui/material_ui.dart';

/// O que aconteceu e o que está previsto numa célula. A cor é a do realizado e,
/// sem ele, a do previsto, com hachura.
@immutable
class CntHeatValue {
  const CntHeatValue(this.value, {this.expected = 0});
  const CntHeatValue.expected(this.expected) : value = 0;

  final double value, expected;

  bool get forecast => value == 0 && expected > 0;
  double get shown => forecast ? expected : value;
}

@immutable
class CntHeatRow {
  const CntHeatRow({required this.label, required this.values, this.detail});

  final String label;

  /// Segunda linha do nome, como a classe do ativo.
  final String? detail;

  /// Um por coluna. Nulo é célula sem dado.
  final List<CntHeatValue?> values;

  /// Só o realizado.
  double get total => values.fold(0, (sum, value) => sum + (value?.value ?? 0));
}

/// Intensidade em duas dimensões, como proventos por ativo e mês. Valores em
/// reais.
class CntHeatGrid extends StatelessWidget {
  const CntHeatGrid({
    super.key,
    required this.title,
    required this.columns,
    required this.rows,
    this.rowHeading = 'Ativo',
    this.totalLabel = 'Total',
    this.columnTotals,
    this.scaleMax,
    this.perRow = false,
    this.currentColumn,
    this.missing = CntFormat.missing,
    this.masked = false,
    this.loading = false,
    this.freshness,
    this.onOpen,
    this.openHint,
  });

  final String title;
  final List<String> columns;
  final List<CntHeatRow> rows;
  final String rowHeading;

  /// Nome da coluna e da linha com a soma do realizado.
  final String totalLabel;

  /// Total de cada coluna quando [rows] é só uma página dos dados.
  final List<double>? columnTotals;

  /// Maior valor da escala geral. Passe o de todos os dados quando [rows] é uma
  /// página, para a cor de um valor não mudar com ela.
  final double? scaleMax;

  /// Cada linha com a própria escala.
  final bool perRow;

  /// Mês atual: destacado e à vista na abertura.
  final int? currentColumn;

  /// Célula nula. Zero é sempre um travessão.
  final String missing;
  final bool masked, loading;

  /// Um `CntFreshness`, no rodapé.
  final Widget? freshness;
  final void Function(int row, int column)? onOpen;

  /// "Abrir extrato".
  final String? openHint;

  static const _dots = '•••••';

  static String _number(double value) =>
      CntFormat.decimal(value, decimals: value != 0 && value.abs() < 1 ? 2 : 0);

  CntHeatValue? _at(int row, int column) =>
      column < rows[row].values.length ? rows[row].values[column] : null;

  /// O asterisco avisa que ainda há previsto no mesmo mês.
  String _text(CntHeatValue? value) => masked
      ? _dots
      : value == null
      ? missing
      : value.shown == 0
      ? CntFormat.missing
      : '${_number(value.shown)}'
            '${!value.forecast && value.expected > 0 ? '*' : ''}';

  String _money(double value) =>
      masked ? maskedValueLabel : CntFormat.brl(value);

  String _spoken(CntHeatValue? value) => masked
      ? maskedValueLabel
      : value == null
      ? 'sem dado'
      : value.shown == 0
      ? 'sem valor'
      : [
          if (value.value != 0) CntFormat.brl(value.value),
          if (value.expected > 0) 'a receber ${CntFormat.brl(value.expected)}',
        ].join(', ');

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
      if (box.maxWidth < 1) return const SizedBox.shrink();
      final empty = CntChartTheme.heightFor(box.maxWidth, scale);
      if (loading) {
        return CntAreaSkeleton.custom(
          label: 'Carregando $title',
          child: CntShapedSkeleton.grid(height: empty),
        );
      }
      if (rows.isEmpty || columns.isEmpty) return cntChartEmpty(context, empty);
      return _board(context, box.maxWidth, scale);
    },
  );

  Widget _board(BuildContext context, double width, double scale) {
    const gap = CntChartTheme.stackGap;
    final c = context.cnt, t = context.cntText;
    final theme = context.cntChart, ink = ChartInk(context);
    final touch = MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min;
    final months = columns.length;
    final lead = math.min(
      width * .4,
      (width < CntChartTheme.mediumWidth ? 88.0 : 128.0) * scale,
    );
    final totals = 84.0 * scale;
    final column = math.max(
      CntSize.touch * scale,
      (width - lead - totals - gap) / months - gap,
    );
    final row = math.max(
      touch ? CntSize.touch : CntSize.controlSm,
      (touch || rows.any((r) => r.detail != null)
              ? CntSize.touch
              : CntSize.controlSm) *
          scale,
    );
    final header = CntSize.controlSm * scale;
    double x(int at) => gap + at * (column + gap);
    double y(int at) => header + gap + at * (row + gap);
    final cells = [
      for (var r = 0; r < rows.length; r++)
        for (var m = 0; m < months; m++) Rect.fromLTWH(x(m), y(r), column, row),
    ];
    final bottom = y(rows.length);
    final canvas = Size(x(months) + totals, bottom + row);

    double peak(Iterable<CntHeatRow> of) => of
        .expand((r) => r.values)
        .fold(0, (max, value) => math.max(max, value?.shown ?? 0));
    final general = scaleMax ?? peak(rows);
    final tops = [
      for (final r in rows) perRow ? peak([r]) : general,
    ];
    final sums =
        columnTotals ??
        [
          for (var m = 0; m < months; m++)
            [for (var r = 0; r < rows.length; r++) _at(r, m)?.value ?? 0.0]
                .fold(0.0, (sum, value) => sum + value),
        ];
    final forecasts = rows.any(
      (r) => r.values.any((value) => value?.forecast ?? false),
    );
    final partial =
        !masked &&
        rows.any(
          (r) =>
              r.values.any((v) => v != null && v.value != 0 && v.expected > 0),
        );

    final caption = t.caption;
    void heading(Canvas canvas, int at, Color color) => ink.label(
      canvas,
      TextSpan(
        text: columns[at],
        style: caption.copyWith(
          color: color,
          fontWeight: at == currentColumn ? FontWeight.w600 : null,
        ),
      ),
      Rect.fromLTWH(x(at), 0, column, header),
      at: Alignment.center,
    );
    void name(Canvas canvas, int at, Color color) {
      final detail = rows[at].detail;
      ink.label(
        canvas,
        TextSpan(
          style: t.labelStrong.copyWith(color: color),
          children: [
            TextSpan(text: rows[at].label),
            if (detail != null)
              TextSpan(
                text: '\n$detail',
                style: caption.copyWith(color: c.textSecondary),
              ),
          ],
        ),
        Rect.fromLTWH(0, y(at), lead - CntSpace.x2, row),
        maxLines: detail == null ? 1 : 2,
      );
    }

    void total(
      Canvas canvas,
      double value,
      Rect box, [
      Alignment at = Alignment.centerRight,
    ]) => ink.number(
      canvas,
      masked
          ? maskedSpan(_dots, t.bodyStrong)
          : TextSpan(
              text: value == 0 ? CntFormat.missing : _number(value),
              style: t.bodyStrong,
            ),
      box,
      at: at,
    );

    return ChartCellBoard(
      summary: _summary(sums),
      cells: cells,
      idOf: (i) => (rows[i ~/ months].label, columns[i % months]),
      canvas: canvas,
      first: currentColumn ?? 0,
      reveal: currentColumn,
      onTap: onOpen == null ? null : (i) => onOpen!(i ~/ months, i % months),
      tapHint: openHint,
      describe: (i) =>
          '${rows[i ~/ months].label}, ${columns[i % months]}, '
          '${_spoken(_at(i ~/ months, i % months))}',
      mark: (canvas, i) => heading(canvas, i % months, c.textPrimary),
      lead: (
        width: lead,
        mark: (canvas, i) => name(canvas, i ~/ months, c.textPrimary),
        painter: ChartCellPainter((canvas) {
          ink
            ..label(
              canvas,
              TextSpan(
                text: rowHeading,
                style: caption.copyWith(color: c.textSecondary),
              ),
              Rect.fromLTWH(0, 0, lead - CntSpace.x2, header),
            )
            ..label(
              canvas,
              TextSpan(text: totalLabel, style: t.labelStrong),
              Rect.fromLTWH(0, bottom, lead - CntSpace.x2, row),
            );
          for (var r = 0; r < rows.length; r++) {
            name(canvas, r, c.textSecondary);
          }
        }, [rows, rowHeading, totalLabel, lead, row, ink, c]),
      ),
      painter: ChartCellPainter(
        (canvas) {
          final inks = [for (final step in c.sequential) theme.inkOn(step)];
          for (final (i, cell) in cells.indexed) {
            final value = _at(i ~/ months, i % months);
            final step = masked
                ? null
                : intensityStep(
                    value?.shown,
                    tops[i ~/ months],
                    c.sequential.length,
                  );
            final shape = CntRadius.tags.toRRect(cell);
            final fill = step == null ? c.elevated : c.sequential[step];
            final tint = step == null ? c.textSecondary : inks[step];
            canvas.drawRRect(shape, Paint()..color = fill);
            final style = caption.copyWith(
              color: tint,
              fontWeight: step == null ? null : FontWeight.w600,
            );
            final text = masked
                ? maskedSpan(_dots, style)
                : TextSpan(text: _text(value), style: style);
            if (step != null && value!.forecast) {
              paintAreaPattern(canvas, shape, CntAreaPattern.diagonal, tint);
              // O número fica sobre a cor lisa, para manter o contraste.
              final size = ink.measure(text);
              canvas.drawRRect(
                CntRadius.tags.toRRect(
                  Rect.fromCenter(
                    center: cell.center,
                    width: math.min(cell.width, size.width + CntSpace.x1),
                    height: math.min(cell.height, size.height),
                  ),
                ),
                Paint()..color = fill,
              );
            }
            ink.number(canvas, text, cell.deflate(CntSpace.x0_5));
            if (c.highContrast) {
              canvas.drawRRect(
                shape.deflate(CntStroke.hairline / 2),
                Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = CntStroke.hairline
                  ..color = c.borderStrong,
              );
            }
          }
          for (var m = 0; m < months; m++) {
            heading(
              canvas,
              m,
              m == currentColumn ? c.textPrimary : c.textSecondary,
            );
            total(
              canvas,
              sums[m],
              Rect.fromLTWH(x(m), bottom, column, row),
              Alignment.center,
            );
          }
          if (currentColumn case final now?) {
            canvas.drawRect(
              Rect.fromLTWH(
                x(now),
                header - CntStroke.focus,
                column,
                CntStroke.focus,
              ),
              Paint()..color = c.primary,
            );
          }
          final last = Rect.fromLTWH(x(months), 0, totals, header);
          ink.label(
            canvas,
            TextSpan(
              text: totalLabel,
              style: caption.copyWith(color: c.textSecondary),
            ),
            last,
            at: Alignment.centerRight,
          );
          for (final (r, data) in rows.indexed) {
            total(
              canvas,
              data.total,
              Rect.fromLTWH(x(months), y(r), totals, row),
            );
          }
          total(
            canvas,
            sums.fold(0, (sum, value) => sum + value),
            Rect.fromLTWH(x(months), bottom, totals, row),
          );
        },
        [
          rows,
          columns,
          sums.length,
          columnTotals,
          general,
          perRow,
          currentColumn,
          missing,
          masked,
          totalLabel,
          column,
          row,
          ink,
          c,
        ],
      ),
      reading: (context, i) => _reading(i, sums),
      table: () => (
        columns: [rowHeading, ...columns, totalLabel],
        rows: [
          for (final (r, data) in rows.indexed)
            [
              data.label,
              for (var m = 0; m < months; m++)
                switch (_at(r, m)) {
                  final v? when v.forecast && !masked => '${_text(v)} prev.',
                  final v => _text(v),
                },
              masked ? _dots : _number(data.total),
            ],
          [
            totalLabel,
            for (final sum in sums) masked ? _dots : _number(sum),
            masked ? _dots : _number(sums.fold(0, (a, b) => a + b)),
          ],
        ],
      ),
      legend: masked
          ? null
          : Wrap(
              spacing: CntSpace.x4,
              runSpacing: CntSpace.x1,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CntLegendScale(
                  colors: c.sequential,
                  low: perRow ? 'Menor' : 'Menor, ${CntFormat.brl(_least)}',
                  high: perRow ? 'Maior' : 'Maior, ${CntFormat.brl(general)}',
                ),
                Text(
                  perRow
                      ? 'Escala de cada linha'
                      : 'Mesma escala em todas as linhas',
                  style: caption.copyWith(color: c.textSecondary),
                ),
                if (forecasts)
                  CntLegend(
                    items: [
                      CntLegendItem(
                        label: 'A receber',
                        color: c.primary,
                        mark: CntLegendMark.square,
                        hatched: true,
                      ),
                    ],
                  ),
                if (partial)
                  Text(
                    '* Ainda há a receber',
                    style: caption.copyWith(color: c.textSecondary),
                  ),
              ],
            ),
      freshness: freshness,
    );
  }

  /// O menor valor com cor.
  double get _least {
    final known = [
      for (final row in rows)
        for (final value in row.values)
          if (value != null && value.shown > 0) value.shown,
    ];
    return known.isEmpty ? 0 : known.reduce(math.min);
  }

  Widget _reading(int? i, List<double> sums) {
    CntAmount amount(double? value) =>
        CntAmount(value, size: CntAmountSize.kpiSm, masked: masked);
    if (i == null) {
      return ChartCellReading(
        name: totalLabel,
        value: [amount(sums.fold<double>(0, (sum, value) => sum + value))],
      );
    }
    final months = columns.length;
    final value = _at(i ~/ months, i % months);
    return ChartCellReading(
      name: '${rows[i ~/ months].label} · ${columns[i % months]}',
      value: [
        amount(value?.shown),
        if (!masked && value != null && value.expected > 0)
          CntBadge(
            value.forecast
                ? 'A receber'
                : 'A receber ${CntFormat.brl(value.expected)}',
          ),
      ],
    );
  }

  String _summary(List<double> sums) {
    final scope =
        '$title, ${CntFormat.plural(rows.length, 'linha', 'linhas')} de '
        '${columns.first} a ${columns.last}.';
    if (masked) return '$scope Valores ocultos.';
    var row = 0, column = 0;
    for (var r = 0; r < rows.length; r++) {
      for (var m = 0; m < columns.length; m++) {
        if ((_at(r, m)?.shown ?? 0) > (_at(row, column)?.shown ?? 0)) {
          (row, column) = (r, m);
        }
      }
    }
    final top = _at(row, column);
    return [
      scope,
      if ((top?.shown ?? 0) > 0)
        'Maior valor: ${rows[row].label} em ${columns[column]}, '
            '${_spoken(top)}.',
      '$totalLabel de ${_money(sums.fold(0, (a, b) => a + b))}.',
    ].join(' ');
  }
}
