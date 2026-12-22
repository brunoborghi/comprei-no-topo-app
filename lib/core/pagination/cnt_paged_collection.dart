/// Client-side window over a filtered list. Desktop slices by [page];
/// mobile appends lots of [pageSize]. Changing [filterKey] resets to page 1.
final class CntPagedCollection<T> {
  const CntPagedCollection({
    required this.items,
    this.pageSize = defaultPageSize,
    this.page = 1,
    this.filterKey = '',
  });

  static const int defaultPageSize = 20;

  final List<T> items;
  final int pageSize;
  final int page;
  final String filterKey;

  int get total => items.length;

  int get totalPages {
    if (total == 0 || pageSize <= 0) return 0;
    return (total + pageSize - 1) ~/ pageSize;
  }

  int get safePage {
    if (totalPages == 0) return 1;
    if (page < 1) return 1;
    if (page > totalPages) return totalPages;
    return page;
  }

  bool get isEmpty => items.isEmpty;

  List<T> get pageItems {
    if (items.isEmpty) return const [];
    final start = (safePage - 1) * pageSize;
    if (start >= items.length) return const [];
    final end = start + pageSize > items.length
        ? items.length
        : start + pageSize;
    return items.sublist(start, end);
  }

  List<T> visibleLots(int lots) {
    if (items.isEmpty || lots <= 0) return const [];
    final count = lots * pageSize;
    if (count >= items.length) return List<T>.unmodifiable(items);
    return items.sublist(0, count);
  }

  bool get hasMoreLots => visibleLots(1).length < total && total > pageSize;

  CntPagedCollection<T> goToPage(int nextPage) {
    return CntPagedCollection<T>(
      items: items,
      pageSize: pageSize,
      page: nextPage,
      filterKey: filterKey,
    );
  }

  /// Replaces the filtered items. A new [filterKey] always resets to page 1.
  CntPagedCollection<T> replaceItems(List<T> nextItems, {String? filterKey}) {
    final nextKey = filterKey ?? this.filterKey;
    final reset = nextKey != this.filterKey;
    return CntPagedCollection<T>(
      items: nextItems,
      pageSize: pageSize,
      page: reset ? 1 : page,
      filterKey: nextKey,
    );
  }
}
