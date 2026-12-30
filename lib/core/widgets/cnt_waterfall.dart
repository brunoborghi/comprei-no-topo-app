import 'dart:math' as math;
import 'dart:ui' show Picture, PictureRecorder;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_cells.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_entrance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// Um passo da conta, em reais. O sinal de [value] diz se soma ou subtrai.
@immutable
class CntWaterfallStep {
  const CntWaterfallStep(this.label, double this.value);

  /// O acumulado até aqui. É calculado, para fechar sempre com as parcelas.
  const CntWaterfallStep.total(this.label) : value = null;

  final String label;
  final double? value;
}

/// De que é feito um número: o começo, o que soma, o que subtrai e o total.
/// Em área estreita, vira uma lista com barras horizontais. Ao montar, as barras
/// crescem do zero, uma depois da outra. Os textos já estão no lugar.
class CntWaterfall extends StatelessWidget {
  const CntWaterfall({
    super.key,
    required this.title,
    required this.steps,
    this.height,
    this.masked = false,
    this.loading = false,
    this.freshness,
  });

  final String title;

  /// O primeiro é o começo. Um [CntWaterfallStep.total] no meio é um subtotal.
  final List<CntWaterfallStep> steps;

  /// Sem altura, vale a da largura. A lista tem a altura das linhas.
  final double? height;
  final bool masked, loading;

  /// Um `CntFreshness`, no rodapé.
  final Widget? freshness;

  /// Opacidade da barra do total.
  static const _totalFill = .8;

  /// Largura de cada passo para o nome e o valor caberem na barra em pé.
  static const _minSlot = 84.0;
  static const _maxBar = 72.0;

  double _amount(int i, List<({double from, double to})> spans) =>
      steps[i].value ?? spans[i].to;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
      final width = box.maxWidth;
      if (width < 1) return const SizedBox.shrink();
      final height = this.height ?? CntChartTheme.heightFor(width, scale);
      if (loading) {
        return CntAreaSkeleton.custom(
          label: 'Carregando $title',
          child: CntShapedSkeleton.columns(height: height),
        );
      }
      if (steps.isEmpty) return cntChartEmpty(context, height);
      final list =
          width < CntChartTheme.mediumWidth ||
          width / steps.length < _minSlot * scale;
      return CntEntrance(
        builder: (context, progress) =>
            _board(context, width, height, scale, progress, list: list),
      );
    },
  );

  Widget _board(
    BuildContext context,
    double width,
    double height,
    double scale,
    Animation<double> progress, {
    required bool list,
  }) {
    final c = context.cnt, t = context.cntText;
    final theme = context.cntChart, ink = ChartInk(context);
    final spans = waterfallSpans([for (final step in steps) step.value]);
    final low = spans.fold(0.0, (m, s) => math.min(m, math.min(s.from, s.to)));
    final high = spans.fold(0.0, (m, s) => math.max(m, math.max(s.from, s.to)));
    final range = high == low ? 1.0 : high - low;
    final count = steps.length;

    final value = t.labelStrong;
    final figure = scale * value.fontSize! * value.height!;
    final label = t.caption.copyWith(color: c.textSecondary);
    final names = scale * label.fontSize! * label.height! * 2;
    const bar = CntSpace.x3;
    final row = math.max(CntSize.touch, figure + bar + CntSpace.x4);

    // Onde o valor cai no eixo: na altura ou, na lista, na largura.
    final area = list
        ? Rect.fromLTWH(0, 0, width, row * count)
        : Rect.fromLTRB(
            0,
            figure + CntSpace.x1,
            width,
            height - names - CntSpace.x2,
          );
    double along(double amount) => list
        ? (amount - low) / range * width
        : area.bottom - (amount - low) / range * area.height;
    final slot = width / count;
    final thickness = math.min(
      _maxBar * scale,
      slot * (1 - CntChartTheme.barGapRatio),
    );
    final cells = [
      for (var i = 0; i < count; i++)
        list
            ? Rect.fromLTWH(0, i * row, width, row - CntChartTheme.stackGap)
            : Rect.fromLTWH(i * slot, 0, slot, height),
    ];
    Rect shape(int i) {
      final a = along(spans[i].from), b = along(spans[i].to);
      // Parcela pequena ainda se vê, sem passar para o outro lado do começo.
      final from = math.min(a, b);
      final length = math.max((a - b).abs(), CntStroke.focus);
      return list
          ? Rect.fromLTWH(from, i * row + figure + CntSpace.x1_5, length, bar)
          : Rect.fromLTWH(
              (i + .5) * slot - thickness / 2,
              from,
              thickness,
              length,
            );
    }

    String short(double amount) {
      final parts = CntFormat.moneyParts(amount, compact: true);
      return 'R\$${CntFormat.thinSpace}${parts.whole}${parts.cents}'
          '${parts.unit.isEmpty ? '' : '\u00A0${parts.unit}'}';
    }

    InlineSpan figureOf(int i) {
      if (masked) return maskedSpan('R\$ •••••', value);
      final amount = _amount(i, spans);
      final sign = steps[i].value == null || i == 0
          ? (amount < 0 ? CntFormat.minus : '')
          : CntFormat.moneyParts(amount, signed: true).sign;
      return TextSpan(text: '$sign${short(amount)}', style: value);
    }

    final subtracts = steps.any((step) => (step.value ?? 0) < 0);
    return ChartCellBoard(
      summary: _summary(spans),
      cells: cells,
      outlines: [for (var i = 0; i < count; i++) shape(i)],
      idOf: (i) => steps[i].label,
      canvas: Size(width, list ? row * count : height),
      describe: (i) => _describe(i, spans),
      reading: (context, i) {
        final at = i ?? count - 1;
        final amount = _amount(at, spans);
        final part = steps[at].value != null && at > 0;
        return ChartCellReading(
          name: part && !masked
              ? '${steps[at].label} · acumulado '
                    '${CntFormat.brlWords(spans[at].to)}'
              : steps[at].label,
          value: [
            CntAmount(
              amount,
              size: CntAmountSize.kpiSm,
              signed: part,
              masked: masked,
            ),
          ],
        );
      },
      table: () => (
        columns: ['Passo', 'Valor', 'Acumulado'],
        rows: [
          for (final (i, step) in steps.indexed)
            [
              step.label,
              for (final amount in [_amount(i, spans), spans[i].to])
                masked ? CntChartFrame.maskedAmount : CntFormat.brl(amount),
            ],
        ],
      ),
      legend: CntLegend(
        items: [
          CntLegendItem(label: 'Soma', color: c.primary),
          if (subtracts)
            CntLegendItem(
              label: 'Subtrai',
              color: c.textSecondary,
              mark: CntLegendMark.square,
              hatched: true,
            ),
          if (steps.any((step) => step.value == null))
            CntLegendItem(
              label: 'Total',
              color: CntChartTheme.fade(c.textPrimary, _totalFill),
            ),
        ],
      ),
      freshness: freshness,
      painter: _GrowingPainter(
        progress,
        marks: (canvas, entry) {
          final thin = Paint()
            ..color = theme.zeroLine
            ..strokeWidth = CntStroke.hairline;
          final zero = along(0);
          // A faixa de cada passo, aberta do zero para os dois lados.
          void grow(VoidCallback marks) {
            if (entry >= 1) return marks();
            final open = Path();
            for (var i = 0; i < count; i++) {
              final g = chartMarkGrowth(entry, i, count);
              open.addRect(
                list
                    ? Rect.fromLTRB(
                        zero * (1 - g),
                        i * row,
                        zero + (width - zero) * g,
                        (i + 1) * row,
                      )
                    : Rect.fromLTRB(
                        i * slot,
                        zero - (zero - area.top) * g,
                        (i + 1) * slot,
                        zero + (area.bottom - zero) * g,
                      ),
              );
            }
            canvas
              ..save()
              ..clipPath(open);
            marks();
            canvas.restore();
          }

          // Na lista, a linha para no texto e continua na barra.
          void down(double x, int step, double from, double to) {
            final text = step * row;
            if (from < text) {
              canvas.drawLine(Offset(x, from), Offset(x, text), thin);
            }
            final below = math.max(from, text + figure);
            canvas.drawLine(Offset(x, below), Offset(x, to), thin);
          }

          if (list) {
            for (var i = 0; i < count; i++) {
              down(zero, i, i * row, (i + 1) * row);
            }
          } else {
            canvas.drawLine(Offset(0, zero), Offset(width, zero), thin);
          }
          void paintShape(int i) {
            final box = shape(i);
            // Do fim de um passo ao começo do próximo.
            if (i < count - 1) {
              final level = along(spans[i].to), next = shape(i + 1);
              if (list) {
                down(level, i + 1, box.bottom, next.top);
              } else {
                canvas.drawLine(
                  Offset(box.right, level),
                  Offset(next.left, level),
                  thin,
                );
              }
            }
            final rounded = CntRadius.tags.toRRect(box);
            final amount = steps[i].value;
            if (_amount(i, spans) == 0) {
              // Sem barra, o nível só atravessa o passo.
              canvas.drawLine(
                box.topLeft,
                list ? box.bottomLeft : box.topRight,
                thin,
              );
            } else if (amount != null && amount < 0) {
              paintHatch(canvas, rounded, c.textSecondary);
              canvas.drawRRect(
                rounded.deflate(CntStroke.hairline / 2),
                Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = CntStroke.hairline
                  ..color = c.textSecondary,
              );
            } else {
              canvas.drawRRect(
                rounded,
                Paint()
                  ..color = amount == null
                      ? CntChartTheme.fade(c.textPrimary, _totalFill)
                      : c.primary,
              );
            }
          }

          grow(() => List.generate(count, paintShape));
        },
        texts: (canvas) {
          for (var i = 0; i < count; i++) {
            final box = shape(i);
            final text = figureOf(i);
            final name = TextSpan(
              text: steps[i].label,
              style: list ? t.label : label,
            );
            if (list) {
              final taken = ink.measure(text).width;
              final line = Rect.fromLTWH(0, i * row, width, figure);
              ink
                ..label(
                  canvas,
                  name,
                  Rect.fromLTRB(
                    0,
                    line.top,
                    math.max(0, width - taken - CntSpace.x2),
                    line.bottom,
                  ),
                )
                ..number(canvas, text, line, at: Alignment.centerRight);
            } else {
              ink
                ..number(
                  canvas,
                  text,
                  Rect.fromLTWH(
                    i * slot + CntSpace.x0_5,
                    box.top - figure - CntSpace.x1,
                    slot - CntSpace.x1,
                    figure,
                  ),
                )
                ..label(
                  canvas,
                  name,
                  Rect.fromLTWH(
                    i * slot + CntSpace.x0_5,
                    area.bottom + CntSpace.x2,
                    slot - CntSpace.x1,
                    names,
                  ),
                  at: Alignment.topCenter,
                  maxLines: 2,
                );
            }
          }
        },
        inputs: [steps, masked, width, height, list, ink, c],
      ),
    );
  }

  String _describe(int i, List<({double from, double to})> spans) {
    final step = steps[i];
    final amount = _amount(i, spans);
    if (masked) return '${step.label}, $maskedValueLabel';
    final spoken = CntFormat.brl(amount.abs());
    return step.value == null || i == 0
        ? '${step.label}, ${CntFormat.brl(amount)}'
        : '${step.label}, ${amount < 0 ? 'subtrai' : 'soma'} $spoken, '
              'acumulado ${CntFormat.brl(spans[i].to)}';
  }

  String _summary(List<({double from, double to})> spans) => [
    title,
    if (masked)
      'Valores ocultos'
    else
      for (var i = 0; i < steps.length; i++)
        if (steps[i].value == null)
          '${steps[i].label}: ${CntFormat.brl(spans[i].to)}'
        else if (i == 0)
          'Começa com ${steps[i].label}, ${CntFormat.brl(spans[i].to)}'
        else
          '${steps[i].label} ${steps[i].value! < 0 ? 'subtrai' : 'soma'} '
              '${CntFormat.brl(steps[i].value!.abs())}',
  ].map((part) => '$part.').join(' ');
}

/// Pintura que recebe a entrada, de 0 a 1, e só se repete com ela ou quando muda
/// um dos dados de que depende. Durante a entrada os textos são os mesmos: medir
/// cada um a cada quadro pesaria.
class _GrowingPainter extends CustomPainter {
  _GrowingPainter(
    this.progress, {
    required this.marks,
    required this.texts,
    required this.inputs,
  }) : super(repaint: progress);
  final Animation<double> progress;
  final void Function(Canvas canvas, double entry) marks;
  final void Function(Canvas canvas) texts;
  final List<Object?> inputs;
  Picture? _texts;

  @override
  void paint(Canvas canvas, Size size) {
    marks(canvas, progress.value);
    if (progress.value >= 1) {
      _texts = null;
      return texts(canvas);
    }
    if (_texts == null) {
      final recorder = PictureRecorder();
      texts(Canvas(recorder));
      _texts = recorder.endRecording();
    }
    canvas.drawPicture(_texts!);
  }

  @override
  bool shouldRepaint(_GrowingPainter old) =>
      old.progress != progress || !listEquals(old.inputs, inputs);
}
