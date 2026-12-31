import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_downsample.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_readout_text.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart' show kIsWeb, listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'cnt_chart_annotations.dart';
part 'cnt_chart_gestures.dart';
part 'cnt_chart_plot.dart';
part 'cnt_chart_reading.dart';

enum CntPlotKind { line, columns, stacked }

/// Variação mostrada ao lado do valor, desde o começo do período.
enum CntReadingChange {
  none,

  /// Sem cor: subir não é ganho, como no saldo que recebe aportes.
  neutral,

  /// Verde ou rosa pelo sinal.
  gain,
}

/// Como a série é desenhada.
enum CntSeriesForm {
  /// Linha ou barra, conforme o gráfico.
  auto,

  /// Linha com pontos sobre as barras. A unidade tem de ser a mesma.
  line,

  /// Limite de uma faixa entre cenários. Só o vão entre as duas é pintado.
  band,
}

/// All readers use the original row index, even while zoomed or over a gap.
class CntSeries {
  const CntSeries(
    this.label,
    this.color,
    this._value, {
    this.dash,
    this.reference = false,
    this.showPoints = false,
    this.legendLabel,
    this.hatched = false,
    this.pattern = CntAreaPattern.solid,
    this.form = CntSeriesForm.auto,
    this.fill = 1,
  });

  final String label;
  final Color color;
  final double? Function(int index) _value;
  final List<int>? dash;
  final bool reference;
  final bool showPoints;

  /// Nome curto, para a legenda e o rótulo no fim da linha.
  final String? legendLabel;

  /// Previsto ou estimado: hachura na barra. Na linha, use [dash].
  final bool hatched;

  /// Segundo sinal da barra no alto contraste.
  final CntAreaPattern pattern;
  final CntSeriesForm form;

  /// Opacidade do preenchimento da barra. Abaixo de 1, ganha contorno.
  final double fill;

  String get shortLabel => legendLabel ?? label;

  double? at(int index) {
    final value = _value(index);
    return value != null && value.isFinite ? value : null;
  }
}

/// Moldura comum dos gráficos de linha e de barra: leitura, desenho, eixos,
/// cursor, legenda, tabela, estados e leitura de tela (`graficos.md` 2 da
/// mudança `ds-cume`).
class CntChartFrame extends StatefulWidget {
  const CntChartFrame({
    super.key,
    this.height,
    required this.labels,
    required this.series,
    required this.format,
    this.title,
    this.kind = CntPlotKind.line,
    this.primaryIndex = 0,
    this.zeroBaseline = false,
    this.axisPrefix = '',
    this.axisSuffix = '',
    this.masked = false,
    this.missing = CntFormat.missing,
    this.selected,
    this.onBarTap,
    this.barTapLabel,
    this.onSelectionChanged,
    this.totalLabel,
    this.change = CntReadingChange.none,
    this.note,
    this.readout,
    this.showReadout = true,
    this.moment,
    this.celebrate = false,
    this.shortFormat,
    this.marks = const [],
    this.currentIndex,
    this.barMaxWidth = CntChartTheme.barMaxWidth,
    this.growth,
    this.missingMark,
    this.details,
    this.partialFrom,
    this.estimated,
    this.onePointMessage = 'O gráfico aparece a partir do segundo mês',
    this.freshness,
    this.loading = false,
  }) : assert(series.length > 0),
       assert(primaryIndex >= 0 && primaryIndex < series.length);

  /// Sem altura, vale a da largura: ver [CntChartTheme.heightFor].
  final double? height;
  final List<String> labels;
  final List<CntSeries> series;
  final String Function(double) format;

  /// O que se vê, para o leitor de tela: "Evolução do patrimônio".
  final String? title;
  final CntPlotKind kind;
  final int primaryIndex;
  final bool zeroBaseline, masked;
  final String axisPrefix, axisSuffix, missing;
  final int? selected;
  final ValueChanged<int>? onBarTap;

  /// O que o toque na barra faz: "Abrir extrato de março".
  final String Function(int index)? barTapLabel;

  /// Names the whole range. At rest the readings show each series' total under
  /// this name, until a point is chosen.
  final String? totalLabel;

  final CntReadingChange change;

  /// Frase sob o valor da leitura. Recebe nulo quando a leitura é a do período
  /// inteiro. Quem escreve cuida dos valores ocultos.
  final String? Function(int? index)? note;

  /// A resposta do gráfico em uma frase, de `cnt_readouts.dart`. Fica no lugar da
  /// [note] até que um ponto seja escolhido.
  final CntReadout? readout;

  /// Falso quando a tela já traz a frase: sobra só o leitor de tela.
  final bool showReadout;

  /// Nome da fase do ponto escolhido, ao lado da data.
  final String? Function(int index)? moment;

  /// O último ponto faz uma onda, uma vez, depois de a linha chegar.
  final bool celebrate;

  /// Valor no fim da linha e sobre a barra. Sem ele, dinheiro usa a forma curta
  /// e o resto, [format].
  final String Function(double value)? shortFormat;
  final List<CntChartMark> marks;

  /// Período corrente, com o rótulo do eixo em destaque.
  final int? currentIndex;
  final double barMaxWidth;

  /// Crescimento sobre o período anterior, em porcento, acima da barra.
  final double? Function(int index)? growth;

  /// Texto na base da categoria sem dado: o travessão.
  final String? missingMark;

  /// Linhas a mais no tooltip, depois das séries.
  final List<(String, String)> Function(int index)? details;

  /// Primeiro ponto com dado incompleto. Dali em diante a linha principal é
  /// tracejada e a leitura diz "Parcial".
  final int? partialFrom;

  /// Pontos com valor estimado, em qualquer parte da linha principal. Os trechos
  /// que chegam a eles ou saem deles são tracejados, e a leitura diz "Estimado".
  final bool Function(int index)? estimated;

  /// Só nas linhas: uma barra sozinha já se lê.
  final String onePointMessage;

  /// Um `CntFreshness`, no rodapé.
  final Widget? freshness;

  /// Primeira carga. O eixo já conhecido continua visível.
  final bool loading;

  static const maskedAmount = 'R\$ •••••';

  String total(CntSeries line) {
    if (masked) return maskedAmount;
    return format(_sum(line));
  }

  double _sum(CntSeries line) {
    var sum = 0.0;
    for (var i = 0; i < labels.length; i++) {
      sum += line.at(i) ?? 0;
    }
    return sum;
  }

  /// A leitura usa `CntAmount` quando o texto do gráfico é o de um valor em
  /// reais, e não uma taxa ou uma quantia em milhões.
  bool get _isMoney => axisPrefix.isNotEmpty && format(1) == CntFormat.brl(1);

  /// O valor no rótulo do fim da linha.
  String _short(double value) {
    if (shortFormat case final short?) return short(value);
    if (!_isMoney) return format(value);
    final parts = CntFormat.moneyParts(value, compact: true);
    return '${parts.sign}R\$${CntFormat.thinSpace}${parts.whole}${parts.cents}'
        '${parts.unit.isEmpty ? '' : '\u00A0${parts.unit}'}';
  }

  /// Barras de cada categoria, fora as séries em linha.
  int get _bars =>
      series.where((line) => line.form == CntSeriesForm.auto).length;

  Iterable<CntPinMark> _pins(int index) =>
      marks.whereType<CntPinMark>().where((pin) => pin.index == index);

  /// Soma da pilha em [index]. Nula quando nenhuma parte tem dado.
  double? _stack(int index) {
    double? sum;
    for (final line in series) {
      if (line.at(index) case final v?) sum = (sum ?? 0) + v;
    }
    return sum;
  }

  /// Committed selections from the plot, keyboard, controls or data table.
  final ValueChanged<int>? onSelectionChanged;

  String reading(CntSeries line, int index) {
    if (masked) return maskedAmount;
    final value = line.at(index);
    return value == null ? missing : format(value);
  }

  String _spoken(CntSeries line, int index) => masked
      ? maskedValueLabel
      : line.at(index) == null && missing == CntFormat.missing
      ? 'sem dado'
      : reading(line, index);

  @override
  State<CntChartFrame> createState() => _CntChartFrameState();
}

typedef _Span = ({int from, int to});

class _CntChartFrameState extends State<CntChartFrame>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  static const _window = 6;
  // The pointer previews a column. Leaving the plot restores the pinned row.
  final _preview = ValueNotifier<int?>(null);

  /// Trecho medido com Shift ou com dois dedos. Fica até a próxima escolha.
  final _measured = ValueNotifier<_Span?>(null);
  late final _inspection = Listenable.merge([_preview, _measured]);
  final _focus = FocusNode(debugLabel: 'Inspecionar gráfico');

  /// Numa lista preguiçosa, rolar para longe e voltar não repete a entrada nem
  /// solta o ponto escolhido.
  @override
  bool get wantKeepAlive => true;

  /// Entrada do desenho. Uma vez por montagem, quando há o que mostrar.
  late final _reveal = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status.isCompleted) _celebrate();
    });

  /// A onda do último ponto. Uma só, com [CntChartFrame.celebrate].
  late final _wave = AnimationController(vsync: this);

  /// Os rótulos do fim chegam com a linha.
  late final _arrival = CurvedAnimation(
    parent: _reveal,
    curve: const Interval(.6, 1, curve: CntMotion.enter),
  );
  int? _pinned;
  int? _isolated, _hovered;
  int? _start;
  int? _measureFrom;
  bool _table = false;

  int get last => widget.labels.length - 1;
  int get index => (_pinned ?? widget.selected ?? last).clamp(0, last);
  bool get zoom => _start != null;
  int? get _highlight => _isolated ?? _hovered;
  bool _unchosen(int? hover) =>
      hover == null &&
      _measured.value == null &&
      _pinned == null &&
      widget.selected == null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _enter();
  }

  void _enter() {
    if (_reveal.isAnimating || _reveal.isCompleted) return;
    if (widget.loading || widget.labels.isEmpty) return;
    final duration = CntMotion.of(context).deliberate;
    if (duration == Duration.zero) {
      _reveal.value = 1;
    } else {
      _reveal
        ..duration = duration
        ..forward();
    }
  }

  void _celebrate() {
    if (!widget.celebrate || _wave.isAnimating || _wave.isCompleted) return;
    final duration = CntMotion.of(context).ripple;
    if (duration == Duration.zero) return;
    _wave
      ..duration = duration
      ..forward();
  }

  @override
  void didUpdateWidget(CntChartFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.celebrate && !oldWidget.celebrate) {
      _wave.value = 0;
      if (_reveal.isCompleted) _celebrate();
    }
    bool moved(int? series) =>
        series != null &&
        (series >= widget.series.length ||
            widget.series[series].label != oldWidget.series[series].label);
    if (moved(_isolated)) _isolated = null;
    if (moved(_hovered)) _hovered = null;
    if (!listEquals(widget.labels, oldWidget.labels)) {
      _pinned = _start = _measureFrom = null;
      _preview.value = _measured.value = null;
      _table = false;
    } else if (oldWidget.selected != widget.selected) {
      _preview.value = _measured.value = _pinned = null;
      _keepVisible(index);
    }
    _enter();
  }

  @override
  void dispose() {
    _arrival.dispose();
    _wave.dispose();
    _reveal.dispose();
    _focus.dispose();
    _preview.dispose();
    _measured.dispose();
    super.dispose();
  }

  // Keep the window still while inspecting it. Only move past an edge.
  void _keepVisible(int i) {
    if (!zoom) return;
    _start = _start!.clamp(i - _window + 1, i);
  }

  void select(int i) {
    _preview.value = _measured.value = null;
    setState(() {
      _pinned = i.clamp(0, last);
      _keepVisible(index);
      _table = false;
    });
    widget.onSelectionChanged?.call(index);
  }

  /// Solta o ponto fixado e o trecho medido.
  bool _release() {
    if (_pinned == null && _measured.value == null) return false;
    _measured.value = null;
    setState(() => _pinned = null);
    return true;
  }

  void preview(int? i) {
    if (i == _preview.value) return;
    if (i != null && i != (_preview.value ?? index)) CntHaptics.selection();
    _preview.value = i;
  }

  void _measure(int from, int to) {
    final span = from == to
        ? null
        : (from: math.min(from, to), to: math.max(from, to));
    if (span == _measured.value) return;
    if (span != null) CntHaptics.selection();
    _preview.value = null;
    _measured.value = span;
  }

  void _showChart() => setState(() {
    _preview.value = null;
    _table = false;
  });

  void _isolate(int? series) => setState(() {
    _isolated = series;
    _hovered = null;
  });

  void _hoverSeries(int? series) {
    if (_hovered != series) setState(() => _hovered = series);
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      select(index - 1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      select(index + 1);
    } else if (key == LogicalKeyboardKey.home) {
      select(0);
    } else if (key == LogicalKeyboardKey.end) {
      select(last);
    } else if (key == LogicalKeyboardKey.enter && widget.onBarTap != null) {
      widget.onBarTap!(index);
    } else if (key == LogicalKeyboardKey.escape && _release()) {
      // Sem nada a soltar, a tecla segue para o painel em volta.
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.hasBoundedWidth
            ? box.maxWidth
            : MediaQuery.sizeOf(context).width;
        // A hidden panel can briefly measure the chart at zero width on resize.
        if (width < 1) return const SizedBox.shrink();
        final full = widget.height ?? CntChartTheme.heightFor(width, scale);
        final compact =
            box.hasBoundedHeight && box.maxHeight < full + 160 * scale;
        final height = compact ? math.min(box.maxHeight, full) : full;
        if (widget.loading) return _loading(context, width, height, compact);
        if (widget.labels.isEmpty) {
          return cntChartEmpty(context, height, compact: compact);
        }
        if (compact) return _graph(context, width, height, scale, compact);
        return TapRegion(
          onTapOutside: (_) => _release(),
          child: _table
              ? _data(context, width, height, scale)
              : _chart(context, width, height, scale),
        );
      },
    );
  }

  Widget _graph(
    BuildContext context,
    double width,
    double height,
    double scale,
    bool compact,
  ) => _interactivePlot(
    context,
    CntPlotLayout(
      width,
      scale,
      zoom ? _window : last + 1,
      _start ?? 0,
      widget.kind,
      highlight: _highlight,
      currency: widget.axisPrefix.isNotEmpty,
    ),
    height,
    compact,
  );

  Widget _chart(
    BuildContext context,
    double width,
    double height,
    double scale,
  ) {
    final t = context.cntText;
    final many = widget.series.length > 1;
    final wide = width >= CntChartTheme.wideWidth;
    final start = _start ?? 0, count = zoom ? _window : last + 1;
    final graph = _graph(context, width, height, scale, false);
    // Com o nome no fim de cada linha, a legenda só aparece para dar o valor do
    // ponto escolhido. O lugar dela fica reservado: o desenho não se move.
    final named =
        wide &&
        _EndLabels.of(
              context,
              widget,
              width,
              height,
              start + count - 1,
            )?.named ==
            true;
    final legend = !many
        ? null
        : ListenableBuilder(
            listenable: _inspection,
            builder: (context, _) =>
                _legend(context, hidden: named && _unchosen(_preview.value)),
          );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x6,
          children: [
            Expanded(
              flex: 2,
              child: ListenableBuilder(
                listenable: _inspection,
                builder: (context, _) => _reading(
                  context,
                  scale,
                  wide && legend != null ? (width - CntSpace.x6) * .4 : width,
                ),
              ),
            ),
            if (wide && legend != null)
              Expanded(
                flex: 3,
                child: Align(alignment: Alignment.topRight, child: legend),
              ),
          ],
        ),
        const SizedBox(height: CntSpace.x4),
        graph,
        if (!wide && legend != null)
          Padding(
            padding: const EdgeInsets.only(top: CntSpace.x1),
            // Em barras, a legenda compara dois ou três valores do mesmo ponto:
            // quebra a linha, para nenhum ficar fora da vista.
            child:
                width < CntChartTheme.mediumWidth &&
                    widget.kind == CntPlotKind.line
                ? SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    // O recorte da rolagem cortaria o realce da ponta.
                    padding: const EdgeInsets.symmetric(
                      horizontal: CntSpace.x1,
                    ),
                    child: legend,
                  )
                : legend,
          ),
        const SizedBox(height: CntSpace.x1),
        Wrap(
          alignment: widget.freshness == null
              ? WrapAlignment.end
              : WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ?widget.freshness,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _button(
                  'Ponto anterior',
                  LucideIcons.chevronLeft,
                  index > 0 ? () => select(index - 1) : null,
                ),
                _button(
                  'Próximo ponto',
                  LucideIcons.chevronRight,
                  index < last ? () => select(index + 1) : null,
                ),
                if (last >= _window)
                  _button(
                    zoom ? 'Restaurar escala' : 'Ampliar seis pontos',
                    zoom ? LucideIcons.zoomOut : LucideIcons.zoomIn,
                    () => setState(() {
                      _preview.value = _measured.value = null;
                      _start = zoom
                          ? null
                          : (index - _window ~/ 2).clamp(0, last + 1 - _window);
                    }),
                    active: zoom,
                  ),
                _button(
                  'Ver dados do gráfico',
                  LucideIcons.table,
                  () => setState(() {
                    _preview.value = _measured.value = null;
                    _table = true;
                  }),
                ),
              ],
            ),
          ],
        ),
        if (zoom)
          Text(
            'Janela de 6 pontos · ${widget.labels[start]} – ${widget.labels[start + count - 1]}',
            style: t.label,
          ),
      ],
    );
  }

  Widget _button(
    String tooltip,
    IconData icon,
    VoidCallback? action, {
    bool active = false,
  }) => CntIconButton(
    tooltip: tooltip,
    onPressed: action,
    selected: active,
    icon: icon,
  );

  Widget _interactivePlot(
    BuildContext context,
    CntPlotLayout base,
    double height,
    bool compact,
  ) {
    final last = base.start + base.count - 1;
    final labels = _EndLabels.of(context, widget, base.width, height, last);
    final layout = base.withLabels(
      labels?.width ?? _levelWidth(context, widget, base),
    );
    final scale = _Scale.forSeries(widget, layout, height);
    if (scale == null) {
      return cntChartEmpty(context, height, compact: compact);
    }
    final area = layout.bounds(height);
    final dates = _dates(context, widget, layout, area);
    final canFloat = layout.width >= 500 * layout.scale || compact;
    int row(Offset point) => layout.start + layout.hit(point.dx);
    String describe(int i) => [
      widget.labels[i],
      for (final line in widget.series)
        '${line.label} ${widget._spoken(line, i)}',
      if (widget.estimated?.call(i) ?? false) 'Estimado',
      ?widget.moment?.call(i),
      for (final pin in widget._pins(i)) pin.spoken,
    ].join(', ');
    final lead = widget.series[widget.primaryIndex];
    final summary = chartSummary(
      title:
          widget.title ??
          'Gráfico de ${widget.series.map((s) => s.label).join(', ')}',
      labels: widget.labels,
      value: widget.kind == CntPlotKind.stacked ? widget._stack : lead.at,
      format: widget._isMoney ? CntFormat.brlWords : widget.format,
      bars: widget.kind != CntPlotKind.line,
      masked: widget.masked,
      others: [
        if (widget.kind == CntPlotKind.line)
          for (final line in widget.series)
            if (line != lead) (line.label, line.at(this.last)),
      ],
    );

    void hover(Offset point) => preview(
      // Sobre os rótulos do fim, o cursor escolhe a série, e não o ponto.
      labels != null && point.dx > area.right + CntChartTheme.axisGap
          ? null
          : row(point),
    );

    return Focus(
      focusNode: _focus,
      onKeyEvent: _handleKey,
      child: Semantics(
        label: [
          if (widget.readout case final readout?) readout.spoken,
          summary,
        ].join(' '),
        value: widget.totalLabel != null && _unchosen(null)
            ? [
                widget.totalLabel!,
                for (final line in widget.series)
                  '${line.label} '
                      '${widget.masked ? maskedValueLabel : widget.total(line)}',
              ].join(', ')
            : describe(index),
        increasedValue: index < this.last ? describe(index + 1) : null,
        decreasedValue: index > 0 ? describe(index - 1) : null,
        hint: 'Use as setas para consultar os períodos',
        onIncrease: index < this.last ? () => select(index + 1) : null,
        onDecrease: index > 0 ? () => select(index - 1) : null,
        onTap: widget.onBarTap == null ? null : () => widget.onBarTap!(index),
        child: MouseRegion(
          cursor: widget.onBarTap == null
              ? SystemMouseCursors.precise
              : SystemMouseCursors.click,
          onHover: (event) => hover(event.localPosition),
          onExit: (_) => preview(null),
          child: RawGestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            gestures: {
              _TwoFingerRecognizer:
                  GestureRecognizerFactoryWithHandlers<_TwoFingerRecognizer>(
                    _TwoFingerRecognizer.new,
                    (it) => it.onUpdate = (a, b) => _measure(row(a), row(b)),
                  ),
              HorizontalDragGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                    HorizontalDragGestureRecognizer
                  >(
                    HorizontalDragGestureRecognizer.new,
                    (it) => it
                      // Na vertical, a página continua rolando.
                      ..gestureSettings = const DeviceGestureSettings(
                        touchSlop: 8,
                      )
                      ..onStart = (event) {
                        final at = row(event.localPosition);
                        if (HardwareKeyboard.instance.isShiftPressed) {
                          _measureFrom = at;
                          _measured.value = null;
                        } else {
                          preview(at);
                        }
                      }
                      ..onUpdate = (event) {
                        final at = row(event.localPosition);
                        if (_measureFrom case final from?) {
                          _measure(from, at);
                        } else {
                          preview(at);
                        }
                      }
                      ..onEnd = (_) {
                        if (_measureFrom != null) {
                          _measureFrom = null;
                        } else if (_preview.value case final i?) {
                          select(i);
                        }
                      }
                      ..onCancel = () {
                        _measureFrom = null;
                        preview(null);
                      },
                  ),
            },
            child: GestureDetector(
              key: const ValueKey('cnt-plot'),
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: (event) {
                final point = event.localPosition;
                final i = row(point);
                _focus.requestFocus();
                if (i != index) CntHaptics.selection();
                select(i);
                // O alvo é a faixa inteira da categoria, não só a barra.
                if (area.contains(point)) widget.onBarTap?.call(i);
              },
              child: SizedBox(
                height: height,
                width: layout.width,
                child: ExcludeSemantics(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: IgnorePointer(
                            child: _plot(
                              context,
                              widget,
                              layout,
                              scale,
                              area,
                              _pinned ?? widget.selected,
                              _reveal,
                              labels,
                              dates,
                            ),
                          ),
                        ),
                      ),
                      if (widget.celebrate &&
                          last == this.last &&
                          lead.at(last) != null)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: RepaintBoundary(
                              child: CustomPaint(
                                painter: _Arrival(
                                  Offset(
                                    layout.x(layout.count - 1),
                                    scale.y(lead.at(last)!, area),
                                  ),
                                  lead.color,
                                  _wave,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (labels != null)
                        ..._endLabels(context, labels, layout, scale, area),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: RepaintBoundary(
                            child: ListenableBuilder(
                              listenable: _inspection,
                              builder: (context, _) => _overlay(
                                context,
                                layout,
                                scale,
                                area,
                                height,
                                canFloat,
                                dates,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: ListenableBuilder(
                          listenable: _focus,
                          builder: (_, _) => IgnorePointer(
                            child: CntFocusRing(
                              focused: _focus.hasFocus,
                              inset: true,
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Cursor, trecho medido e tooltip, sobre o desenho parado.
  Widget _overlay(
    BuildContext context,
    CntPlotLayout layout,
    _Scale scale,
    Rect area,
    double height,
    bool canFloat,
    List<_DateMark> dates,
  ) {
    final hover = _preview.value;
    if (_unchosen(hover)) return const SizedBox.shrink();
    final span = _measured.value;
    final i = hover ?? span?.to ?? index;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _Cursor(
              chart: widget,
              colors: context.cnt,
              theme: context.cntChart,
              axis: context.cntText.axis,
              value: context.cntText.caption.copyWith(
                color: context.cnt.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              scaler: MediaQuery.textScalerOf(context),
              layout: layout,
              scale: scale,
              area: area,
              index: i,
              dates: dates,
              from: hover == null ? span?.from : null,
            ),
          ),
        ),
        if (hover != null && canFloat)
          _tooltip(context, i, layout, area, height),
      ],
    );
  }

  /// Nome e valor de cada série ao lado do último ponto. Clicar isola.
  Iterable<Widget> _endLabels(
    BuildContext context,
    _EndLabels labels,
    CntPlotLayout layout,
    _Scale scale,
    Rect area,
  ) {
    final theme = context.cntChart;
    final height = CntChartTheme.endLabelGap * layout.scale;
    final many = widget.series.length > 1;
    return labels.place(scale, area, layout.scale).map((item) {
      final active = _highlight == null || _highlight == item.series;
      final ink = theme.labelInk(widget.series[item.series].color);
      Widget text = FadeTransition(
        opacity: _arrival,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            item.text,
            maxLines: 1,
            softWrap: false,
            style: _EndLabels.style(context).copyWith(
              color: active ? ink : CntChartTheme.fade(ink, CntOpacity.dimmed),
            ),
          ),
        ),
      );
      if (many) {
        text = MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => _hoverSeries(item.series),
          onExit: (_) => _hoverSeries(null),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () =>
                _isolate(_isolated == item.series ? null : item.series),
            child: CntTooltip(message: _isolateHint(item.series), child: text),
          ),
        );
      }
      return Positioned(
        left: area.right + _EndLabels.inset,
        right: 0,
        top: item.y - height / 2,
        height: height,
        child: text,
      );
    });
  }

  String _isolateHint(int series) => _isolated == series
      ? 'Mostrar todas as séries'
      : 'Destacar ${widget.series[series].label}';
}

/// Sem dados, na altura do gráfico.
Widget cntChartEmpty(
  BuildContext context,
  double height, {
  bool compact = false,
}) => ConstrainedBox(
  constraints: BoxConstraints(
    minHeight: height,
    maxHeight: compact ? height : double.infinity,
  ),
  child: Center(
    heightFactor: compact ? null : 1,
    child: CntEmptyState(
      kind: CntEmptyKind.unavailable,
      size: compact ? CntStateSize.inline : CntStateSize.section,
      title: 'Sem dados para este período',
    ),
  ),
);
