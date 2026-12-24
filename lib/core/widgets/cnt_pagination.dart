import 'package:comprei_no_topo_app/core/pagination/cnt_paged_collection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/page_size_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Density-aware list row. Compact and comfortable both keep the 44dp floor.
class CntDensityListRow extends StatelessWidget {
  const CntDensityListRow({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: context.cntDensity.rowMinHeight),
      child: child,
    );
  }
}

/// Numbered pager for viewports `>= 768px`.
class CntPager extends StatelessWidget {
  const CntPager({
    super.key,
    required this.page,
    required this.totalPages,
    required this.totalItems,
    required this.onPageChanged,
    this.pageSize,
    this.onPageSizeChanged,
  });

  final int page;
  final int totalPages;
  final int totalItems;
  final ValueChanged<int> onPageChanged;
  final int? pageSize;
  final ValueChanged<int>? onPageSizeChanged;

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 0 || totalItems <= 0) {
      return const SizedBox.shrink();
    }

    final c = context.cnt;

    final style = context.cntText.label.copyWith(color: c.textSecondary);
    final canPrev = page > 1;
    final canNext = page < totalPages;
    final sizes = PageSizeCubit.options;
    final adjustable =
        onPageSizeChanged != null &&
        sizes.contains(pageSize) &&
        totalItems > sizes.first;
    if (totalPages == 1 && !adjustable) return const SizedBox.shrink();
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: context.cntDensity.compact ? 4 : 8),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: c.elevated,
        border: Border(top: BorderSide(color: c.borderStrong)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 640 * scale;
          final numbered = wide && totalPages < 1000;
          final info = Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              if (adjustable)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: Text('Itens por página', style: style)),
                    const SizedBox(width: 8),
                    Semantics(
                      label: 'Itens por página',
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: pageSize,
                          icon: Icon(
                            LucideIcons.chevronDown,
                            size: 16,
                            color: c.textSecondary,
                          ),
                          style: style.copyWith(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          borderRadius: CntRadius.controls,
                          items: [
                            for (final size in sizes)
                              DropdownMenuItem(
                                value: size,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Text('$size'),
                                ),
                              ),
                          ],
                          onChanged: (size) {
                            if (size != null && size != pageSize) {
                              onPageSizeChanged!(size);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              if (adjustable && wide)
                Container(width: 1, height: 18, color: c.borderSubtle),
              Text('$totalItems itens', style: style),
              if (numbered && totalPages > 1)
                Text('Página $page de $totalPages', style: style),
            ],
          );
          return Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              info,
              if (totalPages > 1)
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.center,
                  children: [
                    _PagerButton(
                      icon: LucideIcons.chevronLeft,
                      enabled: canPrev,
                      tooltip: 'Página anterior',
                      onTap: canPrev ? () => onPageChanged(page - 1) : null,
                    ),
                    if (!numbered)
                      Text('Página $page de $totalPages', style: style)
                    else
                      for (final n in _visiblePages(page, totalPages))
                        Semantics(
                          button: true,
                          selected: n == page,
                          label: 'Página $n',
                          child: CntPressable(
                            enabled: n != page,
                            onTap: n == page ? null : () => onPageChanged(n),
                            borderRadius: CntRadius.smallCorners,
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: Center(
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                  decoration: n == page
                                      ? BoxDecoration(
                                          color: c.primarySoft,
                                          border: Border(
                                            bottom: BorderSide(
                                              color: c.primary,
                                              width: 2,
                                            ),
                                          ),
                                          borderRadius: CntRadius.smallCorners,
                                        )
                                      : null,
                                  child: Center(
                                    widthFactor: 1,
                                    heightFactor: 1,
                                    child: Text(
                                      '$n',
                                      style: style.copyWith(
                                        color: n == page
                                            ? c.primary
                                            : c.textPrimary,
                                        fontWeight: n == page
                                            ? FontWeight.w700
                                            : FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    _PagerButton(
                      icon: LucideIcons.chevronRight,
                      enabled: canNext,
                      tooltip: 'Próxima página',
                      onTap: canNext ? () => onPageChanged(page + 1) : null,
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

List<int> _visiblePages(int page, int totalPages) {
  if (totalPages <= 7) {
    return [for (var i = 1; i <= totalPages; i++) i];
  }
  final start = (page - 2).clamp(1, totalPages - 4);
  final end = (start + 4).clamp(1, totalPages);
  return [for (var i = start; i <= end; i++) i];
}

class _PagerButton extends StatelessWidget {
  const _PagerButton({
    required this.icon,
    required this.enabled,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Semantics(
      button: true,
      enabled: enabled,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: CntPressable(
          onTap: onTap,
          enabled: enabled,
          borderRadius: CntRadius.smallCorners,
          child: SizedBox(
            width: AppLayoutTokens.touchTargetMin,
            height: AppLayoutTokens.touchTargetMin,
            child: Icon(
              icon,
              size: 18,
              color: enabled
                  ? c.textPrimary
                  : c.textSecondary.withValues(alpha: 0.4),
            ),
          ),
        ),
      ),
    );
  }
}

/// Empty result for a filtered paged list. Hides the pager.
class CntPagedEmptyState extends StatelessWidget {
  const CntPagedEmptyState({
    super.key,
    this.message = 'Nenhum item encontrado para os filtros atuais.',
    this.onClearFilters,
  });

  final String message;
  final VoidCallback? onClearFilters;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: t.body.copyWith(color: c.textSecondary),
          ),
          if (onClearFilters != null) ...[
            const SizedBox(height: 12),
            CntPressable(
              onTap: onClearFilters,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Text(
                  'Limpar filtros',
                  style: t.labelSemiBold.copyWith(color: c.primary),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Adaptive paged list: numbered pager at `>= 768px`, lazy lots below that.
class CntPagedList<T> extends StatefulWidget {
  const CntPagedList({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.filterKey = '',
    this.pageSize,
    this.onClearFilters,
    this.emptyMessage = 'Nenhum item encontrado para os filtros atuais.',
    this.shrinkWrap = false,
    this.physics,
    this.padding,
    this.onVisibleItems,
  });

  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final String filterKey;
  final int? pageSize;
  final VoidCallback? onClearFilters;
  final String emptyMessage;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;
  final ValueChanged<List<T>>? onVisibleItems;

  @override
  State<CntPagedList<T>> createState() => _CntPagedListState<T>();
}

class _CntPagedListState<T> extends State<CntPagedList<T>> {
  late CntPagedCollection<T> _collection;
  int _loadedLots = 1;
  String? _lastVisibleKey;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _collection = CntPagedCollection<T>(
      items: widget.items,
      pageSize: widget.pageSize ?? CntPagedCollection.defaultPageSize,
      filterKey: widget.filterKey,
    );
    _scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant CntPagedList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filterKey != widget.filterKey ||
        oldWidget.items != widget.items ||
        oldWidget.pageSize != widget.pageSize) {
      _collection = _collection.replaceItems(
        widget.items,
        filterKey: widget.filterKey,
      );
      if (oldWidget.filterKey != widget.filterKey) {
        _loadedLots = 1;
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(0);
        }
      }
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 80) {
      _loadNextLot();
    }
  }

  void _notifyVisible(List<T> items) {
    final callback = widget.onVisibleItems;
    if (callback == null) return;
    final key =
        '${widget.filterKey}|${_collection.safePage}|$_loadedLots|${items.length}';
    if (_lastVisibleKey == key) return;
    _lastVisibleKey = key;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) callback(items);
    });
  }

  void _loadNextLot() {
    final visible = _collection.visibleLots(_loadedLots);
    if (visible.length >= _collection.total) return;
    setState(() => _loadedLots += 1);
  }

  @override
  Widget build(BuildContext context) {
    if (_collection.isEmpty) {
      return CntPagedEmptyState(
        message: widget.emptyMessage,
        onClearFilters: widget.onClearFilters,
      );
    }

    final resolvedSize =
        widget.pageSize ?? context.watch<PageSizeCubit?>()?.state ?? _localSize;
    if (_collection.pageSize != resolvedSize) {
      _collection = CntPagedCollection<T>(
        items: widget.items,
        pageSize: resolvedSize,
        filterKey: widget.filterKey,
      );
      _loadedLots = 1;
    }

    final width = MediaQuery.sizeOf(context).width;
    final usePager = width >= AppLayoutTokens.tabletMinWidth;
    if (usePager) {
      return _buildPaged(context, resolvedSize);
    }
    return _buildLazy(context);
  }

  int _localSize = CntPagedCollection.defaultPageSize;

  Widget _buildPaged(BuildContext context, int pageSize) {
    final items = _collection.pageItems;
    _notifyVisible(items);
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: widget.physics ?? const NeverScrollableScrollPhysics(),
          padding: widget.padding,
          itemCount: items.length,
          itemBuilder: (context, index) {
            final absoluteIndex =
                (_collection.safePage - 1) * _collection.pageSize + index;
            return CntDensityListRow(
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: double.infinity,
                  child: widget.itemBuilder(
                    context,
                    items[index],
                    absoluteIndex,
                  ),
                ),
              ),
            );
          },
        ),
        CntPager(
          page: _collection.safePage,
          totalPages: _collection.totalPages,
          totalItems: _collection.total,
          pageSize: pageSize,
          onPageSizeChanged: widget.pageSize != null
              ? null
              : (size) {
                  context.read<PageSizeCubit?>()?.setPageSize(size);
                  _localSize = size;
                  setState(() {
                    _collection = CntPagedCollection<T>(
                      items: widget.items,
                      pageSize: size,
                      filterKey: widget.filterKey,
                    );
                    _loadedLots = 1;
                  });
                },
          onPageChanged: (page) {
            setState(() => _collection = _collection.goToPage(page));
          },
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.hasBoundedHeight) {
          return SingleChildScrollView(child: column);
        }
        return column;
      },
    );
  }

  Widget _buildLazy(BuildContext context) {
    final items = _collection.visibleLots(_loadedLots);
    _notifyVisible(items);
    final hasMore = items.length < _collection.total;
    // An unscrollable inner list grows to its contents. Only the outer
    // viewport can tell us when the user actually reaches its end.
    final parent =
        widget.shrinkWrap && widget.physics is NeverScrollableScrollPhysics
        ? Scrollable.maybeOf(context, axis: Axis.vertical)
        : null;
    return ListView.builder(
      controller: _scrollController,
      shrinkWrap: widget.shrinkWrap,
      physics: widget.physics,
      padding: widget.padding,
      itemCount: items.length + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= items.length) {
          return _LazyLoadSentinel(parent: parent, onVisible: _loadNextLot);
        }
        return CntDensityListRow(
          child: Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: double.infinity,
              child: widget.itemBuilder(context, items[index], index),
            ),
          ),
        );
      },
    );
  }
}

/// Loads the next lot when the sentinel enters the viewport, including when
/// the list is shrink-wrapped inside an ancestor [Scrollable].
class _LazyLoadSentinel extends StatefulWidget {
  const _LazyLoadSentinel({required this.onVisible, required this.parent});
  final ScrollableState? parent;

  final VoidCallback onVisible;

  @override
  State<_LazyLoadSentinel> createState() => _LazyLoadSentinelState();
}

class _LazyLoadSentinelState extends State<_LazyLoadSentinel> {
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _listen();
  }

  @override
  void didUpdateWidget(_LazyLoadSentinel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _listen();
  }

  void _listen() {
    final next = (widget.parent ?? Scrollable.maybeOf(context))?.position;
    if (!identical(next, _position)) {
      _position?.removeListener(_check);
      _position = next;
      _position?.addListener(_check);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (!mounted || (widget.parent != null && !widget.parent!.mounted)) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final scrollable = widget.parent ?? Scrollable.maybeOf(context);
    if (scrollable == null) {
      widget.onVisible();
      return;
    }
    final viewport = scrollable.context.findRenderObject();
    if (viewport is! RenderBox || !viewport.hasSize) return;
    final offset = box.localToGlobal(Offset.zero, ancestor: viewport);
    if (offset.dy <= viewport.size.height + 80) {
      widget.onVisible();
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox(key: Key('cnt-lazy-sentinel'), height: 24);
  }
}
