import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Percorre os itens de um gráfico sem eixo de tempo pelo teclado e pelo leitor
/// de tela: setas, Home, End, Enter escolhe e Esc solta. Quem desenha marca o
/// item [active].
class CntChartItems extends StatefulWidget {
  const CntChartItems({
    super.key,
    required this.summary,
    required this.count,
    required this.describe,
    required this.active,
    required this.onActive,
    required this.child,
    this.initial = 0,
    this.onChoose,
    this.borderRadius = CntRadius.tags,
    this.bleed = EdgeInsets.zero,
  }) : assert(count > 0);

  /// O gráfico em uma frase.
  final String summary;
  final int count;
  final String Function(int index) describe;
  final int? active;
  final ValueChanged<int?> onActive;

  /// Item lido enquanto nenhum está ativo.
  final int initial;
  final ValueChanged<int>? onChoose;
  final BorderRadius borderRadius;

  /// O quanto o realce das linhas passa do gráfico: o anel contorna os dois.
  final EdgeInsets bleed;
  final Widget child;

  @override
  State<CntChartItems> createState() => _CntChartItemsState();
}

class _CntChartItemsState extends State<CntChartItems> {
  bool _focused = false;

  int get _at => (widget.active ?? widget.initial).clamp(0, widget.count - 1);

  void _go(int index) {
    final next = index.clamp(0, widget.count - 1);
    if (next == widget.active) return;
    CntHaptics.selection();
    widget.onActive(next);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    // A primeira seta mostra o item inicial. Só a seguinte anda.
    int step(int by) => widget.active == null ? _at : _at + by;
    if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.arrowDown) {
      _go(step(1));
    } else if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowUp) {
      _go(step(-1));
    } else if (key == LogicalKeyboardKey.home) {
      _go(0);
    } else if (key == LogicalKeyboardKey.end) {
      _go(widget.count - 1);
    } else if (key == LogicalKeyboardKey.enter &&
        widget.onChoose != null &&
        widget.active != null) {
      widget.onChoose!(_at);
    } else if (key == LogicalKeyboardKey.escape && widget.active != null) {
      widget.onActive(null);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final at = _at, last = widget.count - 1;
    return Focus(
      debugLabel: 'Percorrer gráfico',
      onKeyEvent: _key,
      onFocusChange: (focused) {
        setState(() => _focused = focused);
        if (!focused) widget.onActive(null);
      },
      child: Semantics(
        container: true,
        label: widget.summary,
        value: widget.describe(at),
        increasedValue: at < last ? widget.describe(at + 1) : null,
        decreasedValue: at > 0 ? widget.describe(at - 1) : null,
        onIncrease: at < last ? () => _go(at + 1) : null,
        onDecrease: at > 0 ? () => _go(at - 1) : null,
        onTap: widget.onChoose == null ? null : () => widget.onChoose!(at),
        excludeSemantics: true,
        child: CntFocusRing(
          focused: _focused,
          borderRadius: widget.borderRadius,
          bleed: widget.bleed,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Respiro entre o realce de uma linha do gráfico e o conteúdo dela.
const cntChartRowBleed = EdgeInsets.symmetric(horizontal: CntSpace.x2);

/// O realce da linha ativa, atrás de [child], com [cntChartRowBleed].
Widget cntChartRowVeil(
  BuildContext context, {
  required bool active,
  required Widget child,
}) => Stack(
  clipBehavior: Clip.none,
  children: [
    Positioned.fill(
      left: -cntChartRowBleed.left,
      right: -cntChartRowBleed.right,
      child: AnimatedContainer(
        duration: CntMotion.of(context).instant,
        decoration: BoxDecoration(
          color: active ? context.cnt.hover : null,
          borderRadius: CntRadius.tags,
        ),
      ),
    ),
    child,
  ],
);

/// Uma linha de [CntChartData]: o nome e uma célula por coluna. O texto com
/// "•" vira a máscara de largura fixa.
typedef CntChartRow = (String label, List<String> cells);

/// Um gráfico pequeno e os mesmos dados em tabela, com o botão que alterna.
class CntChartData extends StatefulWidget {
  const CntChartData({
    super.key,
    required this.columns,
    required this.rows,
    required this.child,
    this.table,
  });

  /// Nome da primeira coluna e das demais.
  final List<String> columns;
  final List<CntChartRow> rows;
  final Widget child;

  /// Verdadeiro mostra a tabela. Só para o gráfico que também a abre por uma
  /// linha, como "Outros".
  final ValueNotifier<bool>? table;

  @override
  State<CntChartData> createState() => _CntChartDataState();
}

class _CntChartDataState extends State<CntChartData> {
  static const _name = 128.0, _cell = 104.0;
  late final _own = ValueNotifier(false);
  ValueNotifier<bool> get _shown => widget.table ?? _own;

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _shown,
    builder: (context, table, _) => _content(context, table),
  );

  Widget _content(BuildContext context, bool table) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      table ? _data(context) : widget.child,
      // O mesmo botão nos dois modos: o foco do teclado não se perde.
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: CntIconButton(
          tooltip: table ? 'Voltar ao gráfico' : 'Ver dados do gráfico',
          icon: table ? LucideIcons.chartColumn : LucideIcons.table,
          selected: table,
          onPressed: () => _shown.value = !table,
        ),
      ),
    ],
  );

  Widget _data(BuildContext context) {
    final t = context.cntText;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final columns = widget.columns.skip(1);
    Widget cells(Widget first, Iterable<Widget> others) => Row(
      spacing: CntSpace.x2,
      children: [
        SizedBox(width: _name * scale, child: first),
        for (final cell in others)
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: cell,
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: math.max(
            box.maxWidth,
            (_name + (_cell + CntSpace.x2) * columns.length) * scale +
                CntSpace.x2,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CntTableHeader(
                inset: CntSpace.x1,
                child: cells(Text(widget.columns.first), [
                  for (final name in columns)
                    Text(name, textAlign: TextAlign.end),
                ]),
              ),
              for (final (label, values) in widget.rows)
                Semantics(
                  container: true,
                  label: [
                    label,
                    for (final (i, name) in columns.indexed)
                      '$name ${values[i].contains('•') ? maskedValueLabel : values[i]}',
                  ].join(', '),
                  excludeSemantics: true,
                  child: CntDataRow(
                    dense: true,
                    inset: CntSpace.x1,
                    child: cells(Text(label, style: t.label), [
                      for (final value in values)
                        value.contains('•')
                            ? Text.rich(maskedSpan(value, t.bodyStrong))
                            : Text(
                                value,
                                textAlign: TextAlign.end,
                                style: t.bodyStrong,
                              ),
                    ]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Valor escondido numa célula ou num rótulo, com o símbolo da moeda.
String moneyMask(String symbol) => '$symbol •••••';

/// Raio do marcador de valor. O contorno o separa da faixa embaixo.
const valueMarkerRadius = 5.0;

/// Onde o valor está numa escala, sem cor de julgamento.
void paintValueMarker(Canvas canvas, Offset at, Color ink, Color surface) =>
    canvas
      ..drawCircle(
        at,
        valueMarkerRadius + CntStroke.focus,
        Paint()..color = surface,
      )
      ..drawCircle(at, valueMarkerRadius, Paint()..color = ink);

/// Largura de [text] em uma linha, com a escala de texto da tela.
double chartTextWidth(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width.ceilToDouble();
}
