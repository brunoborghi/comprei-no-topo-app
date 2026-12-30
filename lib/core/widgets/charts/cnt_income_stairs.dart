import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_dot_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Situação de um degrau de [CntIncomeStairs].
enum CntIncomeStairState {
  covered,

  /// O primeiro que a renda ainda não cobre.
  next,
  distant,

  /// Já foi coberto e hoje está acima da renda.
  lapsed;

  Color _ink(CntColors c) => switch (this) {
    covered => c.positive,
    next => c.primary,
    distant => c.textSecondary,
    lapsed => c.warning,
  };

  /// Segundo sinal, além da cor e do texto.
  IconData? get _icon => switch (this) {
    covered => LucideIcons.check,
    lapsed => LucideIcons.history,
    next || distant => null,
  };
}

/// Um degrau, com os textos prontos.
@immutable
class CntIncomeStair {
  const CntIncomeStair({
    required this.label,
    required this.value,
    required this.status,
    required this.state,
    required this.height,
  });

  final String label;

  /// Dinheiro já formatado, sem máscara: "R$ 250,00". O período é escrito aqui.
  final String value;

  /// "Coberto · mar 2024" ou "91%".
  final String status;
  final CntIncomeStairState state;

  /// Altura do patamar, de 0 (o mais baixo) a 1 (o mais alto). Indica ordem, e
  /// não proporção: por isso o valor está sempre escrito.
  final double height;
}

/// A escada da renda: um patamar por degrau, o trecho coberto em linha cheia, o
/// restante tracejado e o ponto atual na subida para o próximo degrau.
///
/// Não tem moldura. Dentro de um card, use o card sem preenchimento, para a
/// rolagem chegar às bordas.
class CntIncomeStairs extends StatefulWidget {
  const CntIncomeStairs({
    super.key,
    required this.steps,
    required this.lastCovered,
    required this.climb,
    required this.here,
    required this.masked,
    this.entrance = true,
  });

  /// Abaixo desta largura, com mais degraus que [maxFixed], ou se as situações
  /// não couberem em uma linha, a escada rola. O texto nunca encolhe.
  static const fixedWidth = 900.0;
  static const maxFixed = 8;

  /// Do menor ao maior.
  final List<CntIncomeStair> steps;

  /// Último degrau coberto. -1 quando nenhum está.
  final int lastCovered;

  /// Quanto da subida para o próximo degrau já foi feito, de 0 a 1.
  final double climb;

  /// "Você está aqui · R$ 227,50". Quem usa já mascara o valor.
  final String here;

  /// Esconde o valor dos degraus. Situação e percentual continuam visíveis.
  final bool masked;

  /// Revela a escada ao aparecer. Quem usa garante uma vez por visita.
  final bool entrance;

  @override
  State<CntIncomeStairs> createState() => _CntIncomeStairsState();
}

class _CntIncomeStairsState extends State<CntIncomeStairs>
    with SingleTickerProviderStateMixin {
  late final _reveal = AnimationController(vsync: this);
  ScrollController? _scroll;
  bool _focused = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reveal.isAnimating || _reveal.isCompleted) return;
    final duration = CntMotion.of(context).deliberate;
    if (!widget.entrance || duration == Duration.zero) {
      _reveal.value = 1;
    } else {
      _reveal
        ..duration = duration
        ..forward();
    }
  }

  @override
  void dispose() {
    _scroll?.dispose();
    _reveal.dispose();
    super.dispose();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final side = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => -1,
      LogicalKeyboardKey.arrowRight => 1,
      _ => 0,
    };
    final scroll = _scroll;
    if (event is KeyUpEvent || side == 0 || scroll?.hasClients != true) {
      return KeyEventResult.ignored;
    }
    final position = scroll!.position;
    final to = (position.pixels + side * position.viewportDimension / 2).clamp(
      0.0,
      position.maxScrollExtent,
    );
    final duration = CntMotion.of(context).base;
    if (duration == Duration.zero) {
      position.jumpTo(to);
    } else {
      position.animateTo(to, duration: duration, curve: CntMotion.standard);
    }
    return KeyEventResult.handled;
  }

  String get _summary {
    final CntIncomeStairs(:steps, :lastCovered, :here) = widget;
    final covered = (lastCovered + 1).clamp(0, steps.length);
    final next = covered < steps.length ? steps[covered] : null;
    return [
      'Escada da renda: ${CntFormat.plural(steps.length, 'degrau', 'degraus')}',
      if (next == null)
        'todos cobertos'
      else ...[
        covered == 0
            ? 'nenhum coberto'
            : CntFormat.plural(covered, 'coberto', 'cobertos'),
        'próximo: ${next.label}, ${next.status}',
      ],
      _spokenMoney(here),
    ].join('. ');
  }

  @override
  Widget build(BuildContext context) {
    if (widget.steps.isEmpty) return const SizedBox.shrink();
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: _summary,
      child: LayoutBuilder(
        builder: (context, box) {
          final layout = _StairLayout(context, widget, box.maxWidth);
          final stairs = _stairs(context, layout);
          if (layout.width <= box.maxWidth) return stairs;
          // O ponto atual fica no primeiro terço, com o próximo degrau à vista.
          _scroll ??= ScrollController(
            initialScrollOffset: (layout.point.dx - box.maxWidth / 3).clamp(
              0.0,
              layout.width - box.maxWidth,
            ),
          );
          return Focus(
            onKeyEvent: _key,
            onFocusChange: (focused) => setState(() => _focused = focused),
            child: CntFocusRing(
              focused: _focused,
              inset: true,
              borderRadius: CntRadius.cards,
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: PointerDeviceKind.values.toSet(),
                  scrollbars: false,
                ),
                child: SingleChildScrollView(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  child: stairs,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _stairs(BuildContext context, _StairLayout layout) {
    final c = context.cnt, chart = context.cntChart;
    final steps = widget.steps;
    // Da esquerda para a direita, junto com a linha.
    Animation<double> arrival(double at) => _reveal.drive(
      CurveTween(
        curve: Interval(.6 * at, .6 * at + .4, curve: CntMotion.enter),
      ),
    );
    final here = arrival(layout.point.dx / layout.width);
    return SizedBox(
      width: layout.width,
      height: layout.height,
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: DotGridPainter(c.borderStrong)),
            ),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _StairPainter(
                  layout,
                  _reveal,
                  line: c.primary,
                  rest: c.textTertiary,
                  ground: c.borderSubtle,
                ),
              ),
            ),
          ),
          for (final (i, step) in steps.indexed)
            Positioned(
              left: layout.left(i) + _StairLayout.before,
              width: layout.textWidth,
              bottom: layout.height - layout.levels[i] + _StairLayout.gap,
              child: Semantics(
                container: true,
                // Sem isto, o degrau mais alto seria lido primeiro.
                sortKey: OrdinalSortKey(i.toDouble()),
                label: [
                  step.label,
                  step.status,
                  widget.masked ? maskedValueLabel : _monthly(step.value),
                ].join(', '),
                excludeSemantics: true,
                child: FadeTransition(
                  opacity: arrival(i / steps.length),
                  alwaysIncludeSemantics: true,
                  child: _StepText(step, masked: widget.masked),
                ),
              ),
            ),
          Positioned.fromRect(
            rect: layout.hereText,
            child: ExcludeSemantics(
              child: FadeTransition(
                opacity: here,
                child: Text.rich(
                  _hereSpan(context, widget.here),
                  textAlign: layout.arrived ? TextAlign.right : TextAlign.left,
                ),
              ),
            ),
          ),
          Positioned.fromRect(
            rect: Rect.fromCenter(
              center: layout.point,
              width: CntSize.pinHalo,
              height: CntSize.pinHalo,
            ),
            child: FadeTransition(
              opacity: here,
              child: _HereDot(ink: c.textPrimary, surface: chart.surface),
            ),
          ),
        ],
      ),
    );
  }
}

/// O símbolo não se separa do número, nem o mês do ano: a quebra de linha fica
/// no ponto do meio.
String _tied(String text) {
  final at = text.indexOf('· ') + 2;
  if (at < 2) return text;
  return text.substring(0, at) + text.substring(at).replaceAll(' ', '\u00A0');
}

String _monthly(String value) => '$value por mês';

/// O valor mascarado vira palavra no leitor de tela.
String _spokenMoney(String text) =>
    text.replaceAll(RegExp(r'(?:R\$\s*)?•+'), maskedValueLabel);

TextSpan _hereSpan(BuildContext context, String here) =>
    maskedSpan(_tied(here), context.cntText.labelStrong);

/// Situação, rótulo e valor sobre o patamar.
class _StepText extends StatelessWidget {
  const _StepText(this.step, {required this.masked});
  final CntIncomeStair step;
  final bool masked;

  static const statusLines = 3, labelLines = 4, valueLines = 2;
  static const iconGap = CntSpace.x1;

  static TextStyle statusStyle(BuildContext context, CntIncomeStair step) =>
      context.cntText.labelStrong.copyWith(color: step.state._ink(context.cnt));

  static TextStyle labelStyle(BuildContext context, CntIncomeStair step) =>
      step.state == CntIncomeStairState.distant
      ? context.cntText.sectionTitle.copyWith(color: context.cnt.textSecondary)
      : context.cntText.sectionTitle;

  static TextSpan valueSpan(
    BuildContext context,
    CntIncomeStair step, {
    required bool masked,
  }) => maskedSpan(
    _monthly(masked ? r'R$ •' : step.value),
    context.cntText.label,
  );

  @override
  Widget build(BuildContext context) {
    final status = statusStyle(context, step);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: iconGap,
          children: [
            if (step.state._icon case final icon?)
              SizedBox(
                height: MediaQuery.textScalerOf(context)
                    .scale(status.fontSize! * status.height!),
                child: Icon(icon, size: CntSize.iconXs, color: status.color),
              ),
            Expanded(
              child: Text(
                _tied(step.status),
                style: status,
                maxLines: statusLines,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        Text(
          step.label,
          style: labelStyle(context, step),
          maxLines: labelLines,
          overflow: TextOverflow.ellipsis,
        ),
        MaskReveal(
          masked: masked,
          child: Text.rich(
            valueSpan(context, step, masked: masked),
            maxLines: valueLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Medidas da escada numa largura. A altura sai dos textos: eles crescem com a
/// escala da pessoa e não podem sair do quadro nem cobrir o vizinho.
class _StairLayout {
  _StairLayout(BuildContext context, CntIncomeStairs stairs, double viewport)
    : count = stairs.steps.length {
    final steps = stairs.steps;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    T measure<T>(
      InlineSpan span,
      double width,
      int? lines,
      T Function(TextPainter painter) read,
    ) {
      final painter = TextPainter(
        text: span,
        textDirection: direction,
        textScaler: scaler,
        maxLines: lines,
        ellipsis: lines == null ? null : '…',
      )..layout(maxWidth: math.max(0, width));
      final result = read(painter);
      painter.dispose();
      return result;
    }

    // Coluna mínima: a de leitura, quando a escada rola, e nunca menor que a
    // maior palavra de um rótulo nem que uma situação em uma linha.
    final scale = scaler.scale(1);
    double iconRoom(CntIncomeStair step) =>
        step.state._icon == null ? 0 : CntSize.iconXs + _StepText.iconGap;
    final widest = steps.fold(
      0.0,
      (widest, step) => [
        widest,
        measure(
          TextSpan(
            text: step.label,
            style: _StepText.labelStyle(context, step),
          ),
          double.infinity,
          null,
          (painter) => painter.minIntrinsicWidth,
        ),
        iconRoom(step) +
            measure(
              TextSpan(
                text: _tied(step.status),
                style: _StepText.statusStyle(context, step),
              ),
              double.infinity,
              1,
              (painter) => painter.maxIntrinsicWidth,
            ),
      ].reduce(math.max),
    );
    final many = count > CntIncomeStairs.maxFixed;
    final scrolls = many || viewport < CntIncomeStairs.fixedWidth;
    final least = math.max(
      scrolls ? _column * scale : 0.0,
      math.min(widest.ceilToDouble() + before + after, _widestColumn * scale),
    );
    final room = viewport - edge * 2;
    final share = room / (many ? CntIncomeStairs.maxFixed : count);
    stride = math.max(least, share);
    width = stride * count + edge * 2;
    right = width - edge;

    final last = stairs.lastCovered.clamp(-1, count - 1);
    arrived = last == count - 1;
    covered = last + 1;
    final hereX = arrived ? right : left(covered);
    final hereRoom = arrived
        ? stride - before - beside
        : right - hereX - beside;
    final hereSize = measure(
      _hereSpan(context, stairs.here),
      hereRoom,
      null,
      (painter) => Size(painter.width.ceilToDouble(), painter.height),
    );

    // Do chão ao patamar mais baixo cabe o texto do ponto atual.
    final floor = math.max(
      CntSpace.x16,
      hereSize.height + CntSpace.x4 + CntSpace.x2,
    );
    final range = viewport < CntIncomeStairs.fixedWidth
        ? CntChartTheme.heightCompact
        : CntChartTheme.heightMedium;
    final rises = [
      for (final step in steps)
        floor + range * (step.height.isFinite ? step.height.clamp(0, 1) : 0),
    ];
    var top = 0.0;
    for (final (i, step) in steps.indexed) {
      double tall(InlineSpan span, double width, int lines) =>
          measure(span, width, lines, (painter) => painter.height);
      final block =
          tall(
            TextSpan(
              text: _tied(step.status),
              style: _StepText.statusStyle(context, step),
            ),
            textWidth - iconRoom(step),
            _StepText.statusLines,
          ) +
          tall(
            TextSpan(
              text: step.label,
              style: _StepText.labelStyle(context, step),
            ),
            textWidth,
            _StepText.labelLines,
          ) +
          tall(
            _StepText.valueSpan(context, step, masked: stairs.masked),
            textWidth,
            _StepText.valueLines,
          );
      top = math.max(top, rises[i] + gap + block);
    }
    height = (top + edge * 2).ceilToDouble();
    base = height - edge;
    levels = [for (final rise in rises) base - rise];

    final from = last < 0 ? base : levels[last];
    final climb = stairs.climb.isFinite ? stairs.climb.clamp(0.0, 1.0) : 0.0;
    final next = arrived ? from : levels[covered];
    point = Offset(hereX, arrived ? from : from + (next - from) * climb);
    hereText = Rect.fromLTWH(
      arrived ? hereX - beside - hereSize.width : hereX + beside,
      (point.dy + CntSpace.x2).clamp(
        next + CntSpace.x2,
        math.max(next + CntSpace.x2, base - CntSpace.x2 - hereSize.height),
      ),
      hereSize.width,
      hereSize.height,
    );
  }

  /// Folga nas quatro bordas: o ponto cabe inteiro em qualquer canto.
  static const edge = CntSpace.x3;

  /// Do canto do patamar ao texto, e do texto ao canto seguinte.
  static const before = CntSpace.x4, after = CntSpace.x2;
  static const gap = CntSpace.x2;

  /// Do ponto atual ao texto dele.
  static const beside = CntSpace.x4;
  static const _column = 176.0, _widestColumn = 200.0;

  final int count;
  late final double stride, width, right, height, base;

  /// Quantos degraus estão cobertos.
  late final int covered;

  /// Todos os degraus estão cobertos.
  late final bool arrived;

  /// Altura de cada patamar, em coordenada de tela.
  late final List<double> levels;
  late final Offset point;
  late final Rect hereText;

  double get textWidth => stride - before - after;
  double left(int i) => edge + stride * i;

  bool sameAs(_StairLayout other) =>
      width == other.width &&
      height == other.height &&
      covered == other.covered &&
      point == other.point &&
      count == other.count &&
      levels.indexed.every((level) => other.levels[level.$1] == level.$2);
}

class _StairPainter extends CustomPainter {
  _StairPainter(
    this.layout,
    this.reveal, {
    required this.line,
    required this.rest,
    required this.ground,
  }) : super(repaint: reveal);

  final _StairLayout layout;
  final Animation<double> reveal;
  final Color line, rest, ground;

  @override
  void paint(Canvas canvas, Size size) {
    final _StairLayout(:levels, :covered, :point, :base, :right) = layout;
    canvas.drawLine(
      Offset(_StairLayout.edge, base),
      Offset(right, base),
      Paint()
        ..color = ground
        ..strokeWidth = CntStroke.hairline,
    );
    if (reveal.value < 1) {
      canvas.clipRect(
        Offset.zero &
            Size(
              size.width * CntMotion.standard.transform(reveal.value),
              size.height,
            ),
      );
    }

    final done = Path()..moveTo(_StairLayout.edge, base);
    for (var i = 0; i < covered; i++) {
      done
        ..lineTo(layout.left(i), levels[i])
        ..lineTo(layout.left(i + 1), levels[i]);
    }
    done.lineTo(point.dx, point.dy);
    final area = Path.from(done)
      ..lineTo(point.dx, base)
      ..close();

    final ahead = Path()..moveTo(point.dx, point.dy);
    for (var i = covered; i < levels.length; i++) {
      ahead
        ..lineTo(layout.left(i), levels[i])
        ..lineTo(layout.left(i + 1), levels[i]);
    }
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = CntChartTheme.lineSecondary
      ..color = rest;
    for (final metric in ahead.computeMetrics()) {
      for (final (from, to) in dashSpans(
        metric.length,
        CntChartTheme.investedDash,
      )) {
        canvas.drawPath(metric.extractPath(from, to), dash);
      }
    }
    canvas
      ..drawPath(area, Paint()..color = fadedInk(line, CntChartTheme.bandFill))
      ..drawPath(
        done,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = CntChartTheme.linePrimary
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = line,
      );
  }

  @override
  bool shouldRepaint(_StairPainter old) =>
      !old.layout.sameAs(layout) ||
      old.line != line ||
      old.rest != rest ||
      old.ground != ground;
}

/// O ponto atual. O halo respira devagar, a única animação em laço da escada.
class _HereDot extends StatefulWidget {
  const _HereDot({required this.ink, required this.surface});
  final Color ink, surface;

  @override
  State<_HereDot> createState() => _HereDotState();
}

class _HereDotState extends State<_HereDot>
    with SingleTickerProviderStateMixin {
  /// Em 1, o halo inteiro: é o estado parado.
  late final _pulse = AnimationController(vsync: this, value: 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final period = CntMotion.of(context).skeleton;
    if (period == Duration.zero) {
      _pulse
        ..stop()
        ..value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse
        ..duration = period
        ..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _HerePainter(_pulse, widget.ink, widget.surface),
      ),
    ),
  );
}

class _HerePainter extends CustomPainter {
  const _HerePainter(this.pulse, this.ink, this.surface)
    : super(repaint: pulse);
  final Animation<double> pulse;
  final Color ink, surface;

  @override
  void paint(Canvas canvas, Size size) {
    const least = CntSize.endDot / 2 + CntPinMarks.outline;
    final at = size.center(Offset.zero);
    final open = CntMotion.standard.transform(pulse.value);
    canvas.drawCircle(
      at,
      least + (CntSize.pinHalo / 2 - least) * open,
      Paint()..color = fadedInk(ink, CntOpacity.glow),
    );
    paintEndDot(canvas, at, ink, surface: surface);
  }

  @override
  bool shouldRepaint(_HerePainter old) =>
      old.ink != ink || old.surface != surface;
}
