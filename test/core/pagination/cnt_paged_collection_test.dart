import 'package:comprei_no_topo_app/core/pagination/cnt_paged_collection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final items = List<int>.generate(47, (i) => i + 1);

  test('47 itens geram 3 páginas de lote 20', () {
    final collection = CntPagedCollection<int>(items: items);

    expect(collection.total, 47);
    expect(collection.totalPages, 3);
    expect(collection.pageItems, List<int>.generate(20, (i) => i + 1));

    final page2 = collection.goToPage(2);
    expect(page2.pageItems, List<int>.generate(20, (i) => i + 21));

    final page3 = collection.goToPage(3);
    expect(page3.pageItems, [41, 42, 43, 44, 45, 46, 47]);
  });

  test('troca de filtro reinicia para a primeira página', () {
    final page3 = CntPagedCollection<int>(
      items: items,
      page: 3,
      filterKey: 'todos',
    );

    final filtered = page3.replaceItems(
      items.where((n) => n.isEven).toList(),
      filterKey: 'pares',
    );

    expect(filtered.safePage, 1);
    expect(filtered.filterKey, 'pares');
    expect(filtered.pageItems.first, 2);
    expect(filtered.total, 23);
  });
}
