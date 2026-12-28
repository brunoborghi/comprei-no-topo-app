import 'dart:math' as math;
import 'dart:ui';

/// Uma posição a dispor. [id] desempata valores iguais, para a ordem não mudar
/// com a de chegada.
typedef TreemapEntry = ({String id, String group, double value});

/// Um retângulo do mapa, com as posições que ele representa, da maior para a
/// menor. São várias quando as pequenas foram somadas em "Outros".
typedef TreemapTile = ({
  String group,
  List<int> members,
  double value,
  Rect rect,
});

typedef TreemapGroup = ({String name, double value, Rect rect, bool labeled});

typedef TreemapLayout = ({List<TreemapGroup> groups, List<TreemapTile> tiles});

/// Divide [area] em retângulos de área proporcional a [values], o mais perto do
/// quadrado que a ordem permite (Bruls, Huizing e van Wijk). Devolve na ordem
/// de [values]. Valor nulo, negativo ou não finito recebe um retângulo vazio.
///
/// Passe do maior para o menor: a ordem é mantida, e é ela que dá estabilidade.
List<Rect> squarify(List<double> values, Rect area) {
  double part(double value) => value.isFinite && value > 0 ? value : 0;
  final total = values.fold(0.0, (sum, value) => sum + part(value));
  final out = List.filled(values.length, area.topLeft & Size.zero);
  if (total <= 0 || area.isEmpty) return out;
  final scale = area.width * area.height / total;
  final items = [
    for (final (i, value) in values.indexed)
      if (part(value) > 0) (at: i, size: value * scale),
  ];

  var rest = area;
  var from = 0;
  while (from < items.length) {
    final side = math.min(rest.width, rest.height);
    // A pior proporção da faixa, dados a soma, o maior e o menor.
    double worst(double sum, double big, double small) => math.max(
      side * side * big / (sum * sum),
      sum * sum / (side * side * small),
    );
    var sum = items[from].size, big = sum, small = sum;
    var to = from + 1;
    while (to < items.length) {
      final next = items[to].size;
      final wider = (sum + next, math.max(big, next), math.min(small, next));
      if (worst(wider.$1, wider.$2, wider.$3) > worst(sum, big, small)) break;
      (sum, big, small) = wider;
      to++;
    }

    final wide = rest.width >= rest.height;
    // A última faixa vai até a borda: a soma dos arredondamentos não abre vão.
    final thickness = to == items.length
        ? math.max(rest.width, rest.height)
        : sum / side;
    var offset = 0.0;
    for (final item in items.sublist(from, to)) {
      final length = item.size / sum * side;
      out[item.at] = wide
          ? Rect.fromLTWH(rest.left, rest.top + offset, thickness, length)
          : Rect.fromLTWH(rest.left + offset, rest.top, length, thickness);
      offset += length;
    }
    rest = wide
        ? Rect.fromLTRB(
            math.min(rest.left + thickness, rest.right),
            rest.top,
            rest.right,
            rest.bottom,
          )
        : Rect.fromLTRB(
            rest.left,
            math.min(rest.top + thickness, rest.bottom),
            rest.right,
            rest.bottom,
          );
    from = to;
  }
  return out;
}

/// Grupos e posições em ordem de valor, com [groupGap] entre grupos e [tileGap]
/// entre posições. A área do grupo, com o nome dentro, é proporcional ao valor.
///
/// O que ficaria menor que [minTile] num dos lados é somado, do menor para o
/// maior, até as outras caberem. [labelHeight] é o lugar do nome no topo do grupo,
/// só nos que têm [labelWidth] e o triplo da altura.
TreemapLayout treemapLayout(
  List<TreemapEntry> entries,
  Size size, {
  double tileGap = 0,
  double groupGap = 0,
  double minTile = 0,
  double labelHeight = 0,
  double labelWidth = 0,
}) {
  final byGroup = <String, List<int>>{};
  for (final (i, entry) in entries.indexed) {
    if (entry.value.isFinite && entry.value > 0) {
      (byGroup[entry.group] ??= []).add(i);
    }
  }
  if (byGroup.isEmpty || size.isEmpty) {
    return (groups: const [], tiles: const []);
  }

  int larger(double a, String nameA, double b, String nameB) {
    final order = b.compareTo(a);
    return order != 0 ? order : nameA.compareTo(nameB);
  }

  double sum(Iterable<int> members) =>
      members.fold(0.0, (total, i) => total + entries[i].value);
  final groups = [
    for (final MapEntry(key: name, value: members) in byGroup.entries)
      (
        name: name,
        value: sum(members),
        members: members
          ..sort(
            (a, b) => larger(
              entries[a].value,
              entries[a].id,
              entries[b].value,
              entries[b].id,
            ),
          ),
      ),
  ]..sort((a, b) => larger(a.value, a.name, b.value, b.name));

  // O vão é tirado dos dois lados. A área começa maior para a borda de fora
  // continuar encostada.
  final rects = squarify([
    for (final group in groups) group.value,
  ], (Offset.zero & size).inflate(groupGap / 2));
  final placed = <TreemapGroup>[];
  final tiles = <TreemapTile>[];
  for (final (at, group) in groups.indexed) {
    final rect = _shrink(rects[at], groupGap / 2);
    final labeled =
        labelHeight > 0 &&
        rect.width >= labelWidth &&
        rect.height >= labelHeight * 3;
    placed.add((
      name: group.name,
      value: group.value,
      rect: rect,
      labeled: labeled,
    ));
    final inside = Rect.fromLTRB(
      rect.left,
      rect.top + (labeled ? labelHeight : 0),
      rect.right,
      rect.bottom,
    ).inflate(tileGap / 2);
    tiles.addAll(
      _tiles(group.name, group.members, entries, inside, tileGap, minTile),
    );
  }
  return (groups: placed, tiles: tiles);
}

List<TreemapTile> _tiles(
  String group,
  List<int> members,
  List<TreemapEntry> entries,
  Rect area,
  double gap,
  double minTile,
) {
  for (var folded = 0; ; folded = math.max(2, folded + 1)) {
    final keep = math.max(0, members.length - folded);
    final parts = [
      for (final i in members.take(keep)) [i],
      if (keep < members.length) members.sublist(keep),
    ];
    final values = [
      for (final part in parts)
        part.fold(0.0, (total, i) => total + entries[i].value),
    ];
    // A soma pode passar de uma posição isolada e muda de lugar com ela.
    final order = [for (var i = 0; i < parts.length; i++) i]
      ..sort((a, b) {
        final byValue = values[b].compareTo(values[a]);
        return byValue != 0 ? byValue : a.compareTo(b);
      });
    final rects = squarify([for (final i in order) values[i]], area);
    final tiles = [
      for (final (at, i) in order.indexed)
        (
          group: group,
          members: parts[i],
          value: values[i],
          rect: _shrink(rects[at], gap / 2),
        ),
    ];
    final small = tiles
        .where((t) => t.members.length == 1 && t.rect.shortestSide < minTile)
        .length;
    // Uma posição pequena sozinha fica como está: somá-la a outra esconderia
    // uma que cabe. "Outros" também pode ficar menor que o mínimo.
    if (keep == 0 || small == 0 || folded + small < 2) {
      return tiles;
    }
  }
}

/// Encolhe sem inverter os lados do que é menor que o vão.
Rect _shrink(Rect rect, double by) => Rect.fromCenter(
  center: rect.center,
  width: math.max(0, rect.width - by * 2),
  height: math.max(0, rect.height - by * 2),
);
