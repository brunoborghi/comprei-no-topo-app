import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_items.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_entrance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Uma classe em [CntDriftChart]. Pesos de 0 a 100.
@immutable
class CntDriftItem {
  const CntDriftItem({
    required this.label,
    required this.current,
    required this.target,
    this.suggestion,
    this.color,
  });

  final String label;
  final double current, target;

  /// Aporte sugerido em reais. Só em [CntDriftChart.withSuggestion].
  final double? suggestion;

  /// Padrão: a cor da classe [label].
  final Color? color;

  double get drift => current - target;
}

/// Quanto cada classe está longe da meta, da maior distância para a menor. Estar
/// acima ou abaixo não é ganho nem perda: a escala é a divergente. Ao montar, as
/// barras crescem da meta, uma depois da outra. Os textos já estão no lugar.
class CntDriftChart extends StatelessWidget {
  const CntDriftChart({
    super.key,
    required this.items,
    this.tolerance = 2,
    this.limit,
    this.title = 'Desvio da meta por classe',
    this.loading = false,
  }) : _suggestion = false;

  /// Com o aporte sugerido em cada classe.
  const CntDriftChart.withSuggestion({
    super.key,
    required this.items,
    this.tolerance = 2,
    this.limit,
    this.title = 'Desvio da meta por classe',
    this.loading = false,
  }) : _suggestion = true;

  final List<CntDriftItem> items;

  /// Margem aceita, em pontos percentuais.
  final double tolerance;

  /// Só as mais distantes, como as três da Visão geral.
  final int? limit;

  /// Para o leitor de tela.
  final String title;

  /// Primeira carga.
  final bool loading;
  final bool _suggestion;

  @override
  Widget build(BuildContext context) => CntPending(
    loading: loading,
    label: 'Carregando $title',
    placeholder: CntShapedSkeleton.table(
      columns: const [2, 4, 2],
      rows: limit ?? 5,
    ),
    child: _DriftChart(this),
  );
}

class _DriftChart extends StatefulWidget {
  const _DriftChart(this.chart);
  final CntDriftChart chart;

  @override
  State<_DriftChart> createState() => _DriftChartState();
}

class _DriftChartState extends State<_DriftChart> {
  /// Larguras sem a escala do texto. Abaixo de [_wide], a barra desce para a
  /// linha de baixo.
  static const _wide = 480.0, _name = 132.0, _weights = 92.0, _amount = 104.0;
  int? _active;

  void _activate(int? i) {
    if (i != _active) setState(() => _active = i);
  }

  @override
  Widget build(BuildContext context) {
    final chart = widget.chart, tolerance = chart.tolerance;
    final masked = context.select<PrivacyCubit?, bool>(
      (cubit) => cubit?.state ?? false,
    );
    final sorted = [
      for (final item in chart.items)
        if (item.drift.isFinite) item,
    ]..sort((a, b) => b.drift.abs().compareTo(a.drift.abs()));
    if (sorted.isEmpty) {
      return const CntEmptyState(
        kind: CntEmptyKind.unavailable,
        size: CntStateSize.inline,
        title: 'Sem metas para comparar',
      );
    }
    final items = sorted.take(chart.limit ?? sorted.length).toList();
    final reach = driftReach(items.map((item) => item.drift), tolerance);
    String amount(CntDriftItem item) => masked
        ? moneyMask(CntCurrency.brl.symbol)
        : item.suggestion == null
        ? CntFormat.missing
        : CntFormat.brl(item.suggestion!);
    // Por fora da tabela: voltar ao gráfico não refaz a entrada.
    return CntEntrance(
      builder: (context, progress) => CntChartData(
        columns: [
          'Classe',
          'Atual',
          'Meta',
          'Desvio',
          if (chart._suggestion) 'Aporte sugerido',
        ],
        rows: [
          for (final item in items)
            (
              item.label,
              [
                shortPercent(item.current),
                shortPercent(item.target),
                signedPoints(item.drift),
                if (chart._suggestion) amount(item),
              ],
            ),
        ],
        child: CntChartItems(
          summary: _summary(items),
          count: items.length,
          describe: (i) => _describe(items[i], masked),
          active: _active,
          onActive: _activate,
          borderRadius: CntRadius.controls,
          bleed: cntChartRowBleed,
          child: LayoutBuilder(
            builder: (context, box) {
              final scale = MediaQuery.textScalerOf(context).scale(1);
              final wide =
                  box.maxWidth / scale >=
                  _wide + (chart._suggestion ? _amount : 0);
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context, wide, scale),
                  for (final (i, item) in items.indexed)
                    MouseRegion(
                      onEnter: (_) => _activate(i),
                      onExit: (_) => _activate(null),
                      child: cntChartRowVeil(
                        context,
                        active: _active == i,
                        child: _row(context, item, reach, wide, scale, (
                          progress: progress,
                          index: i,
                          count: items.length,
                        )),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  bool _onTarget(CntDriftItem item) =>
      withinTolerance(item.drift, widget.chart.tolerance);

  String _describe(CntDriftItem item, bool masked) => [
    item.label,
    '${shortPercent(item.current)} de ${shortPercent(item.target)}',
    signedPoints(item.drift),
    if (_onTarget(item)) 'na meta',
    if (widget.chart._suggestion)
      if (masked)
        'aporte sugerido: valor oculto'
      else if (item.suggestion case final value?)
        'aporte sugerido de ${CntFormat.moneySpoken(value)}',
  ].join(', ');

  String _summary(List<CntDriftItem> items) {
    final title = widget.chart.title, far = items.first;
    if (_onTarget(far)) return '$title. Todas as classes estão na meta.';
    final others = items.where((item) => !_onTarget(item)).length - 1;
    return '$title. ${far.label} é a mais distante, '
        '${CntFormat.decimal(far.drift.abs(), decimals: 1)} p.p. '
        '${far.drift > 0 ? 'acima' : 'abaixo'}.'
        '${others > 0 ? ' Mais ${CntFormat.plural(others, 'classe fora', 'classes fora')} da margem.' : ''}';
  }

  /// Diz o que cada lado do eixo significa.
  Widget _header(BuildContext context, bool wide, double scale) {
    final style = context.cntText.caption.copyWith(
      color: context.cnt.textSecondary,
    );
    final sides = Row(
      spacing: CntSpace.x4,
      children: [
        Expanded(
          child: Text('Abaixo da meta', style: style, textAlign: TextAlign.end),
        ),
        Expanded(child: Text('Acima da meta', style: style)),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: CntSpace.x1),
      child: wide
          ? _columns(
              scale,
              const SizedBox.shrink(),
              sides,
              Text('Atual e meta', style: style, textAlign: TextAlign.end),
              Text('Aporte sugerido', style: style, textAlign: TextAlign.end),
            )
          : sides,
    );
  }

  Widget _columns(
    double scale,
    Widget name,
    Widget plot,
    Widget weights,
    Widget amount,
  ) => Row(
    spacing: CntSpace.x3,
    children: [
      SizedBox(width: _name * scale, child: name),
      Expanded(child: plot),
      SizedBox(width: _weights * scale, child: weights),
      if (widget.chart._suggestion)
        SizedBox(width: _amount * scale, child: amount),
    ],
  );

  Widget _row(
    BuildContext context,
    CntDriftItem item,
    double reach,
    bool wide,
    double scale,
    _Entry entry,
  ) {
    final c = context.cnt, t = context.cntText;
    final name = Row(
      spacing: CntSpace.x2,
      children: [
        CustomPaint(
          size: CntLegendMarkPainter.sizeOf(CntLegendMark.dot),
          painter: CntLegendMarkPainter(
            CntLegendItem(
              label: item.label,
              color: item.color ?? c.assetClassColor(item.label),
            ),
          ),
        ),
        Expanded(
          child: Wrap(
            spacing: CntSpace.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(item.label, style: t.labelStrong),
              if (_onTarget(item)) const CntBadge('Na meta'),
            ],
          ),
        ),
      ],
    );
    final weights = Text(
      '${shortPercent(item.current)} de ${shortPercent(item.target)}',
      style: t.label,
      textAlign: TextAlign.end,
    );
    final amount = Align(
      alignment: AlignmentDirectional.centerEnd,
      child: CntAmount(item.suggestion, size: CntAmountSize.body),
    );
    final plot = _DriftPlot(
      item: item,
      reach: reach,
      tolerance: widget.chart.tolerance,
      onTarget: _onTarget(item),
      entry: entry,
      height: math.max(wide ? CntSize.touch : CntSpace.x6, 20 * scale),
    );
    if (wide) return _columns(scale, name, plot, weights, amount);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: CntSpace.x2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: CntSpace.x2,
            children: [
              Expanded(child: name),
              weights,
            ],
          ),
          plot,
          if (widget.chart._suggestion)
            Row(
              spacing: CntSpace.x2,
              children: [
                Expanded(child: Text('Aporte sugerido', style: t.label)),
                Flexible(child: amount),
              ],
            ),
        ],
      ),
    );
  }
}

/// A entrada do gráfico e o lugar de uma linha nela.
typedef _Entry = ({Animation<double> progress, int index, int count});

/// A barra de uma classe, com o desvio escrito na ponta.
class _DriftPlot extends StatelessWidget {
  const _DriftPlot({
    required this.item,
    required this.reach,
    required this.tolerance,
    required this.onTarget,
    required this.entry,
    required this.height,
  });

  final CntDriftItem item;
  final double reach, tolerance, height;
  final bool onTarget;
  final _Entry entry;

  /// Menor espaço para a barra mais longa.
  static const _minHalf = CntSpace.x16;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final style = context.cntText.labelStrong;
    final steps = c.diverging, edge = c.highContrast ? 0 : 1;
    final color = onTarget
        ? c.textTertiary
        : steps[item.drift > 0 ? steps.length - 1 - edge : edge];
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth, middle = width / 2;
          // O maior rótulo cabe depois da maior barra, dos dois lados.
          final label = chartTextWidth(context, '+00,0 p.p.', style);
          final beside = middle - label - CntSpace.x2;
          // Com texto grande não sobra barra: o rótulo vai para o outro lado do
          // eixo, que está sempre vazio.
          final across = beside < _minHalf;
          final half = across ? middle : beside;
          final length = item.drift.abs() / reach * half;
          final right = item.drift >= 0;
          final gap = (across ? 0 : length) + CntSpace.x1_5;
          final text = Text(
            signedPoints(item.drift),
            style: style.copyWith(
              color: onTarget ? c.textSecondary : c.textPrimary,
            ),
            maxLines: 1,
            softWrap: false,
          );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _DriftPainter(
                      entry: entry,
                      length: right ? length : -length,
                      half: half,
                      band: math.min(tolerance / reach, 1) * half,
                      color: color,
                      bandColor: c.elevated,
                      edge: context.cntChart.grid,
                      axis: context.cntChart.zeroLine,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: right != across ? middle + gap : null,
                right: right != across ? null : middle + gap,
                top: 0,
                bottom: 0,
                child: Center(widthFactor: 1, child: text),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DriftPainter extends CustomPainter {
  _DriftPainter({
    required this.entry,
    required this.length,
    required this.half,
    required this.band,
    required this.color,
    required this.bandColor,
    required this.edge,
    required this.axis,
  }) : super(repaint: entry.progress);

  final _Entry entry;

  /// Negativo vai para a esquerda.
  final double length;

  /// Comprimento da barra mais longa possível.
  final double half;
  final double band;
  final Color color, bandColor, edge, axis;

  static const _thickness = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2, y = size.height / 2;
    final line = Paint()..strokeWidth = CntStroke.hairline;
    void vertical(double at, Color color) => canvas.drawLine(
      Offset(at, 0),
      Offset(at, size.height),
      line..color = color,
    );
    canvas.drawRect(
      Rect.fromLTRB(x - band, 0, x + band, size.height),
      Paint()..color = bandColor,
    );
    vertical(x - band, edge);
    vertical(x + band, edge);
    if (length != 0) {
      final box = Rect.fromLTRB(
        math.min(x, x + length),
        y - _thickness / 2,
        math.max(x, x + length),
        y + _thickness / 2,
      );
      final tip = CntRadius.tags.toRRect(box);
      final grown = chartMarkGrowth(
        entry.progress.value,
        entry.index,
        entry.count,
      );
      canvas.save();
      if (grown < 1) {
        final open = half * grown;
        canvas.clipRect(Rect.fromLTRB(x - open, 0, x + open, size.height));
      }
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          box,
          topLeft: length < 0 ? tip.tlRadius : Radius.zero,
          bottomLeft: length < 0 ? tip.blRadius : Radius.zero,
          topRight: length > 0 ? tip.trRadius : Radius.zero,
          bottomRight: length > 0 ? tip.brRadius : Radius.zero,
        ),
        Paint()..color = color,
      );
      canvas.restore();
    }
    vertical(x, axis);
  }

  @override
  bool shouldRepaint(_DriftPainter old) =>
      old.entry != entry ||
      old.length != length ||
      old.half != half ||
      old.band != band ||
      old.color != color ||
      old.bandColor != bandColor ||
      old.edge != edge ||
      old.axis != axis;
}
