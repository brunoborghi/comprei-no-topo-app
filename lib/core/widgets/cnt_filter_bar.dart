import 'dart:async';

import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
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
    prefixIcon: const Icon(LucideIcons.search, size: 17),
    suffixIcon: suffixIcon,
    contentPadding: const EdgeInsets.only(right: 10, top: 8, bottom: 8),
  );
}

/// Compact class and sort menus. A null key represents "all", so the popup
/// returns an entry to distinguish it from dismissing the menu.
class CntFilterMenu<T> extends StatelessWidget {
  const CntFilterMenu({
    super.key,
    required this.tooltip,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.active = false,
    this.compact = false,
  });

  final String tooltip;
  final IconData? icon;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final bool active;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final style = context.cntText.labelSemiBold.copyWith(fontSize: 13);
    final outline = c.highContrast ? c.borderStrong : c.borderSubtle;
    return PopupMenuButton<MapEntry<T, String>>(
      tooltip: tooltip,
      requestFocus: true,
      borderRadius: CntRadius.panels,
      offset: const Offset(0, 4),
      onSelected: (entry) => onSelected(entry.key),
      itemBuilder: (_) => [
        for (final entry in options.entries)
          CheckedPopupMenuItem(
            checked: entry.key == selected,
            value: entry,
            child: Text(
              entry.value,
              style: style.copyWith(
                color: entry.key == selected ? c.accent : c.textPrimary,
              ),
            ),
          ),
      ],
      child: Builder(
        builder: (inner) {
          // Listen to the popup's own focus node. The contents stay a single
          // keyboard target and the 2 dp stroke never moves the label.
          final focused = Focus.maybeOf(inner)?.hasFocus ?? false;
          return Container(
            foregroundDecoration: focused
                ? BoxDecoration(
                    borderRadius: CntRadius.panels,
                    border: Border.all(color: c.focus, width: 2),
                  )
                : null,
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 12,
              vertical: 8,
            ),
            constraints: const BoxConstraints(minHeight: 44),
            decoration: BoxDecoration(
              color: active ? c.primarySoft : c.fieldWell,
              borderRadius: CntRadius.panels,
              border: Border.all(color: active ? c.primary : outline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: compact ? 4 : 8,
              children: [
                if (icon != null)
                  Icon(
                    icon,
                    size: 16,
                    color: active ? c.accent : c.textSecondary,
                  ),
                Flexible(
                  child: Text(
                    options[selected]!,
                    style: style.copyWith(
                      color: active ? c.accent : c.textPrimary,
                    ),
                  ),
                ),
                Icon(LucideIcons.chevronDown, size: 15, color: c.textSecondary),
              ],
            ),
          );
        },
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
  });
  final TextEditingController controller;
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

class _CntFilterBarState<T extends Object> extends State<CntFilterBar<T>> {
  Timer? timer;
  late T? draft = widget.initiallyOpen ? widget.applied : null;
  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void submit(String q) {
    timer?.cancel();
    if (q.trim() != widget.query) widget.onSearch(q.trim());
  }

  void apply(T next) {
    timer?.cancel();
    setState(() => draft = null);
    widget.onApply(next, widget.controller.text.trim());
  }

  void edit(T next) => setState(() => draft = next);

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText, a = widget.applied;
    final open = draft != null;
    final tags = widget.tags;
    final field = ValueListenableBuilder<TextEditingValue>(
      valueListenable: widget.controller,
      builder: (context, value, _) => Semantics(
        label: value.text.isEmpty ? null : widget.placeholder,
        child: TextField(
          controller: widget.controller,
          scrollPadding: const EdgeInsets.only(bottom: 20),
          style: t.body,
          textInputAction: TextInputAction.search,
          onSubmitted: submit,
          onChanged: (q) {
            timer?.cancel();
            if (q.trim().isEmpty) {
              submit('');
            } else {
              timer = Timer(
                const Duration(milliseconds: 300),
                () => submit(widget.controller.text),
              );
            }
          },
          decoration: cntSearchDecoration(
            context,
            hintText: widget.placeholder,
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpar busca',
                    onPressed: () {
                      widget.controller.clear();
                      submit('');
                    },
                    icon: const Icon(LucideIcons.x, size: 18),
                  ),
          ),
        ),
      ),
    );
    final active = open || tags.isNotEmpty;
    Widget toggle({required bool compact}) => Semantics(
      expanded: open,
      child: TextButton(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: compact ? 10 : 14),
          ),
          textStyle: WidgetStatePropertyAll(t.labelSemiBold),
          foregroundColor: WidgetStatePropertyAll(
            active ? c.accent : c.textPrimary,
          ),
          backgroundColor: WidgetStatePropertyAll(
            active ? c.primarySoft : c.card,
          ),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return BorderSide(color: c.focus, width: 2);
            }
            return BorderSide(
              color: active
                  ? c.primary.withValues(alpha: c.highContrast ? 1 : .4)
                  : c.highContrast
                  ? c.borderStrong
                  : c.borderSubtle,
            );
          }),
        ),
        onPressed: () {
          FocusScope.of(context).unfocus();
          setState(() => draft = open ? null : a);
        },
        child: Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Icon(LucideIcons.slidersHorizontal, size: 17),
            const Text('Filtros'),
            if (tags.isNotEmpty)
              Container(
                alignment: Alignment.center,
                width: 21 * MediaQuery.textScalerOf(context).scale(1),
                height: 21 * MediaQuery.textScalerOf(context).scale(1),
                decoration: BoxDecoration(
                  color: c.primaryButtonBg,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${tags.length}',
                  style: t.labelSemiBold.copyWith(
                    fontSize: 12,
                    color: c.primaryButtonFg,
                    fontFeatures: CntTheme.tabular,
                  ),
                ),
              ),
            if (!compact)
              Icon(
                open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                size: 15,
              ),
          ],
        ),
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
              const SizedBox(height: 8),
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
                  const SizedBox(width: 8),
                  toggle(compact: box.maxWidth < 445 * scale),
                ],
              ),
            if (tags.isNotEmpty && !open) const SizedBox(height: 6),
            if (tags.isNotEmpty && !open)
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final tag in tags.entries)
                    CntFilterChip(
                      label: tag.key,
                      selected: true,
                      removeTooltip: 'Remover ${tag.key}',
                      onTap: () => apply(tag.value),
                    ),
                  TextButton(
                    onPressed: () => apply(widget.empty),
                    child: const Text('Limpar filtros'),
                  ),
                ],
              ),
            if (open) panel(context, draft!, box.maxWidth >= 670 * scale),
          ],
        );
      },
    );
  }

  Widget panel(BuildContext context, T state, bool wide) {
    final c = context.cnt;
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: EdgeInsets.all(wide ? 20 : 14),
      decoration: BoxDecoration(
        color: c.card,
        border: Border.all(
          color: c.highContrast ? c.borderStrong : c.borderSubtle,
        ),
        borderRadius: CntRadius.cards,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.builder(context, state, edit, wide),
          Divider(height: 28, color: c.borderSubtle),
          CntActionBar(
            leading: TextButton.icon(
              onPressed: () => edit(widget.empty),
              icon: const Icon(LucideIcons.rotateCcw),
              label: const Text('Redefinir'),
            ),
            secondary: CntCancelButton(
              onPressed: () => setState(() => draft = null),
            ),
            primary: FilledButton.icon(
              onPressed: widget.canApply?.call(state) == false
                  ? null
                  : () => apply(state),
              icon: const Icon(LucideIcons.check),
              label: const Text('Aplicar filtros'),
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
