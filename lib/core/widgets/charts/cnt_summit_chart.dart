import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_summit_text.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_readout_text.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Um ponto da série de [CntSummitChart].
class WealthPoint {
  const WealthPoint({
    required this.label,
    required this.wealth,
    this.invested,
    this.contribution,
    this.date,
    this.estimated = false,
  });

  final String label;

  /// Nulo onde não há saldo. Fica como lacuna, e não como zero.
  final double? wealth;
  final double? invested;

  /// Aporte do mês. Só aparece com `showContributions`.
  final double? contribution;

  /// Quando o saldo foi apurado. Sem ela, a frase não diz há quanto tempo.
  final DateTime? date;

  /// O saldo usa preço carregado ou custo. A linha fica tracejada ali.
  final bool estimated;

  static CntHighWater? highWater(List<WealthPoint> points) => CntHighWater.of(
    points.length,
    (i) => points[i].wealth,
    date: (i) => points[i].date,
  );
}

/// Uma compra, ou um grupo delas, sobre a série.
typedef CntSummitPin = CntPinMark;

/// Em quais pontos a nota do gráfico diz a distância do topo. Sai de onde a tela já
/// traz um percentual, para não haver dois números para a mesma coisa. Com
/// `never`, não há nota, nem o espaço dela.
enum CntSummitGap { always, exceptLast, never }

/// Quanto o investidor tem, onde esteve o topo e a distância até ele: a linha e
/// o alfinete da marca com o dado real. A frase vem antes do desenho.
class CntSummitChart extends StatefulWidget {
  const CntSummitChart({
    super.key,
    required this.data,
    required this.isMasked,
    this.title = 'Evolução do patrimônio',
    this.seriesLabel = 'Patrimônio',
    this.height,
    this.showContributions = false,
    this.loading = false,
    this.celebrate = false,
    this.pins = const [],
    this.summit,
    this.readout,
    this.investedLabel = ('Valor investido', 'Investido'),
    this.gainOver = 'do investido',
    this.gap = CntSummitGap.always,
  }) : _compact = false;

  /// Altura fixa e sem eixo, para um card. Não tem cursor: o card leva ao
  /// gráfico inteiro.
  const CntSummitChart.compact({
    super.key,
    required this.data,
    required this.isMasked,
    this.title = 'Evolução do patrimônio',
    this.loading = false,
  }) : _compact = true,
       seriesLabel = '',
       height = compactHeight,
       showContributions = false,
       celebrate = false,
       summit = null,
       readout = null,
       investedLabel = const ('', ''),
       gainOver = '',
       gap = CntSummitGap.always,
       pins = const [];

  static const compactHeight = 120.0;

  final List<WealthPoint> data;
  final bool isMasked;
  final String title, seriesLabel;
  final double? height;

  /// Marca na base os meses com aporte, com o valor no tooltip.
  final bool showContributions;
  final bool loading;

  /// Faz a onda no último ponto quando ele é um novo topo. Quem usa garante uma
  /// vez por topo.
  final bool celebrate;

  /// Só no gráfico de uma posição. No da carteira inteira seriam dezenas: a
  /// Travessia usa `CntJourneyChart`, com um alfinete por mês.
  final List<CntSummitPin> pins;

  /// O topo de toda a história, quando [data] é só um período dela. A frase é
  /// sempre a dele. Se ele ficou fora do período, o desenho não marca outro.
  final CntHighWater? summit;

  /// A frase de um período à parte, no lugar da do topo de toda a história. O
  /// maior valor é então só o do período, e nunca um "Novo topo".
  final CntReadout? readout;

  /// Nome da segunda linha, inteiro e na legenda, e como a leitura a cita.
  final (String, String) investedLabel;
  final String gainOver;

  /// Com "Mostrar leitura dos gráficos", o último ponto nunca a diz: a frase está
  /// logo acima.
  final CntSummitGap gap;
  final bool _compact;

  @override
  State<CntSummitChart> createState() => _CntSummitChartState();
}

class _CntSummitChartState extends State<CntSummitChart> {
  late CntHighWater? _high = _measure();

  /// O topo a desenhar.
  CntHighWater? _measure() {
    final high = WealthPoint.highWater(widget.data);
    final whole = widget.summit;
    return high == null || whole != null && whole.top > high.top ? null : high;
  }

  CntHighWater? get _told => widget.summit ?? _high;

  @override
  void didUpdateWidget(CntSummitChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.data != oldWidget.data || widget.summit != oldWidget.summit) {
      _high = _measure();
    }
  }

  /// "2,7% abaixo do topo · R$ 25,9 mil acima do investido". Com a frase
  /// acima do gráfico ([told]), o último ponto não repete a distância.
  String? _note(int i, {required bool told}) {
    final high = _high;
    final WealthPoint(:wealth, :invested) = widget.data[i];
    if (wealth == null) return null;
    final gain = invested == null ? 0.0 : wealth - invested;
    final side = gain < 0 ? 'abaixo' : 'acima';
    return [
      for (final pin in widget.pins)
        if (pin.index == i) pin.spoken,
      if (high != null &&
          i > high.peak &&
          (i < high.last || !told && widget.gap == CntSummitGap.always) &&
          wealth < high.top)
        '${summitDistance(high.below(wealth))} abaixo do topo',
      if (gain.abs() >= .005)
        widget.isMasked
            ? '${widget.seriesLabel} $side ${widget.gainOver}'
            : '${CntFormat.brlWords(gain.abs())} $side ${widget.gainOver}',
    ].join(' · ');
  }

  bool _contributed(int i) => (widget.data[i].contribution ?? 0) > 0;

  @override
  Widget build(BuildContext context) {
    final CntSummitChart(:data, :isMasked, :loading) = widget;
    final told = CntReadings.of(context);
    final own = widget.readout;
    final readout = own ?? highWaterReadout(_told, masked: isMasked);
    final atTop = own == null && (_told?.atTop ?? false);
    final sentence = loading && !told
        ? null
        : loading
        ? CntAreaSkeleton.custom(
            label: 'Carregando ${widget.title}',
            child: CntBone(
              .6,
              MediaQuery.textScalerOf(context).scale(CntSpace.x5),
            ),
          )
        : data.isEmpty
        ? null
        : !told && !readout.notice && !atTop
        ? null
        : _Readout(readout, atTop: atTop);
    final plot = widget._compact
        ? _CompactSummit(
            data: data,
            high: _high,
            loading: loading,
            label: [
              if (!told && data.isNotEmpty) readout.spoken,
              chartSummary(
                title: widget.title,
                labels: [for (final p in data) p.label],
                value: (i) => data[i].wealth,
                format: CntFormat.brlWords,
                masked: isMasked,
              ),
            ].join(' '),
          )
        : _frame(context, told ? null : readout, told: told);
    return LayoutBuilder(
      builder: (context, box) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          ?sentence,
          // Numa caixa de altura fixa, a moldura encolhe para a frase caber.
          if (box.hasBoundedHeight) Flexible(child: plot) else plot,
        ],
      ),
    );
  }

  Widget _frame(
    BuildContext context,
    CntReadout? readout, {
    required bool told,
  }) {
    final c = context.cnt, voice = CntVoice.of(context);
    final CntSummitChart(:data, :isMasked, :loading) = widget;
    final high = _high;
    return CntChartFrame(
      title: widget.title,
      change: CntReadingChange.neutral,
      height: widget.height,
      loading: loading,
      labels: [for (final p in data) p.label],
      series: [
        CntSeries(widget.seriesLabel, c.primary, (i) => data[i].wealth),
        if (loading || data.any((p) => p.invested != null))
          CntSeries(
            widget.investedLabel.$1,
            c.textTertiary,
            (i) => data[i].invested,
            legendLabel: widget.investedLabel.$2,
            dash: CntChartTheme.investedDash,
          ),
      ],
      // Fora da tela, a frase vai ao leitor de tela com o desenho.
      readout: readout,
      showReadout: false,
      note: widget.gap == CntSummitGap.never
          ? null
          : (i) => i == null ? null : _note(i, told: told),
      moment: high == null || widget.readout != null
          ? null
          : (i) => voice.moment(high.phases[i]),
      celebrate: widget.celebrate && (_told?.atTop ?? false),
      marks: [
        if (high != null) CntTopMark(high, ofPeriod: widget.readout != null),
        if (widget.showContributions) CntBaseTicks(_contributed),
        ...widget.pins,
      ],
      details: !widget.showContributions
          ? null
          : (i) => [
              if (_contributed(i))
                ('Aporte', AppFormatters.brl(data[i].contribution!)),
            ],
      estimated: data.any((p) => p.estimated) ? (i) => data[i].estimated : null,
      missing: 'Indisponível',
      masked: isMasked,
      axisPrefix: 'R\$ ',
      format: AppFormatters.brl,
    );
  }
}

/// A frase do topo, com o selo de novo topo.
class _Readout extends StatelessWidget {
  const _Readout(this.readout, {required this.atTop});
  final CntReadout readout;
  final bool atTop;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: CntSpace.x2,
    runSpacing: CntSpace.x1,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      ?CntReadoutText.optional(context, readout),
      if (atTop) const CntBadge('Novo topo', tone: CntTone.brand),
    ],
  );
}

/// A distância do topo como métrica avulsa. O percentual fica à vista mesmo com
/// os valores ocultos.
class CntSummitMetric extends StatelessWidget {
  const CntSummitMetric(
    this.high, {
    super.key,
    this.masked,
    this.loadingArea,
    this.loading = false,
    this.missing = 'Ainda sem histórico',
  });
  final CntHighWater? high;
  final bool loading;

  /// Sem dizer, vale a escolha da pessoa.
  final bool? masked;

  /// Por que não há o que medir.
  final String missing;
  final SkeletonArea? loadingArea;

  @override
  Widget build(BuildContext context) => CntMetric(
    label: CntTerm.distanciaDoPico.label,
    loadingArea: loadingArea,
    value: loading
        ? null
        : Text(switch (high) {
            null => CntFormat.missing,
            final h when h.atTop => 'No topo',
            final h => summitDistance(h.distance),
          }),
    caption: loading
        ? null
        : Text(switch (high) {
            null => missing,
            final h => summitCaption(
              h,
              masked:
                  masked ??
                  context.select<PrivacyCubit, bool>((cubit) => cubit.state),
            ),
          }),
  );
}

class _CompactSummit extends StatelessWidget {
  const _CompactSummit({
    required this.data,
    required this.high,
    required this.loading,
    required this.label,
  });
  final List<WealthPoint> data;
  final CntHighWater? high;
  final bool loading;
  final String label;

  @override
  Widget build(BuildContext context) {
    const height = CntSummitChart.compactHeight;
    if (loading) {
      return const SizedBox(
        height: height,
        child: CntAreaSkeleton.custom(
          label: 'Carregando gráfico',
          child: CntShapedSkeleton.curve(),
        ),
      );
    }
    return Semantics(
      image: true,
      label: label,
      child: RepaintBoundary(
        child: CustomPaint(
          size: const Size(double.infinity, height),
          painter: _CompactPainter(
            data,
            high,
            context.cnt,
            context.cntChart.surface,
          ),
        ),
      ),
    );
  }
}

class _CompactPainter extends CustomPainter {
  const _CompactPainter(this.data, this.high, this.c, this.surface);
  final List<WealthPoint> data;
  final CntHighWater? high;
  final CntColors c;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    final values = [
      for (final p in data)
        if (p.wealth case final v? when v.isFinite) v else null,
    ];
    final known = values.nonNulls.toList();
    if (known.isEmpty) return;
    final low = known.reduce((a, b) => a < b ? a : b);
    final top = known.reduce((a, b) => a > b ? a : b);
    // O ponto de chegada cabe inteiro nas quatro bordas.
    final area = (Offset.zero & size).deflate(
      CntSize.endDot / 2 + CntPinMarks.outline,
    );
    Offset at(int i) => Offset(
      values.length == 1
          ? area.right
          : area.left + area.width * i / (values.length - 1),
      top == low
          ? area.center.dy
          : area.bottom - area.height * (values[i]! - low) / (top - low),
    );
    final color = c.primary;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = CntChartTheme.linePrimary
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..shader = ui.Gradient.linear(area.topCenter, area.bottomCenter, [
        fadedInk(color, CntOpacity.areaTop),
        fadedInk(color, 0),
      ]);
    // Um trecho por sequência sem lacuna.
    for (var from = 0; from < values.length; from++) {
      if (values[from] == null) continue;
      final path = Path()..moveTo(at(from).dx, at(from).dy);
      var to = from;
      while (to + 1 < values.length && values[to + 1] != null) {
        to++;
        path.lineTo(at(to).dx, at(to).dy);
      }
      final base = Path.from(path)
        ..lineTo(at(to).dx, area.bottom)
        ..lineTo(at(from).dx, area.bottom)
        ..close();
      canvas
        ..drawPath(base, fill)
        ..drawPath(path, stroke);
      from = to;
    }
    if (high case final high?) {
      final peak = at(high.peak);
      if (!high.atTop) {
        for (var from = high.peak; from <= high.last; from++) {
          if (values[from] == null) continue;
          final gap = Path()..moveTo(at(from).dx, peak.dy);
          var to = from;
          gap.lineTo(at(to).dx, at(to).dy);
          while (to < high.last && values[to + 1] != null) {
            to++;
            gap.lineTo(at(to).dx, at(to).dy);
          }
          paintHatchLines(
            canvas,
            gap
              ..lineTo(at(to).dx, peak.dy)
              ..close(),
            CntChartTheme.fade(c.negative, CntOpacity.hatch),
          );
          from = to;
        }
      }
      paintTopLevel(
        canvas,
        peak.translate(CntPinMarks.levelInset, 0),
        size.width,
        c.topLevel,
      );
    }
    final last = values.lastIndexWhere((v) => v != null);
    paintEndDot(canvas, at(last), color, surface: surface);
  }

  @override
  bool shouldRepaint(_CompactPainter old) =>
      old.data != data ||
      old.high != high ||
      old.c != c ||
      old.surface != surface;
}
