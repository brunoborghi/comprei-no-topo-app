import 'dart:async';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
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
    this.busyMessage,
  });

  final Widget primary;
  final Widget secondary;
  final Widget? leading;

  /// O que a ação em andamento está fazendo: "Consultando cotações…". Nulo, não
  /// há ação. A frase só aparece depois de [slowAfter].
  final String? busyMessage;

  /// Antes disso, o botão em espera basta.
  static const slowAfter = Duration(seconds: 4);

  /// Faixa presa no fim de um painel ou diálogo, com divisor em cima.
  final bool footer;

  static Widget _ordered(double order, Widget child) => Semantics(
    sortKey: OrdinalSortKey(order),
    child: FocusTraversalOrder(order: NumericFocusOrder(order), child: child),
  );

  @override
  Widget build(BuildContext context) {
    final bar = _SlowAction(
      message: busyMessage,
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Semantics(
          explicitChildNodes: true,
          child: LayoutBuilder(builder: _layout),
        ),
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

/// A frase de uma ação demorada, acima dos botões.
class _SlowAction extends StatefulWidget {
  const _SlowAction({required this.message, required this.child});
  final String? message;
  final Widget child;

  @override
  State<_SlowAction> createState() => _SlowActionState();
}

class _SlowActionState extends State<_SlowAction> {
  /// Os botões mudam de lugar na árvore sem perder o foco nem a espera.
  final _bar = GlobalKey();
  Timer? _wait;
  bool _slow = false;

  void _start() {
    _wait = Timer(CntActionBar.slowAfter, () => setState(() => _slow = true));
  }

  @override
  void initState() {
    super.initState();
    if (widget.message != null) _start();
  }

  @override
  void didUpdateWidget(_SlowAction old) {
    super.didUpdateWidget(old);
    // Trocar a frase no meio da ação não recomeça a contagem.
    if ((old.message == null) == (widget.message == null)) return;
    _wait?.cancel();
    _slow = false;
    if (widget.message != null) _start();
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bar = KeyedSubtree(key: _bar, child: widget.child);
    final message = widget.message;
    if (!_slow || message == null) return bar;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            message,
            style: context.cntText.caption.copyWith(
              color: context.cnt.textSecondary,
            ),
          ),
        ),
        bar,
      ],
    );
  }
}

/// Confirmação ou formulário curto, aberto por [showCntDialog]. O título faz a
/// pergunta e o botão repete o verbo.
///
/// Com [action], o botão é montado aqui e o diálogo devolve `true`. Com
/// [primary], quem abre monta o botão e fecha. Cancelar devolve `false`.
class CntActionDialog extends StatefulWidget {
  const CntActionDialog({
    super.key,
    required this.title,
    required this.content,
    this.primary,
    this.action,
    this.icon = LucideIcons.messageCircleQuestionMark,
    this.destructive = false,
    this.confirmWord,
    this.cancelLabel = 'Cancelar',
    this.size = CntDialogSize.standard,
  }) : assert((primary == null) != (action == null)),
       assert(confirmWord == null || action != null);

  final String title;
  final IconData? icon;

  /// Ícone e botão de perigo.
  final bool destructive;
  final Widget content;
  final Widget? primary;
  final String? action;

  /// Palavra a digitar antes de liberar [action]. Só para o que não tem volta,
  /// como apagar a carteira.
  final String? confirmWord;
  final String cancelLabel;
  final CntDialogSize size;

  @override
  State<CntActionDialog> createState() => _CntActionDialogState();
}

class _CntActionDialogState extends State<CntActionDialog> {
  final _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _confirm() => Navigator.pop(context, true);

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final word = widget.confirmWord;
    Widget action({required bool ready}) => CntButton(
      label: widget.action!,
      kind: widget.destructive ? CntButtonKind.danger : CntButtonKind.primary,
      onPressed: ready ? _confirm : null,
    );
    bool matches() =>
        _typed.text.trim().toUpperCase() == word!.trim().toUpperCase();
    return CntDialog(
      size: widget.size,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            spacing: CntSpace.x3,
            children: [
              if (widget.icon case final icon?)
                Container(
                  width: CntSize.controlMd,
                  height: CntSize.controlMd,
                  decoration: CntShape.box(
                    color: widget.destructive ? c.negativeSoft : c.primarySoft,
                    radius: CntRadius.controls,
                  ),
                  child: Icon(
                    icon,
                    size: CntSize.iconLg,
                    color: widget.destructive ? c.negative : c.primary,
                  ),
                ),
              Expanded(
                child: Semantics(
                  header: true,
                  namesRoute: true,
                  child: Text(widget.title, style: t.pageTitle),
                ),
              ),
            ],
          ),
          const SizedBox(height: CntSpace.x4),
          DefaultTextStyle(style: t.body, child: widget.content),
          if (word != null) ...[
            const SizedBox(height: CntSpace.x4),
            CntTextField(
              label: 'Digite $word para confirmar',
              reserveMessage: false,
              controller: _typed,
              autofocus: true,
              onSubmitted: (_) {
                if (matches()) _confirm();
              },
            ),
          ],
          const SizedBox(height: CntSpace.x5),
          CntActionBar(
            footer: true,
            secondary: CntButton.quiet(
              label: widget.cancelLabel,
              onPressed: () => Navigator.pop(context, false),
            ),
            primary:
                widget.primary ??
                (word == null
                    ? action(ready: true)
                    : ListenableBuilder(
                        listenable: _typed,
                        builder: (_, _) => action(ready: matches()),
                      )),
          ),
        ],
      ),
    );
  }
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
