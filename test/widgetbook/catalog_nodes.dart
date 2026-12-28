import 'package:widgetbook/widgetbook.dart';

import '../../widgetbook/main.dart' as catalog;

typedef CatalogCase = ({
  List<String> folders,
  String component,
  WidgetbookUseCase entry,
});

/// Todos os casos do catálogo, na ordem do menu.
List<CatalogCase> catalogCases() {
  final found = <CatalogCase>[];
  void walk(List<WidgetbookNode> nodes, List<String> folders) {
    for (final node in nodes) {
      if (node is WidgetbookComponent) {
        for (final entry in node.useCases) {
          found.add((folders: folders, component: node.name, entry: entry));
        }
      } else {
        walk(node.children!, [...folders, node.name]);
      }
    }
  }

  walk(catalog.catalogDirectories, const []);
  return found;
}
