import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_board.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _third = CntSpan.third, _half = CntSpan.half;
const _twoThirds = CntSpan.twoThirds, _full = CntSpan.full;
const _windows = [390.0, 768.0, 1200.0, 1440.0, 1920.0, 2560.0];
const _scales = [1.0, 1.3, 1.5, 2.0];
const _heights = [180.0, 260.0, 140.0, 220.0, 160.0];

/// A área da página numa janela, com a barra lateral do app.
double _area(double window) =>
    window -
    switch (window) {
      >= 1440 => 252 + 64,
      >= 1200 => 252 + 48,
      >= 768 => 76 + 48,
      _ => 32,
    };

Widget _block(int i) =>
    SizedBox(key: ValueKey('bloco $i'), height: _heights[i]);

Future<List<Rect>> _rects(
  WidgetTester tester,
  Widget child, {
  required double window,
  required double scale,
  required int count,
}) async {
  tester.view
    ..physicalSize = Size(window, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: CntTheme.dark(),
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: page!,
      ),
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: _area(window), child: child),
      ),
    ),
  );
  return [
    for (var i = 0; i < count; i++)
      tester.getRect(find.byKey(ValueKey('bloco $i'))),
  ];
}

/// O quadro com os blocos no padrão da tela.
Widget _board(
  List<CntSpan> spans, {
  CntArrangeGrid? grid,
  Set<int> side = const {},
}) {
  final specs = [
    for (final (i, span) in spans.indexed)
      BlockSpec(
        id: '$i',
        title: '$i',
        span: span,
        region: side.contains(i) ? BlockRegion.side : BlockRegion.main,
      ),
  ];
  return CntArrangeBoard(
    specs: specs,
    layout: resolveLayout(specs, [for (final spec in specs) spec.id], null),
    grid: grid,
    blocks: {for (var i = 0; i < specs.length; i++) '$i': _block(i)},
    onChanged: (_) {},
  );
}

Widget _stack(List<Widget> children, {double gap = CntSpace.x8}) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: gap,
  children: children,
);

Widget _row(List<int> flexes, List<int> blocks) => CntEqualHeightRow(
  gap: CntSpace.x6,
  flexes: flexes,
  children: [for (final i in blocks) _block(i)],
);

/// Roda [today] e [board] nas seis larguras e nos quatro tamanhos de texto.
void _same(
  String name, {
  required int count,
  required Widget Function(double area, double scale) today,
  required Widget Function(double area, double scale) board,
}) => testWidgets(name, (tester) async {
  for (final window in _windows) {
    for (final scale in _scales) {
      final area = _area(window);
      Future<List<Rect>> of(Widget child) =>
          _rects(tester, child, window: window, scale: scale, count: count);
      final before = await of(today(area, scale));
      final after = await of(board(area, scale));
      for (var i = 0; i < count; i++) {
        final reason = 'bloco $i em $window, texto $scale';
        expect(after[i].left, closeTo(before[i].left, .02), reason: reason);
        expect(after[i].top, closeTo(before[i].top, .02), reason: reason);
        expect(after[i].width, closeTo(before[i].width, .02), reason: reason);
        expect(after[i].height, closeTo(before[i].height, .02), reason: reason);
      }
    }
  }
});

void main() {
  // Mensais, anuais, classes, pagadores e conferência: uma coluna, 12 / 8+4 /
  // 12, e 6+6 / 4+8 na área em que a tabela de pagadores cabe inteira.
  _same(
    'Proventos: os pares 8:4, 4:8 e 6:6 de hoje',
    count: 5,
    today: (area, scale) => switch (area / scale) {
      >= 1560 => _stack([
        _row([6, 6], [0, 1]),
        _row([4, 8], [2, 3]),
        _block(4),
      ]),
      >= 1040 => _stack([
        _block(0),
        _row([8, 4], [1, 2]),
        _block(3),
        _block(4),
      ]),
      _ => _stack([for (var i = 0; i < 5; i++) _block(i)]),
    },
    board: (area, scale) {
      const grid = CntArrangeGrid(gap: CntSpace.x6, columns: 12);
      return switch (area / scale) {
        >= 1560 => _board([
          _half,
          _half,
          _third,
          _twoThirds,
          _full,
        ], grid: grid),
        >= 1040 => _board([
          _full,
          _twoThirds,
          _third,
          _full,
          _full,
        ], grid: grid),
        _ => _board([
          _full,
          _full,
          _full,
          _full,
          _full,
        ], grid: const CntArrangeGrid(gap: CntSpace.x6)),
      };
    },
  );

  // Cinco cards iguais, em uma, duas ou três colunas. Em 2560 px com texto a
  // 200% são duas.
  _same(
    'Risco: as colunas de hoje, também com texto ampliado',
    count: 4,
    today: (_, scale) => CntFlowGrid(
      minItemWidth: 438,
      maxColumns: 3,
      rowGap: CntSpace.x8,
      fillLastRow: true,
      children: [for (var i = 0; i < 4; i++) _block(i)],
    ),
    board: (area, scale) {
      final columns = CntFlowGrid.columnsFor(
        area,
        minItemWidth: 438 * scale,
        maxColumns: 3,
      );
      return _board(
        List.filled(4, columns == 3 ? _third : _half),
        grid: CntArrangeGrid(
          gap: CntSpace.x6,
          columns: const {1: 1, 2: 2, 3: 12}[columns],
        ),
      );
    },
  );

  // Constância e hábitos à esquerda, o cofre na coluna. A coluna depende da
  // área e do texto, e não da janela.
  double side(double area, double scale) {
    final room = area / scale;
    return room < 1216
        ? 0
        : (room - 896).clamp(
                CntPageScaffold.asideMin,
                CntPageScaffold.asideMax,
              ) *
              scale;
  }

  _same(
    'Hábitos: calha de 16 e coluna lateral pela área',
    count: 3,
    today: (area, scale) {
      final width = side(area, scale);
      final main = _stack([_block(0), _block(1)], gap: CntSpace.x4);
      return width == 0
          ? _stack([main, _block(2)], gap: CntSpace.x4)
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x4,
              children: [
                Expanded(child: main),
                SizedBox(width: width, child: _block(2)),
              ],
            );
    },
    board: (area, scale) => _board(
      [_full, _full, _full],
      side: {2},
      grid: CntArrangeGrid(
        gap: CntSpace.x4,
        rowGap: CntSpace.x4,
        side: side(area, scale),
      ),
    ),
  );

  testWidgets('sem coluna agora, a região gravada continua', (tester) async {
    const specs = [
      BlockSpec(id: 'a', title: 'A'),
      BlockSpec(id: 'b', title: 'B', sideable: true),
    ];
    final stored = ScreenLayout(order: const ['a', 'b'], side: const {'b'});
    final layout = resolveLayout(specs, const ['a', 'b'], stored);
    Widget board(double side) => CntArrangeBoard(
      specs: specs,
      layout: layout,
      grid: CntArrangeGrid(side: side),
      blocks: {'a': _block(0), 'b': _block(1)},
      onChanged: (_) => fail('a largura não muda o arranjo'),
    );
    Future<List<Rect>> at(double side) =>
        _rects(tester, board(side), window: 1440, scale: 1, count: 2);
    final flow = await at(0);
    expect(flow[1].top, greaterThan(flow[0].bottom));
    final beside = await at(350);
    expect(beside[1].top, beside[0].top);
    expect(beside[1].width, 350);
  });

  // O padrão da Visão geral: dois gráficos em 6+6 e o resto inteiro.
  testWidgets('sem grade própria, a metade e as calhas são as de antes', (
    tester,
  ) async {
    for (final window in _windows) {
      for (final scale in _scales) {
        final rects = await _rects(
          tester,
          _board([_half, _half, _full]),
          window: window,
          scale: scale,
          count: 3,
        );
        final area = _area(window);
        final beside = window >= 768 && scale <= 1.5;
        final reason = '$window, texto $scale';
        expect(
          rects[0].width,
          closeTo(beside ? (area - CntSpace.x8) / 2 : area, .02),
          reason: reason,
        );
        expect(
          rects[2].top,
          beside
              ? math.max(_heights[0], _heights[1]) + CntSpace.x8
              : _heights[0] + _heights[1] + CntSpace.x8 * 2,
          reason: reason,
        );
      }
    }
  });
}
