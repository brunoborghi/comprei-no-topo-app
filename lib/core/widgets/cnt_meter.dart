import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_items.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Uma faixa da escala de [CntMeter], do fim da anterior até [end].
typedef CntMeterBand = ({String label, double end});

/// Um valor numa escala conhecida, com faixas que têm significado. Sem faixas,
/// use `CntProgress`. As faixas são neutras: nenhuma é boa ou ruim.
class CntMeter extends StatelessWidget {
  const CntMeter(
    this.value, {
    super.key,
    required this.label,
    required this.bands,
    this.min = 0,
    this.format = _whole,
    this.size = 200,
    this.private = false,
    this.loading = false,
  }) : _linear = false;

  /// A mesma leitura em barra, para espaços baixos.
  const CntMeter.linear(
    this.value, {
    super.key,
    required this.label,
    required this.bands,
    this.min = 0,
    this.format = _whole,
    this.private = false,
    this.loading = false,
  }) : size = 0,
       _linear = true;

  /// Nulo quando não há dado.
  final double? value;

  /// O que se mede, para o leitor de tela: "Diversificação".
  final String label;

  /// Em ordem crescente. O fim da última é o fim da escala.
  final List<CntMeterBand> bands;
  final double min;
  final String Function(double value) format;

  /// Diâmetro do arco. Cresce até 20% com o texto a 200%.
  final double size;

  /// O valor e o marcador somem com os valores ocultos. Nota e percentual, em
  /// geral, não são privados.
  final bool private;

  /// Primeira carga.
  final bool loading;
  final bool _linear;

  static String _whole(double value) => CntFormat.decimal(value, decimals: 0);

  @override
  Widget build(BuildContext context) => CntPending(
    loading: loading,
    label: 'Carregando $label',
    placeholder: _linear
        ? const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x3,
            children: [CntBone(.4, CntSpace.x5), CntBone(1, CntSize.progress)],
          )
        : CntShapedSkeleton.ring(height: size * .8),
    child: _Meter(this),
  );
}

class _Meter extends StatefulWidget {
  const _Meter(this.meter);
  final CntMeter meter;

  @override
  State<_Meter> createState() => _MeterState();
}

class _MeterState extends State<_Meter> {
  int? _active;

  @override
  Widget build(BuildContext context) {
    final meter = widget.meter, bands = meter.bands;
    assert(bands.length >= 2, 'Sem faixas, use CntProgress.');
    final hidden =
        meter.private &&
        context.select<PrivacyCubit?, bool>((cubit) => cubit?.state ?? false);
    final value = meter.value?.isFinite == true ? meter.value : null;
    final ends = [for (final band in bands) band.end];
    final at = value == null || hidden ? null : bandAt(value, ends);
    double start(int i) => i == 0 ? meter.min : ends[i - 1];
    String range(int i) =>
        'de ${meter.format(start(i))} a ${meter.format(ends[i])}';
    final active = _active != null && _active! < bands.length ? _active : null;
    final c = context.cnt;
    final inks = [
      for (var i = 0; i < bands.length; i++)
        Color.lerp(
          c.elevated,
          c.textTertiary,
          .25 + .55 * i / (bands.length - 1),
        )!,
    ];
    final spoken = hidden
        ? maskedValueLabel
        : value == null
        ? 'sem dado'
        : '${meter.format(value)}, ${bands[at!].label}';
    final view = _View(
      reading: active != null
          ? range(active)
          : value == null
          ? CntFormat.missing
          : meter.format(value),
      masked: hidden && active == null,
      band: active != null
          ? bands[active].label
          : hidden
          ? null
          : at == null
          ? 'Sem dado'
          : bands[at].label,
      previewing: active != null,
      active: active,
      inks: inks,
      ends: [for (final end in ends) scalePosition(end, meter.min, ends.last)],
      marker: at == null ? null : scalePosition(value!, meter.min, ends.last),
    );
    return CntChartData(
      columns: ['Faixa', 'De', 'Até', if (!hidden) meter.label],
      rows: [
        for (final (i, band) in bands.indexed)
          (
            band.label,
            [
              meter.format(start(i)),
              meter.format(band.end),
              if (!hidden) i == at ? meter.format(value!) : CntFormat.missing,
            ],
          ),
      ],
      child: CntChartItems(
        summary:
            '${meter.label}: $spoken. Escala de ${meter.format(meter.min)} a '
            '${meter.format(ends.last)}.',
        count: bands.length,
        describe: (i) => '${bands[i].label}, ${range(i)}',
        active: active,
        onActive: (i) => setState(() => _active = i),
        initial: at ?? 0,
        borderRadius: CntRadius.controls,
        child: meter._linear
            ? _LinearMeter(view, bands)
            : _ArcMeter(view, bands, meter.size),
      ),
    );
  }
}

class _View {
  const _View({
    required this.reading,
    required this.masked,
    required this.band,
    required this.previewing,
    required this.active,
    required this.inks,
    required this.ends,
    required this.marker,
  });

  final String reading;
  final String? band;

  /// [previewing] mostra uma faixa percorrida pelo teclado, e não o valor.
  final bool masked, previewing;
  final int? active;
  final List<Color> inks;

  /// Fim de cada faixa e lugar do valor, de 0 a 1.
  final List<double> ends;
  final double? marker;

  Widget number(TextStyle style) => masked
      ? Text.rich(maskedSpan('•', style), maxLines: 1)
      : Text(reading, style: style, maxLines: 1);

  _MeterPainter painter(BuildContext context, {required bool arc}) =>
      _MeterPainter(
        arc: arc,
        inks: [
          for (final (i, ink) in inks.indexed)
            active == null || active == i ? ink : context.cntChart.grid,
        ],
        ends: ends,
        marker: marker,
        ink: context.cnt.textPrimary,
        surface: context.cntChart.surface,
      );
}

Widget _bandLegend(List<CntMeterBand> bands, List<Color> inks) => CntLegend(
  items: [
    for (final (i, band) in bands.indexed)
      CntLegendItem(
        label: band.label,
        color: inks[i],
        mark: CntLegendMark.square,
      ),
  ],
);

class _ArcMeter extends StatelessWidget {
  const _ArcMeter(this.view, this.bands, this.size);
  final _View view;
  final List<CntMeterBand> bands;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return Center(
      heightFactor: 1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: CntSpace.x2,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final width = math.min(
                size * (1 + .2 * (scale - 1).clamp(0, 1)),
                box.maxWidth,
              );
              return SizedBox(
                width: width,
                height: _MeterPainter.heightFor(width),
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: view.painter(context, arc: true),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        width * .16,
                        width * .3,
                        width * .16,
                        0,
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        // O arco não cresce tanto quanto o texto.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              view.number(view.previewing ? t.kpiSm : t.kpi),
                              if (view.band case final band?)
                                Text(band, style: t.label),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          _bandLegend(bands, view.inks),
        ],
      ),
    );
  }
}

class _LinearMeter extends StatelessWidget {
  const _LinearMeter(this.view, this.bands);
  final _View view;
  final List<CntMeterBand> bands;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final caption = t.caption.copyWith(color: c.textSecondary);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        Wrap(
          spacing: CntSpace.x2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            view.number(t.kpiSm),
            if (view.band case final band?) Text(band, style: t.label),
          ],
        ),
        RepaintBoundary(
          child: CustomPaint(
            size: const Size(
              double.infinity,
              (valueMarkerRadius + CntStroke.focus) * 2,
            ),
            painter: view.painter(context, arc: false),
          ),
        ),
        LayoutBuilder(
          builder: (context, box) {
            double start(int i) => i == 0 ? 0 : view.ends[i - 1];
            final widths = [
              for (final (i, end) in view.ends.indexed)
                box.maxWidth * (end - start(i)),
            ];
            final fits = bands.indexed.every(
              (band) =>
                  chartTextWidth(context, band.$2.label, caption) <=
                  widths[band.$1],
            );
            return fits
                ? Row(
                    children: [
                      for (final (i, band) in bands.indexed)
                        SizedBox(
                          width: widths[i],
                          child: Text(
                            band.label,
                            style: caption,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                          ),
                        ),
                    ],
                  )
                : _bandLegend(bands, view.inks);
          },
        ),
      ],
    );
  }
}

class _MeterPainter extends CustomPainter {
  const _MeterPainter({
    required this.arc,
    required this.inks,
    required this.ends,
    required this.marker,
    required this.ink,
    required this.surface,
  });

  final bool arc;
  final List<Color> inks;
  final List<double> ends;
  final double? marker;
  final Color ink, surface;

  static const _stroke = 10.0,
      _start = math.pi * 5 / 6,
      _sweep = math.pi * 4 / 3;

  /// O marcador é mais largo que o traço.
  static const _edge = valueMarkerRadius + CntStroke.focus;

  static double _radius(double width) => math.max(0, width / 2 - _edge);

  /// Os 120° de baixo ficam de fora.
  static double heightFor(double width) => _radius(width) * 1.5 + _edge * 2;

  @override
  void paint(Canvas canvas, Size size) =>
      arc ? _paintArc(canvas, size) : _paintLine(canvas, size);

  void _paintArc(Canvas canvas, Size size) {
    final radius = _radius(size.width);
    if (radius == 0) return;
    final center = Offset(size.width / 2, radius + _edge);
    final box = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _stroke;
    // A ponta redonda passa do fim do traço: entra em cada emenda.
    final cap = (_stroke / 2 + CntStroke.hairline) / radius;
    var from = 0.0;
    for (final (i, end) in ends.indexed) {
      final a = _start + _sweep * from + (i == 0 ? 0 : cap);
      final b = _start + _sweep * end - (i == ends.length - 1 ? 0 : cap);
      canvas.drawArc(
        box,
        a,
        math.max(b - a, .001),
        false,
        paint..color = inks[i],
      );
      from = end;
    }
    if (marker case final at?) {
      paintValueMarker(
        canvas,
        center + Offset.fromDirection(_start + _sweep * at, radius),
        ink,
        surface,
      );
    }
  }

  void _paintLine(Canvas canvas, Size size) {
    final y = size.height / 2;
    const half = CntSize.progress / 2;
    final round = CntRadius.pills.topLeft;
    var from = 0.0;
    for (final (i, end) in ends.indexed) {
      final first = i == 0, last = i == ends.length - 1;
      canvas.drawRRect(
        RRect.fromLTRBAndCorners(
          size.width * from + (first ? 0 : CntStroke.hairline),
          y - half,
          size.width * end - (last ? 0 : CntStroke.hairline),
          y + half,
          topLeft: first ? round : Radius.zero,
          bottomLeft: first ? round : Radius.zero,
          topRight: last ? round : Radius.zero,
          bottomRight: last ? round : Radius.zero,
        ),
        Paint()..color = inks[i],
      );
      from = end;
    }
    if (marker case final at?) {
      final x = (size.width * at).clamp(_edge, size.width - _edge);
      paintValueMarker(canvas, Offset(x, y), ink, surface);
    }
  }

  @override
  bool shouldRepaint(_MeterPainter old) =>
      old.arc != arc ||
      old.marker != marker ||
      old.ink != ink ||
      old.surface != surface ||
      !listEquals(old.inks, inks) ||
      !listEquals(old.ends, ends);
}
