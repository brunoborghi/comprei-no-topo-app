import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:flutter/semantics.dart' show OrdinalSortKey;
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
      final gap = context.cntDensity.compact ? CntSpace.x1_5 : CntSpace.x2;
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

/// Rodapé de formulário, painel e diálogo. A ação principal fica à direita e,
/// quando falta largura, no topo da pilha. Na leitura e no teclado ela vem
/// primeiro e o cancelamento por último, nas duas formas.
class CntActionBar extends StatelessWidget {
  const CntActionBar({
    super.key,
    required this.primary,
    required this.secondary,
    this.leading,
    this.footer = false,
  });

  final Widget primary;
  final Widget secondary;
  final Widget? leading;

  /// Faixa presa no fim de um painel ou diálogo, com divisor em cima.
  final bool footer;

  static Widget _ordered(double order, Widget child) => Semantics(
    sortKey: OrdinalSortKey(order),
    child: FocusTraversalOrder(order: NumericFocusOrder(order), child: child),
  );

  @override
  Widget build(BuildContext context) {
    final bar = FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Semantics(
        explicitChildNodes: true,
        child: LayoutBuilder(builder: _layout),
      ),
    );
    if (!footer) return bar;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.cnt.borderFaint)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: CntSpace.x3),
        child: bar,
      ),
    );
  }

  Widget _layout(BuildContext context, BoxConstraints box) {
    final gap = context.cntDensity.compact ? CntSpace.x1_5 : CntSpace.x2;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final main = _ordered(1, primary);
    final start = leading == null ? null : _ordered(2, leading!);
    final cancel = _ordered(3, secondary);
    if (box.maxWidth < (leading == null ? 310 : 400) * scale) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: [
          main,
          if (start == null)
            cancel
          else
            OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: gap,
              overflowSpacing: gap,
              children: [start, cancel],
            ),
        ],
      );
    }
    final actions = OverflowBar(
      alignment: MainAxisAlignment.end,
      overflowAlignment: OverflowBarAlignment.end,
      spacing: gap,
      overflowSpacing: gap,
      children: [cancel, main],
    );
    if (start == null) return actions;
    return Row(
      spacing: gap,
      children: [
        start,
        Expanded(child: actions),
      ],
    );
  }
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
                      child: Text(title, style: t.sectionTitle),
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

/// Fecha sem gravar. Não serve a uma segunda operação, como exportar.
class CntCancelButton extends StatelessWidget {
  const CntCancelButton({
    super.key,
    required this.onPressed,
    this.label = 'Cancelar',
  });

  final VoidCallback? onPressed;
  final String label;

  @override
  Widget build(BuildContext context) =>
      CntButton.quiet(label: label, onPressed: onPressed);
}

/// Leva a outra tela ou painel. A seta anda 2 px sob o cursor.
class CntActionLink extends StatefulWidget {
  const CntActionLink({
    super.key,
    required this.label,
    required this.onTap,
    this.external = false,
  });

  final String label;
  final VoidCallback? onTap;

  /// Abre fora do app.
  final bool external;

  @override
  State<CntActionLink> createState() => _CntActionLinkState();
}

class _CntActionLinkState extends State<CntActionLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final move = _hovered && widget.onTap != null && !widget.external;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Semantics(
        link: true,
        child: CntButton.ghost(
          label: widget.label,
          size: CntControlSize.sm,
          onPressed: widget.onTap,
          trailing: AnimatedSlide(
            offset: Offset(move ? CntSpace.x0_5 / CntSize.iconSm : 0, 0),
            duration: CntMotion.of(context).instant,
            curve: CntMotion.standard,
            child: Icon(
              widget.external
                  ? LucideIcons.externalLink
                  : LucideIcons.arrowRight,
              semanticLabel: widget.external ? 'Abre em outra janela' : null,
            ),
          ),
        ),
      ),
    );
  }
}
