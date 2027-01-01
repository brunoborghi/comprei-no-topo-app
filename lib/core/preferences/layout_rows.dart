import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';

/// Um bloco a acomodar. [minWidth] é a menor largura útil com texto a 100%.
typedef PackItem = ({String id, CntSpan span, double minWidth});

/// Um bloco numa linha, em colunas da grade de 12.
typedef PackCell = ({String id, int columns});

const _grid = 12;
const _tabletMin = 768, _desktopMin = 1200;

/// Quantas colunas a janela oferece: 1 no celular, 2 metades no tablet e 12 a
/// partir de 1200 px. Com texto acima de 130% vale a regra do tablet, e acima de
/// 150%, uma coluna.
int layoutColumns(double window, double textScale) =>
    window < _tabletMin || textScale > 1.5
    ? 1
    : window < _desktopMin || textScale > 1.3
    ? 2
    : _grid;

/// A largura de [columns] colunas da grade de 12, com as calhas entre elas.
double columnWidth(int columns, {required double width, required double gap}) =>
    (width - gap * (_grid - 1)) / _grid * columns + gap * (columns - 1);

/// A largura de um bloco de [columns] colunas que divide a linha com outros, até
/// [peers]. Descontadas as calhas, a linha é repartida na proporção: 8+4 é 2:1.
double cellWidth(
  int columns, {
  required double width,
  required double gap,
  required int peers,
}) => (width - gap * (peers - 1)) * columns / _grid;

/// Acomoda os blocos em linhas de 12 colunas, na ordem de leitura. Uma linha que
/// soma menos cresce na proporção, e um bloco que ficaria mais estreito que o
/// mínimo manda o último da linha para a seguinte.
List<List<PackCell>> packRows(
  List<PackItem> items, {
  required double width,
  required double gap,
  int columns = _grid,
  double scale = 1,
}) {
  int wanted(CntSpan span) => switch (columns) {
    1 => _grid,
    2 => span.columns <= CntSpan.half.columns ? CntSpan.half.columns : _grid,
    _ => span.columns,
  };

  final rows = <List<PackCell>>[];
  var start = 0;
  while (start < items.length) {
    var end = start, used = 0;
    while (end < items.length && used + wanted(items[end].span) <= _grid) {
      used += wanted(items[end++].span);
    }
    while (true) {
      final row = items.sublist(start, end);
      final sizes = _grow([for (final item in row) wanted(item.span)]);
      final fits = [
        for (final (i, item) in row.indexed)
          // A folga absorve o arredondamento da conta da calha.
          cellWidth(sizes[i], width: width, gap: gap, peers: row.length) +
                  .01 >=
              item.minWidth * scale,
      ].every((fit) => fit);
      if (fits || row.length == 1) {
        rows.add([
          for (final (i, item) in row.indexed) (id: item.id, columns: sizes[i]),
        ]);
        start = end;
        break;
      }
      end--;
    }
  }
  return rows;
}

/// Leva a soma a 12 mantendo a proporção. O resto do arredondamento vai para
/// quem perdeu mais.
List<int> _grow(List<int> sizes) {
  final total = sizes.fold(0, (sum, size) => sum + size);
  final exact = [for (final size in sizes) size * _grid / total];
  final grown = [for (final size in exact) size.floor()];
  var left = _grid - grown.fold(0, (sum, size) => sum + size);
  final byLoss = [for (var i = 0; i < sizes.length; i++) i]
    ..sort((a, b) {
      final loss = (exact[b] - grown[b]).compareTo(exact[a] - grown[a]);
      return loss != 0 ? loss : a.compareTo(b);
    });
  for (final i in byLoss) {
    if (left-- <= 0) break;
    grown[i]++;
  }
  return grown;
}
