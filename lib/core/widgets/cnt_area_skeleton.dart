import 'dart:async';
import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Replaces only the unresolved part of a component. The owning layout,
/// controls, labels and independently resolved siblings stay mounted.
///
/// Um esqueleto que chegou a aparecer fica ao menos [CntMotion.skeletonHold], mesmo
/// que a resposta venha antes.
class CntPending extends StatefulWidget {
  const CntPending({
    super.key,
    required this.loading,
    required this.child,
    required this.placeholder,
    this.label = 'Carregando',
    this.area,
  });
  final bool loading;
  final Widget child;

  /// Pode ser nulo fora da carga. O último continua até o fim da espera.
  final Widget? placeholder;
  final String label;
  final SkeletonArea? area;

  @override
  State<CntPending> createState() => _CntPendingState();
}

class _CntPendingState extends State<CntPending> {
  Timer? _timer;

  /// O esqueleto está à vista há menos de [CntMotion.skeletonHold].
  bool _fresh = false;
  Widget? _placeholder;

  @override
  void initState() {
    super.initState();
    if (widget.loading) _start();
    _placeholder = widget.placeholder;
  }

  @override
  void didUpdateWidget(CntPending old) {
    super.didUpdateWidget(old);
    if (widget.placeholder != null) _placeholder = widget.placeholder;
    if (widget.loading && !old.loading) {
      _start();
    } else if (!widget.loading && !_fresh) {
      _timer?.cancel();
    }
  }

  void _start() {
    // Uma carga nova durante a espera da anterior segue a contagem dela.
    if (_fresh) return;
    _timer?.cancel();
    if (CntSkeletonDelay.anyShown) {
      _hold();
    } else {
      _timer = Timer(CntMotion.skeletonDelay, _hold);
    }
  }

  void _hold() {
    _fresh = true;
    _timer = Timer(CntMotion.skeletonHold, () {
      _fresh = false;
      if (!widget.loading) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.loading || _fresh
      ? CntAreaSkeleton.custom(
          label: widget.label,
          area: widget.area,
          child: _placeholder!,
        )
      : widget.child;
}

enum SkeletonArea {
  overview('Visão geral'),
  explore('Explorar ativos'),
  assets('Meus ativos'),
  ledger('Proventos e extrato'),
  news('Notícias'),
  calendar('Calendário');

  const SkeletonArea(this.title);
  final String title;
}

/// First load only. It keeps pulsing until the response replaces it.
class CntAreaSkeleton extends StatelessWidget {
  const CntAreaSkeleton({
    super.key,
    required SkeletonArea this.area,
    this.paused = false,
    this.rows = 6,
    this.label,
  }) : child = null;
  const CntAreaSkeleton.custom({
    super.key,
    required String this.label,
    required Widget this.child,
    this.paused = false,
    this.area,
  }) : rows = 0;

  /// Altura do texto da linha, com espaço ou apertada.
  static const line = 22.0;
  static const smallLine = 18.0;

  final Widget? child;
  final SkeletonArea? area;
  final bool paused;
  final int rows;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final animate =
        !paused &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    final description = label ?? 'Carregando ${area!.title}';
    final content = child != null
        ? KeyedSubtree(key: const Key('cnt-list-skeleton'), child: child!)
        : LayoutBuilder(
            builder: (context, box) {
              final wide = box.maxWidth >= 800 * scale;
              return Column(
                key: const Key('cnt-list-skeleton'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < rows; i++) ...[
                    _PlaceholderRow(area: area!, wide: wide, index: i),
                    Divider(height: 1, color: c.borderSubtle),
                  ],
                ],
              );
            },
          );
    return CntRefreshMark(
      label: description,
      child: CntSkeletonDelay(
        builder: (context, shown) {
          // Structural skeletons also contain titles, tabs and card surfaces.
          // Keep them still and visible while only the values wait or pulse.
          Widget at(double opacity, Widget frame) => child == null
              ? CntBonePulse(
                  opacity: 1,
                  child: opacity == 1
                      ? frame
                      : Opacity(opacity: opacity, child: frame),
                )
              : CntBonePulse(opacity: opacity, child: frame);
          return Semantics(
            container: true,
            label: description,
            liveRegion: shown,
            excludeSemantics: true,
            child: !shown || !animate
                ? at(shown ? 1 : 0, content)
                : CntLoadingLoop(
                    period: CntSkeleton.pulsePeriod,
                    child: RepaintBoundary(child: content),
                    builder: (context, phase, frame) =>
                        at(CntSkeleton.pulse(phase), frame!),
                  ),
          );
        },
      ),
    );
  }
}

class _PlaceholderRow extends StatelessWidget {
  const _PlaceholderRow({
    required this.area,
    required this.wide,
    required this.index,
  });
  final SkeletonArea area;
  final bool wide;
  final int index;
  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final news = area == SkeletonArea.news;
    final explore = area == SkeletonArea.explore;
    final count = switch (area) {
      SkeletonArea.news => 0,
      SkeletonArea.explore => 5,
      SkeletonArea.calendar => 1,
      _ => 2,
    };
    final stacked = scale > 1.3;
    final compact = !wide && count > 1;
    // Vary the line lengths without changing the final row height or
    // alignment. This pattern stays stable when the widget rebuilds.
    final rhythm = const [1.0, .78, .92, .68, .86][index % 5];
    Widget shape(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: CntSkeleton.fill(context),
        borderRadius: CntRadius.tags,
      ),
    );
    Widget bar(double width, {bool small = false, bool end = false}) =>
        SizedBox(
          height:
              (small ? CntAreaSkeleton.smallLine : CntAreaSkeleton.line) *
              scale,
          child: Align(
            alignment: end ? Alignment.centerRight : Alignment.centerLeft,
            child: shape(width, (small ? 9 : 13) * scale),
          ),
        );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: news ? CntSpace.x5 : CntSpace.x3),
      child: Column(
        children: [
          Row(
            children: [
              if (!news) ...[
                CntSkeleton(
                  width: 40 * scale,
                  height: 40 * scale,
                  radius: area == SkeletonArea.calendar
                      ? CntRadius.tag
                      : CntRadius.panel,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    bar(news ? 620 : 72 * rhythm),
                    if (news) bar((wide ? 310 : 190) * rhythm),
                    bar((news ? 180 : 118) * rhythm, small: true),
                  ],
                ),
              ),
              if (!stacked)
                for (int i = 0; i < (compact ? 1 : count); i++)
                  Expanded(
                    flex: compact ? 2 : 1,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: bar(74 * rhythm, end: true),
                    ),
                  ),
            ],
          ),
          if (stacked && count > 0) ...[
            const SizedBox(height: 8),
            for (int i = 0; i < count; i++) bar(86, end: true),
          ] else if (compact) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                for (int i = 1; i < count; i++)
                  Expanded(
                    flex: explore && i == count - 1 ? 2 : 1,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: bar(explore ? 56 : 86, small: true, end: true),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class CntBone extends StatelessWidget {
  const CntBone(this.fraction, this.height, {super.key, this.end = false});
  final double fraction, height;

  /// Alinha à direita, como um número de tabela.
  final bool end;
  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: fraction,
    alignment: end ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      height: height,
      decoration: BoxDecoration(
        color: CntSkeleton.fill(
          context,
          opacity: CntBonePulse.maybeOf(context) ?? 1,
        ),
        borderRadius: CntRadius.tags,
      ),
    ),
  );
}

/// Esqueleto com a forma do conteúdo: linhas de texto, tabela, curva, colunas,
/// anel ou grade. Vai dentro de [CntPending] ou de [CntAreaSkeleton.custom], que anuncia,
/// espera e pulsa.
class CntShapedSkeleton extends StatelessWidget {
  const CntShapedSkeleton.lines({super.key, int count = 3})
    : _rows = count,
      _columns = const [1],
      _shape = null,
      height = null;

  /// [columns] são as larguras relativas das colunas. A primeira fica à
  /// esquerda e as demais, à direita, como os números.
  const CntShapedSkeleton.table({
    super.key,
    required this._columns,
    this._rows = 5,
  }) : _shape = null,
       height = null;

  const CntShapedSkeleton.curve({super.key, this.height})
    : _shape = _ChartShape.curve,
      _rows = 0,
      _columns = const [];
  const CntShapedSkeleton.columns({super.key, this.height})
    : _shape = _ChartShape.columns,
      _rows = 0,
      _columns = const [];
  const CntShapedSkeleton.ring({super.key, this.height})
    : _shape = _ChartShape.ring,
      _rows = 0,
      _columns = const [];

  /// Grade de mapa: [columns] células iguais em cada linha.
  CntShapedSkeleton.grid({
    super.key,
    int columns = 12,
    this._rows = 5,
    this.height,
  }) : _shape = _ChartShape.grid,
       _columns = List.filled(columns, 1);

  final int _rows;
  final List<int> _columns;
  final _ChartShape? _shape;

  /// Altura do gráfico. Sem ela, ocupa a altura que houver.
  final double? height;

  static const _rhythm = [.92, .68, .8, .56, .74];

  @override
  Widget build(BuildContext context) {
    if (_shape case final shape?) {
      return SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _ChartBonePainter(
            shape,
            CntSkeleton.fill(
              context,
              opacity: CntBonePulse.maybeOf(context) ?? 1,
            ),
            rows: _rows,
            columns: _columns.length,
          ),
        ),
      );
    }
    final t = context.cntText;
    final scaler = MediaQuery.textScalerOf(context);
    final line = scaler.scale(t.body.fontSize!);
    final table = _columns.length > 1;
    final row = table ? context.cntDensity.rowMinHeight : line * t.body.height!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < _rows; i++)
          SizedBox(
            height: math.max(row, line),
            child: Row(
              spacing: table ? CntSpace.x4 : 0,
              children: [
                for (final (at, flex) in _columns.indexed)
                  Expanded(
                    flex: flex,
                    child: Align(
                      alignment: at == 0
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: CntBone(
                        !table && i == _rows - 1
                            ? .4
                            : _rhythm[(i + at) % _rhythm.length],
                        line * .8,
                        end: at > 0,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

enum _ChartShape { curve, columns, ring, grid }

class _ChartBonePainter extends CustomPainter {
  const _ChartBonePainter(
    this.shape,
    this.color, {
    this.rows = 0,
    this.columns = 0,
  });
  final _ChartShape shape;
  final Color color;

  /// Só na grade.
  final int rows, columns;

  static const _heights = [.42, .6, .5, .78, .66, .9, .72, .84];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    switch (shape) {
      case _ChartShape.curve:
        final step = size.width / (_heights.length - 1);
        double y(int i) => size.height * (1 - _heights[i]);
        final path = Path()
          ..moveTo(0, size.height)
          ..lineTo(0, y(0));
        for (var i = 1; i < _heights.length; i++) {
          final middle = (i - .5) * step;
          path.cubicTo(middle, y(i - 1), middle, y(i), i * step, y(i));
        }
        canvas.drawPath(
          path
            ..lineTo(size.width, size.height)
            ..close(),
          paint,
        );
      case _ChartShape.columns:
        final slot = size.width / _heights.length;
        for (final (i, value) in _heights.indexed) {
          canvas.drawRRect(
            CntRadius.tags.toRRect(
              Rect.fromLTRB(
                slot * (i + .2),
                size.height * (1 - value),
                slot * (i + .8),
                size.height,
              ),
            ),
            paint,
          );
        }
      case _ChartShape.ring:
        final radius = size.shortestSide / 2;
        const width = CntChartTheme.donutStroke;
        canvas.drawCircle(
          size.center(Offset.zero),
          radius - width / 2,
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = width,
        );
      case _ChartShape.grid:
        const gap = CntSpace.x0_5;
        final cell = Size(
          (size.width - gap * (columns - 1)) / columns,
          (size.height - gap * (rows - 1)) / rows,
        );
        for (var i = 0; i < rows * columns; i++) {
          final at = Offset(
            i % columns * (cell.width + gap),
            i ~/ columns * (cell.height + gap),
          );
          canvas.drawRRect(CntRadius.tags.toRRect(at & cell), paint);
        }
    }
  }

  @override
  bool shouldRepaint(_ChartBonePainter old) =>
      shape != old.shape ||
      color != old.color ||
      rows != old.rows ||
      columns != old.columns;
}
