import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Nomes das colunas sobre um divisor, sem fundo próprio.
class CntTableHeader extends StatelessWidget {
  const CntTableHeader({
    super.key,
    required this.child,
    this.inset = 0,
    this.expandable = false,
    this.arrow = false,
  });

  final Widget child;
  final double inset;

  /// As linhas abaixo mostram a seta do hover: reserva o mesmo lugar à direita.
  final bool arrow;

  /// As linhas abaixo abrem: reserva o lugar da seta delas.
  final bool expandable;

  static TextStyle style(BuildContext context) =>
      context.cntText.caption.copyWith(color: context.cnt.textTertiary);

  static BoxDecoration surface(BuildContext context) {
    final c = context.cnt;
    return BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: c.highContrast ? c.borderStrong : c.borderSubtle,
        ),
      ),
    );
  }

  /// No celular, a altura é a do alvo de toque.
  static double heightOf(BuildContext context) =>
      MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min
      ? CntSize.touch
      : context.cntDensity.compact
      ? CntSize.controlSm
      : 36;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: surface(context),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: heightOf(context)),
      child: Padding(
        padding: EdgeInsets.only(
          left: inset + (expandable ? CntDataRow.disclosureWidth : 0),
          right: inset + (arrow ? CntDataRow.arrowWidth : 0),
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: DefaultTextStyle.merge(style: style(context), child: child),
        ),
      ),
    ),
  );
}

/// Nome de coluna que ordena. A seta fica do lado de dentro, para o nome
/// continuar alinhado aos dados.
class CntSortHeading extends StatelessWidget {
  const CntSortHeading({
    super.key,
    required this.label,
    required this.active,
    required this.ascending,
    required this.onPressed,
    this.right = true,
    this.inset = 0,
    this.term,
  });

  /// Adds a help target beside the label. Sorting stays on the label.
  final CntTerm? term;

  final String label;
  final bool active, ascending, right;
  final double inset;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ink = active ? context.cnt.textPrimary : context.cnt.textTertiary;
    final icon = active
        ? Icon(
            ascending ? LucideIcons.arrowUp : LucideIcons.arrowDown,
            size: CntSpace.x3,
            color: ink,
          )
        : null;
    final bleed = math.max(0.0, CntSpace.x2 - inset);
    // Do lado da outra coluna, o respiro fica dentro da própria coluna. Com
    // ajuda, o nome abraça o texto e a ajuda está desse lado.
    final fill = term == null;
    final far = fill ? bleed : 0.0;
    final heading = MergeSemantics(
      child: Semantics(
        header: true,
        button: true,
        value: active ? (ascending ? 'Crescente' : 'Decrescente') : null,
        child: CntPressable(
          onTap: onPressed,
          selected: active,
          haptic: CntHapticLevel.selection,
          borderRadius: CntRadius.tags,
          focusInset: true,
          bleed: EdgeInsets.only(
            left: right && fill ? 0 : bleed,
            right: right || !fill ? bleed : 0,
          ),
          child: Container(
            constraints: BoxConstraints(
              minHeight: CntTableHeader.heightOf(context),
              minWidth: CntSize.touch,
            ),
            padding: EdgeInsets.fromLTRB(
              inset + (right ? far : 0),
              CntSpace.x1,
              inset + (right ? 0 : far),
              CntSpace.x1,
            ),
            child: Row(
              mainAxisSize: term == null ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: right
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              spacing: CntSpace.x2,
              children: [
                if (right) ?icon,
                Flexible(
                  child: Text(
                    label,
                    textAlign: right ? TextAlign.end : TextAlign.start,
                    style: CntTableHeader.style(context).copyWith(color: ink),
                  ),
                ),
                if (!right) ?icon,
              ],
            ),
          ),
        ),
      ),
    );
    if (term == null) return heading;
    final help = CntTermHelpButton(term!, beside: false);
    // The help stays against its own label, never near the next column.
    return Row(
      mainAxisAlignment: right
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        if (right) help,
        Flexible(child: heading),
        if (!right) help,
      ],
    );
  }
}

/// Linha de tabela, com o recuo do cabeçalho. Divisor, barra de seleção e
/// realce são pintados sem mudar a largura das colunas.
///
/// Com [onTap], a linha guarda à direita o lugar da seta do hover, e o cabeçalho
/// pede o mesmo em [CntTableHeader.arrow]. Com [detail], a linha abre: [onTap]
/// alterna [expanded], e a seta fica à esquerda.
class CntDataRow extends StatefulWidget {
  const CntDataRow({
    super.key,
    required this.child,
    this.index,
    this.selected = false,
    this.onTap,
    this.inset = 0,
    this.dense = false,
    this.divider = true,
    this.expanded = false,
    this.detail,
    this.arrow = true,
    this.bleed,
  });

  /// Seta à esquerda da linha que abre, com o vão até a primeira coluna.
  static const disclosureWidth = CntSize.iconXs + CntSpace.x2;

  /// Seta do hover, à direita, com o vão até a última coluna.
  static const arrowWidth = CntSpace.x2 + CntSize.iconXs;

  final Widget child;

  /// Sem efeito desde a saída da zebra. Sai com a migração das telas.
  final int? index;
  final bool selected, divider, dense, expanded;
  final VoidCallback? onTap;
  final double inset;
  final Widget? detail;

  /// Falso quando o conteúdo já traz a própria seta ou outro sinal de que abre.
  final bool arrow;

  /// Quanto o realce e a seleção passam da linha, de cada lado. Sem valor, a
  /// linha com toque completa o recuo até `x3`.
  final double? bleed;

  @override
  State<CntDataRow> createState() => _CntDataRowState();
}

class _CntDataRowState extends State<CntDataRow> {
  final _hovered = ValueNotifier(false);

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final density = context.cntDensity;
    final CntDataRow(:inset, :onTap, :detail, :expanded, :selected) = widget;
    final bleed = EdgeInsets.symmetric(
      horizontal:
          widget.bleed ??
          (onTap == null ? 0 : math.max(0, CntSpace.x3 - inset)),
    );
    final arrow = onTap != null && detail == null && widget.arrow;
    final line = BorderSide(
      color: c.highContrast ? c.borderStrong : c.borderFaint,
    );
    final content = Container(
      constraints: BoxConstraints(minHeight: density.rowMinHeight),
      padding: EdgeInsets.symmetric(
        horizontal: inset,
        vertical: widget.dense ? CntSpace.x2 : density.listGap,
      ),
      alignment: Alignment.centerLeft,
      child: detail == null && !arrow
          ? widget.child
          : Row(
              children: [
                if (detail != null) ...[
                  CntDisclosureArrow(expanded, size: CntIconSize.xs),
                  const SizedBox(width: CntSpace.x2),
                ],
                Expanded(child: widget.child),
                if (arrow) ...[
                  const SizedBox(width: CntSpace.x2),
                  // Sempre montada: aparecer não refaz o layout da linha.
                  ValueListenableBuilder(
                    valueListenable: _hovered,
                    builder: (context, hovered, icon) => AnimatedOpacity(
                      opacity: hovered ? 1 : 0,
                      duration: CntMotion.of(context).instant,
                      curve: hovered ? CntMotion.enter : CntMotion.exit,
                      child: icon,
                    ),
                    child: Icon(
                      LucideIcons.chevronRight,
                      size: CntSize.iconXs,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
    );
    Widget row = onTap == null
        ? content
        : Semantics(
            expanded: detail == null ? null : expanded,
            child: CntPressable(
              onTap: onTap,
              haptic: CntHapticLevel.selection,
              borderRadius: CntRadius.tags,
              focusInset: true,
              bleed: bleed,
              child: content,
            ),
          );
    if (arrow) {
      row = MouseRegion(
        opaque: false,
        onEnter: (_) => _hovered.value = true,
        onExit: (_) => _hovered.value = false,
        child: row,
      );
    }
    return CustomPaint(
      painter: selected
          ? _SelectionPainter(
              target: context,
              fill: c.primarySoft,
              bar: c.primary,
              bleed: bleed,
            )
          : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: widget.divider ? line : BorderSide.none),
        ),
        child: detail == null
            ? row
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  row,
                  CntDisclosureBody(
                    expanded: expanded,
                    child: Container(
                      color: c.elevated,
                      padding: EdgeInsets.symmetric(
                        horizontal: math.max(inset, CntSpace.x3),
                        vertical: CntSpace.x3,
                      ),
                      child: detail,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Fundo e barra da linha escolhida, na mesma caixa do realce.
class _SelectionPainter extends CustomPainter {
  const _SelectionPainter({
    required this.target,
    required this.fill,
    required this.bar,
    required this.bleed,
  });

  final BuildContext target;
  final Color fill, bar;
  final EdgeInsets bleed;

  @override
  void paint(Canvas canvas, Size size) {
    final box = cntBleedRoom(
      target.findRenderObject(),
      bleed,
    ).inflateRect(Offset.zero & size);
    canvas
      ..drawRect(box, Paint()..color = fill)
      ..drawRect(
        Rect.fromLTWH(box.left, box.top, CntStroke.focus, box.height),
        Paint()..color = bar,
      );
  }

  @override
  bool shouldRepaint(_SelectionPainter old) =>
      old.fill != fill || old.bar != bar || old.bleed != bleed;
}

/// Amounts use an independent line before the description becomes too narrow.
class CntRecord extends StatelessWidget {
  const CntRecord({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.minInlineWidth,
  });
  final Widget? leading, subtitle, trailing;
  final Widget title;
  final double? minInlineWidth;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final copy = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x0_5,
      children: [
        DefaultTextStyle.merge(style: t.bodyStrong, child: title),
        if (subtitle != null)
          DefaultTextStyle.merge(
            style: t.caption.copyWith(color: context.cnt.textSecondary),
            child: subtitle!,
          ),
      ],
    );
    final value = trailing == null
        ? null
        : DefaultTextStyle.merge(
            style: t.bodyStrong,
            textAlign: TextAlign.end,
            child: trailing!,
          );
    return LayoutBuilder(
      builder: (context, box) {
        final stack =
            value != null &&
            box.maxWidth <
                (minInlineWidth ?? (leading == null ? 270 : 315)) *
                    MediaQuery.textScalerOf(context).scale(1);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: CntSpace.x1_5,
          children: [
            Row(
              spacing: CntSpace.x3,
              children: [
                ?leading,
                Expanded(flex: 3, child: copy),
                if (value != null && !stack)
                  Expanded(
                    flex: 2,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: value,
                    ),
                  ),
              ],
            ),
            if (stack) value,
          ],
        );
      },
    );
  }
}

/// Use a fixed rhythm across repeated mobile rows, even with missing metrics.
class CntMetricGrid extends StatelessWidget {
  const CntMetricGrid({
    super.key,
    required this.children,
    this.minWidth = 98,
    this.maxItemWidth,
  });
  final List<Widget> children;
  final double minWidth;

  /// Limite por item em área larga: os itens param nele e ficam à esquerda.
  /// Cresce com o tamanho do texto.
  final double? maxItemWidth;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final fit =
            ((box.maxWidth + CntSpace.x3) / (minWidth * scale + CntSpace.x3))
                .floor()
                .clamp(1, children.length);
        final columns = cntEvenColumns(children.length, fit);
        final grid = Column(
          spacing: CntSpace.x3,
          children: [
            for (var start = 0; start < children.length; start += columns)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x3,
                children: [
                  for (var n = 0; n < columns; n++)
                    Expanded(
                      child: start + n < children.length
                          ? children[start + n]
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
          ],
        );
        if (maxItemWidth == null) return grid;
        final most =
            maxItemWidth! * scale * columns + CntSpace.x3 * (columns - 1);
        return Align(
          alignment: Alignment.topLeft,
          heightFactor: 1,
          child: SizedBox(width: math.min(box.maxWidth, most), child: grid),
        );
      },
    );
  }
}
