import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A single baseline and a lightly tinted surface separate labels from values.
class CntTableHeader extends StatelessWidget {
  const CntTableHeader({super.key, required this.child, this.inset = 0});

  final Widget child;
  final double inset;

  static TextStyle style(BuildContext context) =>
      context.cntText.labelSemiBold.copyWith(
        fontSize: 12,
        letterSpacing: .35,
        color: context.cnt.textSecondary,
      );

  static BoxDecoration surface(BuildContext context) {
    final c = context.cnt;
    return BoxDecoration(
      color: Color.alphaBlend(c.primary.withValues(alpha: .045), c.card),
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(CntRadius.control),
      ),
      border: Border(
        bottom: BorderSide(
          color: c.highContrast ? c.borderStrong : c.borderSubtle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: surface(context),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: inset),
        child: Align(
          alignment: Alignment.centerLeft,
          child: DefaultTextStyle.merge(style: style(context), child: child),
        ),
      ),
    ),
  );
}

/// The sort icon sits on the inside so column labels line up with the data.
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
    final c = context.cnt;
    final ink = active ? c.accent : c.textSecondary;
    final icon = Icon(
      active
          ? (ascending ? LucideIcons.arrowUp : LucideIcons.arrowDown)
          : LucideIcons.chevronsUpDown,
      size: 14,
      color: active || c.highContrast ? ink : ink.withValues(alpha: .72),
    );
    final heading = Semantics(
      header: true,
      button: true,
      selected: active,
      value: active ? (ascending ? 'Crescente' : 'Decrescente') : null,
      child: TextButton(
        onPressed: () {
          CntHaptics.selection();
          onPressed();
        },
        style: TextButton.styleFrom(
          foregroundColor: ink,
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.standard,
          minimumSize: const Size(44, 48),
          shape: const RoundedRectangleBorder(),
        ),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 44),
          padding: EdgeInsets.symmetric(horizontal: inset, vertical: 6),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: active ? c.primary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: term == null ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: right
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            spacing: 4,
            children: [
              if (right) icon,
              Flexible(
                child: Text(
                  label,
                  textAlign: right ? TextAlign.end : TextAlign.start,
                  style: CntTableHeader.style(context).copyWith(color: ink),
                ),
              ),
              if (!right) icon,
            ],
          ),
        ),
      ),
    );
    if (term == null) return heading;
    final help = CntTermHelpButton(term!);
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

/// A row reserves the same insets as its heading. Its rule is painted inside
/// the bounds so column widths never change between rows.
class CntDataRow extends StatelessWidget {
  const CntDataRow({
    super.key,
    required this.child,
    this.index,
    this.selected = false,
    this.onTap,
    this.inset = 0,
    this.dense = false,
    this.divider = true,
  });

  final Widget child;
  final int? index;
  final bool selected, divider, dense;
  final VoidCallback? onTap;
  final double inset;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final density = context.cntDensity;
    final content = Container(
      constraints: BoxConstraints(minHeight: density.rowMinHeight),
      padding: EdgeInsets.symmetric(
        horizontal: inset,
        vertical: dense ? density.listGap / 2 : density.listGap,
      ),
      alignment: Alignment.centerLeft,
      child: child,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected
            ? c.primarySoft
            : index?.isOdd == true
            ? c.textPrimary.withValues(alpha: .025)
            : null,
        border: divider
            ? Border(
                bottom: BorderSide(
                  color: c.highContrast ? c.borderStrong : c.borderSubtle,
                ),
              )
            : null,
      ),
      child: onTap == null
          ? content
          : CntPressable(
              onTap: onTap,
              borderRadius: CntRadius.smallCorners,
              focusInset: true,
              pressedScale: 1,
              child: content,
            ),
    );
  }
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
      spacing: 3,
      children: [
        DefaultTextStyle.merge(style: t.tableValue, child: title),
        if (subtitle != null)
          DefaultTextStyle.merge(
            style: t.label.copyWith(
              fontFeatures: CntTheme.tabular,
              height: 1.35,
            ),
            child: subtitle!,
          ),
      ],
    );
    final value = trailing == null
        ? null
        : DefaultTextStyle.merge(
            style: t.tableValue,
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
          spacing: 6,
          children: [
            Row(
              spacing: 10,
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
  const CntMetricGrid({super.key, required this.children, this.minWidth = 98});
  final List<Widget> children;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final fit = ((box.maxWidth + 10) / (minWidth * scale + 10))
            .floor()
            .clamp(1, children.length);
        final columns = (children.length / (children.length / fit).ceil())
            .ceil();
        return Column(
          spacing: 10,
          children: [
            for (var start = 0; start < children.length; start += columns)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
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
      },
    );
  }
}
