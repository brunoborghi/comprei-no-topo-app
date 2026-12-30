import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_entrance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Uma classe da carteira, em valor e em parte do total.
class AllocationSlice {
  const AllocationSlice({
    required this.label,
    required this.valueBrl,
    required this.percentage,
    required this.color,
    this.targetPct,
  });

  final String label;
  final double valueBrl;
  final double percentage;
  final Color color;

  /// Meta da classe. Marca por fora do anel onde a fatia terminaria.
  final double? targetPct;
}

/// Uma fatia desenhada: uma classe ou a soma das pequenas.
class AllocationPart {
  const AllocationPart(this.slice, this.sources, [this.detail]);
  final AllocationSlice slice;

  /// Posições nos dados recebidos.
  final List<int> sources;

  /// O que há dentro de "Outros".
  final String? detail;

  /// Tira as classes sem saldo, ordena pela tabela de classes e soma em
  /// "Outros" as que têm menos de [smallest]%. Uma só pequena continua com o
  /// próprio nome. Sem todas na tabela, fica a ordem recebida.
  static List<AllocationPart> of(
    List<AllocationSlice> slices,
    List<String> order,
    Color rest,
  ) {
    final parts = [
      for (final (i, slice) in slices.indexed)
        if (slice.percentage > 0 && slice.percentage.isFinite)
          AllocationPart(slice, [i]),
    ];
    if (parts.every((part) => order.contains(part.slice.label))) {
      parts.sort(
        (a, b) => order
            .indexOf(a.slice.label)
            .compareTo(order.indexOf(b.slice.label)),
      );
    }
    final small = [
      for (final part in parts)
        if (part.slice.percentage < smallest) part,
    ];
    if (small.length < 2) return parts;
    double sum(double Function(AllocationSlice) read) =>
        small.fold(0, (total, part) => total + read(part.slice));
    return [
      for (final part in parts)
        if (part.slice.percentage >= smallest) part,
      AllocationPart(
        AllocationSlice(
          label: 'Outros',
          valueBrl: sum((s) => s.valueBrl),
          percentage: sum((s) => s.percentage),
          color: rest,
        ),
        [for (final part in small) part.sources.single],
        [
          for (final part in small)
            '${part.slice.label} ${_share(part.slice.percentage)}',
        ].join(' · '),
      ),
    ];
  }

  static const smallest = 1.5;
}

String _share(double value) => CntFormat.percent(
  value,
  decimals: value % 1 == 0 ? 0 : 1,
  showPlusSign: false,
);

/// Como o dinheiro está dividido: o anel, o total no centro e, com [showList],
/// a lista que é a legenda e a tabela ao mesmo tempo.
class CntAllocationDonutChart extends StatefulWidget {
  const CntAllocationDonutChart({
    super.key,
    required this.slices,
    required this.totalBrl,
    this.selectedIndex,
    this.onSliceTapped,
    this.size = 204,
    this.showList = false,
    this.isMasked,
    this.loading = false,
  });

  final List<AllocationSlice> slices;
  final double totalBrl;
  final int? selectedIndex;

  /// Posição em [slices], ou nulo ao soltar. "Outros" não tem posição: o foco
  /// dele fica no gráfico.
  final ValueChanged<int?>? onSliceTapped;
  final double size;

  /// Falso onde a tela já lista as classes.
  final bool showList;

  /// Sem valor, segue a preferência de privacidade.
  final bool? isMasked;
  final bool loading;

  @override
  State<CntAllocationDonutChart> createState() =>
      _CntAllocationDonutChartState();
}

class _CntAllocationDonutChartState extends State<CntAllocationDonutChart> {
  /// Quanto a fatia em foco cresce para fora.
  static const _grow = 3.0;
  static const _target = 5.0;

  int? _hover, _picked;

  @override
  void didUpdateWidget(CntAllocationDonutChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.slices.length != oldWidget.slices.length) {
      _hover = _picked = null;
    } else if (widget.selectedIndex != oldWidget.selectedIndex) {
      _picked = null;
    }
  }

  void _hoverPart(int? part) {
    if (part != _hover) setState(() => _hover = part);
  }

  void _pick(List<AllocationPart> parts, int? part) {
    final notify = widget.onSliceTapped;
    final source = part == null || parts[part].detail != null
        ? null
        : parts[part].sources.single;
    setState(() {
      _hover = null;
      _picked = source == null || notify == null ? part : null;
    });
    notify?.call(source);
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    if (widget.loading) {
      return CntAreaSkeleton.custom(
        label: 'Carregando alocação',
        child: CntShapedSkeleton.ring(height: size),
      );
    }
    final c = context.cnt;
    final parts = AllocationPart.of(
      widget.slices,
      c.assetClass.keys.toList(),
      c.textTertiary,
    );
    if (parts.isEmpty) return cntChartEmpty(context, size);
    final chosen = parts.indexWhere(
      (part) =>
          part.detail == null && part.sources.single == widget.selectedIndex,
    );
    final pinned = _picked ?? (chosen < 0 ? null : chosen);
    var focus = _hover ?? pinned;
    if (focus != null && focus >= parts.length) focus = null;
    final masked =
        widget.isMasked ??
        context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    final ring = _ring(context, parts, focus, pinned, masked);
    if (!widget.showList) return ring;
    final list = CntLegend(
      layout: CntLegendLayout.list,
      isolated: pinned,
      onIsolate: (part) => _pick(parts, part),
      onHover: _hoverPart,
      items: [
        for (final (i, part) in parts.indexed)
          _item(context, part, masked: masked, selected: i == pinned),
      ],
    );
    return LayoutBuilder(
      builder: (_, box) => box.maxWidth >= 480
          ? Row(
              spacing: CntSpace.x8,
              children: [
                ring,
                Expanded(child: list),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              spacing: CntSpace.x4,
              children: [ring, list],
            ),
    );
  }

  CntLegendItem _item(
    BuildContext context,
    AllocationPart part, {
    required bool masked,
    required bool selected,
  }) {
    final slice = part.slice;
    final pattern = context.cnt.highContrast
        ? CntChartTheme.classPattern[slice.label] ?? CntAreaPattern.solid
        : CntAreaPattern.solid;
    final patterned = pattern != CntAreaPattern.solid;
    return CntLegendItem(
      label: slice.label,
      color: slice.color,
      mark: patterned ? CntLegendMark.square : CntLegendMark.dot,
      pattern: pattern,
      patternInk: patterned ? context.cntChart.inkOn(slice.color) : null,
      value: masked
          ? CntChartFrame.maskedAmount
          : CntFormat.brl(slice.valueBrl),
      masked: masked,
      percent: _share(slice.percentage),
      hint:
          part.detail ??
          (selected ? 'Mostrar todas as classes' : 'Destacar ${slice.label}'),
    );
  }

  Widget _ring(
    BuildContext context,
    List<AllocationPart> parts,
    int? focus,
    int? pinned,
    bool masked,
  ) {
    final c = context.cnt;
    final size = widget.size;
    final marked = parts.any((part) => part.slice.targetPct != null);
    const stroke = CntChartTheme.donutStroke, gap = CntChartTheme.donutGap;
    final inner = math.max(
      1.0,
      size / 2 - stroke - _grow - (marked ? _target : 0),
    );
    final whole = parts.fold<double>(0, (sum, p) => sum + p.slice.percentage);
    Color color(int i) => focus == null || focus == i
        ? parts[i].slice.color
        : CntChartTheme.fade(parts[i].slice.color, CntOpacity.dimmed);
    // Uma fatia curta não comporta a ponta redonda inteira.
    double corner(AllocationSlice slice) => math.min(
      stroke / 2,
      (2 * math.pi * inner * slice.percentage / whole - gap) / 2,
    );
    final geometry = _RingGeometry(
      parts: [for (final part in parts) part.slice],
      whole: whole,
      inner: inner,
      stroke: stroke,
    );
    return Semantics(
      container: true,
      image: true,
      label: [
        'Alocação por classe',
        for (final part in parts)
          '${part.slice.label} ${_share(part.slice.percentage)}',
      ].join(', '),
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            RepaintBoundary(
              // Uma vez, ao montar. Trocar os dados ou rolar não reanima.
              child: CntEntrance(
                builder: (_, progress) => ClipPath(
                  clipper: _Clockwise(progress),
                  child: Stack(
                    children: [
                      PieChart(
                        PieChartData(
                          startDegreeOffset: -90,
                          sectionsSpace: parts.length == 1 ? 0 : gap,
                          centerSpaceRadius: inner,
                          sections: [
                            for (final (i, part) in parts.indexed)
                              PieChartSectionData(
                                value: part.slice.percentage,
                                color: color(i),
                                cornerRadius: parts.length == 1
                                    ? 0
                                    : math.max(0, corner(part.slice)),
                                radius: focus == i ? stroke + _grow : stroke,
                                showTitle: false,
                              ),
                          ],
                          pieTouchData: PieTouchData(
                            touchCallback: (event, response) =>
                                _touch(parts, pinned, event, geometry),
                          ),
                        ),
                        duration: Duration.zero,
                      ),
                      if (marked || c.highContrast)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _RingMarks(
                                geometry,
                                context.cntChart,
                                c.textPrimary,
                                focus,
                                patterns: c.highContrast,
                                grow: _grow,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            IgnorePointer(
              child: ExcludeSemantics(
                child: SizedBox(
                  // O maior quadrado que cabe no furo, um pouco mais largo:
                  // são três linhas curtas.
                  width: inner * 1.55,
                  child: _center(
                    context,
                    focus == null ? null : parts[focus].slice,
                    masked,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _touch(
    List<AllocationPart> parts,
    int? pinned,
    FlTouchEvent event,
    _RingGeometry ring,
  ) {
    final at = event.localPosition;
    final part = at == null ? null : ring.partAt(at, widget.size);
    if (event is FlPointerExitEvent) {
      _hoverPart(null);
    } else if (event is FlPointerHoverEvent || event is FlPointerEnterEvent) {
      _hoverPart(part);
    } else if (event is FlTapUpEvent) {
      _pick(parts, part == pinned ? null : part);
    }
  }

  /// O total ou a fatia em foco: nome, parte e valor.
  Widget _center(BuildContext context, AllocationSlice? slice, bool masked) {
    final c = context.cnt, t = context.cntText;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            slice?.label ?? 'Total',
            textAlign: TextAlign.center,
            style: t.caption.copyWith(
              color: slice == null
                  ? c.textSecondary
                  : context.cntChart.labelInk(slice.color),
            ),
          ),
          const SizedBox(height: CntSpace.x0_5),
          if (slice == null)
            CntAmount(widget.totalBrl, masked: masked)
          else ...[
            Text(_share(slice.percentage), style: t.kpi),
            const SizedBox(height: CntSpace.x0_5),
            CntAmount(
              slice.valueBrl,
              size: CntAmountSize.caption,
              masked: masked,
            ),
          ],
        ],
      ),
    );
  }
}

/// Ângulos e raios do anel, os mesmos do `PieChart`.
class _RingGeometry {
  const _RingGeometry({
    required this.parts,
    required this.whole,
    required this.inner,
    required this.stroke,
  });
  final List<AllocationSlice> parts;
  final double whole, inner, stroke;

  /// A fatia na direção do toque. O anel é fino para o dedo: vale também a borda
  /// de dentro do furo.
  int? partAt(Offset point, double size) {
    final way = point - Offset(size / 2, size / 2);
    if (way.distance > size / 2 || way.distance < inner - CntSpace.x6) {
      return null;
    }
    final angle = (way.direction + math.pi / 2) % (2 * math.pi);
    var end = 0.0;
    for (final (i, part) in parts.indexed) {
      end += part.percentage / whole * 2 * math.pi;
      if (angle < end) return i;
    }
    return parts.length - 1;
  }

  /// Começo e tamanho de cada fatia, em radianos, a partir do alto.
  Iterable<(double from, double sweep)> get arcs sync* {
    var from = -math.pi / 2;
    for (final part in parts) {
      final sweep = part.percentage / whole * 2 * math.pi;
      yield (from, sweep);
      from += sweep;
    }
  }
}

/// Padrão de cada classe no alto contraste e a marca da meta.
class _RingMarks extends CustomPainter {
  const _RingMarks(
    this.ring,
    this.theme,
    this.ink,
    this.focus, {
    required this.patterns,
    required this.grow,
  });
  final _RingGeometry ring;
  final CntChartTheme theme;
  final Color ink;
  final int? focus;
  final bool patterns;
  final double grow;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (final (i, (from, sweep)) in ring.arcs.indexed) {
      final slice = ring.parts[i];
      final outer = ring.inner + ring.stroke;
      if (patterns) {
        final pattern =
            CntChartTheme.classPattern[slice.label] ?? CntAreaPattern.solid;
        final edge = Rect.fromCircle(center: center, radius: outer);
        // Meio vão de cada lado, para o padrão não invadir a vizinha.
        final trim = CntChartTheme.donutGap / outer;
        if (pattern != CntAreaPattern.solid && sweep > trim * 2) {
          canvas
            ..save()
            ..clipPath(
              Path()
                ..arcTo(edge, from + trim, sweep - trim * 2, true)
                ..arcTo(
                  Rect.fromCircle(center: center, radius: ring.inner),
                  from + sweep - trim,
                  trim * 2 - sweep,
                  false,
                )
                ..close(),
            );
          paintAreaPattern(
            canvas,
            RRect.fromRectAndRadius(edge, Radius.zero),
            pattern,
            theme.inkOn(slice.color),
          );
          canvas.restore();
        }
      }
      final target = slice.targetPct;
      if (target == null || !target.isFinite) continue;
      final angle = from + target / 100 * 2 * math.pi;
      final way = Offset(math.cos(angle), math.sin(angle));
      final start = outer + grow;
      canvas.drawLine(
        center + way * start,
        center + way * (size.width / 2),
        Paint()
          ..color = focus == null || focus == i
              ? theme.labelInk(slice.color)
              : CntChartTheme.fade(slice.color, CntOpacity.dimmed)
          ..strokeWidth = CntStroke.focus
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RingMarks old) => true;
}

/// O anel se desenha no sentido horário, a partir do alto.
class _Clockwise extends CustomClipper<Path> {
  _Clockwise(this.progress) : super(reclip: progress);
  final Animation<double> progress;

  @override
  Path getClip(Size size) {
    final whole = Offset.zero & size;
    final sweep = CntMotion.enter.transform(progress.value);
    if (sweep >= 1) return Path()..addRect(whole);
    final center = whole.center;
    return Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: size.longestSide),
        -math.pi / 2,
        2 * math.pi * sweep,
        false,
      )
      ..close();
  }

  @override
  bool shouldReclip(_Clockwise old) => old.progress != progress;
}
