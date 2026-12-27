import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A toolbar starts with the most frequent action. If there is no room for
/// the group, the primary control gets its own row above the alternatives.
class CntActionGroup extends StatelessWidget {
  const CntActionGroup({
    super.key,
    required this.primary,
    required this.secondary,
  });
  final Widget primary;
  final List<Widget> secondary;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final gap = context.cntDensity.compact ? 6.0 : 10.0;
      final width =
          box.maxWidth /
          MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
      if (secondary.isEmpty) return primary;
      if (width < 205 + 150 * secondary.length) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: gap,
          children: [
            primary,
            if (secondary.length == 1 || width < 285)
              ...secondary
            else
              Wrap(
                spacing: gap,
                runSpacing: gap,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: secondary,
              ),
          ],
        );
      }
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [primary, ...secondary],
      );
    },
  );
}

/// Keep the commit action last in both reading and keyboard traversal order.
/// Narrow sheets give it a full row, leaving room for translated labels.
class CntActionBar extends StatelessWidget {
  const CntActionBar({
    super.key,
    required this.primary,
    required this.secondary,
    this.leading,
  });

  final Widget primary;
  final Widget secondary;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final gap = context.cntDensity.compact ? 6.0 : 10.0;
      final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
      final stack = box.maxWidth < (leading == null ? 310 : 400) * scale;
      if (stack) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            if (leading == null)
              secondary
            else
              OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                overflowAlignment: OverflowBarAlignment.end,
                spacing: gap,
                overflowSpacing: gap,
                children: [leading!, secondary],
              ),
            primary,
          ],
        );
      }
      final actions = OverflowBar(
        alignment: MainAxisAlignment.end,
        overflowAlignment: OverflowBarAlignment.end,
        spacing: gap,
        overflowSpacing: gap,
        children: [secondary, primary],
      );
      if (leading == null) return actions;
      return Row(
        spacing: gap,
        children: [
          leading!,
          Expanded(child: actions),
        ],
      );
    },
  );
}

/// A scrollable confirmation or short form with the same action order as
/// full-screen sheets. The caller owns validation and the confirmation result.
class CntActionDialog extends StatelessWidget {
  const CntActionDialog({
    super.key,
    required this.title,
    required this.content,
    required this.primary,
    this.icon = LucideIcons.messageCircleQuestionMark,
    this.destructive = false,
  });

  final String title;
  final IconData icon;
  final bool destructive;
  final Widget content;
  final Widget primary;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final accent = destructive ? c.negative : c.primary;
    return Dialog(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                spacing: 12,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: destructive ? c.negativeSoft : c.primarySoft,
                      borderRadius: CntRadius.panels,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Icon(icon, color: accent, size: 20),
                    ),
                  ),
                  Expanded(
                    child: Semantics(
                      header: true,
                      namesRoute: true,
                      child: Text(
                        title,
                        style: t.sectionTitle.copyWith(
                          fontSize: 18,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DefaultTextStyle(
                style: t.body.copyWith(height: 1.5),
                child: content,
              ),
              const SizedBox(height: 18),
              const Divider(),
              const SizedBox(height: 14),
              CntActionBar(
                secondary: CntCancelButton(
                  onPressed: () => Navigator.pop(context, false),
                ),
                primary: primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A low-emphasis dismissal distinct from a second operation, such as export.
class CntCancelButton extends StatelessWidget {
  const CntCancelButton({
    super.key,
    required this.onPressed,
    this.label = 'Cancelar',
  });

  final VoidCallback? onPressed;
  final String label;

  @override
  Widget build(BuildContext context) => TextButton(
    style: CntActionStyles.of(context, CntActionKind.quiet),
    onPressed: onPressed,
    child: Text(label),
  );
}

/// Contextual navigation keeps a trailing arrow and the standard tap target.
class CntActionLink extends StatelessWidget {
  const CntActionLink({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () {
      CntHaptics.light();
      onTap();
    },
    iconAlignment: IconAlignment.end,
    icon: const Icon(LucideIcons.arrowRight, size: 16),
    label: Text(label),
  );
}
