import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_menu.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

InputDecoration cntSearchDecoration(
  BuildContext context, {
  required String hintText,
  Widget? suffixIcon,
}) {
  final c = context.cnt;
  return InputDecoration(
    constraints: const BoxConstraints(minHeight: 48),
    isDense: true,
    hintText: hintText,
    hintMaxLines: 3,
    hintStyle: context.cntText.label.copyWith(color: c.textSecondary),
    prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 48),
    prefixIcon: const Icon(LucideIcons.search, size: CntSize.iconSm),
    suffixIcon: suffixIcon,
    contentPadding: const EdgeInsets.only(
      right: CntSpace.x2,
      top: CntSpace.x2,
      bottom: CntSpace.x2,
    ),
  );
}

/// Filtro ou ordenação de uma escolha. O botão mostra o valor escolhido. A
/// chave nula é uma opção como as outras, "Todas".
class CntFilterMenu<T> extends StatefulWidget {
  const CntFilterMenu({
    super.key,
    required this.tooltip,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.prefix,
    this.icon,
    this.active = false,
    this.compact = false,
    this.enabled = true,
  });

  final String tooltip;

  /// Antes do valor: "Ordenar" vira "Ordenar: Saldo".
  final String? prefix;
  final IconData? icon;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  /// A lista está filtrada por este menu.
  final bool active;

  /// Sem [prefix], quando falta largura.
  final bool compact;
  final bool enabled;

  @override
  State<CntFilterMenu<T>> createState() => _CntFilterMenuState<T>();
}

class _CntFilterMenuState<T> extends State<CntFilterMenu<T>> {
  final _trigger = FocusNode();

  @override
  void dispose() {
    _trigger.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    // A camada devolve o foco a quem o tinha: o gatilho.
    _trigger.requestFocus();
    final choice = await openCntMenu<T>(
      context,
      label: widget.tooltip,
      choice: true,
      entries: [
        for (final MapEntry(:key, :value) in widget.options.entries)
          CntMenuItem(
            value: key,
            label: value,
            checked: key == widget.selected,
          ),
      ],
    );
    if (choice != null && mounted) widget.onSelected(choice.$1);
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.options[widget.selected] ?? widget.tooltip;
    return CntTooltip(
      message: widget.tooltip,
      child: CntButton.secondary(
        label: widget.prefix == null || widget.compact
            ? value
            : '${widget.prefix}: $value',
        icon: widget.icon,
        trailingIcon: LucideIcons.chevronDown,
        size: CntControlSize.sm,
        selected: widget.active,
        focusNode: _trigger,
        onPressed: widget.enabled ? _open : null,
      ),
    );
  }
}

/// Search commits independently. A panel edits a draft until Apply.
class CntFilterBar<T extends Object> extends StatefulWidget {
  const CntFilterBar({
    super.key,
    required this.controller,
    required this.placeholder,
    this.inlineMinWidth = 320,
    this.compactSearch = false,
    required this.applied,
    required this.empty,
    required this.tags,
    required this.onSearch,
    required this.onApply,
    required this.builder,
    this.canApply,
    this.initiallyOpen = false,
    this.query,
    this.searchFocus,
  });
  final TextEditingController controller;

  /// Para um atalho levar à busca.
  final FocusNode? searchFocus;
  final String placeholder;
  final double inlineMinWidth;
  final bool compactSearch;
  final String? query;
  final T applied, empty;
  final Map<String, T> tags;
  final ValueChanged<String> onSearch;
  final void Function(T, String) onApply;
  final Widget Function(BuildContext, T, ValueChanged<T>, bool) builder;
  final bool Function(T)? canApply;
  final bool initiallyOpen;
  @override
  State<CntFilterBar<T>> createState() => _CntFilterBarState<T>();
}

class _CntFilterBarState<T extends Object>
    extends VisibleFilterState<CntFilterBar<T>> {
  late T? draft = widget.initiallyOpen ? widget.applied : null;
  void submit(String q) {
    cancelFilter();
    if (q.trim() != widget.query) widget.onSearch(q.trim());
  }

  void apply(T next) {
    cancelFilter();
    setState(() => draft = null);
    widget.onApply(next, widget.controller.text.trim());
  }

  void edit(T next) => setState(() => draft = next);

  @override
  Widget build(BuildContext context) {
    final a = widget.applied;
    final open = draft != null;
    final tags = widget.tags;
    // O atraso fica aqui: uma aba escondida guarda a busca até voltar.
    final field = CntSearchField(
      controller: widget.controller,
      focusNode: widget.searchFocus,
      hint: widget.placeholder,
      onSubmitted: submit,
      onChanged: (q) {
        cancelFilter();
        if (q.trim().isEmpty) {
          submit('');
        } else {
          debounceFilter(
            CntMotion.debounce,
            () => submit(widget.controller.text),
          );
        }
      },
    );
    Widget toggle({required bool compact}) => Semantics(
      expanded: open,
      child: CntButton.secondary(
        label: 'Filtros',
        // A mesma altura da busca ao lado, no celular.
        size: CntFieldWell.heightOf(context) < CntSize.controlLg
            ? CntControlSize.md
            : CntControlSize.lg,
        icon: LucideIcons.slidersHorizontal,
        selected: open || tags.isNotEmpty,
        trailing: tags.isEmpty
            ? null
            : CntCount(tags.length, tone: CntCountTone.brand),
        trailingIcon: compact
            ? null
            : open
            ? LucideIcons.chevronUp
            : LucideIcons.chevronDown,
        onPressed: () {
          FocusScope.of(context).unfocus();
          setState(() => draft = open ? null : a);
        },
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (box.maxWidth < widget.inlineMinWidth * scale) ...[
              field,
              const SizedBox(height: CntSpace.x2),
              toggle(compact: false),
            ] else
              Row(
                children: [
                  Flexible(
                    fit: widget.compactSearch ? FlexFit.loose : FlexFit.tight,
                    child: !widget.compactSearch
                        ? field
                        : ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: 460 * scale),
                            child: field,
                          ),
                  ),
                  const SizedBox(width: CntSpace.x2),
                  toggle(compact: box.maxWidth < 445 * scale),
                ],
              ),
            if (tags.isNotEmpty && !open) const SizedBox(height: CntSpace.x1),
            if (tags.isNotEmpty && !open)
              Wrap(
                spacing: CntSpace.x2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final tag in tags.entries)
                    CntFilterChip(
                      label: tag.key,
                      selected: true,
                      removeTooltip: 'Remover ${tag.key}',
                      onTap: () => apply(tag.value),
                    ),
                  CntButton.quiet(
                    label: 'Limpar filtros',
                    size: CntControlSize.sm,
                    onPressed: () => apply(widget.empty),
                  ),
                ],
              ),
            CntDisclosureBody(
              expanded: open,
              child: open
                  ? panel(context, draft!, box.maxWidth >= 670 * scale)
                  : null,
            ),
          ],
        );
      },
    );
  }

  Widget panel(BuildContext context, T state, bool wide) {
    final c = context.cnt;
    return Container(
      margin: const EdgeInsets.only(top: CntSpace.x2),
      padding: EdgeInsets.all(wide ? CntSpace.x5 : CntSpace.x4),
      decoration: CntShape.box(
        color: c.card,
        side: BorderSide(
          color: c.highContrast ? c.borderStrong : c.borderSubtle,
        ),
        radius: CntRadius.cards,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.builder(context, state, edit, wide),
          const CntDivider(gap: CntSpace.x8),
          CntActionBar(
            leading: CntButton.quiet(
              label: 'Redefinir',
              icon: LucideIcons.rotateCcw,
              onPressed: () => edit(widget.empty),
            ),
            secondary: CntButton.quiet(
              label: 'Cancelar',
              onPressed: () => setState(() => draft = null),
            ),
            primary: CntButton(
              label: 'Aplicar filtros',
              icon: LucideIcons.check,
              onPressed: widget.canApply?.call(state) == false
                  ? null
                  : () {
                      // Um número digitado só vale ao sair do campo.
                      FocusManager.instance
                        ..primaryFocus?.unfocus()
                        ..applyFocusChangesIfNeeded();
                      apply(draft ?? state);
                    },
            ),
          ),
        ],
      ),
    );
  }
}

/// Keep only the visible part of the old results while a query is active.
/// Otherwise a shorter list clamps the outer scroll offset and moves the
/// clear button between aiming at it and tapping it.
class CntSearchRegion extends StatefulWidget {
  const CntSearchRegion({
    super.key,
    required this.query,
    required this.children,
  });
  final String query;
  final List<Widget> children;
  @override
  State<CntSearchRegion> createState() => _CntSearchRegionState();
}

class _CntSearchRegionState extends State<CntSearchRegion> {
  double _floor = 0;
  @override
  void didUpdateWidget(CntSearchRegion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query == oldWidget.query) return;
    _floor = 0;
    if (widget.query.isEmpty) return;
    final position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    final box = context.findRenderObject();
    if (position == null ||
        !position.hasContentDimensions ||
        position.pixels <= 0 ||
        box is! RenderBox ||
        !box.hasSize) {
      return;
    }
    _floor = (box.size.height - position.extentAfter).clamp(
      0.0,
      position.viewportDimension,
    );
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: _floor.clamp(0.0, MediaQuery.sizeOf(context).height),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: widget.children,
    ),
  );
}
