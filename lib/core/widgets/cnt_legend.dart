import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

enum CntLegendMark {
  /// Ponto, para fatia e barra.
  dot,

  /// Traço, com o mesmo tracejado da linha.
  line,

  /// Quadrado, com a mesma hachura da área.
  square,
}

class CntLegendItem {
  const CntLegendItem({
    required this.label,
    required this.color,
    this.mark = CntLegendMark.dot,
    this.dash,
    this.hatched = false,
    this.fill = 1,
    this.pattern = CntAreaPattern.solid,
    this.patternInk,
    this.value,
    this.percent,
    this.masked = false,
    this.hint,
  });

  final String label;
  final Color color;
  final CntLegendMark mark;

  /// O tracejado da série. Só no traço.
  final List<int>? dash;

  /// Previsto ou estimado. Só no quadrado.
  final bool hatched;

  /// Opacidade do quadrado. Abaixo de 1, tem contorno na cor cheia.
  final double fill;

  /// Padrão da classe no alto contraste, em [patternInk]. Só no quadrado.
  final CntAreaPattern pattern;
  final Color? patternInk;
  final String? value, percent;

  /// Os pontos de [value] viram a máscara de largura fixa.
  final bool masked;

  /// O que o toque faz, no tooltip e para o leitor de tela.
  final String? hint;

  @override
  bool operator ==(Object other) =>
      other is CntLegendItem &&
      other.label == label &&
      other.color == color &&
      other.mark == mark &&
      listEquals(other.dash, dash) &&
      other.hatched == hatched &&
      other.fill == fill &&
      other.pattern == pattern &&
      other.patternInk == patternInk &&
      other.value == value &&
      other.percent == percent &&
      other.masked == masked &&
      other.hint == hint;

  @override
  int get hashCode => Object.hash(label, color, mark, hatched, value, percent);
}

enum CntLegendLayout { inline, list }

/// Legenda de gráfico. Com [onIsolate], tocar num item isola a série e tocar de
/// novo traz todas de volta.
class CntLegend extends StatelessWidget {
  const CntLegend({
    super.key,
    required this.items,
    this.layout = CntLegendLayout.inline,
    this.isolated,
    this.onIsolate,
    this.onHover,
  });

  final List<CntLegendItem> items;
  final CntLegendLayout layout;

  /// Posição do item isolado. Os outros ficam apagados.
  final int? isolated;
  final ValueChanged<int?>? onIsolate;

  /// Item sob o cursor, para o gráfico destacar a série.
  final ValueChanged<int?>? onHover;

  @override
  Widget build(BuildContext context) {
    final list = layout == CntLegendLayout.list;
    final rows = [
      for (final (i, item) in items.indexed)
        _Item(
          item,
          list: list,
          off: isolated != null && isolated != i,
          selected: isolated == i,
          onTap: onIsolate == null
              ? null
              : () => onIsolate!(isolated == i ? null : i),
          onHover: onHover == null ? null : (on) => onHover!(on ? i : null),
        ),
    ];
    return list
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          )
        : Wrap(
            spacing: onIsolate == null ? CntSpace.x4 : CntSpace.x2,
            runSpacing: CntSpace.x1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: rows,
          );
  }
}

/// Faixa contínua de uma escala de cor, com o nome das duas pontas.
class CntLegendScale extends StatelessWidget {
  const CntLegendScale({
    super.key,
    required this.colors,
    this.low = 'Menor',
    this.high = 'Maior',
  }) : assert(colors.length >= 2);

  /// Da menor à maior.
  final List<Color> colors;
  final String low, high;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final style = context.cntText.caption.copyWith(color: c.textSecondary);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: CntSpace.x2,
      children: [
        Flexible(child: Text(low, style: style)),
        Container(
          width: CntSpace.x16 * 2,
          height: CntSpace.x2,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
            borderRadius: CntRadius.pills,
            border: c.highContrast ? Border.all(color: c.borderStrong) : null,
          ),
        ),
        Flexible(child: Text(high, style: style)),
      ],
    );
  }
}

class _Item extends StatelessWidget {
  const _Item(
    this.item, {
    required this.list,
    required this.off,
    required this.selected,
    required this.onTap,
    required this.onHover,
  });

  final CntLegendItem item;
  final bool list, off, selected;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onHover;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final label = Text(item.label, style: t.label);
    final value = item.value;
    Widget row = Row(
      mainAxisSize: list ? MainAxisSize.max : MainAxisSize.min,
      spacing: CntSpace.x2,
      children: [
        CustomPaint(
          size: CntLegendMarkPainter.sizeOf(item.mark),
          painter: CntLegendMarkPainter(item, hollow: off),
        ),
        list ? Expanded(child: label) : Flexible(child: label),
        if (value != null)
          item.masked
              ? Text.rich(
                  maskedSpan(value, t.bodyStrong),
                  semanticsLabel: maskedValueLabel,
                )
              : Text(value, style: t.bodyStrong, textAlign: TextAlign.end),
        if (item.percent case final percent?)
          Text(
            percent,
            style: t.caption.copyWith(color: context.cnt.textSecondary),
          ),
      ],
    );
    if (off) row = Opacity(opacity: CntOpacity.disabled, child: row);
    row = onTap == null
        ? Padding(
            padding: EdgeInsets.symmetric(vertical: list ? CntSpace.x1_5 : 0),
            child: row,
          )
        : Semantics(
            button: true,
            child: CntPressable(
              onTap: onTap,
              selected: selected,
              haptic: CntHapticLevel.selection,
              bleed: const EdgeInsets.symmetric(horizontal: CntSpace.x1),
              borderRadius: CntRadius.tags,
              focusInset: true,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: CntSize.touch),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: CntSpace.x1),
                  child: Center(widthFactor: 1, heightFactor: 1, child: row),
                ),
              ),
            ),
          );
    if (item.hint case final hint?) {
      row = Semantics(
        label: [
          item.label,
          if (value != null) item.masked ? maskedValueLabel : value,
          ?item.percent,
        ].join(', '),
        hint: hint,
        button: onTap != null,
        selected: selected,
        onTap: onTap,
        excludeSemantics: true,
        child: CntTooltip(
          message: hint,
          excludeFromSemantics: true,
          child: row,
        ),
      );
    }
    return MergeSemantics(
      child: onHover == null
          ? row
          : MouseRegion(
              opaque: false,
              onEnter: (_) => onHover!(true),
              onExit: (_) => onHover!(false),
              child: row,
            ),
    );
  }
}

/// A marca de uma série na legenda, na leitura e no tooltip do gráfico.
class CntLegendMarkPainter extends CustomPainter {
  const CntLegendMarkPainter(this.item, {this.hollow = false});
  final CntLegendItem item;

  /// Série desligada: só o contorno.
  final bool hollow;

  static Size sizeOf(CntLegendMark mark) => switch (mark) {
    CntLegendMark.dot => const Size.square(CntSize.dot),
    CntLegendMark.line => const Size(CntSize.iconXs, CntStroke.focus),
    CntLegendMark.square => const Size.square(10),
  };

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = item.color;
    final line = Paint()
      ..color = item.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = CntStroke.hairline;
    final box = Offset.zero & size;
    switch (item.mark) {
      case CntLegendMark.dot:
        final radius = size.width / 2;
        hollow
            ? canvas.drawCircle(box.center, radius - line.strokeWidth / 2, line)
            : canvas.drawCircle(box.center, radius, fill);
      case CntLegendMark.line:
        // Apagado, o traço fica mais fino: não há como esvaziá-lo.
        final height = hollow ? CntStroke.hairline : size.height;
        for (final (from, to) in dashSpans(size.width, item.dash)) {
          canvas.drawRect(
            Rect.fromLTRB(
              from,
              (size.height - height) / 2,
              to,
              (size.height + height) / 2,
            ),
            fill,
          );
        }
      case CntLegendMark.square:
        final shape = CntRadius.tags.toRRect(box);
        if (!hollow && !item.hatched) {
          canvas.drawRRect(
            shape,
            Paint()..color = CntChartTheme.fade(item.color, item.fill),
          );
          if (item.patternInk case final ink?) {
            paintAreaPattern(canvas, shape, item.pattern, ink);
          }
          if (item.fill == 1) return;
        }
        if (!hollow && item.hatched) {
          paintHatch(canvas, shape, item.color, step: CntSpace.x1);
        }
        canvas.drawRRect(shape.deflate(line.strokeWidth / 2), line);
    }
  }

  @override
  bool shouldRepaint(CntLegendMarkPainter old) =>
      old.item != item || old.hollow != hollow;
}
