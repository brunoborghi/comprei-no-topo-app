import 'package:comprei_no_topo_app/core/preferences/layout_rows.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:flutter_test/flutter_test.dart';

const _t = CntSpan.third, _h = CntSpan.half;
const _w = CntSpan.twoThirds, _f = CntSpan.full;

/// As linhas em colunas. Em [mine], os blocos de largura escolhida pela pessoa.
String _rows(
  List<CntSpan> spans, {
  Set<int> mine = const {},
  List<double> least = const [],
  double width = 1200,
  int columns = 12,
}) => packRows(
  [
    for (final (i, span) in spans.indexed)
      (id: '$i', span: span, minWidth: i < least.length ? least[i] : 0),
  ],
  exact: {for (final i in mine) '$i'},
  width: width,
  gap: 24,
  columns: columns,
).map((row) => row.map((cell) => cell.columns).join('+')).join(' / ');

void main() {
  test('dois terços sozinho na linha ocupa 8 de 12', () {
    expect(_rows([_w, _f], mine: {0}), '8 / 12');
    expect(_rows([_t], mine: {0}), '4');
  });

  test('na linha mista só a largura padrão absorve a sobra', () {
    expect(_rows([_t, _h], mine: {0}), '4+8');
    expect(_rows([_t, _h], mine: {1}), '6+6');
    expect(_rows([_t, _t, _t], mine: {1}), '4+4+4');
  });

  test('todos escolhidos: a sobra fica no fim da linha', () {
    expect(_rows([_t, _h], mine: {0, 1}), '4+6');
    expect(_rows([_h, _w], mine: {0, 1}), '6 / 8');
  });

  test('sem escolha, a linha fecha como antes', () {
    expect(_rows([_w]), '12');
    expect(_rows([_t, _h]), '5+7');
  });

  test('no tablet vale a escolha convertida', () {
    expect(_rows([_t, _f], mine: {0}, columns: 2), '6 / 12');
    expect(_rows([_w], mine: {0}, columns: 2), '12');
    expect(_rows([_t], mine: {0}, columns: 1), '12');
    expect(shownSpan(_t, 2), _h);
    expect(shownSpan(_w, 2), _f);
    expect(shownSpan(_h, 1), _f);
    expect(shownSpan(_w, 12), _w);
  });

  test('abaixo da menor largura desce, e sozinho ocupa a linha toda', () {
    expect(_rows([_h, _h], mine: {0, 1}, least: [600, 0]), '12 / 6');
    expect(_rows([_h, _h], mine: {0, 1}, least: [0, 600]), '6 / 12');
  });

  test('a sobra conta como vizinho: 8 sozinho mede o mesmo que em 8+4', () {
    expect(rowPeers([(id: 'a', columns: 8)]), 2);
    expect(rowPeers([(id: 'a', columns: 8), (id: 'b', columns: 4)]), 2);
    expect(rowPeers([(id: 'a', columns: 12)]), 1);
  });

  test('arranjo gravado antes da regra lê igual e é regravado igual', () {
    const specs = [
      BlockSpec(id: 'a', title: 'Alfa', spans: {_w, _f}),
      BlockSpec(id: 'b', title: 'Beta', span: _h, spans: {_h, _f}),
    ];
    const json = {
      'o': ['b', 'a'],
      's': {'a': 'two-thirds'},
      'a': <String>[],
    };
    final layout = resolveLayout(specs, const [
      'a',
      'b',
    ], ScreenLayout.fromJson(json));
    // Só o que diferia do padrão estava gravado: o resto segue automático.
    expect(layout.spans, {'a': _w});
    expect(layout.toJson(), json);
  });

  test('a largura igual à padrão também é uma escolha', () {
    const spec = BlockSpec(id: 'a', title: 'Alfa', span: _h, spans: {_h, _f});
    final standard = resolveLayout(const [spec], const ['a'], null);
    final mine = standard.withSpan(spec, _h);
    expect(mine.spans, {'a': _h});
    expect(storedLayout(mine, standard), mine);
    expect(resolveLayout(const [spec], const ['a'], mine), mine);
  });
}
