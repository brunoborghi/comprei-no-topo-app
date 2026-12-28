import 'dart:math' as math;
import 'dart:ui';

import 'package:comprei_no_topo_app/core/utils/cnt_treemap_layout.dart';
import 'package:flutter_test/flutter_test.dart';

double _area(Rect rect) => rect.width * rect.height;

void main() {
  const box = Rect.fromLTWH(10, 20, 600, 400);
  const values = [6.0, 6.0, 4.0, 3.0, 2.0, 2.0, 1.0];

  group('squarify', () {
    test('a área é proporcional, cobre tudo e não se sobrepõe', () {
      for (final set in [
        values,
        [for (var i = 250; i > 0; i--) i * i * 1.0],
        [1e9, 1.0, .01],
      ]) {
        final rects = squarify(set, box);
        final total = set.reduce((a, b) => a + b);
        for (final (i, rect) in rects.indexed) {
          expect(_area(rect), closeTo(set[i] / total * _area(box), .01));
          expect(rect.left, greaterThanOrEqualTo(box.left - 1e-6));
          expect(rect.top, greaterThanOrEqualTo(box.top - 1e-6));
          expect(rect.right, lessThanOrEqualTo(box.right + 1e-6));
          expect(rect.bottom, lessThanOrEqualTo(box.bottom + 1e-6));
          for (final other in rects.skip(i + 1)) {
            expect(rect.deflate(1e-6).overlaps(other), isFalse);
          }
        }
        expect(rects.map(_area).reduce((a, b) => a + b), closeTo(240000, .1));
      }
    });

    test('fica perto do quadrado', () {
      // O exemplo do artigo: em 6 por 4, a pior proporção é 25/9.
      for (final rect in squarify(values, const Rect.fromLTWH(0, 0, 6, 4))) {
        final ratio = rect.longestSide / rect.shortestSide;
        expect(ratio, lessThanOrEqualTo(25 / 9 + 1e-9));
      }
    });

    test('valor inválido fica vazio sem deslocar os outros', () {
      final rects = squarify([3, 0, double.nan, -2, 1], box);
      expect(rects.sublist(1, 4).every((r) => r.isEmpty), isTrue);
      expect(_area(rects.first), closeTo(_area(box) * .75, .01));
      expect(squarify([0, -1], box).every((r) => r.isEmpty), isTrue);
      expect(squarify([], box), isEmpty);
      expect(squarify([1], Rect.zero).single.isEmpty, isTrue);
    });
  });

  group('treemapLayout', () {
    const entries = <TreemapEntry>[
      (id: 'A', group: 'x', value: 400),
      (id: 'B', group: 'x', value: 300),
      (id: 'C', group: 'x', value: 100),
      (id: 'D', group: 'y', value: 300),
      (id: 'E', group: 'y', value: 100),
      (id: 'F', group: 'z', value: 100),
      (id: 'G', group: 'z', value: 100),
    ];
    const size = Size(700, 320);
    TreemapLayout place(List<TreemapEntry> of, {double min = 0}) =>
        treemapLayout(
          of,
          size,
          tileGap: 2,
          groupGap: 6,
          minTile: min,
          labelHeight: 20,
          labelWidth: 56,
        );
    Map<String, Rect> byId(List<TreemapEntry> of, TreemapLayout layout) => {
      for (final tile in layout.tiles)
        tile.members.map((i) => of[i].id).join('+'): tile.rect,
    };

    test('sem vão e sem nome, cada área é o peso na carteira', () {
      final layout = treemapLayout(entries, size);
      for (final tile in layout.tiles) {
        expect(
          _area(tile.rect),
          closeTo(tile.value / 1400 * size.width * size.height, .01),
        );
      }
    });

    test('grupos a 6 px, posições a 2 px e tudo encostado na borda', () {
      final layout = place(entries);
      final groups = layout.groups;
      expect(groups.first.rect.topLeft, Offset.zero);
      for (final (i, a) in groups.indexed) {
        for (final b in groups.skip(i + 1)) {
          expect(a.rect.inflate(5.99).overlaps(b.rect), isFalse);
        }
        final own = layout.tiles.where((t) => t.group == a.name).toList();
        expect(a.labeled, isTrue);
        for (final (j, tile) in own.indexed) {
          expect(tile.rect.top, greaterThanOrEqualTo(a.rect.top + 19.99));
          expect(tile.rect.right, lessThanOrEqualTo(a.rect.right + .01));
          for (final other in own.skip(j + 1)) {
            expect(tile.rect.inflate(1.99).overlaps(other.rect), isFalse);
          }
        }
      }
    });

    test('a ordem de chegada não muda o desenho, nem com empate', () {
      final wanted = byId(entries, place(entries));
      for (var seed = 0; seed < 20; seed++) {
        final mixed = [...entries]..shuffle(math.Random(seed));
        expect(byId(mixed, place(mixed)), wanted);
      }
    });

    test('a oscilação de um dia mal move as posições', () {
      final before = byId(entries, place(entries));
      final next = [
        for (final (i, e) in entries.indexed)
          (
            id: e.id,
            group: e.group,
            // Até 0,5%, sem trocar a ordem. Quase empatadas podem trocar.
            value: e.value * (1 + (i.isEven ? .002 : .005)),
          ),
      ];
      final after = byId(next, place(next));
      for (final id in before.keys) {
        expect(
          (before[id]!.center - after[id]!.center).distance,
          lessThan(5),
          reason: id,
        );
      }
    });

    test('as pequenas viram uma só, sem levar as que cabem', () {
      final many = [
        ...entries,
        for (var i = 0; i < 6; i++) (id: 's$i', group: 'x', value: .5),
      ];
      final layout = place(many, min: 24);
      final folded = layout.tiles.where((t) => t.members.length > 1).single;
      expect(folded.group, 'x');
      expect(
        folded.members.map((i) => many[i].id),
        everyElement(contains('s')),
      );
      expect(folded.value, 3);
      expect(
        layout.tiles.expand((t) => t.members).toSet(),
        hasLength(many.length),
      );
      for (final tile in layout.tiles.where((t) => t.members.length == 1)) {
        expect(tile.rect.shortestSide, greaterThanOrEqualTo(24));
      }
    });

    test('uma pequena sozinha continua com o próprio nome', () {
      final layout = place([
        ...entries,
        (id: 's', group: 'x', value: .5),
      ], min: 24);
      expect(layout.tiles.every((t) => t.members.length == 1), isTrue);
    });

    test('vazio, sem área e só com valores inválidos', () {
      expect(place(const []).tiles, isEmpty);
      expect(treemapLayout(entries, Size.zero).tiles, isEmpty);
      expect(place(const [(id: 'A', group: 'x', value: 0)]).groups, isEmpty);
    });
  });
}
