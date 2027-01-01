import 'package:comprei_no_topo_app/core/preferences/layout_rows.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:flutter_test/flutter_test.dart';

const _t = CntSpan.third, _h = CntSpan.half;
const _w = CntSpan.twoThirds, _f = CntSpan.full;

/// As linhas em colunas: `6+6 / 12`.
String _rows(
  List<CntSpan> spans, {
  List<double> least = const [],
  double width = 1200,
  int columns = 12,
  double scale = 1,
}) => packRows(
  [
    for (final (i, span) in spans.indexed)
      (id: '$i', span: span, minWidth: i < least.length ? least[i] : 0),
  ],
  width: width,
  gap: 24,
  columns: columns,
  scale: scale,
).map((row) => row.map((cell) => cell.columns).join('+')).join(' / ');

/// A área da página numa janela, com a barra lateral do app.
double _area(double window) =>
    window -
    switch (window) {
      >= 1440 => 252 + 64,
      >= 1200 => 252 + 48,
      >= 768 => 76 + 48,
      _ => 32,
    };

void main() {
  test('1. colunas por janela', () {
    expect(layoutColumns(390, 1), 1);
    expect(layoutColumns(767, 1), 1);
    expect(layoutColumns(768, 1), 2);
    expect(layoutColumns(1199, 1), 2);
    expect(layoutColumns(1200, 1), 12);
    // No tablet, terço vira meia e dois terços vira inteira.
    expect(_rows([_t, _h, _w, _t], columns: 2), '6+6 / 12 / 12');
    expect(_rows([_h, _h, _t], columns: 1), '12 / 12 / 12');
  });

  test('2. texto grande usa a regra do tablet e depois uma coluna', () {
    expect(layoutColumns(1440, 1.3), 12);
    expect(layoutColumns(1440, 1.31), 2);
    expect(layoutColumns(1440, 1.5), 2);
    expect(layoutColumns(1440, 1.51), 1);
    expect(layoutColumns(800, 2), 1);
  });

  test('3. fecha a linha quando o próximo não cabe em 12', () {
    expect(_rows([_t, _t, _t, _h, _h]), '4+4+4 / 6+6');
    expect(_rows([_w, _t, _f]), '8+4 / 12');
    expect(_rows([_h, _w, _t]), '12 / 8+4');
  });

  test('4. linha incompleta cresce na proporção', () {
    expect(_rows([_h]), '12');
    expect(_rows([_w]), '12');
    expect(_rows([_t, _t]), '6+6');
    expect(_rows([_t, _h]), '5+7');
    expect(_rows([_h, _t]), '7+5');
  });

  test('5. o que não cabe na menor largura desce', () {
    expect(_rows([_h, _h], least: [600, 0]), '12 / 12');
    expect(_rows([_h, _h], least: [0, 600]), '12 / 12');
    expect(_rows([_h, _h], least: [588, 588]), '6+6');
    // O que desceu continua a linha seguinte.
    expect(_rows([_h, _h, _h], least: [600, 0, 0]), '12 / 6+6');
    expect(_rows([_t, _t, _t], least: [0, 0, 500]), '6+6 / 12');
    // A menor largura cresce com o texto.
    expect(_rows([_h, _h], least: [500, 500], scale: 1.2), '12 / 12');
    // Sozinho, ocupa tudo mesmo que a área seja menor que o mínimo.
    expect(_rows([_h], least: [5000]), '12');
  });

  test('6. as larguras fecham a área, alinhadas à grade de 12', () {
    const width = 1200.0, gap = 24.0;
    double of(int n) => columnWidth(n, width: width, gap: gap);
    expect(of(12), width);
    expect(of(6) * 2 + gap, closeTo(width, .001));
    expect(of(4) * 3 + gap * 2, closeTo(width, .001));
    expect(of(8) + of(4) + gap, closeTo(width, .001));
    // O começo do último terço é o começo do 4 em 8+4.
    expect(of(4) * 2 + gap * 2, closeTo(of(8) + gap, .001));
  });

  test('Renda passiva e Risco ficam lado a lado só quando cabem', () {
    for (final (least, first) in [(840.0, 2048.0), (1072.0, 2512.0)]) {
      for (final window in [390.0, 768.0, 1200.0, 1440.0, 1920.0, 2560.0]) {
        for (final scale in [1.0, 1.3, 1.5, 2.0]) {
          final width = _area(window);
          final rows = _rows(
            [_h, _h],
            least: [least, least],
            width: width,
            columns: layoutColumns(window, scale),
            scale: scale,
          );
          final half = (width - 24) / 2;
          final beside = scale <= 1.5 && half >= least * scale;
          expect(
            rows,
            beside ? '6+6' : '12 / 12',
            reason: '$least em $window, texto $scale',
          );
          if (scale == 1 && beside) expect(window, greaterThan(first));
        }
      }
    }
  });

  test('os pares de hoje de Proventos, Risco e Extrato têm a mesma medida', () {
    // `Row` com flexes: o que sobra das calhas, na proporção.
    double of(double width, double gap, int columns, int peers) =>
        cellWidth(columns, width: width, gap: gap, peers: peers);
    for (final window in [1200.0, 1440.0, 1920.0, 2560.0]) {
      final width = _area(window);
      expect(of(width, 24, 8, 2), closeTo((width - 24) * 2 / 3, .001));
      expect(of(width, 24, 4, 2), closeTo((width - 24) / 3, .001));
      expect(of(width, 24, 6, 2), closeTo((width - 24) / 2, .001));
      expect(of(width, 24, 4, 3), closeTo((width - 48) / 3, .001));
    }
    // A metade é a mesma da grade de 12: o padrão da Visão geral não muda.
    for (final width in [900.0, 1124.0, 2244.0]) {
      expect(
        of(width, 32, 6, 2),
        closeTo(columnWidth(6, width: width, gap: 32), .001),
      );
    }
  });

  test('a menor largura vale para a medida que o bloco vai ter', () {
    // 8+4 em 1124 com calha de 24: 733,3 e 366,7.
    expect(_rows([_w, _t], width: 1124, least: [733, 366]), '8+4');
    expect(_rows([_w, _t], width: 1124, least: [734]), '12 / 12');
    expect(_rows([_w, _t], width: 1124, least: [0, 367]), '12 / 12');
  });

  test('nunca passa de 12 e nunca perde um bloco', () {
    for (final a in CntSpan.values) {
      for (final b in CntSpan.values) {
        for (final c in CntSpan.values) {
          for (final columns in [1, 2, 12]) {
            final rows = packRows(
              [
                for (final (i, span) in [a, b, c].indexed)
                  (id: '$i', span: span, minWidth: 300),
              ],
              width: 900,
              gap: 24,
              columns: columns,
            );
            expect(
              [
                for (final row in rows)
                  for (final cell in row) cell.id,
              ],
              ['0', '1', '2'],
            );
            for (final row in rows) {
              expect(row.fold(0, (sum, cell) => sum + cell.columns), 12);
            }
          }
        }
      }
    }
  });
}
