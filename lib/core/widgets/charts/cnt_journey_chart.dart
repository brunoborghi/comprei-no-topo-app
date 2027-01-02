import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart'
    show monthNames;
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_smooth_path.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart'
    show WealthPoint;
import 'package:comprei_no_topo_app/core/widgets/cnt_dot_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_entrance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/foundation.dart' show ValueListenable, listEquals;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Um mês com marco. [index] é a posição na série e [group], o do primeiro
/// marco do mês.
typedef CntJourneyMonth = ({int index, CntJourneyGroup group, int count});

/// "Outubro de 2026".
String journeyMonth(DateTime date) {
  final name = monthNames[date.month - 1];
  return '${name[0].toUpperCase()}${name.substring(1)} de ${date.year}';
}

/// A carteira inteira, mês a mês, com um alfinete em cada mês com marco. O
/// ponteiro, o dedo arrastado ou as setas do teclado leem um mês: a posição vai
/// para [reading] e nada além do cursor é redesenhado. Não escreve dinheiro.
///
/// Para uma posição, ou para ler valores num eixo, use `CntSummitChart`.
class CntJourneyChart extends StatefulWidget {
  const CntJourneyChart({
    super.key,
    required this.data,
    required this.pins,
    required this.selected,
    required this.onSelected,
    required this.reading,
    required this.label,
    required this.describe,
    this.height,
  });

  /// Um ponto por mês, em ordem, com a data. Passe a mesma lista enquanto o
  /// dado não mudar.
  final List<WealthPoint> data;

  /// Em ordem crescente, no máximo um por mês.
  final List<CntJourneyMonth> pins;

  /// Posição do mês escolhido.
  final int? selected;
  final ValueChanged<int> onSelected;

  /// O mês sob o ponteiro. Nulo, a leitura é a de hoje. É de quem usa, que a
  /// mostra acima do gráfico e a descarta.
  final ValueNotifier<int?> reading;

  /// O gráfico inteiro numa frase, para o leitor de tela.
  final String label;

  /// A leitura de um mês, para o leitor de tela. Sem reais quando ocultos.
  final String Function(int index) describe;

  /// Sem altura, vale a da janela: ver [heightFor].
  final double? height;

  static const heightWide = 440.0, heightMedium = 360.0, heightCompact = 280.0;

  static double heightFor(BuildContext context) =>
      switch (CntBreakpoint.of(context)) {
        CntBreakpoint.desktop || CntBreakpoint.wide => heightWide,
        CntBreakpoint.tablet => heightMedium,
        _ => heightCompact,
      };

  @override
  State<CntJourneyChart> createState() => _CntJourneyChartState();
}

class _CntJourneyChartState extends State<CntJourneyChart> {
  final _overPin = ValueNotifier(false);
  final _focused = ValueNotifier(false);
  late CntHighWater? _high = WealthPoint.highWater(widget.data);

  @override
  void didUpdateWidget(CntJourneyChart old) {
    super.didUpdateWidget(old);
    if (widget.data != old.data) _high = WealthPoint.highWater(widget.data);
  }

  @override
  void dispose() {
    _overPin.dispose();
    _focused.dispose();
    super.dispose();
  }

  void _select(int index) {
    CntHaptics.trigger(CntHapticLevel.selection);
    widget.onSelected(index);
  }

  void _step(CntJourneyGeometry plot, int by) {
    final from = widget.reading.value ?? plot.last;
    if (from == null) return;
    var i = from + by;
    while (i >= 0 && i < widget.data.length) {
      if (widget.data[i].wealth != null) {
        widget.reading.value = i;
        return;
      }
      i += by;
    }
  }

  KeyEventResult _key(CntJourneyGeometry plot, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        _step(plot, -1);
      case LogicalKeyboardKey.arrowRight:
        _step(plot, 1);
      case LogicalKeyboardKey.home:
        widget.reading.value = plot.first;
      case LogicalKeyboardKey.end:
        widget.reading.value = plot.last;
      case LogicalKeyboardKey.escape when widget.reading.value != null:
        widget.reading.value = null;
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: widget.height ?? CntJourneyChart.heightFor(context),
    child: LayoutBuilder(
      builder: (context, box) => CntEntrance(
        builder: (context, progress) => _plot(
          context,
          CntJourneyGeometry(
            [for (final p in widget.data) p.wealth],
            box.biggest,
            small: MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min,
          ),
          progress,
        ),
      ),
    ),
  );

  Widget _plot(
    BuildContext context,
    CntJourneyGeometry plot,
    Animation<double> progress,
  ) {
    final c = context.cnt, t = context.cntText, chart = context.cntChart;
    final CntJourneyChart(:data, :pins, :selected, :reading) = widget;
    final high = _high;
    final years = _years(plot);
    final scaler = CntTextStyles.displayScaler(context);
    final yearStyle = t.heading.copyWith(color: c.textSecondary);
    final yearWidth = scaler.scale(yearStyle.fontSize!) * _yearEms;
    // A linha não passa do topo: só um alfinete alcança o nome dele.
    final topStyle = t.caption.copyWith(color: c.textSecondary);
    final topWidth =
        MediaQuery.textScalerOf(context).scale(topStyle.fontSize!) * _topEms;
    final right =
        plot.pinnedAt(0, topWidth, pins) &&
        !plot.pinnedAt(plot.area.width - topWidth, plot.area.width, pins);
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _BandsPainter([
                for (final (i, year) in years.indexed)
                  if (i.isOdd) (year.from, year.to),
              ], chart.readBand),
              foregroundPainter: DotGridPainter(c.borderFaint),
            ),
          ),
        ),
        Positioned.fill(
          child: RepaintBoundary(
            child: ClipRect(
              clipper: RevealClipper(progress),
              child: CustomPaint(
                painter: _LinePainter(
                  plot,
                  line: c.primary,
                  area: fadedInk(c.primary, CntChartTheme.zoneFill),
                  level: high == null ? null : c.textTertiary,
                ),
              ),
            ),
          ),
        ),
        for (final year in years)
          if (year.to - year.from - CntSpace.x2 >= yearWidth)
            Positioned(
              left: math.max(year.from, plot.area.left) + CntSpace.x2,
              bottom: CntSpace.x2,
              child: ExcludeSemantics(
                child: Text(
                  '${year.year}',
                  textScaler: scaler,
                  style: yearStyle,
                ),
              ),
            ),
        if (high != null)
          Positioned(
            left: right ? null : plot.area.left,
            right: right ? plot.size.width - plot.area.right : null,
            bottom: plot.size.height - plot.y(high.top) + CntSpace.x1,
            child: ExcludeSemantics(
              child: Text(
                [
                  'Topo',
                  if (high.date case final date?) CntFormat.month(date),
                ].join(' · '),
                style: topStyle,
              ),
            ),
          ),
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _CursorPainter(
                plot,
                reading,
                rule: c.textSecondary,
                dot: c.primary,
                surface: chart.surface,
              ),
            ),
          ),
        ),
        if (plot.last case final last?)
          Positioned.fill(
            child: FadeTransition(
              opacity: progress.drive(CurveTween(curve: CntMotion.enter)),
              child: _TodayDot(plot.at(last)),
            ),
          ),
        Positioned.fill(child: _reader(plot)),
        // O escolhido por último, para ficar sobre os vizinhos.
        for (final (turn, pin) in pins.indexed)
          if (pin.index != selected) _pin(plot, pin, turn, progress),
        for (final (turn, pin) in pins.indexed)
          if (pin.index == selected) _pin(plot, pin, turn, progress),
        Positioned.fill(child: _pointer(plot)),
      ],
    );
  }

  /// Largura de quatro algarismos, com folga.
  static const _yearEms = 2.6;

  /// Largura de "Topo · out/2026", com folga.
  static const _topEms = 9.0;

  List<({int year, double from, double to})> _years(CntJourneyGeometry plot) {
    final starts = <(int, double)>[];
    for (final (i, point) in widget.data.indexed) {
      final year = point.date?.year;
      if (year != null && (starts.isEmpty || starts.last.$1 != year)) {
        starts.add((year, starts.isEmpty ? 0 : plot.x(i)));
      }
    }
    return [
      for (final (i, (year, from)) in starts.indexed)
        (
          year: year,
          from: from,
          to: i + 1 < starts.length ? starts[i + 1].$2 : plot.size.width,
        ),
    ];
  }

  /// Os toques são resolvidos por [_pointer]. Aqui ficam o foco e o leitor de
  /// tela.
  Widget _pin(
    CntJourneyGeometry plot,
    CntJourneyMonth pin,
    int turn,
    Animation<double> progress,
  ) {
    final at = plot.at(pin.index);
    final date = widget.data[pin.index].date;
    return Positioned(
      key: ValueKey(pin.index),
      left: at.dx,
      top: at.dy,
      child: FractionalTranslation(
        translation: const Offset(-.5, -1),
        child: MergeSemantics(
          child: Semantics(
            button: true,
            child: CntTapTarget(
              onTap: () => _select(pin.index),
              builder: (_, states) => CntFocusRing(
                focused: states.contains(WidgetState.focused),
                child: CntJourneyPin(
                  pin.group,
                  count: pin.count,
                  selected: pin.index == widget.selected,
                  small: plot.small,
                  stem: plot.stem(turn),
                  drop: inTurn(progress, turn),
                  label: [
                    if (date != null) journeyMonth(date),
                    CntFormat.plural(pin.count, 'marco', 'marcos'),
                  ].join(', '),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// O gráfico para o teclado e o leitor de tela: um controle que anda de mês
  /// em mês.
  Widget _reader(CntJourneyGeometry plot) {
    final reading = widget.reading;
    String? describe(int? i) => i == null || i < 0 || i >= widget.data.length
        ? null
        : widget.describe(i);
    return Focus(
      onKeyEvent: (_, event) => _key(plot, event),
      onFocusChange: (on) {
        _focused.value = on;
        if (!on) reading.value = null;
      },
      child: ListenableBuilder(
        listenable: Listenable.merge([reading, _focused]),
        builder: (_, _) {
          final at = reading.value ?? plot.last;
          final before = at == null ? null : describe(at - 1);
          final after = at == null ? null : describe(at + 1);
          return Semantics(
            container: true,
            label: widget.label,
            value: describe(at) ?? '',
            increasedValue: after,
            decreasedValue: before,
            onIncrease: after == null ? null : () => _step(plot, 1),
            onDecrease: before == null ? null : () => _step(plot, -1),
            child: CntFocusRing(
              focused: _focused.value,
              inset: true,
              child: const SizedBox.expand(),
            ),
          );
        },
      ),
    );
  }

  Widget _pointer(CntJourneyGeometry plot) {
    void read(Offset at) => widget.reading.value = plot.monthAt(at.dx);
    void leave() {
      widget.reading.value = null;
      _overPin.value = false;
    }

    return ValueListenableBuilder(
      valueListenable: _overPin,
      builder: (_, over, child) => MouseRegion(
        cursor: over ? SystemMouseCursors.click : SystemMouseCursors.precise,
        onHover: (event) {
          read(event.localPosition);
          _overPin.value = plot.pinAt(event.localPosition, widget.pins) != null;
        },
        onExit: (_) => leave(),
        child: child,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: (event) {
          final pin = plot.pinAt(event.localPosition, widget.pins);
          if (pin != null) _select(pin);
        },
        onHorizontalDragStart: (event) => read(event.localPosition),
        onHorizontalDragUpdate: (event) => read(event.localPosition),
        onHorizontalDragEnd: (_) => leave(),
        onHorizontalDragCancel: leave,
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// Onde cada mês cai no desenho. Separada do pintor para ser testada.
class CntJourneyGeometry {
  CntJourneyGeometry(this.values, this.size, {this.small = false}) {
    final side = small ? CntSpace.x4 : CntSpace.x6;
    area = Rect.fromLTRB(
      side,
      CntJourneyPin.stemLong + _head + CntSpace.x2,
      size.width - side,
      size.height - CntSpace.x10,
    );
    _top = values.nonNulls.fold(0, math.max);
  }

  final List<double?> values;
  final Size size;

  /// Alfinetes pequenos, no celular.
  final bool small;

  /// Do maior saldo à base. Acima dela cabe o alfinete mais alto, escolhido.
  late final Rect area;
  late final double _top;

  double get _head => (small ? CntSize.logoXs : CntSize.avatarMd) + CntSpace.x3;

  double x(int i) => values.length < 2
      ? area.right
      : area.left + area.width * i / (values.length - 1);

  /// A base é zero: a altura é proporcional ao saldo.
  double y(double value) =>
      _top <= 0 ? area.bottom : area.bottom - area.height * value / _top;

  /// O mês sem saldo fica na base.
  Offset at(int i) => Offset(x(i), y(values[i] ?? 0));

  int? get first => _known((i) => i);
  int? get last => _known((i) => values.length - 1 - i);

  int? _known(int Function(int i) order) {
    for (var i = 0; i < values.length; i++) {
      if (values[order(i)] != null) return order(i);
    }
    return null;
  }

  /// O mês com saldo mais perto de [dx].
  int? monthAt(double dx) {
    int? best;
    for (var i = 0; i < values.length; i++) {
      if (values[i] == null) continue;
      if (best == null || (x(i) - dx).abs() < (x(best) - dx).abs()) best = i;
    }
    return best;
  }

  /// Alturas alternadas, para alfinetes vizinhos não se cobrirem.
  double stem(int turn) =>
      turn.isOdd ? CntJourneyPin.stemLong : CntJourneyPin.stemShort;

  /// Se entre [from] e [to], contados do começo da área, um alfinete passa do
  /// nível do topo.
  bool pinnedAt(double from, double to, List<CntJourneyMonth> pins) =>
      pins.indexed.any((entry) {
        final (turn, pin) = entry;
        final base = at(pin.index), dx = base.dx - area.left;
        return dx > from - _head / 2 &&
            dx < to + _head / 2 &&
            base.dy - stem(turn) - _head < area.top;
      });

  /// O alfinete mais perto de [point], a meio alvo de toque no máximo. Conta a
  /// haste inteira, que pode ficar ao lado da cabeça do vizinho.
  int? pinAt(Offset point, List<CntJourneyMonth> pins) {
    int? found;
    var nearest = CntSize.touch / 2;
    for (final (turn, pin) in pins.indexed) {
      final base = at(pin.index);
      final top = base.dy - stem(turn) - _head / 2;
      final gap =
          (point - Offset(base.dx, point.dy.clamp(top, base.dy))).distance;
      if (gap <= nearest) {
        nearest = gap;
        found = pin.index;
      }
    }
    return found;
  }

  /// Um trecho por sequência de meses com saldo.
  late final List<List<Offset>> runs = () {
    final runs = <List<Offset>>[];
    var open = false;
    for (var i = 0; i < values.length; i++) {
      if (values[i] == null) {
        open = false;
        continue;
      }
      if (!open) runs.add([]);
      runs.last.add(at(i));
      open = true;
    }
    return runs;
  }();
}

class _BandsPainter extends CustomPainter {
  const _BandsPainter(this.bands, this.color);
  final List<(double, double)> bands;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (from, to) in bands) {
      canvas.drawRect(
        Rect.fromLTRB(from, 0, to, size.height),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_BandsPainter old) =>
      old.color != color || !listEquals(old.bands, bands);
}

class _LinePainter extends CustomPainter {
  const _LinePainter(
    this.plot, {
    required this.line,
    required this.area,
    required this.level,
  });
  final CntJourneyGeometry plot;
  final Color line, area;

  /// Nula sem topo a medir.
  final Color? level;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = CntChartTheme.linePrimary
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final run in plot.runs) {
      final curve = smoothPath(run);
      canvas
        ..drawPath(
          Path.from(curve)
            ..lineTo(run.last.dx, size.height)
            ..lineTo(run.first.dx, size.height)
            ..close(),
          Paint()..color = area,
        )
        ..drawPath(curve, stroke);
    }
    if (level case final level?) {
      paintTopLevel(canvas, Offset(0, plot.area.top), size.width, level);
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.line != line ||
      old.area != area ||
      old.level != level ||
      old.plot.size != plot.size ||
      old.plot.small != plot.small ||
      !listEquals(old.plot.values, plot.values);
}

class _CursorPainter extends CustomPainter {
  const _CursorPainter(
    this.plot,
    this.reading, {
    required this.rule,
    required this.dot,
    required this.surface,
  }) : super(repaint: reading);
  final CntJourneyGeometry plot;
  final ValueListenable<int?> reading;
  final Color rule, dot, surface;

  @override
  void paint(Canvas canvas, Size size) {
    final i = reading.value;
    if (i == null || i >= plot.values.length || plot.values[i] == null) return;
    final at = plot.at(i);
    canvas
      ..drawLine(
        Offset(at.dx, 0),
        Offset(at.dx, size.height),
        Paint()
          ..color = rule
          ..strokeWidth = CntStroke.hairline,
      )
      ..drawCircle(at, CntSize.pin / 2, Paint()..color = surface)
      ..drawCircle(
        at,
        CntSize.pin / 2,
        Paint()
          ..color = dot
          ..style = PaintingStyle.stroke
          ..strokeWidth = CntStroke.focus,
      );
  }

  @override
  bool shouldRepaint(_CursorPainter old) =>
      old.plot != plot ||
      old.reading != reading ||
      old.rule != rule ||
      old.dot != dot ||
      old.surface != surface;
}

/// O ponto de hoje. A onda lenta é o único laço da Travessia e não existe com
/// movimento reduzido nem com a aba fora de vista.
class _TodayDot extends StatefulWidget {
  const _TodayDot(this.at);
  final Offset at;

  @override
  State<_TodayDot> createState() => _TodayDotState();
}

class _TodayDotState extends State<_TodayDot>
    with SingleTickerProviderStateMixin {
  late final _wave = AnimationController(vsync: this, value: 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final duration = CntMotion.of(context).story;
    if (duration == Duration.zero) {
      _wave.value = 1;
    } else if (!_wave.isAnimating) {
      _wave
        ..duration = duration
        ..repeat();
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return RepaintBoundary(
      child: CustomPaint(
        painter: _TodayPainter(
          _wave,
          widget.at,
          dot: c.textPrimary,
          wave: c.primary,
          surface: context.cntChart.surface,
        ),
      ),
    );
  }
}

class _TodayPainter extends CustomPainter {
  const _TodayPainter(
    this.progress,
    this.at, {
    required this.dot,
    required this.wave,
    required this.surface,
  }) : super(repaint: progress);
  final Animation<double> progress;
  final Offset at;
  final Color dot, wave, surface;

  @override
  void paint(Canvas canvas, Size size) {
    paintRipple(canvas, at, wave, progress.value, reach: CntSpace.x5);
    paintEndDot(canvas, at, dot, surface: surface);
  }

  @override
  bool shouldRepaint(_TodayPainter old) =>
      old.at != at ||
      old.dot != dot ||
      old.wave != wave ||
      old.surface != surface;
}
