import 'dart:async';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Search commits independently. A panel edits a draft until Apply.
class CntFilterBar<T extends Object> extends StatefulWidget {
  const CntFilterBar({
    super.key,
    required this.controller,
    required this.placeholder,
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
          decoration: InputDecoration(
            constraints: const BoxConstraints(minHeight: 48),
            hintText: widget.placeholder,
            hintMaxLines: 3,
            hintStyle: t.label.copyWith(color: c.textSecondary),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 48,
              minHeight: 48,
            ),
            prefixIcon: Icon(
              LucideIcons.search,
              size: 18,
              color: c.textSecondary,
            ),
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
            filled: true,
            fillColor: c.elevated,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: c.textSecondary),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(width: 2, color: c.primary),
            ),
          ),
        ),
      ),
    );
    final toggle = Semantics(
      expanded: open,
      child: TextButton(
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.standard,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          foregroundColor: open || tags.isNotEmpty ? c.primary : c.textPrimary,
          backgroundColor: open || tags.isNotEmpty ? c.primarySoft : c.elevated,
          shape: RoundedRectangleBorder(borderRadius: CntRadius.controls),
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
            if (tags.isNotEmpty) Text('${tags.length}'),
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
            if (box.maxWidth < 445 * scale) ...[
              field,
              const SizedBox(height: 8),
              toggle,
            ] else
              Row(
                children: [
                  Expanded(child: field),
                  const SizedBox(width: 8),
                  toggle,
                ],
              ),
            if (tags.isNotEmpty && !open) const SizedBox(height: 8),
            if (tags.isNotEmpty && !open)
              _AppliedFilters(
                tags: [
                  for (final tag in tags.entries)
                    Tooltip(
                      message: 'Remover ${tag.key}',
                      child: TextButton(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.standard,
                          minimumSize: const Size(44, 44),
                          padding: EdgeInsets.zero,
                          foregroundColor: c.primary,
                        ),
                        onPressed: () => apply(tag.value),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 10,
                          ),
                          decoration: BoxDecoration(
                            color: c.primarySoft,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            children: [
                              Text(tag.key),
                              const Icon(LucideIcons.x, size: 14),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
                clear: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: c.primary,
                    visualDensity: VisualDensity.standard,
                    minimumSize: const Size(44, 44),
                  ),
                  onPressed: () => apply(widget.empty),
                  child: const Text('Limpar filtros'),
                ),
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
      margin: const EdgeInsets.only(top: 8),
      padding: EdgeInsets.all(wide ? 20 : 14),
      decoration: BoxDecoration(
        color: c.elevated,
        borderRadius: CntRadius.panels,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.builder(context, state, edit, wide),
          Divider(height: 32, color: c.borderSubtle),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 10,
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: c.primary,
                  visualDensity: VisualDensity.standard,
                  minimumSize: const Size(44, 44),
                ),
                onPressed: () => edit(widget.empty),
                child: const Text('Redefinir'),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: c.primary,
                  visualDensity: VisualDensity.standard,
                  minimumSize: const Size(44, 44),
                ),
                onPressed: () => setState(() => draft = null),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: widget.canApply?.call(state) == false
                    ? null
                    : () => apply(state),
                style: FilledButton.styleFrom(
                  backgroundColor: c.primaryButtonBg,
                  foregroundColor: c.primaryButtonFg,
                  visualDensity: VisualDensity.standard,
                  minimumSize: const Size(44, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: CntRadius.controls,
                  ),
                ),
                child: const Text('Aplicar filtros'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Keep the reset action visible while scrolling selected filters on phones.
class _AppliedFilters extends StatelessWidget {
  const _AppliedFilters({required this.tags, required this.clear});
  final List<Widget> tags;
  final Widget clear;

  @override
  Widget build(BuildContext context) {
    final tagsRow = Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: tags,
    );
    if (MediaQuery.sizeOf(context).width < 768 &&
        MediaQuery.textScalerOf(context).scale(1) <= 1.3) {
      return Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: tagsRow,
            ),
          ),
          clear,
        ],
      );
    }
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [...tags, clear],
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
