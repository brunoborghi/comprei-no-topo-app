part of 'cnt_chart_frame.dart';

/// Marca de leitura sobre a área de desenho, além das séries. As linhas e áreas
/// ficam sob a série, e os rótulos, por cima.
sealed class CntChartMark {
  const CntChartMark();
}

/// Maior valor da série principal: o nível tracejado até a borda direita, o vão
/// hachurado até a série e o rótulo "TOPO".
final class CntTopMark extends CntChartMark {
  const CntTopMark(this.high, {this.ofPeriod = false});
  final CntHighWater high;

  /// O maior valor é só o do período à vista: no último ponto, não é um novo
  /// topo.
  final bool ofPeriod;
}

/// Nível horizontal com nome, como a média do ano.
final class CntLevelMark extends CntChartMark {
  const CntLevelMark(this.value, this.label);
  final double value;

  /// O valor vem depois, e some quando os valores estão ocultos.
  final String label;
}

/// Faixa horizontal aceita, como a meta de inflação.
final class CntZoneMark extends CntChartMark {
  const CntZoneMark({
    required this.low,
    required this.high,
    required this.label,
  });
  final double low, high;
  final String label;
}

/// Onde a série principal alcança um nível. Leva o ponto de chegada, que sai do
/// fim da linha. Sem [at], a série não alcança e o rótulo fica na borda.
final class CntArrivalMark extends CntChartMark {
  const CntArrivalMark({required this.value, required this.label, this.at});
  final double value;
  final String label;

  /// Posição entre os pontos, contada do primeiro.
  final double? at;
}

/// Linha vertical fina no primeiro ponto.
final class CntStartMark extends CntChartMark {
  const CntStartMark(this.label);
  final String label;
}

/// Traços na base dos pontos em que algo aconteceu, como um aporte.
final class CntBaseTicks extends CntChartMark {
  const CntBaseTicks(this.has);
  final bool Function(int index) has;
}

/// Alfinete sobre a série principal, como numa compra.
final class CntPinMark extends CntChartMark {
  const CntPinMark(
    this.index, {
    required this.nearTop,
    required this.spoken,
    required this.label,
  });
  final int index;

  /// Rosa, o tom da marca. Os demais usam a cor do texto.
  final bool nearTop;

  /// Para o leitor de tela. Quem escreve cuida dos valores ocultos.
  final String spoken;

  /// O que aparece com o cursor no ponto.
  final WidgetBuilder label;
}

/// Espaço que os rótulos pedem acima do maior valor, em pixels.
double _headroom(CntChartFrame chart, double textScale) {
  const line = CntSpace.x4;
  final mark = chart.marks.whereType<CntTopMark>().firstOrNull;
  final top = mark == null ? 0.0 : line + CntSpace.x1_5;
  final growth = chart.growth == null ? 0.0 : line * 2 + CntSpace.x1;
  return math.max(top, growth) * textScale +
      (mark == null ? 0 : _topLift(chart, mark.high));
}

/// O que o rótulo do topo sobe para sair do halo de uma compra nele.
double _topLift(CntChartFrame chart, CntHighWater high) =>
    chart._pins(high.peak).isEmpty ? 0 : CntSize.pinHalo / 2;

/// Curvas da linha principal, uma por trecho sem lacuna, iguais às que o
/// `fl_chart` desenha.
Iterable<({Path path, Offset end})> _curves(
  LineChartBarData line,
  Offset Function(FlSpot spot) place, {
  double from = double.negativeInfinity,
}) sync* {
  final spots = line.spots;
  Path? path;
  var temp = Offset.zero, end = Offset.zero;
  for (var i = 0; i < spots.length; i++) {
    if (spots[i].isNull()) {
      if (path != null) yield (path: path, end: end);
      path = null;
      temp = Offset.zero;
      continue;
    }
    final current = place(spots[i]);
    final previous = i > 0 && !spots[i - 1].isNull()
        ? place(spots[i - 1])
        : null;
    final next = i + 1 < spots.length && !spots[i + 1].isNull()
        ? place(spots[i + 1])
        : current;
    final start = temp;
    if (previous != null) {
      temp = (next - previous) / 2 * (line.isCurved ? line.curveSmoothness : 0);
      if (line.preventCurveOverShooting) {
        final before = current - previous, after = next - current;
        // No último ponto não há seguinte: os dois eixos zeram.
        temp = Offset(
          before.dx <= 0 || after.dx <= 0 ? 0 : temp.dx,
          before.dy <= 0 || after.dy <= 0 ? 0 : temp.dy,
        );
      }
    }
    if (spots[i].x < from) continue;
    if (path == null || previous == null) {
      path = Path()..moveTo(current.dx, current.dy);
    } else {
      final a = previous + start, b = current - temp;
      path.cubicTo(a.dx, a.dy, b.dx, b.dy, current.dx, current.dy);
    }
    end = current;
  }
  if (path != null) yield (path: path, end: end);
}

/// Faixas, níveis e réguas, entre a grade e as séries.
class _Marks extends CustomPainter {
  const _Marks(
    this.chart,
    this.layout,
    this.scale,
    this.area,
    this.theme,
    this.colors,
    this.lines,
  );
  final CntChartFrame chart;
  final CntPlotLayout layout;
  final _Scale scale;
  final Rect area;
  final CntChartTheme theme;
  final CntColors colors;
  final List<LineChartBarData> lines;

  @override
  void paint(Canvas canvas, Size size) {
    _band(canvas);
    for (final mark in chart.marks) {
      switch (mark) {
        case CntTopMark(:final high):
          _top(canvas, high);
        case CntZoneMark(:final low, :final high):
          canvas.drawRect(
            Rect.fromLTRB(
              area.left,
              scale.y(high, area),
              area.right,
              scale.y(low, area),
            ),
            Paint()
              ..color = CntChartTheme.fade(
                colors.positive,
                CntChartTheme.zoneFill,
              ),
          );
        case CntStartMark():
          if (layout.start > 0) break;
          canvas.drawLine(
            Offset(area.left, area.top),
            Offset(area.left, area.bottom),
            Paint()
              ..color = theme.cursor
              ..strokeWidth = CntStroke.hairline,
          );
        case CntBaseTicks(:final has):
          final paint = Paint()
            ..color = colors.textSecondary
            ..strokeWidth = CntStroke.focus
            ..strokeCap = StrokeCap.round;
          for (var i = 0; i < layout.count; i++) {
            if (!has(i + layout.start)) continue;
            canvas.drawLine(
              Offset(layout.x(i), area.bottom - 1),
              Offset(layout.x(i), area.bottom - CntSpace.x1_5),
              paint,
            );
          }
        case CntLevelMark():
        case CntArrivalMark():
        case CntPinMark():
          break;
      }
    }
  }

  /// Entre o menor e o maior cenário de cada ponto.
  void _band(Canvas canvas) {
    final parts = [
      for (final line in chart.series)
        if (line.form == CntSeriesForm.band) line,
    ];
    if (parts.length < 2) return;
    final upper = <Offset>[], lower = <Offset>[];
    void flush() {
      if (upper.length > 1) {
        canvas.drawPath(
          Path()..addPolygon([...upper, ...lower.reversed], true),
          Paint()
            ..color = CntChartTheme.fade(
              parts.first.color,
              CntChartTheme.bandFill,
            ),
        );
      }
      upper.clear();
      lower.clear();
    }

    for (var i = 0; i < layout.count; i++) {
      final values = [for (final line in parts) ?line.at(i + layout.start)];
      if (values.length < parts.length) {
        flush();
        continue;
      }
      final x = layout.x(i);
      upper.add(Offset(x, scale.y(values.reduce(math.max), area)));
      lower.add(Offset(x, scale.y(values.reduce(math.min), area)));
    }
    flush();
  }

  void _top(Canvas canvas, CntHighWater high) {
    final peak = high.peak - layout.start;
    if (peak >= layout.count) return;
    final level = scale.y(high.top, area);
    if (!high.atTop) {
      // Só os trechos da linha principal, a primeira e a última quando parcial.
      final own = layout.color(
        chart.series[chart.primaryIndex],
        chart.primaryIndex,
      );
      for (final line in lines) {
        if (line.color != own) continue;
        for (final (:path, :end) in _curves(
          line,
          (spot) => Offset(layout.x(spot.x.round()), scale.y(spot.y, area)),
          from: peak.toDouble(),
        )) {
          final start = path.getBounds().left;
          paintHatchLines(
            canvas,
            path
              ..lineTo(end.dx, level)
              ..lineTo(start, level)
              ..close(),
            CntChartTheme.fade(colors.negative, CntOpacity.hatch),
          );
        }
      }
    }
    // O nível começa um pouco depois do máximo, como na ilustração.
    final from = peak < 0 ? area.left : layout.x(peak) + CntPinMarks.levelInset;
    paintTopLevel(canvas, Offset(from, level), area.right, colors.topLevel);
  }

  @override
  bool shouldRepaint(_Marks old) => true;
}

/// Níveis sobre as barras e o ponto em que a série alcança a meta.
class _MarksAbove extends CustomPainter {
  const _MarksAbove(
    this.chart,
    this.layout,
    this.scale,
    this.area,
    this.theme,
    this.colors,
  );
  final CntChartFrame chart;
  final CntPlotLayout layout;
  final _Scale scale;
  final Rect area;
  final CntChartTheme theme;
  final CntColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    for (final mark in chart.marks) {
      if (mark is CntLevelMark) {
        final y = scale.y(mark.value, area);
        final paint = Paint()
          ..color = colors.textTertiary
          ..strokeWidth = CntChartTheme.lineSecondary;
        for (final (from, to) in dashSpans(
          area.width,
          CntChartTheme.averageDash,
        )) {
          canvas.drawLine(
            Offset(area.left + from, y),
            Offset(area.left + to, y),
            paint,
          );
        }
      } else if (mark is CntArrivalMark) {
        if (_arrival(mark, layout, scale, area) case final at?) {
          final lead = chart.series[chart.primaryIndex];
          paintEndDot(canvas, at, lead.color, surface: theme.surface);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_MarksAbove old) => true;
}

/// Nulo quando a série não alcança o nível ou a chegada está fora da janela.
Offset? _arrival(
  CntArrivalMark mark,
  CntPlotLayout layout,
  _Scale scale,
  Rect area,
) {
  final at = mark.at;
  if (at == null) return null;
  final local = at - layout.start;
  if (local < 0 || local > layout.count - 1) return null;
  final low = local.floor(), high = local.ceil();
  final x = layout.x(low) + (layout.x(high) - layout.x(low)) * (local - low);
  return Offset(x, scale.y(mark.value, area));
}

/// Nome de cada marca. São textos comuns, e não pintura, para medirem e
/// quebrarem como os outros.
Iterable<Widget> _markLabels(
  BuildContext context,
  CntChartFrame chart,
  CntPlotLayout layout,
  _Scale scale,
  Rect area,
) sync* {
  final c = context.cnt, t = context.cntText, theme = context.cntChart;
  final caption = t.caption.copyWith(color: c.textSecondary);
  Widget place(Offset anchor, Widget child, {bool backed = false}) =>
      Positioned.fill(
        child: CustomSingleChildLayout(
          delegate: _AboveLeft(anchor, area),
          child: backed
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: CntChartTheme.fade(
                      theme.surface,
                      CntChartTheme.axisBacking,
                    ),
                    borderRadius: CntRadius.tags,
                  ),
                  child: child,
                )
              : child,
        ),
      );
  for (final mark in chart.marks) {
    switch (mark) {
      case CntTopMark(:final high, :final ofPeriod):
        if (high.peak >= layout.start + layout.count) break;
        final when = shortPeriod(chart.labels[high.peak]);
        yield place(
          Offset(area.right, scale.y(high.top, area) - _topLift(chart, high)),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: high.atTop && !ofPeriod ? 'NOVO TOPO' : 'TOPO',
                  style: t.overline.copyWith(color: c.textSecondary),
                ),
                TextSpan(
                  text: chart.masked
                      ? '  $when'
                      : '  ${chart._short(high.top)} · $when',
                  style: caption,
                ),
              ],
            ),
            maxLines: 1,
          ),
          backed: true,
        );
      case CntArrivalMark(:final label, :final value):
        final at = _arrival(mark, layout, scale, area);
        if (at == null && mark.at != null) break;
        yield place(
          at?.translate(-CntSpace.x1, 0) ??
              Offset(area.right, scale.y(value, area)),
          Text(
            label,
            maxLines: 1,
            style: caption.copyWith(
              color: c.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      case CntZoneMark(:final high, :final label):
        // Dentro da faixa, junto da borda de cima.
        yield Positioned(
          left: area.left + (layout.axisInside ? CntSpace.x12 : CntSpace.x2),
          top: scale.y(high, area) + CntSpace.x0_5,
          child: Text(
            label,
            style: caption.copyWith(color: theme.labelInk(c.positive)),
          ),
        );
      case CntStartMark(:final label):
        if (layout.start > 0) break;
        yield Positioned(
          left: area.left + CntSpace.x1_5,
          top: area.top - CntSpace.x1,
          child: Text(label, style: caption),
        );
      case CntLevelMark(:final value):
        final text = Text(
          mark._text(chart),
          maxLines: 1,
          style: caption.copyWith(fontWeight: FontWeight.w600),
        );
        final y = scale.y(value, area);
        yield layout.axisInside
            ? place(Offset(area.right, y), text, backed: true)
            : Positioned(
                left: area.right + CntChartTheme.axisGap,
                right: 0,
                top: y - 9 * layout.scale,
                height: 18 * layout.scale,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: text,
                ),
              );
      case CntBaseTicks():
      case CntPinMark():
        break;
    }
  }
}

/// Alfinetes, que caem no lugar quando a linha chega.
class _Pins extends CustomPainter {
  const _Pins(
    this.chart,
    this.layout,
    this.scale,
    this.area,
    this.c,
    this.reveal,
  ) : super(repaint: reveal);
  final CntChartFrame chart;
  final CntPlotLayout layout;
  final _Scale scale;
  final Rect area;
  final CntColors c;
  final Animation<double> reveal;

  @override
  void paint(Canvas canvas, Size size) {
    final landing = const Interval(.6, 1).transform(reveal.value);
    if (landing == 0) return;
    final pins = chart.marks.whereType<CntPinMark>().toList()
      // O rosa fica por cima.
      ..sort((a, b) => (a.nearTop ? 1 : 0) - (b.nearTop ? 1 : 0));
    for (final pin in pins) {
      final local = pin.index - layout.start;
      final value = chart.series[chart.primaryIndex].at(pin.index);
      if (local < 0 || local >= layout.count || value == null) continue;
      paintPin(
        canvas,
        Offset(layout.x(local), scale.y(value, area)),
        pin.nearTop ? c.pin : c.textPrimary,
        opacity: landing,
        landing: landing,
      );
    }
  }

  @override
  bool shouldRepaint(_Pins old) => true;
}

/// A onda do último ponto num novo topo.
class _Arrival extends CustomPainter {
  const _Arrival(this.at, this.color, this.wave) : super(repaint: wave);
  final Offset at;
  final Color color;
  final Animation<double> wave;

  @override
  void paint(Canvas canvas, Size size) {
    if (wave.value > 0) paintRipple(canvas, at, color, wave.value);
  }

  @override
  bool shouldRepaint(_Arrival old) => old.at != at || old.color != color;
}

extension on CntLevelMark {
  String _text(CntChartFrame chart) =>
      chart.masked ? label : '$label ${chart._short(value)}';
}

/// Largura do nome de um nível ao lado do eixo. Zero quando não há nível ou
/// quando o nome fica dentro da área.
double _levelWidth(
  BuildContext context,
  CntChartFrame chart,
  CntPlotLayout layout,
) {
  if (layout.axisInside) return 0;
  var widest = 0.0;
  for (final mark in chart.marks.whereType<CntLevelMark>()) {
    final painter = TextPainter(
      text: TextSpan(
        text: mark._text(chart),
        style: context.cntText.caption.copyWith(fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    widest = math.max(widest, painter.width.ceilToDouble() + 1);
    painter.dispose();
  }
  return widest == 0
      ? 0
      : math.min(widest + CntChartTheme.axisGap, layout.width * .3);
}

/// Acima e à esquerda da âncora, sem sair da largura da área.
class _AboveLeft extends SingleChildLayoutDelegate {
  const _AboveLeft(this.anchor, this.area);
  final Offset anchor;
  final Rect area;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: area.width);

  @override
  Offset getPositionForChild(Size size, Size child) => Offset(
    (anchor.dx - child.width).clamp(
      area.left,
      math.max(area.left, area.right - child.width),
    ),
    math.max(0, anchor.dy - child.height - CntSpace.x1),
  );

  @override
  bool shouldRelayout(_AboveLeft old) =>
      old.anchor != anchor || old.area != area;
}

/// Valor de cada barra: o total sobre a pilha ou um por barra do grupo.
Iterable<({Offset at, double value, bool below, double room})> _barValues(
  CntChartFrame chart,
  CntPlotLayout layout,
  int local,
  _Scale scale,
  Rect area,
) sync* {
  final slot = layout.plot / layout.count;
  if (chart.kind == CntPlotKind.stacked) {
    final total = chart._stack(local + layout.start);
    if (total == null || total == 0) return;
    // Com parte negativa, o topo da pilha não é o total.
    final top = _extent(chart, local + layout.start);
    yield (
      at: Offset(
        layout.x(local),
        scale.y(total < 0 ? top.low : top.high, area),
      ),
      value: total,
      below: total < 0,
      room: slot,
    );
    return;
  }
  final bars = _bars(chart, layout, local, scale, area);
  for (final bar in bars) {
    final value = chart.series[bar.series].at(local + layout.start);
    if (value == null) continue;
    yield (
      at: Offset(
        bar.rect.center.dx,
        value < 0 ? bar.rect.bottom : bar.rect.top,
      ),
      value: value,
      below: value < 0,
      room: bars.length == 1 ? slot : bar.rect.width + layout.gap,
    );
  }
}

/// Até seis barras, todas têm o valor. Acima disso, só a barra em foco.
bool _valuesAlways(CntChartFrame chart, CntPlotLayout layout) =>
    layout.count * (chart.kind == CntPlotKind.stacked ? 1 : chart._bars) <= 6;

/// [backed] apaga o que estiver atrás do número, como a barra vizinha.
void _paintBarValue(
  Canvas canvas,
  String text,
  TextStyle style,
  TextScaler scaler,
  Rect area,
  ({Offset at, double value, bool below, double room}) bar, {
  Color? backed,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
    maxLines: 1,
  )..layout();
  if (backed != null || painter.width <= bar.room) {
    final at = Offset(
      (bar.at.dx - painter.width / 2).clamp(
        area.left,
        math.max(area.left, area.right - painter.width),
      ),
      bar.below
          ? bar.at.dy + CntSpace.x0_5
          : math.max(0, bar.at.dy - painter.height - CntSpace.x0_5),
    );
    if (backed != null) {
      canvas.drawRRect(
        CntRadius.tags.toRRect((at & painter.size).inflate(CntSpace.x0_5)),
        Paint()..color = CntChartTheme.fade(backed, CntChartTheme.axisBacking),
      );
    }
    painter.paint(canvas, at);
  }
  painter.dispose();
}
