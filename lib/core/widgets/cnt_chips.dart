part of 'cnt_primitives.dart';

/// Escolha de filtro ou filtro aplicado. Desenho de 32 px e alvo de 44.
class CntFilterChip extends StatelessWidget {
  const CntFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.multi = false,
    this.icon,
    this.leading,
    this.dotColor,
    this.count,
    this.removeTooltip,
    this.onRemove,
    this.enabled = true,
    this.radio = false,
    this.focusNode,
  }) : assert(onRemove == null || removeTooltip != null);

  final String label;
  final bool selected;

  /// Mais de um pode ficar ligado: o escolhido leva um tique.
  final bool multi;

  /// Mostra o X. Sem [onRemove], o chip inteiro remove, por [onTap].
  final String? removeTooltip;

  /// Com ele, o X é um alvo próprio e [onTap] continua no resto do chip.
  final VoidCallback? onRemove;
  final VoidCallback? onTap;
  final IconData? icon;

  /// Marca desenhada antes do rótulo, no lugar do ícone.
  final Widget? leading;

  /// Cor da classe do ativo.
  final Color? dotColor;
  final int? count;
  final bool enabled;

  /// Anuncia como opção de escolha única. Quem usa é `CntChoiceChips`.
  final bool radio;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final ink = selected ? c.primary : c.textSecondary;
    final removable = removeTooltip != null;
    final split = removable && onRemove != null;
    final active = enabled && onTap != null;

    Widget cross(Set<WidgetState> states) => CntFocusRing(
      focused: states.contains(WidgetState.focused),
      borderRadius: CntRadius.tags,
      child: Icon(LucideIcons.x, size: CntSize.iconXs, color: ink),
    );

    Widget face() => AnimatedContainer(
      duration: CntMotion.of(context).fast,
      curve: CntMotion.standard,
      constraints: const BoxConstraints(minHeight: CntSize.controlSm),
      padding: EdgeInsets.only(
        left: CntSpace.x3,
        // O X próprio traz a sua margem.
        right: split ? CntSpace.x8 : CntSpace.x3,
        top: CntSpace.x2,
        bottom: CntSpace.x2,
      ),
      foregroundDecoration: CntShape.box(
        radius: CntRadius.controls,
        side: !selected
            ? BorderSide(color: c.borderSubtle)
            : c.highContrast
            ? BorderSide(color: c.primary)
            : BorderSide.none,
      ),
      decoration: CntShape.box(
        color: selected ? c.primarySoft : null,
        radius: CntRadius.controls,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: CntSpace.x1_5,
        children: [
          if (multi && selected)
            Icon(LucideIcons.check, size: CntSize.iconXs, color: ink)
          else if (icon != null)
            Icon(icon, size: CntSize.iconXs, color: ink),
          ?leading,
          if (dotColor != null)
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dotColor,
              ),
              child: const SizedBox.square(dimension: CntSize.dot),
            ),
          Flexible(
            child: Text(
              label,
              style: context.cntText.labelStrong.copyWith(color: ink),
            ),
          ),
          if (count != null)
            Text('$count', style: context.cntText.caption.copyWith(color: ink)),
          if (removable && !split) cross(const {}),
        ],
      ),
    );

    // O véu tem tempo próprio: o hover é mais rápido que a escolha.
    Widget body(Set<WidgetState> states) {
      final pressed = states.contains(WidgetState.pressed);
      return AnimatedContainer(
        duration: pressed
            ? CntMotion.of(context).fast
            : CntMotion.of(context).instant,
        curve: CntMotion.standard,
        foregroundDecoration: CntShape.box(
          radius: CntRadius.controls,
          color: pressed
              ? c.pressed
              : states.contains(WidgetState.hovered)
              ? c.hover
              : null,
        ),
        child: face(),
      );
    }

    // Só com o X, o rótulo é texto: não ganha foco nem toque.
    final chip = split && onTap == null
        ? ConstrainedBox(
            constraints: const BoxConstraints(minHeight: CntSize.touch),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Opacity(
                opacity: enabled ? 1 : CntOpacity.disabled,
                child: body(const {}),
              ),
            ),
          )
        : MergeSemantics(
            child: Semantics(
              enabled: active,
              button: radio ? null : true,
              selected: removable || radio ? null : selected,
              checked: radio ? selected : null,
              inMutuallyExclusiveGroup: radio ? true : null,
              child: CntTapTarget(
                focusNode: focusNode,
                onTap: active ? onTap : null,
                builder: (context, states) => CntFocusRing(
                  focused: states.contains(WidgetState.focused),
                  child: body(states),
                ),
              ),
            ),
          );
    if (!removable) return chip;
    if (!split) return CntTooltip(message: removeTooltip!, child: chip);
    return Stack(
      alignment: Alignment.centerRight,
      children: [
        chip,
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          child: CntTooltip(
            message: removeTooltip!,
            child: Semantics(
              button: true,
              child: CntTapTarget(
                onTap: enabled ? onRemove : null,
                // Encosta o X na borda: o alvo avança sobre o fim do texto.
                alignment: Alignment.centerRight,
                builder: (context, states) => Padding(
                  padding: const EdgeInsets.only(right: CntSpace.x3),
                  child: cross(states),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
