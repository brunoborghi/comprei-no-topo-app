import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/pagination/cnt_paged_collection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/page_size_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_sticky_edges.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Density-aware list row. Compact and comfortable both keep the 44dp floor.
class _DensityRow extends StatelessWidget {
  const _DensityRow({required this.child});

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
  }) : compact = false,
       onPrevious = null,
       onNext = null;

  /// "2 de 5" entre duas setas, para painéis e celular.
  const CntPager.compact({
    super.key,
    required this.page,
    required this.totalPages,
    required this.onPageChanged,
  }) : compact = true,
       totalItems = 1,
       pageSize = null,
       onPageSizeChanged = null,
       onPrevious = null,
       onNext = null;

  /// "Página 2" entre duas setas, para a consulta que anda por cursor e não sabe
  /// quantas páginas há. Seta nula fica desabilitada.
  const CntPager.cursor({
    super.key,
    required this.page,
    required this.onPrevious,
    required this.onNext,
  }) : compact = true,
       totalPages = null,
       totalItems = 0,
       onPageChanged = null,
       pageSize = null,
       onPageSizeChanged = null;

  final bool compact;
  final int page;
  final int? totalPages;
  final int totalItems;
  final ValueChanged<int>? onPageChanged;
  final VoidCallback? onPrevious, onNext;
  final int? pageSize;
  final ValueChanged<int>? onPageSizeChanged;

  Widget _arrow({required bool back, required VoidCallback? onPressed}) =>
      CntIconButton(
        icon: back ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
        tooltip: back ? 'Página anterior' : 'Próxima página',
        size: CntControlSize.sm,
        onPressed: onPressed,
      );

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    final style = context.cntText.label.copyWith(
      color: c.textSecondary,
      fontFeatures: CntTheme.tabular,
    );
    final totalPages = this.totalPages;
    if (totalPages == null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _arrow(back: true, onPressed: onPrevious),
          Flexible(child: Text('Página $page', style: style)),
          _arrow(back: false, onPressed: onNext),
        ],
      );
    }
    if (totalPages <= 0 || totalItems <= 0) return const SizedBox.shrink();
    final go = onPageChanged!;
    final back = _arrow(
      back: true,
      onPressed: page > 1 ? () => go(page - 1) : null,
    );
    final forward = _arrow(
      back: false,
      onPressed: page < totalPages ? () => go(page + 1) : null,
    );
    if (compact) {
      if (totalPages == 1) return const SizedBox.shrink();
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          back,
          Flexible(
            child: Semantics(
              label: 'Página $page de $totalPages',
              excludeSemantics: true,
              child: Text('$page de $totalPages', style: style),
            ),
          ),
          forward,
        ],
      );
    }
    final sizes = PageSizeCubit.options;
    final adjustable =
        onPageSizeChanged != null &&
        sizes.contains(pageSize) &&
        totalItems > sizes.first;
    if (totalPages == 1 && !adjustable) return const SizedBox.shrink();
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(
        top: context.cntDensity.compact ? CntSpace.x1 : CntSpace.x2,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: CntSpace.x3,
        vertical: CntSpace.x1,
      ),
      decoration: CntShape.box(
        color: c.fieldWell,
        radius: CntRadius.panels,
        side: BorderSide(
          color: c.highContrast ? c.borderStrong : c.borderSubtle,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 640 * scale;
          final numbered = wide && totalPages < 1000;
          final info = Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: CntSpace.x3,
            children: [
              if (adjustable)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: Text('Itens por página', style: style)),
                    const SizedBox(width: CntSpace.x2),
                    CntFilterMenu<int>(
                      tooltip: 'Itens por página',
                      options: {for (final size in sizes) size: '$size'},
                      selected: pageSize!,
                      onSelected: (size) {
                        if (size != pageSize) onPageSizeChanged!(size);
                      },
                    ),
                  ],
                ),
              if (adjustable && wide)
                Container(
                  width: CntStroke.hairline,
                  height: CntSpace.x4,
                  color: c.borderSubtle,
                ),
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
                    back,
                    if (!numbered)
                      Text('Página $page de $totalPages', style: style)
                    else
                      for (final n in _visiblePages(page, totalPages))
                        n == null
                            ? SizedBox(
                                width: CntSize.controlSm,
                                child: Text(
                                  '…',
                                  textAlign: TextAlign.center,
                                  style: style,
                                ),
                              )
                            : _PageButton(
                                n,
                                current: n == page,
                                onTap: () => go(n),
                              ),
                    forward,
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Até sete páginas aparecem todas. Acima disso ficam a primeira, a última e as
/// vizinhas da atual, sempre com sete posições. Nulo é uma reticência.
List<int?> _visiblePages(int page, int total) {
  List<int> range(int from, int to) => [for (var i = from; i <= to; i++) i];
  if (total <= 7) return range(1, total);
  if (page <= 4) return [...range(1, 5), null, total];
  if (page >= total - 3) return [1, null, ...range(total - 4, total)];
  return [1, null, ...range(page - 1, page + 1), null, total];
}

class _PageButton extends StatelessWidget {
  const _PageButton(this.number, {required this.current, required this.onTap});

  final int number;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return MergeSemantics(
      child: Semantics(
        button: true,
        label: 'Página $number',
        child: CntPressable(
          selected: current,
          onTap: current ? null : onTap,
          haptic: CntHapticLevel.selection,
          borderRadius: CntRadius.controls,
          child: SizedBox(
            width: CntSize.touch,
            height: CntSize.touch,
            child: Center(
              child: Container(
                constraints: const BoxConstraints(
                  minWidth: CntSize.controlSm,
                  minHeight: CntSize.controlSm,
                ),
                padding: const EdgeInsets.symmetric(vertical: CntSpace.x2),
                decoration: current
                    ? CntShape.box(
                        color: c.primarySoft,
                        radius: CntRadius.controls,
                        side: c.highContrast
                            ? BorderSide(color: c.primary)
                            : BorderSide.none,
                      )
                    : null,
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    '$number',
                    style: context.cntText.labelStrong.copyWith(
                      color: current ? c.primary : c.textPrimary,
                      fontFeatures: CntTheme.tabular,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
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
    this.emptyMessage = 'Nenhum resultado',
    this.shrinkWrap = false,
    this.physics,
    this.padding,
    this.onVisibleItems,
    this.header,
    this.footer,
    this.loading = false,
    this.skeleton,
    this.error,
    this.onRetry,
  }) : assert(error == null || onRetry != null);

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

  /// Nomes das colunas, a partir de 768 px. Com mais de 12 linhas na página,
  /// fica à vista durante a rolagem, e [footer] também.
  final Widget? header;

  /// Linha de total, depois da última linha.
  final Widget? footer;

  /// Primeira carga. Com itens à vista, eles continuam na tela.
  final bool loading;

  /// Uma linha de esqueleto com a forma das colunas. Padrão: a de [CntRecord].
  final Widget? skeleton;

  /// O que não carregou, como em "Não foi possível carregar os proventos".
  final String? error;
  final VoidCallback? onRetry;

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
    if (_collection.isEmpty && widget.error != null) {
      return CntLoadFailure(subject: widget.error!, onRetry: widget.onRetry!);
    }
    final waiting = _collection.isEmpty && widget.loading;
    return CntPending(
      loading: waiting,
      label: 'Carregando a lista',
      placeholder: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (MediaQuery.sizeOf(context).width >= CntBreakpoint.tablet.min)
            ?widget.header,
          for (var i = 0; i < math.min(widget.pageSize ?? 6, 6); i++)
            widget.skeleton ?? const _SkeletonRecord(),
        ],
      ),
      child: waiting ? const SizedBox.shrink() : _loaded(context),
    );
  }

  Widget _loaded(BuildContext context) {
    if (_collection.isEmpty) {
      return CntEmptyState(
        size: CntStateSize.inline,
        kind: widget.onClearFilters == null
            ? CntEmptyKind.unavailable
            : CntEmptyKind.filtered,
        title: widget.emptyMessage,
        onAction: widget.onClearFilters,
      );
    }

    final resolvedSize =
        widget.pageSize ??
        context.select((PageSizeCubit? c) => c?.state) ??
        _localSize;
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
    final list = ListView.builder(
      shrinkWrap: true,
      // A lista não rola: o recorte só cortaria o realce das linhas.
      clipBehavior: Clip.none,
      physics: widget.physics ?? const NeverScrollableScrollPhysics(),
      padding: widget.padding,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final absoluteIndex =
            (_collection.safePage - 1) * _collection.pageSize + index;
        return _DensityRow(
          child: Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: double.infinity,
              child: widget.itemBuilder(context, items[index], absoluteIndex),
            ),
          ),
        );
      },
    );
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.header == null && widget.footer == null)
          list
        else
          CntStickyEdges(
            header: widget.header,
            body: list,
            footer: widget.footer,
            pinned: items.length > 12,
            background: context.cnt.card,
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
      // Sem rolagem própria, o recorte só cortaria o realce das linhas.
      clipBehavior: widget.physics is NeverScrollableScrollPhysics
          ? Clip.none
          : Clip.hardEdge,
      physics: widget.physics,
      padding: widget.padding,
      itemCount: items.length + (hasMore || widget.footer != null ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= items.length && !hasMore) return widget.footer;
        if (index >= items.length) {
          return _LazyLoadSentinel(parent: parent, onVisible: _loadNextLot);
        }
        return _DensityRow(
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

class _SkeletonRecord extends StatelessWidget {
  const _SkeletonRecord();

  @override
  Widget build(BuildContext context) => const _DensityRow(
    child: Row(
      spacing: CntSpace.x3,
      children: [
        SizedBox(width: CntSize.logoMd, child: CntBone(1, CntSize.logoMd)),
        Expanded(
          flex: 3,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x1_5,
            children: [CntBone(.3, CntSpace.x3), CntBone(.55, CntSpace.x3)],
          ),
        ),
        Expanded(child: CntBone(1, CntSpace.x4)),
      ],
    ),
  );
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
