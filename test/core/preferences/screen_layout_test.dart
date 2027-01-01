import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:flutter_test/flutter_test.dart';

BlockSpec _spec(
  String id, {
  CntSpan span = CntSpan.full,
  Set<CntSpan>? spans,
  bool hideable = true,
  BlockRegion region = BlockRegion.main,
  bool sideable = false,
}) => BlockSpec(
  id: id,
  title: id.toUpperCase(),
  span: span,
  spans: spans ?? {span},
  hideable: hideable,
  region: region,
  sideable: sideable,
);

final _specs = [
  _spec('a'),
  _spec('b', span: CntSpan.half, spans: {CntSpan.half, CntSpan.full}),
  _spec('c', hideable: false),
  _spec('d', region: BlockRegion.side, sideable: true),
];
const _order = ['a', 'b', 'c', 'd'];

ScreenLayout _resolve(ScreenLayout? stored) =>
    resolveLayout(_specs, _order, stored);

void main() {
  group('resolve', () {
    test('1. sem arranjo, devolve o padrão', () {
      final layout = _resolve(null);
      expect(layout.order, _order);
      expect(layout.hidden, isEmpty);
      expect(layout.spans, isEmpty);
      expect(layout.side, {'d'});
    });

    test('2. id que não existe mais é descartado', () {
      final layout = _resolve(
        ScreenLayout(
          order: const ['velho', 'c', 'a', 'b', 'd'],
          hidden: const {'velho', 'a'},
          spans: const {'velho': CntSpan.half},
          side: const {'velho'},
        ),
      );
      expect(layout.order, ['c', 'a', 'b', 'd']);
      expect(layout.hidden, {'a'});
      expect(layout.spans, isEmpty);
      expect(layout.side, isEmpty);
    });

    test('2. id repetido vale uma vez', () {
      final layout = _resolve(
        ScreenLayout(order: const ['b', 'a', 'b', 'c', 'd']),
      );
      expect(layout.order, ['b', 'a', 'c', 'd']);
    });

    test('3. bloco novo entra depois do vizinho anterior do padrão', () {
      expect(_resolve(ScreenLayout(order: const ['d', 'b', 'a'])).order, [
        'd',
        'b',
        'c',
        'a',
      ]);
      // Dois novos seguidos mantêm a ordem do padrão.
      expect(_resolve(ScreenLayout(order: const ['d', 'a'])).order, [
        'd',
        'a',
        'b',
        'c',
      ]);
    });

    test('3. sem vizinho anterior presente, entra no início', () {
      expect(_resolve(ScreenLayout(order: const ['d', 'c', 'b'])).order, [
        'a',
        'd',
        'c',
        'b',
      ]);
    });

    test('3. bloco novo fica na região padrão dele', () {
      final layout = _resolve(
        ScreenLayout(order: const ['a', 'b', 'c'], side: const {}),
      );
      expect(layout.side, {'d'});
    });

    test('4. oculto que não pode ser oculto volta', () {
      expect(
        _resolve(ScreenLayout(order: _order, hidden: const {'a', 'c'})).hidden,
        {'a'},
      );
    });

    test('5. largura fora das permitidas volta à padrão', () {
      final layout = _resolve(
        ScreenLayout(
          order: _order,
          spans: const {'a': CntSpan.half, 'b': CntSpan.full},
        ),
      );
      expect(layout.spans, {'b': CntSpan.full});
    });

    test('5. a largura escolhida igual à padrão é guardada', () {
      final layout = _resolve(
        ScreenLayout(order: _order, spans: const {'b': CntSpan.half}),
      );
      expect(layout.spans, {'b': CntSpan.half});
    });

    test('6. a coluna lateral só aceita quem pode ir para ela', () {
      final layout = _resolve(
        ScreenLayout(order: _order, side: const {'a', 'd'}),
      );
      expect(layout.side, {'d'});
      expect(
        _resolve(ScreenLayout(order: _order, side: const {})).side,
        isEmpty,
      );
    });

    test('7. bloco ausente some da tela e mantém a posição gravada', () {
      final layout = _resolve(
        ScreenLayout(
          order: const ['c', 'b', 'a', 'd'],
          hidden: const {'b', 'a'},
        ),
      );
      const present = {'a', 'c', 'd'};
      expect(layout.visible(present), ['c', 'd']);
      expect(layout.hiddenIn(present), ['a']);
      expect(layout.order, ['c', 'b', 'a', 'd']);
      // Mover outro bloco não tira o ausente do lugar.
      final moved = layout.show('a').moveBefore('d', 'c', present);
      expect(moved.order, ['d', 'c', 'b', 'a']);
    });

    test('8. igual ao padrão é ausência', () {
      final standard = _resolve(null);
      expect(storedLayout(standard, standard), isNull);
      final moved = standard.moveBefore('c', 'a', _order.toSet());
      expect(storedLayout(moved, standard), isNotNull);
      final back = moved.moveBefore('c', 'd', _order.toSet());
      expect(storedLayout(back, standard), isNull);
    });
  });

  group('mudanças', () {
    final all = _order.toSet();

    test('mover para cima e para baixo pula ocultos e ausentes', () {
      final layout = _resolve(null).hide('b');
      expect(layout.moveBy('c', -1, all).order, ['c', 'a', 'b', 'd']);
      expect(layout.moveBy('a', 1, all).order, ['b', 'c', 'a', 'd']);
      expect(layout.moveBy('a', -1, all), layout);
    });

    test('numa coluna só, a região não separa a ordem', () {
      final layout = _resolve(null).toRegion('c', BlockRegion.side);
      expect(layout.moveBy('c', -1, all), layout);
      expect(layout.moveBy('c', -1, all, sided: false).order, [
        'a',
        'c',
        'b',
        'd',
      ]);
    });

    test('mover para o fim', () {
      expect(_resolve(null).moveBefore('a', null, all).order, [
        'b',
        'c',
        'd',
        'a',
      ]);
    });

    test('largura guarda o que a pessoa escolheu', () {
      final layout = _resolve(null);
      final wide = layout.withSpan(_specs[1], CntSpan.full);
      expect(wide.spans, {'b': CntSpan.full});
      expect(wide.withSpan(_specs[1], CntSpan.half).spans, {'b': CntSpan.half});
    });

    test('os blocos da visão prevalecem sobre a lista comum', () {
      final surface = CntArrangeSurface(
        id: 'tela',
        title: 'Tela',
        specs: _specs,
        defaults: (_, _) => _order,
        specsBy: (lens, _) => [
          for (final spec in _specs)
            if (lens == CntLens.price && spec.id == 'b')
              const BlockSpec(id: 'b', title: 'Beta')
            else
              spec,
        ],
        byLens: true,
      );
      const phone = CntLayoutForm.phone;
      expect(surface.specsFor(CntLens.price, phone)[1].span, CntSpan.full);
      expect(surface.specsFor(CntLens.business, phone)[1].span, CntSpan.half);
      expect(surface.keyFor(CntLens.price), 'tela--price');
    });
  });

  group('serialização', () {
    test('ida e volta', () {
      final layout = ScreenLayout(
        order: const ['b', 'a'],
        hidden: const {'a'},
        spans: const {'b': CntSpan.twoThirds},
        side: const {'c'},
      );
      final json = layout.toJson();
      expect(json, {
        'o': ['b', 'a'],
        'h': ['a'],
        's': {'b': 'two-thirds'},
        'a': ['c'],
      });
      expect(ScreenLayout.fromJson(json), layout);
    });

    test('o que não se entende é ausente naquele ponto', () {
      expect(ScreenLayout.fromJson('texto'), isNull);
      expect(ScreenLayout.fromJson({'o': 3}), isNull);
      expect(
        ScreenLayout.fromJson({
          'o': ['a', 2, 'b'],
          'h': 'a',
          's': {'a': 'quarter', 'b': 'half', 'c': 4},
          'a': 1,
        }),
        ScreenLayout(order: const ['a', 'b'], spans: const {'b': CntSpan.half}),
      );
    });

    test('acima de 40 ids, o resto é ignorado', () {
      final layout = ScreenLayout(order: [for (var i = 0; i < 50; i++) 'b$i']);
      expect(layout.toJson()['o'], hasLength(40));
      expect(ScreenLayout.fromJson(layout.toJson())!.order, hasLength(40));
    });

    test('documento: ida e volta, com navegação', () {
      final document = LayoutDocument(
        forms: {
          CntLayoutForm.large: {
            'visao-geral--business': ScreenLayout(order: const ['a']),
          },
        },
        nav: const NavLayout(
          order: ['proventos', 'visao-geral'],
          bar: ['visao-geral', 'ativos', 'proventos', 'travessia'],
        ),
      );
      final json = document.toJson();
      expect(json['v'], 1);
      expect(LayoutDocument.fromJson(json), document);
    });

    test('a barra só vale com quatro telas', () {
      expect(
        NavLayout.fromJson({
          'bar': ['visao-geral', 'ativos'],
        })?.bar,
        isNull,
      );
    });

    test('versão desconhecida vale como ausente e é reconhecida', () {
      for (final raw in [
        {'v': 2, 'large': <String, Object?>{}},
        {'large': <String, Object?>{}},
        'texto',
      ]) {
        final document = LayoutDocument.fromJson(raw);
        expect(document.forms, isEmpty);
        expect(document.foreign, isTrue);
      }
      expect(LayoutDocument.fromJson(null).foreign, isFalse);
    });
  });

  test('a forma vem da largura da janela', () {
    expect(CntLayoutForm.forWidth(767), CntLayoutForm.phone);
    expect(CntLayoutForm.forWidth(768), CntLayoutForm.large);
  });

  test('chave aceita pelas regras', () {
    expect(validLayoutKey('visao-geral.kpis--price'), isTrue);
    for (final key in ['', 'Visao', 'a/b', 'é', 'a' * 49]) {
      expect(validLayoutKey(key), isFalse, reason: key);
    }
  });
}
