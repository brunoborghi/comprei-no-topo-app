import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_items.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart' show BoxParentData, RenderShiftedBox;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Referência numa [CntRangeBar]: preço médio, preço-teto, valor justo.
@immutable
class CntRangeMark {
  const CntRangeMark(this.label, this.value, {this.private = false});

  final String label;
  final double value;

  /// Dado da carteira, como o preço médio. Com valores ocultos, a marca sai do
  /// trilho: entre dois preços públicos, o lugar dela diria o valor.
  final bool private;
}

/// Onde um preço está entre o mínimo e o máximo de uma faixa.
class CntRangeBar extends StatelessWidget {
  const CntRangeBar({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    this.minName = 'mínimo',
    this.maxName = 'máximo',
    this.valueName = 'Preço atual',
    this.marks = const [],
    this.currency = CntCurrency.brl,
    this.private = false,
    this.inline = false,
    this.loading = false,
  });

  final double? value, min, max;

  /// Nomes na frase: "a 12% do máximo de 52 semanas".
  final String minName, maxName, valueName;
  final List<CntRangeMark> marks;
  final CntCurrency currency;

  /// Todos os valores somem com os valores ocultos, e só a proporção fica. Para
  /// a distância do topo do patrimônio. Preço de mercado é público.
  final bool private;

  /// Dentro de uma linha ou de um card que já é um controle: sem parada de
  /// teclado própria e sem o botão da tabela.
  final bool inline;

  /// Primeira carga.
  final bool loading;

  @override
  Widget build(BuildContext context) => CntPending(
    loading: loading,
    label: 'Carregando $valueName',
    placeholder: const Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x2,
      children: [CntBone(.3, CntSpace.x4), CntBone(1, CntSpace.x1)],
    ),
    child: _RangeBar(this),
  );
}

typedef _Point = ({String label, double value, bool hidden});

class _RangeBar extends StatefulWidget {
  const _RangeBar(this.bar);
  final CntRangeBar bar;

  @override
  State<_RangeBar> createState() => _RangeBarState();
}

class _RangeBarState extends State<_RangeBar> {
  int? _active;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final bar = widget.bar;
    final masked = context.select<PrivacyCubit?, bool>(
      (cubit) => cubit?.state ?? false,
    );
    double? finite(double? v) => v?.isFinite == true ? v : null;
    final value = finite(bar.value), min = finite(bar.min);
    final max = finite(bar.max);
    final caption = t.caption.copyWith(color: c.textSecondary);
    if (value == null || min == null || max == null || min > max) {
      return Semantics(
        label: '${bar.valueName}: sem dado',
        excludeSemantics: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x1,
          children: [
            _track(context, null, const []),
            Text('Sem dado', style: caption),
          ],
        ),
      );
    }
    final allHidden = masked && bar.private;
    String text(double v, {bool hidden = false}) => hidden || allHidden
        ? moneyMask(bar.currency.symbol)
        : bar.currency == CntCurrency.usd
        ? CntFormat.usd(v)
        : CntFormat.brl(v);
    String spoken(double v, {bool hidden = false}) =>
        hidden || allHidden ? maskedValueLabel : text(v);

    final marks = <_Point>[
      for (final mark in bar.marks)
        if (mark.value.isFinite)
          (
            label: mark.label,
            value: mark.value,
            hidden: allHidden || (masked && mark.private),
          ),
    ];
    // Com o trilho em proporção, o lugar das marcas não diz o valor.
    bool placed(_Point mark) => !mark.hidden || allHidden;
    final points = <_Point>[
      (label: _capital(bar.minName), value: min, hidden: allHidden),
      ...marks,
      (label: bar.valueName, value: value, hidden: allHidden),
      (label: _capital(bar.maxName), value: max, hidden: allHidden),
    ];
    // Uma marca escondida não entra na ordem: o lugar dela diria o valor.
    points.sort(
      (a, b) => a.hidden != b.hidden
          ? (a.hidden ? 1 : -1)
          : a.value.compareTo(b.value),
    );
    final distance = distanceToMax(value, max, bar.maxName);
    final sentence = [
      [
        spoken(value),
        ?(value < min
            ? 'abaixo do ${bar.minName}'
            : value == min && min < max
            ? 'no ${bar.minName}'
            : distance),
      ].join(', '),
      for (final mark in marks)
        '${mark.label}: ${spoken(mark.value, hidden: mark.hidden)}',
    ].map((part) => '$part.').join(' ');

    final active = _active == null || _active! >= points.length
        ? null
        : points[_active!];
    double at(double v) => scalePosition(v, min, max);
    TextStyle ink(TextStyle style, String label) => active == null
        ? style
        : style.copyWith(
            color: active.label == label ? c.textPrimary : c.textTertiary,
          );
    Widget amount(double v, TextStyle style, {bool hidden = false}) =>
        hidden || allHidden
        ? Text.rich(maskedSpan(text(v, hidden: hidden), style), maxLines: 1)
        : Text(text(v), style: style, maxLines: 1, softWrap: false);

    final drawing = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LabelAt(
          at: at(value),
          child: amount(value, ink(t.labelStrong, bar.valueName)),
        ),
        const SizedBox(height: CntSpace.x1),
        _track(context, at(value), [
          for (final mark in marks)
            if (placed(mark)) at(mark.value),
        ]),
        const SizedBox(height: CntSpace.x1),
        for (final mark in marks)
          if (placed(mark))
            _LabelAt(
              at: at(mark.value),
              child: _markLabel(
                mark,
                amount(
                  mark.value,
                  ink(caption, mark.label),
                  hidden: mark.hidden,
                ),
                ink(caption, mark.label),
                mark.value > max
                    ? 'acima do ${bar.maxName}'
                    : mark.value < min
                    ? 'abaixo do ${bar.minName}'
                    : null,
              ),
            )
          else
            _markLabel(
              mark,
              amount(mark.value, ink(caption, mark.label), hidden: true),
              ink(caption, mark.label),
              null,
            ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: CntSpace.x3,
          children: [
            amount(min, ink(caption, _capital(bar.minName))),
            amount(max, ink(caption, _capital(bar.maxName))),
          ],
        ),
      ],
    );
    if (bar.inline) {
      return Semantics(
        label: '${bar.valueName}: $sentence',
        excludeSemantics: true,
        child: drawing,
      );
    }
    return CntChartData(
      columns: const ['Ponto', 'Valor', 'Diferença do atual'],
      rows: [
        for (final point in points)
          (
            point.label,
            [
              text(point.value, hidden: point.hidden),
              point.label == bar.valueName || value <= 0
                  ? CntFormat.missing
                  : point.hidden && !allHidden
                  ? '•••••'
                  : CntFormat.percent(
                      (point.value - value) / value * 100,
                      decimals: 1,
                      showPlusSign: true,
                    ),
            ],
          ),
      ],
      child: CntChartItems(
        summary: '${bar.valueName}: $sentence',
        count: points.length,
        describe: (i) =>
            '${points[i].label}, '
            '${spoken(points[i].value, hidden: points[i].hidden)}',
        active: active == null ? null : _active,
        onActive: (i) => setState(() => _active = i),
        initial: points.indexWhere((point) => point.label == bar.valueName),
        child: drawing,
      ),
    );
  }

  static String _capital(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  Widget _markLabel(
    _Point mark,
    Widget amount,
    TextStyle style,
    String? outside,
  ) => Wrap(
    spacing: CntSpace.x1,
    children: [
      Text(mark.label, style: style),
      amount,
      if (outside != null) Text('· $outside', style: style),
    ],
  );

  Widget _track(BuildContext context, double? value, List<double> marks) {
    final c = context.cnt;
    return RepaintBoundary(
      child: CustomPaint(
        size: const Size(double.infinity, _RangePainter.height),
        painter: _RangePainter(
          value: value,
          marks: marks,
          track: c.borderStrong,
          mark: c.textSecondary,
          ink: c.textPrimary,
          surface: context.cntChart.surface,
        ),
      ),
    );
  }
}

/// Um rótulo centrado em [at] da largura, sem sair dela.
class _LabelAt extends SingleChildRenderObjectWidget {
  const _LabelAt({required this.at, required super.child});
  final double at;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLabelAt(at);

  @override
  void updateRenderObject(BuildContext context, _RenderLabelAt box) =>
      box.at = at;
}

class _RenderLabelAt extends RenderShiftedBox {
  _RenderLabelAt(this._at) : super(null);

  double _at;
  set at(double value) {
    if (value == _at) return;
    _at = value;
    markNeedsLayout();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => Size(
    constraints.maxWidth,
    child!.getDryLayout(constraints.loosen()).height,
  );

  @override
  void performLayout() {
    final child = this.child!
      ..layout(constraints.loosen(), parentUsesSize: true);
    size = Size(constraints.maxWidth, child.size.height);
    (child.parentData! as BoxParentData).offset = Offset(
      (size.width * _at - child.size.width / 2).clamp(
        0,
        math.max(0, size.width - child.size.width),
      ),
      0,
    );
  }
}

class _RangePainter extends CustomPainter {
  const _RangePainter({
    required this.value,
    required this.marks,
    required this.track,
    required this.mark,
    required this.ink,
    required this.surface,
  });

  static const _edge = valueMarkerRadius + CntStroke.focus;
  static const height = _edge * 2;

  final double? value;
  final List<double> marks;
  final Color track, mark, ink, surface;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    canvas.drawRRect(
      CntRadius.pills.toRRect(
        Rect.fromLTWH(0, y - CntSpace.x1 / 2, size.width, CntSpace.x1),
      ),
      Paint()..color = track,
    );
    final line = Paint()
      ..color = mark
      ..strokeWidth = CntStroke.focus;
    for (final at in marks) {
      final x = (size.width * at)
          .clamp(1, math.max(1, size.width - 1))
          .toDouble();
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    if (value case final at?) {
      final x = (size.width * at)
          .clamp(_edge, math.max(_edge, size.width - _edge))
          .toDouble();
      paintValueMarker(canvas, Offset(x, y), ink, surface);
    }
  }

  @override
  bool shouldRepaint(_RangePainter old) =>
      old.value != value ||
      !listEquals(old.marks, marks) ||
      old.track != track ||
      old.mark != mark ||
      old.ink != ink ||
      old.surface != surface;
}
