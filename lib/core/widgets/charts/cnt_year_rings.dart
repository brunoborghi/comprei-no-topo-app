import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart'
    as parts
    show monthNames;
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_items.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Situação de um mês em [CntYearRings].
enum CntRingMonth {
  contribution('aporte'),
  grace('folga'),
  missed('sem aporte'),

  /// Antes do começo ou depois do mês corrente. Não é desenhado nem lido.
  outside('fora do histórico');

  const CntRingMonth(this.spoken);

  /// Como o leitor de tela diz a situação.
  final String spoken;
}

/// Um ano de [CntYearRings], de janeiro a dezembro.
class CntRingYear extends Equatable {
  const CntRingYear(this.year, this.months);

  final int year;

  /// Sempre doze.
  final List<CntRingMonth> months;

  @override
  List<Object?> get props => [year, months];
}

enum CntYearRingsView { rings, list }

/// Em que meses houve aporte. Um anel por ano, o mais antigo no centro, com
/// janeiro no alto e os meses no sentido horário; ou uma linha por ano, em
/// lista. Não mostra valor, então não muda com os valores ocultos.
///
/// Os anéis mostram no máximo os [maxRings] anos mais recentes. A lista mostra
/// todos.
class CntYearRings extends StatefulWidget {
  const CntYearRings({
    super.key,
    required this.years,
    required this.streak,
    required this.streakLabel,
    this.monthNames = parts.monthNames,
    this.view,
    this.onViewChanged,
    this.animate = true,
  });

  /// Do mais antigo ao mais recente.
  final List<CntRingYear> years;

  /// O número do centro e a legenda dele: 25, "meses".
  final int streak;
  final String streakLabel;

  /// De janeiro a dezembro, por extenso. A inicial vai no desenho.
  final List<String> monthNames;

  /// Apresentação ao abrir. Nulo escolhe pela largura disponível e pela escala
  /// de texto. O botão do componente alterna nos dois casos.
  final CntYearRingsView? view;
  final ValueChanged<CntYearRingsView>? onViewChanged;

  /// Falso quando a entrada já aconteceu nesta visita.
  final bool animate;

  static const maxRings = 4;

  /// Largura mínima dos anéis como padrão.
  static const ringsMinWidth = 480.0;

  /// Escala de texto a partir da qual a lista é o padrão.
  static const listTextScale = 2.0;

  /// Diâmetro máximo, com as iniciais.
  static const maxSize = 380.0;

  @override
  State<CntYearRings> createState() => _CntYearRingsState();
}

class _CntYearRingsState extends State<CntYearRings> {
  CntYearRingsView? _chosen;
  late bool _entered = !widget.animate;

  @override
  void didUpdateWidget(CntYearRings old) {
    super.didUpdateWidget(old);
    if (old.view != widget.view) _chosen = null;
    if (!widget.animate) _entered = true;
  }

  void _choose(CntYearRingsView view) {
    setState(() => _chosen = view);
    widget.onViewChanged?.call(view);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      assert(widget.years.every((year) => year.months.length == 12));
      final large =
          MediaQuery.textScalerOf(context).scale(1) >=
          CntYearRings.listTextScale;
      final view =
          _chosen ??
          widget.view ??
          (box.maxWidth < CntYearRings.ringsMinWidth || large
              ? CntYearRingsView.list
              : CntYearRingsView.rings);
      final rings = view == CntYearRingsView.rings;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x2,
        children: [
          if (rings) ..._rings(context) else _list(context),
          // O mesmo botão nos dois modos: o foco do teclado não se perde.
          Center(
            child: CntButton.ghost(
              label: rings ? 'Ver como lista' : 'Ver anéis',
              icon: rings ? LucideIcons.list : LucideIcons.target,
              onPressed: () => _choose(
                rings ? CntYearRingsView.list : CntYearRingsView.rings,
              ),
            ),
          ),
        ],
      );
    },
  );

  List<Widget> _rings(BuildContext context) {
    final all = widget.years;
    final cut = all.length > CntYearRings.maxRings;
    final years = cut ? all.sublist(all.length - CntYearRings.maxRings) : all;
    return [
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: CntYearRings.maxSize),
          child: AspectRatio(
            aspectRatio: 1,
            child: _Rings(
              years: years,
              streak: widget.streak,
              streakLabel: widget.streakLabel,
              monthNames: widget.monthNames,
              summary: _summary(
                'Anéis de aporte',
                years,
                ', do centro à borda',
              ),
              animate: !_entered,
              onEntered: () => _entered = true,
            ),
          ),
        ),
      ),
      if (cut)
        Text(
          'Os ${CntYearRings.maxRings} anos mais recentes. '
          'A lista mostra todos.',
          textAlign: TextAlign.center,
          style: context.cntText.caption.copyWith(
            color: context.cnt.textSecondary,
          ),
        ),
    ];
  }

  Widget _list(BuildContext context) => _YearList(
    years: widget.years,
    monthNames: widget.monthNames,
    summary: _summary('Lista de aportes', widget.years, ''),
  );

  /// "Anéis de aporte de 2023 a 2026, do centro à borda. 39 de 46 meses com
  /// aporte, 1 folga. Sequência atual: 25 meses."
  String _summary(String name, List<CntRingYear> years, String order) {
    if (years.isEmpty) return '$name, sem histórico.';
    int total(CntRingMonth state) => years.fold(
      0,
      (sum, year) => sum + year.months.where((m) => m == state).length,
    );
    final done = total(CntRingMonth.contribution);
    final grace = total(CntRingMonth.grace);
    final months = done + grace + total(CntRingMonth.missed);
    final from = years.first.year, to = years.last.year;
    return '$name ${from == to ? 'de $from' : 'de $from a $to$order'}. '
        '$done de $months meses com aporte'
        '${switch (grace) {
          0 => '',
          1 => ', 1 folga',
          _ => ', $grace folgas',
        }}. '
        'Sequência atual: ${widget.streak} ${widget.streakLabel}.';
  }
}

/// "Março de 2026: aporte".
String _spoken(String month, int year, CntRingMonth state) =>
    '${month[0].toUpperCase()}${month.substring(1)} de $year: ${state.spoken}';

CustomPainterSemantics _monthNode(
  Rect rect,
  String label,
  int order,
  TextDirection direction,
) => CustomPainterSemantics(
  key: ValueKey(order),
  rect: rect,
  properties: SemanticsProperties(
    label: label,
    textDirection: direction,
    sortKey: OrdinalSortKey(order.toDouble()),
  ),
);

/// Traço da folga: mais fino que o do aporte e grosso o bastante para não
/// parecer um vão entre segmentos.
const _graceStroke = CntSize.progress;

/// Tracejado da folga, ajustado para começar e terminar num traço inteiro. Ao
/// menos dois traços, para nunca parecer um aporte.
Iterable<(double, double)> _graceDashes(double length) sync* {
  final [dash, gap] = CntChartTheme.investedDash;
  final count = math.max(2, ((length + gap) / (dash + gap)).round());
  final unit = length / (count * (dash + gap) - gap);
  for (var i = 0; i < count; i++) {
    final from = i * (dash + gap) * unit;
    yield (from, from + dash * unit);
  }
}

/// As cores das três situações, iguais nos anéis e na lista.
class _Inks extends Equatable {
  _Inks(CntColors c)
    : on = c.primary,
      off = c.highContrast ? c.borderStrong : c.borderSubtle;

  final Color on, off;

  @override
  List<Object?> get props => [on, off];
}

class _Rings extends StatefulWidget {
  const _Rings({
    required this.years,
    required this.streak,
    required this.streakLabel,
    required this.monthNames,
    required this.summary,
    required this.animate,
    required this.onEntered,
  });

  final List<CntRingYear> years;
  final int streak;
  final String streakLabel, summary;
  final List<String> monthNames;
  final bool animate;
  final VoidCallback onEntered;

  @override
  State<_Rings> createState() => _RingsState();
}

class _RingsState extends State<_Rings> with SingleTickerProviderStateMixin {
  late final _entry = AnimationController(
    vsync: this,
    value: widget.animate ? 0 : 1,
  );
  late final _reveal = CurvedAnimation(parent: _entry, curve: CntMotion.enter);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final duration = CntMotion.of(context).deliberate;
    if (duration == Duration.zero) {
      _entry.value = 1;
    } else if (_entry.value == 0 && !_entry.isAnimating) {
      _entry
        ..duration = duration
        ..forward();
    }
    widget.onEntered();
  }

  @override
  void dispose() {
    _reveal.dispose();
    _entry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final initials = t.axis.copyWith(color: c.textSecondary);
    final scaler = MediaQuery.textScalerOf(context);
    final band = (scaler.scale(initials.fontSize!) * initials.height!)
        .ceilToDouble();
    return LayoutBuilder(
      builder: (context, box) {
        final geometry = _RingGeometry(
          box.biggest.shortestSide,
          widget.years.length,
          band,
        );
        return Semantics(
          container: true,
          explicitChildNodes: true,
          label: widget.summary,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _RingsPainter(
                      geometry: geometry,
                      years: widget.years,
                      monthNames: widget.monthNames,
                      inks: _Inks(c),
                      initials: initials,
                      scaler: scaler,
                      direction: Directionality.of(context),
                      reveal: _reveal,
                    ),
                  ),
                ),
              ),
              // O resumo já diz a sequência.
              ExcludeSemantics(
                child: SizedBox.square(
                  dimension: geometry.hole,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${widget.streak}',
                            style: t.posterSm,
                            textScaler: CntTextStyles.displayScaler(context),
                          ),
                          Text(
                            widget.streakLabel,
                            style: t.caption.copyWith(color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Medidas proporcionais ao lado do desenho. O anel mais recente fica sempre
/// junto das iniciais; com muitos anos, os anéis afinam em vez de invadir o
/// centro.
class _RingGeometry extends Equatable {
  _RingGeometry(this.side, int count, this.band)
    : edge = side / 2 - band - CntSpace.x1,
      _count = math.max(1, count) {
    final widest = side * _widestPitch;
    pitch = math.max(
      0,
      _count == 1
          ? widest
          : math.min(widest, (edge - side * _center) / (_count - .5)),
    );
    stroke = pitch * _fill;
  }

  /// Distância entre anéis e raio livre do centro, em partes do lado; e a parte
  /// da distância que o traço ocupa.
  static const _widestPitch = .07, _center = .17, _fill = .6;

  final double side;

  /// Faixa das iniciais, por fora.
  final double band;

  /// Raio da borda externa do último anel.
  final double edge;
  final int _count;
  late final double pitch, stroke;

  Offset get center => Offset(side / 2, side / 2);

  /// Raio do meio do traço. Zero é o anel mais antigo.
  double radius(int ring) => edge - stroke / 2 - (_count - 1 - ring) * pitch;

  /// Lado do maior quadrado dentro do primeiro anel, com folga.
  double get hole =>
      math.max(0, radius(0) - stroke / 2 - CntSpace.x1) * math.sqrt2;

  static double start(int month) => -math.pi / 2 + month * _month;
  static const _month = math.pi / 6;

  /// Começo e abertura do segmento. O vão tem a mesma largura em todo raio.
  (double, double) arc(double radius, int month) {
    final gap = radius <= 0 ? 0.0 : CntSpace.x1 / radius;
    return (start(month) + gap / 2, math.max(0, _month - gap));
  }

  Offset middle(double radius, int month) =>
      center + Offset.fromDirection(start(month) + _month / 2, radius);

  @override
  List<Object?> get props => [side, band, _count];
}

class _RingsPainter extends CustomPainter {
  _RingsPainter({
    required this.geometry,
    required this.years,
    required this.monthNames,
    required this.inks,
    required this.initials,
    required this.scaler,
    required this.direction,
    required this.reveal,
  }) : super(repaint: reveal);

  final _RingGeometry geometry;
  final List<CntRingYear> years;
  final List<String> monthNames;
  final _Inks inks;
  final TextStyle initials;
  final TextScaler scaler;
  final TextDirection direction;
  final Animation<double> reveal;

  /// Atraso de cada anel para o anterior, em partes da volta.
  static const _delay = .12;

  @override
  void paint(Canvas canvas, Size size) {
    final g = geometry;
    if (g.stroke <= 0) return;
    final on = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = g.stroke
      ..color = inks.on;
    final off = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = g.stroke
      ..color = inks.off;
    final thin = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _graceStroke
      ..color = inks.on;
    for (final (ring, year) in years.indexed) {
      final radius = g.radius(ring);
      final area = Rect.fromCircle(center: g.center, radius: radius);
      final turn =
          (reveal.value * (1 + _delay * (years.length - 1)) - _delay * ring)
              .clamp(0.0, 1.0);
      final end = _RingGeometry.start(0) + turn * 2 * math.pi;
      for (final (month, state) in year.months.indexed) {
        final (start, sweep) = g.arc(radius, month);
        switch (state) {
          case CntRingMonth.contribution:
            final shown = math.min(sweep, end - start);
            if (shown > 0) canvas.drawArc(area, start, shown, false, on);
          case CntRingMonth.missed:
            canvas.drawArc(area, start, sweep, false, off);
          case CntRingMonth.grace:
            for (final (a, b) in _graceDashes(sweep * radius)) {
              canvas.drawArc(
                area,
                start + a / radius,
                (b - a) / radius,
                false,
                thin,
              );
            }
          case CntRingMonth.outside:
        }
      }
    }
    for (final (month, name) in monthNames.indexed) {
      final label = TextPainter(
        text: TextSpan(text: name[0].toUpperCase(), style: initials),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      label.paint(
        canvas,
        g.middle(g.side / 2 - g.band / 2, month) -
            Offset(label.width / 2, label.height / 2),
      );
      label.dispose();
    }
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder =>
      (size) => [
        for (final (ring, year) in years.indexed)
          for (final (month, state) in year.months.indexed)
            if (state != CntRingMonth.outside)
              _monthNode(
                Rect.fromCenter(
                  center: geometry.middle(geometry.radius(ring), month),
                  width: geometry.pitch,
                  height: geometry.pitch,
                ),
                _spoken(monthNames[month], year.year, state),
                ring * 12 + month,
                direction,
              ),
      ];

  @override
  bool shouldRepaint(_RingsPainter old) =>
      shouldRebuildSemantics(old) ||
      old.inks != inks ||
      old.initials != initials ||
      old.scaler != scaler ||
      old.reveal != reveal;

  @override
  bool shouldRebuildSemantics(_RingsPainter old) =>
      old.geometry != geometry ||
      old.direction != direction ||
      !listEquals(old.years, years) ||
      !listEquals(old.monthNames, monthNames);
}

/// Os mesmos meses em linhas. O ano sobe para cima das marcas quando, ao lado
/// delas, as iniciais não caberiam.
class _YearList extends StatelessWidget {
  const _YearList({
    required this.years,
    required this.monthNames,
    required this.summary,
  });

  final List<CntRingYear> years;
  final List<String> monthNames;
  final String summary;

  static const _markHeight = 14.0;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final initials = t.axis.copyWith(color: c.textSecondary);
    final inks = _Inks(c);
    final direction = Directionality.of(context);
    final widest = [
      for (final name in monthNames)
        chartTextWidth(context, name[0].toUpperCase(), initials),
    ].fold(0.0, math.max);
    final yearWidth =
        [
          for (final year in years)
            chartTextWidth(context, '${year.year}', t.labelStrong),
        ].fold(0.0, math.max) +
        CntSpace.x3;
    return LayoutBuilder(
      builder: (context, box) {
        final beside = (box.maxWidth - yearWidth) / 12 >= widest + CntSpace.x1;
        Widget row(Widget? year, Widget marks) => beside
            ? Row(
                children: [
                  SizedBox(width: yearWidth, child: year),
                  Expanded(child: marks),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [?year, marks],
              );
        return Semantics(
          container: true,
          explicitChildNodes: true,
          label: summary,
          child: RepaintBoundary(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: beside ? 0 : CntSpace.x1,
              children: [
                ExcludeSemantics(
                  child: row(
                    null,
                    Row(
                      children: [
                        for (final name in monthNames)
                          Expanded(
                            child: Text(
                              name[0].toUpperCase(),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.visible,
                              style: initials,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                for (final (i, year) in years.indexed)
                  row(
                    ExcludeSemantics(
                      child: Text('${year.year}', style: t.labelStrong),
                    ),
                    CustomPaint(
                      size: const Size(double.infinity, CntSpace.x8),
                      painter: _YearRowPainter(
                        year: year,
                        order: i * 12,
                        monthNames: monthNames,
                        inks: inks,
                        direction: direction,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _YearRowPainter extends CustomPainter {
  const _YearRowPainter({
    required this.year,
    required this.order,
    required this.monthNames,
    required this.inks,
    required this.direction,
  });

  final CntRingYear year;

  /// Posição do primeiro mês na leitura da lista inteira.
  final int order;
  final List<String> monthNames;
  final _Inks inks;
  final TextDirection direction;

  Rect _slot(Size size, int month) =>
      Rect.fromLTWH(size.width / 12 * month, 0, size.width / 12, size.height);

  @override
  void paint(Canvas canvas, Size size) {
    for (final (month, state) in year.months.indexed) {
      final slot = _slot(size, month);
      final mark = Rect.fromCenter(
        center: slot.center,
        width: math.max(0, slot.width - CntSpace.x1),
        height: _YearList._markHeight,
      );
      switch (state) {
        case CntRingMonth.contribution:
          canvas.drawRect(mark, Paint()..color = inks.on);
        case CntRingMonth.missed:
          canvas.drawRect(mark, Paint()..color = inks.off);
        case CntRingMonth.grace:
          final thin = Paint()
            ..color = inks.on
            ..strokeWidth = _graceStroke;
          for (final (a, b) in _graceDashes(mark.width)) {
            canvas.drawLine(
              mark.centerLeft + Offset(a, 0),
              mark.centerLeft + Offset(b, 0),
              thin,
            );
          }
        case CntRingMonth.outside:
      }
    }
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder =>
      (size) => [
        for (final (month, state) in year.months.indexed)
          if (state != CntRingMonth.outside)
            _monthNode(
              _slot(size, month),
              _spoken(monthNames[month], year.year, state),
              order + month,
              direction,
            ),
      ];

  @override
  bool shouldRepaint(_YearRowPainter old) =>
      shouldRebuildSemantics(old) || old.inks != inks;

  @override
  bool shouldRebuildSemantics(_YearRowPainter old) =>
      old.year != year ||
      old.order != order ||
      old.direction != direction ||
      !listEquals(old.monthNames, monthNames);
}
