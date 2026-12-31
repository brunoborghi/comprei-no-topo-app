import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/load_explore_profiles.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_explore_catalog.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_screener.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screener_stub.dart';

class _Quotes extends Mock implements MarketQuotesRepository {}

/// O buscador de verdade, com a API simulada, na tela.
void main() {
  late _Quotes catalog;

  Future<void> settle(WidgetTester tester) async {
    // A espera de 400 ms não pede quadro: o pumpAndSettle sozinho não a vê.
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
  }

  Future<void> show(
    WidgetTester tester,
    ScreenerStub api, {
    double width = 1440,
    ExploreCriteria criteria = const ExploreCriteria(),
  }) async {
    tester.view
      ..physicalSize = Size(width, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    catalog = _Quotes();
    final search = TextEditingController();
    addTearDown(search.dispose);
    final bloc = ExploreCatalogBloc(
      QueryExploreCatalog(catalog),
      SearchScreener(api),
      LoadExploreProfiles(catalog),
    )..add(CatalogRequested(criteria: criteria));
    addTearDown(bloc.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: BlocBuilder<ExploreCatalogBloc, ExploreState>(
              bloc: bloc,
              builder: (_, state) => ExploreScreener(
                list: state.search,
                controller: search,
                onRequest: bloc.add,
                compared: const [],
                onCompare: (_) {},
                onChart: (_) {},
                onAlert: (_) {},
                onRecord: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
  }

  for (final (chip, market, menu, has, lacks) in [
    (
      'Ações BR',
      ScreenerMarket.acoes,
      'Todos os setores',
      ['P/L máximo', 'ROE mínimo', 'Margem líquida mínima'],
      ['Liquidez diária mínima', 'Mínimo de cotistas'],
    ),
    (
      'FIIs',
      ScreenerMarket.fiis,
      'Todos os setores',
      ['Liquidez diária mínima', 'Mínimo de cotistas'],
      ['P/L máximo', 'ROE mínimo'],
    ),
    (
      'Fundos Listados',
      ScreenerMarket.fundosListados,
      'Todos os tipos',
      ['Liquidez diária mínima', 'Mínimo de cotistas'],
      ['P/L máximo', 'ROE mínimo'],
    ),
  ]) {
    testWidgets('$chip: filtros do mercado, sem chamar o catálogo', (
      tester,
    ) async {
      final api = ScreenerStub(screenerPage);
      await show(tester, api);
      await tester.tap(find.text(chip).first);
      await settle(tester);
      expect(api.asked.last.market, market);
      expect(find.text(menu), findsOneWidget);
      await tester.tap(find.text('Filtros'));
      await tester.pumpAndSettle();
      for (final label in has) {
        expect(find.text(label), findsOneWidget);
      }
      for (final label in lacks) {
        expect(find.text(label), findsNothing);
      }
      verifyZeroInteractions(catalog);
    });
  }

  testWidgets('no computador, a página 2 é outro pedido', (tester) async {
    final api = ScreenerStub(screenerPage);
    await show(tester, api);
    expect(find.text('ACO0'), findsWidgets);
    expect(find.text('25 itens'), findsOneWidget);
    await tester.tap(find.text('2'));
    await settle(tester);
    expect(api.asked.last.page, 2);
    expect(api.asked, hasLength(2));
    expect(find.text('ACO0'), findsNothing);
    expect(find.text('ACO10'), findsOneWidget);
  });

  testWidgets('filtro sem resultado não é falha, e a falha tenta de novo', (
    tester,
  ) async {
    final api = ScreenerStub((query) => screenerPage(query, items: const []));
    await show(tester, api);
    await tester.enterText(find.byType(TextField).first, 'XYZ');
    await settle(tester);
    expect(api.asked.last.search, 'XYZ');
    expect(find.text('Nenhum ativo atende a esses critérios'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);

    api.answer = (_) => const Err(NetworkFailure());
    await tester.tap(find.text('Limpar filtros').last);
    await settle(tester);
    expect(find.text('Nenhum ativo atende a esses critérios'), findsNothing);
    expect(find.text('Tentar de novo'), findsOneWidget);

    api.answer = screenerPage;
    await tester.tap(find.text('Tentar de novo'));
    await settle(tester);
    expect(find.text('ACO0'), findsWidgets);
  });

  testWidgets('com qualquer ordem, o nome e o valor ficam em uma linha', (
    tester,
  ) async {
    final api = ScreenerStub(
      (query) => screenerPage(
        query,
        items: [
          screenerRow(
            'TEST3',
            metrics: {
              for (final key in query.market.keys)
                key: key == ScreenerKey.totalInvestors ? 332220 : 328.3,
            },
          ),
        ],
      ),
    );
    final broken = <String>[];
    for (final width in [900.0, 1024.0, 1440.0]) {
      for (final market in [ScreenerMarket.acoes, ScreenerMarket.fiis]) {
        final criteria = ExploreCriteria(
          assetClass: market == ScreenerMarket.fiis
              ? AssetClass.fiis
              : AssetClass.acoesBr,
          // Todos os filtros ligados não espremem a tabela.
          limits: {for (final key in market.keys) key: 1},
        );
        for (final column in MarketColumn.forMarket(market)) {
          await show(
            tester,
            api,
            width: width,
            criteria: criteria.sortedBy(column.sortBy(ascending: false)),
          );
          final table = find.byType(ExploreAssetList);
          broken.addAll([
            for (final text
                in find
                    .descendant(of: table, matching: find.byType(Text))
                    .evaluate())
              if (tester.getSize(find.byWidget(text.widget).first).height > 24)
                '$width, ordem ${column.label}: ${(text.widget as Text).data}',
          ]);
        }
      }
    }
    expect(broken, isEmpty);
  });
}
