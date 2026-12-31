import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_slider_field.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/explore_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_asset_list.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/explorar.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/cume_widths.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

Widget _screen(ScreenState state) => Builder(builder: state.builder);

ScreenState _state(String tab, String name) => explorarScreens
    .firstWhere((screen) => screen.name.endsWith(tab))
    .states
    .firstWhere((state) => state.name == name);

CumeCase _at(double width) =>
    (width: width, scale: 1, dark: true, masked: false);

void main() {
  for (final screen in explorarScreens) {
    testCume(
      screen.name,
      build: (_) => _screen(screen.states.first),
      settle: _settle,
    );
    for (final state in screen.states.skip(1)) {
      testWidgets('${screen.name} · ${state.name}, nas seis larguras', (
        tester,
      ) async {
        for (final width in cumeWidths) {
          await showCume(tester, _screen(state), _at(width));
          await _settle(tester);
          expect(tester.takeException(), isNull, reason: '$width');
          // Falha e vazio da página ficam no centro, sem card.
          expect(
            cumeProblems(tester, _at(width))
              ..remove('nenhum card, grade ou tabela na tela'),
            isEmpty,
            reason: '$width',
          );
          await tester.pumpWidget(const SizedBox());
        }
      });
    }
  }

  testCume(
    'Explorar com os filtros abertos',
    build: (_) => _screen(_state('Buscar ativos', 'Pronto')),
    settle: (tester) async {
      await _settle(tester);
      await tester.tap(find.text('Filtros'));
      await _settle(tester);
    },
  );

  testWidgets('Os filtros ganham colunas sem passar do máximo por item', (
    tester,
  ) async {
    Future<int> columns(double width) async {
      await showCume(
        tester,
        _screen(_state('Buscar ativos', 'Pronto')),
        _at(width),
      );
      await _settle(tester);
      if (find.byType(CntSliderField).evaluate().isEmpty) {
        await tester.tap(find.text('Filtros'));
        await _settle(tester);
      }
      final fields = [
        for (final field in find.byType(CntSliderField).evaluate())
          tester.getRect(find.byElementPredicate((e) => e == field)),
      ];
      expect(fields, hasLength(9));
      if (width >= 1200) {
        for (final rect in fields) {
          expect(rect.width, lessThanOrEqualTo(CntStatStrip.itemMax + .1));
        }
      }
      return fields.where((rect) => rect.top == fields.first.top).length;
    }

    expect(await columns(390), 1);
    expect(await columns(1440), 3);
    // Quatro colunas deixariam o nono sozinho.
    expect(await columns(2560), 3);
  });

  testWidgets(
    'As colunas da lista crescem juntas, e o preço fica perto do nome',
    (tester) async {
      for (final (tab, ticker) in [
        ('Buscar ativos', 'PETR4'),
        ('Fundos imobiliários', 'KNCR11'),
      ]) {
        Future<({double price, double second, double away})> at(
          double width,
        ) async {
          await showCume(tester, _screen(_state(tab, 'Pronto')), _at(width));
          await _settle(tester);
          final identity = find.ancestor(
            of: find.text(ticker),
            matching: find.byType(ExploreAssetIdentity),
          );
          final row = find.ancestor(
            of: identity,
            matching: find.byType(CntDataRow),
          );
          final columns = [
            for (final cell
                in find
                    .descendant(of: row, matching: find.byType(ExploreValue))
                    .evaluate())
              tester.getRect(find.byElementPredicate((e) => e == cell)).right,
          ];
          final start = tester.getRect(identity).left;
          final name = tester.getRect(find.text(ticker)).right;
          return (
            price: columns[0] - start,
            second: columns[1] - columns[0],
            away: columns[0] - name,
          );
        }

        final small = await at(1440), wide = await at(2560);
        final growth = wide.price / small.price;
        // Em 2560 entram outras colunas, que também dividem a largura.
        expect(growth, greaterThan(1.4), reason: tab);
        expect(wide.second / small.second, closeTo(growth, .1), reason: tab);
        // Antes, só a coluna do nome crescia, e passava de 1.300.
        expect(wide.away, lessThan(800), reason: tab);
      }
    },
  );

  testWidgets('Métrica ausente é travessão e a sigla abre a ajuda', (
    tester,
  ) async {
    await showCume(
      tester,
      _screen(_state('Comparador', 'Pronto')),
      _at(1440),
      height: 2400,
    );
    await _settle(tester);
    expect(find.text('N/D'), findsNothing);
    expect(find.text(CntFormat.missing), findsWidgets);
    expect(find.text('14,20%'), findsOneWidget);
    expect(find.text('R\$\u00A0233,09\u00A0bi'), findsOneWidget);
    expect(find.text('CAGR receitas (5a)'), findsNothing);
    await tester.tap(find.byTooltip('Entenda P/L'));
    await _settle(tester);
    expect(find.textContaining('Preço da ação dividido pelo lucro'), findsOne);
  });

  test('Valor de mercado tem duas casas, também abaixo de um bilhão', () {
    expect(exploreMarketCap(233.088), 'R\$\u00A0233,09\u00A0bi');
    expect(exploreMarketCap(1), 'R\$\u00A01,00\u00A0bi');
    expect(exploreMarketCap(.999999), 'R\$\u00A01,00\u00A0bi');
    expect(exploreMarketCap(.0042), 'R\$\u00A04,20\u00A0mi');
  });

  testWidgets('DY tem duas casas na lista, nos fundos e nos filtros', (
    tester,
  ) async {
    for (final (tab, percent) in [
      ('Buscar ativos', '9,40%'),
      ('Fundos imobiliários', '8,90%'),
    ]) {
      await showCume(tester, _screen(_state(tab, 'Pronto')), _at(1440));
      await _settle(tester);
      expect(find.text(percent), findsOneWidget, reason: tab);
    }
    await showCume(
      tester,
      _screen(_state('Buscar ativos', 'Pronto')),
      _at(1440),
    );
    await _settle(tester);
    // O ROE continua com uma.
    expect(find.text('28,4%'), findsOneWidget);
    await tester.tap(find.text('Filtros'));
    await _settle(tester);
    CntSliderField field(String label) => tester.widget(
      find.byWidgetPredicate((w) => w is CntSliderField && w.label == label),
    );
    expect(field('DY mínimo (12m)').format(8.5), '8,50%');
    expect(field('ROE mínimo').format(8.5), '8,5%');
    field('DY mínimo (12m)').onChangeEnd!(8.5);
    await _settle(tester);
    await tester.tap(find.text('Aplicar filtros'));
    await _settle(tester);
    expect(find.text('DY ≥ 8,50%'), findsOneWidget);
  });

  testWidgets('Alertas em duas colunas só onde cabem', (tester) async {
    Future<bool> paired(double width) async {
      await showCume(
        tester,
        _screen(_state('Alertas de preço', 'Pronto')),
        _at(width),
        height: 1800,
      );
      await _settle(tester);
      return tester.getTopLeft(find.text('PETR4')).dy ==
          tester.getTopLeft(find.text('WEGE3')).dy;
    }

    expect(await paired(390), isFalse);
    expect(await paired(1920), isTrue);
  });

  testWidgets('Falha de salvar, de excluir e de carregar ficam separadas', (
    tester,
  ) async {
    final size = _at(1440);
    await showCume(
      tester,
      _screen(_state('Alertas de preço', 'Pronto')),
      size,
      height: 1800,
    );
    await _settle(tester);
    await tester.enterText(find.byType(TextField).first, 'PETR4');
    await tester.enterText(find.byType(TextField).last, '30,50');
    await tester.tap(find.text('Criar alerta'));
    await _settle(tester);
    expect(find.text('O alerta não foi salvo'), findsOneWidget);
    expect(find.byType(CntLoadFailure), findsNothing);
    expect(find.byType(CntBadge), findsWidgets);

    await showCume(
      tester,
      _screen(_state('Alertas de preço', 'Falha')),
      size,
      height: 1800,
    );
    await _settle(tester);
    expect(find.byType(CntLoadFailure), findsOneWidget);
    expect(find.text('Tentar de novo'), findsOneWidget);

    await showCume(
      tester,
      _screen(_state('Alertas de preço', 'Pronto')),
      size,
      height: 1800,
    );
    await _settle(tester);
    await tester.tap(find.byTooltip('Excluir alerta de WEGE3'));
    await _settle(tester);
    await tester.tap(find.text('Excluir alerta'));
    await _settle(tester);
    expect(find.text('O alerta não foi excluído'), findsOneWidget);
    expect(find.byType(CntLoadFailure), findsNothing);
  });

  testWidgets('Lista do catálogo vencida traz a ação no aviso', (tester) async {
    await showCume(
      tester,
      _screen(_state('Buscar ativos', 'Todas, lista vencida')),
      _at(1440),
    );
    await _settle(tester);
    expect(find.text('Atualizar lista'), findsOneWidget);
    expect(find.byType(CntLoadFailure), findsNothing);
    expect(find.text('HGLG11'), findsOneWidget);
  });

  testWidgets('Sem conexão, o aviso fica no topo e a lista continua', (
    tester,
  ) async {
    await showCume(
      tester,
      _screen(_state('Buscar ativos', 'Sem conexão')),
      _at(1440),
    );
    await _settle(tester);
    expect(find.text('Você está sem conexão'), findsOneWidget);
    expect(find.text('PETR4'), findsOneWidget);
  });
}
