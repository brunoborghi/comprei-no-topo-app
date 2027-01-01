import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/bench_positions.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/assets_surfaces.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const tabs = [
    RaioXTabId.price,
    RaioXTabId.business,
    RaioXTabId.income,
    RaioXTabId.moves,
  ];
  final all = <CntArrangeSurface>[
    assetsSurface(bench: false),
    assetsSurface(bench: true),
    BenchLayout.surface,
    for (final lens in [true, false]) ...[
      RaioXSurfaces.tabs(lens: lens),
      for (final tab in tabs) RaioXSurfaces.of(tab, lens: lens),
    ],
  ];

  test('chaves aceitas pela conta, com blocos dentro do limite', () {
    for (final surface in all) {
      for (final lens in CntLens.values) {
        expect(validLayoutKey(surface.keyFor(lens)), isTrue);
        for (final form in CntLayoutForm.values) {
          // Confere também que a ordem padrão tem cada bloco uma vez.
          final layout = surface.resolve(lens, form, null);
          expect(layout.order.length, lessThanOrEqualTo(40));
          expect(layout.order.every(validLayoutKey), isTrue);
        }
      }
    }
  });

  test('só os ativos com visão guardam um Raio-X por visão', () {
    expect(
      RaioXSurfaces.of(RaioXTabId.income, lens: true).keyFor(CntLens.price),
      'raio-x.income--price',
    );
    expect(
      RaioXSurfaces.of(RaioXTabId.income, lens: false).keyFor(CntLens.price),
      'raio-x.income',
    );
  });

  group('Colunas da Tabela', () {
    const lens = CntLens.price;
    final everything = BenchColumn.values.toSet();
    final saved = BenchLayout.surface.resolve(lens, CntLayoutForm.large, null);
    final opened = BenchLayout.open(lens, saved);

    test('sem arranjo, as da visão na ordem de hoje', () {
      for (final lens in CntLens.values) {
        expect(
          BenchLayout.columns(BenchLayout.standard(lens), everything),
          BenchColumn.defaults(lens),
        );
      }
      expect(opened, BenchLayout.standard(lens));
      expect(BenchLayout.close(lens, opened), saved);
      expect(BenchLayout.toSave(lens, opened), isNull);
    });

    test('mudar e voltar apaga o arranjo', () {
      final off = BenchLayout.toggle(opened, BenchColumn.trend, on: false);
      expect(
        BenchLayout.columns(off, everything),
        isNot(contains(BenchColumn.trend)),
      );
      expect(BenchLayout.toSave(lens, off), off);
      final back = BenchLayout.toggle(off, BenchColumn.trend, on: true);
      expect(BenchLayout.toSave(lens, back), isNull);
    });

    test('uma coluna entra depois da que a precede', () {
      final next = BenchLayout.toggle(opened, BenchColumn.cost, on: true);
      expect(BenchLayout.columns(next, everything), const [
        BenchColumn.quote,
        BenchColumn.session,
        BenchColumn.trend,
        BenchColumn.cost,
        BenchColumn.profitability,
        BenchColumn.summit,
        BenchColumn.volatility,
        BenchColumn.balance,
      ]);
      var bare = opened;
      for (final column in BenchColumn.defaults(lens)) {
        bare = BenchLayout.toggle(bare, column, on: false);
      }
      expect(BenchLayout.columns(bare, everything), isEmpty);
      bare = BenchLayout.toggle(bare, BenchColumn.balance, on: true);
      bare = BenchLayout.toggle(bare, BenchColumn.quote, on: true);
      expect(BenchLayout.columns(bare, everything), const [
        BenchColumn.quote,
        BenchColumn.balance,
      ]);
    });

    test('as gravadas no aparelho viram ordem e ocultas', () {
      final moved = BenchLayout.fromDevice(lens, ['balance', 'cost', 'quote']);
      expect(BenchLayout.columns(moved, everything), const [
        BenchColumn.quote,
        BenchColumn.cost,
        BenchColumn.balance,
      ]);
      expect(moved.hidden, hasLength(BenchColumn.values.length - 3));
      // O que volta da conta é o mesmo.
      expect(
        BenchLayout.surface.resolve(
          lens,
          CntLayoutForm.large,
          ScreenLayout.fromJson(moved.toJson()),
        ),
        moved,
      );
      expect(
        BenchLayout.toSave(
          lens,
          BenchLayout.fromDevice(lens, [
            for (final column in BenchColumn.defaults(lens)) column.name,
          ]),
        ),
        isNull,
      );
    });

    test('sem fundamentos, a coluna some e guarda o lugar', () {
      const lens = CntLens.business;
      final order = BenchLayout.standard(lens).moveBefore(
        'price-book',
        'quote',
        {for (final column in everything) column.id},
      );
      final offered = {...everything}..remove(BenchColumn.priceBook);
      expect(BenchLayout.columns(order, offered).first, BenchColumn.quote);
      expect(
        BenchLayout.columns(order, everything).first,
        BenchColumn.priceBook,
      );
    });
  });
}
