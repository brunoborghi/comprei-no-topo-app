import 'package:comprei_no_topo_app/core/pagination/cnt_paged_collection.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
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
  });

  final int page;
  final int totalPages;
  final int totalItems;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 0 || totalItems <= 0) {
      return const SizedBox.shrink();
    }

    final c = context.cnt;
    final t = context.cntText;
    final canPrev = page > 1;
    final canNext = page < totalPages;

    final density = context.cntDensity;
    return Padding(
      padding: EdgeInsets.only(top: density.compact ? 8 : 12),
      child: Row(
        children: [
          Text('$totalItems itens', style: t.micro),
          const Spacer(),
          _PagerButton(
            icon: LucideIcons.chevronLeft,
            enabled: canPrev,
            tooltip: 'Página anterior',
            onTap: canPrev ? () => onPageChanged(page - 1) : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'Página $page de $totalPages',
              style: t.tableValue.copyWith(color: c.textPrimary),
            ),
          ),
          for (final n in _visiblePages(page, totalPages))
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Semantics(
                button: true,
                selected: n == page,
                label: 'Página $n',
                child: CntPressable(
                  onTap: n == page ? null : () => onPageChanged(n),
                  enabled: n != page,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: n == page ? c.primarySoft : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: n == page ? c.primary : c.borderSubtle,
                      ),
                    ),
                    child: Text(
                      '$n',
                      style: t.tableValue.copyWith(
                        color: n == page ? c.primary : c.textPrimary,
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
          borderRadius: BorderRadius.circular(AppLayoutTokens.radiusMd),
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
    this.pageSize = CntPagedCollection.defaultPageSize,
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
  final int pageSize;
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
      pageSize: widget.pageSize,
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

    final width = MediaQuery.sizeOf(context).width;
    final usePager = width >= AppLayoutTokens.tabletMinWidth;
    if (usePager) {
      return _buildPaged(context);
    }
    return _buildLazy(context);
  }

  Widget _buildPaged(BuildContext context) {
    final items = _collection.pageItems;
    _notifyVisible(items);
    return Column(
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
              child: widget.itemBuilder(context, items[index], absoluteIndex),
            );
          },
        ),
        CntPager(
          page: _collection.safePage,
          totalPages: _collection.totalPages,
          totalItems: _collection.total,
          onPageChanged: (page) {
            setState(() => _collection = _collection.goToPage(page));
          },
        ),
      ],
    );
  }

  Widget _buildLazy(BuildContext context) {
    final items = _collection.visibleLots(_loadedLots);
    _notifyVisible(items);
    final hasMore = items.length < _collection.total;
    return ListView.builder(
      controller: _scrollController,
      shrinkWrap: widget.shrinkWrap,
      physics: widget.physics,
      padding: widget.padding,
      itemCount: items.length + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= items.length) {
          return _LazyLoadSentinel(onVisible: _loadNextLot);
        }
        return CntDensityListRow(
          child: widget.itemBuilder(context, items[index], index),
        );
      },
    );
  }
}

/// Loads the next lot when the sentinel enters the viewport, including when
/// the list is shrink-wrapped inside an ancestor [Scrollable].
class _LazyLoadSentinel extends StatefulWidget {
  const _LazyLoadSentinel({required this.onVisible});

  final VoidCallback onVisible;

  @override
  State<_LazyLoadSentinel> createState() => _LazyLoadSentinelState();
}

class _LazyLoadSentinelState extends State<_LazyLoadSentinel> {
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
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
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final scrollable = Scrollable.maybeOf(context);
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
